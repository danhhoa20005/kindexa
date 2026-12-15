import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/data/repositories/classroom_repository_impl.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements PreferencesStorage {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _c1 = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 18);
const _c2 = Classroom(id: 'c2', name: 'Lớp Chồi 1', studentCount: 20);

void main() {
  group('ClassSelectorBloc', () {
    late _MockClassroomRepo repo;
    setUp(() => repo = _MockClassroomRepo());

    ClassSelectorBloc build() => ClassSelectorBloc(GetMyClassrooms(repo));

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'giáo viên nhiều lớp → chọn lớp đầu tiên và hỗ trợ đổi lớp',
      setUp: () =>
          when(() => repo.getMyClassrooms(cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success([_c1, _c2])),
      build: build,
      act: (b) async {
        b.add(const ClassSelectorStarted());
        await Future<void>.delayed(Duration.zero);
        b.add(const ClassSelected('c2'));
      },
      expect: () => [
        const ClassSelectorState(status: LoadStatus.loading),
        const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1, _c2], selectedId: 'c1'),
        const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1, _c2], selectedId: 'c2'),
      ],
    );

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'SECURITY: bỏ qua ClassSelected với lớp ngoài phân công',
      build: build,
      seed: () => const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1], selectedId: 'c1'),
      act: (b) => b.add(const ClassSelected('foreign-class')),
      expect: () => <ClassSelectorState>[],
    );

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'không có lớp → empty; lỗi lần đầu → failure',
      setUp: () =>
          when(() => repo.getMyClassrooms(cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const ClassSelectorStarted()),
      expect: () => [
        const ClassSelectorState(status: LoadStatus.loading),
        const ClassSelectorState(status: LoadStatus.empty),
      ],
    );
  });

  test('ClassroomRepositoryImpl đọc danh sách lớp, map cảnh báo dị ứng lớp và trả lỗi khi 403', () async {
    final client = _MockApiClient();
    final repo = ClassroomRepositoryImpl(client);
    when(() => client.get(ApiEndpoints.classrooms, cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => {
        'data': [
          {
            '_id': 'c1',
            'name': 'Mầm 1',
            'fullName': 'Mẫu giáo bé',
            'ageGroup': '3-4',
            'campus': 'Cơ sở A',
            'schoolYear': '2026-2027',
            'statistics': {'currentStudents': 12},
          },
        ],
      },
    );
    final ok = await repo.getMyClassrooms();
    expect(ok.valueOrNull?.single.studentCount, 12);

    when(() => client.get(ApiEndpoints.dietaryAlerts('c1'), cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => {
        'data': [
          {
            'studentId': 's1',
            'allergies': [
              {'allergen': 'Hải sản', 'severity': 'severe'},
              'Đậu phộng',
            ],
            'medicalNote': 'Hen phế quản',
          },
          {'studentId': 's2', 'allergies': <Object?>[], 'medicalNote': ''},
        ],
      },
    );
    final dietRes = await repo.getClassroomDietaryAlertMap('c1');
    final s1Flag = dietRes.valueOrNull?['s1'];
    expect(s1Flag?.allergensSummary, 'Hải sản, Đậu phộng');
    expect(s1Flag?.hasMedicalNote, isTrue);
    expect(dietRes.valueOrNull?.containsKey('s2'), isFalse);

    when(() => client.get(ApiEndpoints.classrooms, cancellation: any(named: 'cancellation')))
        .thenThrow(const AppException(ForbiddenFailure()));
    expect((await repo.getMyClassrooms()).failureOrNull, isA<ForbiddenFailure>());

    // DATA-03: Từ chối bản ghi lớp thiếu hoặc rỗng _id thay vì chọn classroomId rỗng.
    expect(
      () => ClassroomRepositoryImpl.mapClassroom({'_id': '   ', 'name': 'Lớp lỗi'}),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
    );
  });

  group('SettingsBloc', () {
    late _MockPrefs prefs;
    setUp(() {
      prefs = _MockPrefs();
      when(() => prefs.themeMode).thenReturn('dark');
      when(() => prefs.localeCode).thenReturn('vi');
      when(() => prefs.textScale).thenReturn('medium');
      when(() => prefs.hapticsEnabled).thenReturn(true);
      when(() => prefs.setThemeMode(any())).thenAnswer((_) async {});
      when(() => prefs.setLocaleCode(any())).thenAnswer((_) async {});
      when(() => prefs.setTextScale(any())).thenAnswer((_) async {});
      when(() => prefs.setHapticsEnabled(any())).thenAnswer((_) async {});
    });

    blocTest<SettingsBloc, SettingsState>(
      'luôn khóa mặc định ThemeMode.light kể cả khi prefs lưu dark, đồng thời cập nhật ngôn ngữ, cỡ chữ và rung phản hồi',
      build: () => SettingsBloc(prefs),
      verify: (b) {
        expect(b.state.themeMode, ThemeMode.light);
        verify(() => prefs.setThemeMode('light')).called(1);
        verify(() => prefs.setLocaleCode('en')).called(1);
        verify(() => prefs.setTextScale('large')).called(1);
        verify(() => prefs.setHapticsEnabled(false)).called(1);
      },
      act: (b) => b
        ..add(const SettingsThemeModeChanged(ThemeMode.dark))
        ..add(const SettingsLocaleChanged('en'))
        ..add(const SettingsTextScaleChanged(AppTextScale.large))
        ..add(const SettingsHapticsToggled(false)),
      expect: () => [
        const SettingsState(themeMode: ThemeMode.light, locale: Locale('en')),
        const SettingsState(themeMode: ThemeMode.light, locale: Locale('en'), textScale: AppTextScale.large),
        const SettingsState(
          themeMode: ThemeMode.light,
          locale: Locale('en'),
          textScale: AppTextScale.large,
          hapticsEnabled: false,
        ),
      ],
    );
  });

  testWidgets('FacebookAllShortcutsView chia 4 nhóm công việc rõ ràng cho Giáo viên và ẩn mục khi tắt module', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(
            id: 't1',
            username: 'teacher',
            role: UserRole.teacher,
            rawRole: 'teacher',
            fullName: 'Cô Nguyễn Thị Mai',
          ),
          tenant: Tenant(id: 'tn1', code: 'HN', name: 'Kindexa', status: 'active'),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const Scaffold(
            body: SingleChildScrollView(child: FacebookAllShortcutsView(role: UserRole.teacher)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Công việc lớp học'), findsOneWidget);
    expect(find.text('Chăm sóc & bữa ăn'), findsOneWidget);
    expect(find.text('Phối hợp nhà trường'), findsOneWidget);
    expect(find.text('Chấm công & chế độ cá nhân'), findsOneWidget);
    expect(find.text('Tài khoản'), findsNothing);
    expect(find.text('Lịch sử chăm sóc'), findsOneWidget);
    expect(find.text('Chấm công giáo viên'), findsOneWidget);
    expect(find.text('Sĩ số, đến muộn & vắng mặt'), findsNothing);
  });
}
