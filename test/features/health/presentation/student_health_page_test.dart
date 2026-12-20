import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_health_page.dart';
import 'package:school_mobile/features/health/presentation/pages/student_profile_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockStudentHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  const summary = StudentSummary(
    id: 's1',
    fullName: 'Bé Giả Lập',
    studentCode: 'HS99',
    classroomId: 'c1',
    className: 'Lớp Mầm 1',
    gender: 'female',
  );
  final detail = StudentDetail(
    summary: summary,
    address: '123 Đường Mẫu',
    bloodType: 'A+',
    allergies: const ['Đậu phộng — Nổi mẩn', 'Sữa bò'],
    allergyItems: const [
      StudentAllergyItem(allergen: 'Đậu phộng', severity: 'severe', note: 'Nổi mẩn'),
      StudentAllergyItem(allergen: 'Sữa bò', severity: 'mild'),
    ],
    diseaseNote: 'Cần giữ ấm cổ họng',
    growthRecords: [
      GrowthRecord(date: DateTime(2026, 9, 1), heightCm: 94.0, weightKg: 13.5),
      GrowthRecord(date: DateTime(2026, 11, 1), heightCm: 96.5, weightKg: 14.2),
    ],
    vaccinations: [VaccinationRecord(name: 'Sởi', doseNumber: 2, date: DateTime(2026, 10, 12))],
    authorizedPickers: const [
      AuthorizedPicker(
        id: 'p1',
        fullName: 'Chị Mẫu',
        phone: '0900000001',
        relationship: 'Mẹ',
        vehicleType: 'Xe máy',
        vehiclePlate: '29A1-12345',
      ),
    ],
    emergencyContactName: 'Anh Mẫu',
    emergencyContactPhone: '0900000002',
  );

  Widget wrap(
    Widget child, {
    required ChildSelectorBloc childBloc,
    required StudentHealthBloc healthBloc,
    Locale locale = const Locale('vi'),
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          BlocProvider<StudentHealthBloc>.value(value: healthBloc),
        ],
        child: child,
      ),
    );
  }

  testWidgets('StudentHealthView hiển thị số liệu, badge mức độ dị ứng, mũi tiêm theo locale và Semantics biểu đồ', (
    tester,
  ) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    when(() => healthBloc.state).thenReturn(
      StudentHealthState(
        status: LoadStatus.success,
        studentId: 's1',
        detail: detail,
        lastUpdated: DateTime(2026, 11, 30, 8, 30),
      ),
    );

    await tester.pumpWidget(wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    expect(find.text('96.5 cm'), findsOneWidget);
    expect(find.text('14.2 kg'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Biểu đồ tăng trưởng Chiều cao.*2 lần đo')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Đậu phộng'), 200);
    expect(find.text('Đậu phộng'), findsOneWidget);
    expect(find.text('Nặng'), findsOneWidget);
    expect(find.text('Sữa bò'), findsOneWidget);
    expect(find.text('Nhẹ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('A+'), 200);
    expect(find.text('A+'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sởi (Mũi 2)'), 200);
    expect(find.text('Sởi (Mũi 2)'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Đề nghị sửa hồ sơ'), 200);
    expect(find.text('Đề nghị sửa hồ sơ'), findsOneWidget);
  });

  testWidgets('P2-24: StudentHealthView định dạng số mũi tiêm theo locale tiếng Anh (Dose 2)', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    when(() => healthBloc.state)
        .thenReturn(StudentHealthState(status: LoadStatus.success, studentId: 's1', detail: detail));

    await tester.pumpWidget(
      wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc, locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Sởi (Dose 2)'), 200);
    expect(find.text('Sởi (Dose 2)'), findsOneWidget);
  });

  testWidgets('StudentProfileView hiển thị mã HS, địa chỉ, giới tính chuẩn hóa và người được phép đón', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    const otherSummary = StudentSummary(
      id: 's2',
      fullName: 'Bé Khác',
      studentCode: 'HS88',
      classroomId: 'c1',
      className: 'Lớp Mầm 1',
      gender: 'other',
    );
    final otherDetail = StudentDetail(
      summary: otherSummary,
      address: '123 Đường Mẫu',
      authorizedPickers: detail.authorizedPickers,
    );
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [otherSummary], selectedId: 's2'));
    when(() => healthBloc.state)
        .thenReturn(StudentHealthState(status: LoadStatus.success, studentId: 's2', detail: otherDetail));

    await tester.pumpWidget(wrap(const StudentProfileView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    expect(find.text('HS88'), findsOneWidget);
    expect(find.text('Khác'), findsOneWidget);
    expect(find.text('123 Đường Mẫu'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Chị Mẫu'), 200);
    expect(find.text('Chị Mẫu'), findsOneWidget);
    expect(find.text('Xe máy · 29A1-12345'), findsOneWidget);
  });

  testWidgets('P1-09: StudentHealthView pull-to-refresh an toàn khi BLoC đóng giữa chừng', (tester) async {
    final childBloc = _MockChildSelectorBloc();
    final healthBloc = _MockStudentHealthBloc();
    final controller = StreamController<StudentHealthState>.broadcast();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
    whenListen(
      healthBloc,
      controller.stream,
      initialState: StudentHealthState(status: LoadStatus.success, studentId: 's1', detail: detail),
    );

    await tester.pumpWidget(wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc));
    await tester.pumpAndSettle();

    final refresh = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
    final future = refresh.onRefresh();
    await controller.close();
    await expectLater(future, completes);
  });

  testWidgets(
    'STT 16-18: StudentProfileView & StudentHealthView hiển thị đủ khối xác nhận, liên hệ, chuyển lớp và trạng thái tiêm',
    (tester) async {
      final childBloc = _MockChildSelectorBloc();
      final healthBloc = _MockStudentHealthBloc();
      final authBloc = _MockAuthBloc();
      final richSummary = StudentSummary(
        id: 's10',
        fullName: 'Bé Minh An',
        studentCode: 'HS10',
        classroomId: 'c2',
        className: 'Lớp Chồi 1',
        gender: 'male',
        status: 'enrolled',
        admissionDate: DateTime(2025, 9, 5),
        avatarUrl: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );
      final richDetail = StudentDetail(
        summary: richSummary,
        schoolYear: '2026-2027',
        address: '88 Nguyễn Trãi',
        bloodType: 'B+',
        allergyItems: const [StudentAllergyItem(allergen: 'Hải sản', severity: 'severe')],
        diseaseNote: 'Viêm mũi dị ứng',
        notes: 'Bé ngủ trưa cần gối thấp',
        vaccinations: [
          VaccinationRecord(
            name: 'Viêm não Nhật Bản',
            doseNumber: 1,
            date: DateTime(2026, 8, 15),
            status: 'scheduled',
            facility: 'VNVC Cầu Giấy',
          ),
          const VaccinationRecord(name: 'Cúm mùa', doseNumber: 1, status: 'missed'),
        ],
        authorizedPickers: const [
          AuthorizedPicker(
            id: 'pk-1',
            fullName: 'Ông Nội Bé An',
            phone: '0912345678',
            relationship: 'Ông nội',
            photoUrl: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
          ),
        ],
        emergencyContactName: 'Bố Minh',
        emergencyContactPhone: '0987654321',
        emergencyContactRelationship: 'Bố',
      );
      final transfers = [
        StudentTransferRecord(
          id: 'tr-1',
          fromClassName: 'Lớp Mầm 1',
          toClassName: 'Lớp Chồi 1',
          schoolYear: '2026-2027',
          effectiveDate: DateTime(2026, 9, 1),
        ),
      ];

      when(() => childBloc.state)
          .thenReturn(ChildSelectorState(status: LoadStatus.success, children: [richSummary], selectedId: 's10'));
      when(() => healthBloc.state).thenReturn(
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's10',
          detail: richDetail,
          transferHistory: transfers,
          transferHistoryStatus: LoadStatus.success,
        ),
      );
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: 'u1',
              username: 'phuhuynh01',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Mẹ Thu Hà',
              phone: '0909112233',
              email: 'thuha@example.com',
            ),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<StudentHealthBloc>.value(value: healthBloc),
            ],
            child: const StudentProfileView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final avatars = tester.widgetList<AppAvatar>(find.byType(AppAvatar)).toList();
      expect(avatars.first.photoUrl, isNotEmpty);

      final profileScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('05/09/2025'), 200, scrollable: profileScrollable);
      expect(find.text('05/09/2025'), findsOneWidget);
      expect(find.text('2026-2027'), findsWidgets);

      await tester.scrollUntilVisible(find.text('thuha@example.com'), 200, scrollable: profileScrollable);
      expect(find.text('Mẹ Thu Hà'), findsOneWidget);
      expect(find.text('0909112233'), findsOneWidget);
      expect(find.text('thuha@example.com'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Bố Minh'), 200, scrollable: profileScrollable);
      expect(find.text('Bố Minh'), findsOneWidget);
      expect(find.text('Bố'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Xem chi tiết sức khỏe & biểu đồ'), 200, scrollable: profileScrollable);
      expect(find.text('Xem chi tiết sức khỏe & biểu đồ'), findsOneWidget);
      expect(find.text('Bé ngủ trưa cần gối thấp'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Lớp Mầm 1 → Lớp Chồi 1'), 200);
      expect(find.text('Lớp Mầm 1 → Lớp Chồi 1'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Xem các yêu cầu sửa hồ sơ đã gửi'), 200);
      expect(find.text('Xem các yêu cầu sửa hồ sơ đã gửi'), findsOneWidget);

      // Kiểm tra trạng thái mũi tiêm & cơ sở tiêm trên StudentHealthView
      await tester.pumpWidget(wrap(const StudentHealthView(), childBloc: childBloc, healthBloc: healthBloc));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Viêm não Nhật Bản (Mũi 1)'), 200);
      expect(find.text('Đã hẹn lịch'), findsOneWidget);
      expect(find.text('Cơ sở tiêm: VNVC Cầu Giấy'), findsOneWidget);
      expect(find.text('Chưa tiêm / Hoãn'), findsOneWidget);
    },
  );

  testWidgets(
    'P-08: StudentHealthView hiện thẻ Ghi nhận sức khỏe hôm nay (có dữ liệu/trống/lỗi), fallback YYYY-MM trên biểu đồ và ẩn nút yêu cầu khi tắt profileRequestsAnyOf',
    (tester) async {
      final childBloc = _MockChildSelectorBloc();
      final healthBloc = _MockStudentHealthBloc();
      final authBloc = _MockAuthBloc();

      const monthOnlyDetail = StudentDetail(
        summary: summary,
        growthRecords: [
          GrowthRecord(date: null, month: '2026-09', heightCm: 93.0, weightKg: 13.0),
          GrowthRecord(date: null, month: '2026-11', heightCm: 95.5, weightKg: 14.0),
        ],
      );

      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [summary], selectedId: 's1'));
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Mẹ Bé'),
            tenant: Tenant(
              id: 't1',
              code: 'HN',
              name: 'Kindexa',
              status: 'active',
              moduleGateConfigured: true,
              enabledModules: [TenantModules.students, TenantModules.dailyCare],
            ),
          ),
        ),
      );
      when(() => healthBloc.state).thenReturn(
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: monthOnlyDetail,
          todayHealthStatus: LoadStatus.success,
          todayHealthReport: StudentDailyReport(
            id: 'dr-1',
            dateKey: '2026-11-30',
            content: const CareContent(health: 'Bé vui vẻ, không sốt'),
            recordedByName: 'Cô Lan',
            sentAt: DateTime.utc(2026, 11, 30, 2, 30),
          ),
        ),
      );

      Widget wrapWithAuth(Widget page) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<StudentHealthBloc>.value(value: healthBloc),
          ],
          child: page,
        ),
      );

      await tester.pumpWidget(wrapWithAuth(const StudentHealthView()));
      await tester.pumpAndSettle();

      // 1. Thẻ ghi nhận sức khỏe hôm nay ở đầu màn hình + fallback kỳ đo MM/YYYY (09/2026, 11/2026).
      expect(find.text('Ghi nhận sức khỏe hôm nay'), findsOneWidget);
      expect(find.text('Bé vui vẻ, không sốt'), findsOneWidget);
      expect(find.textContaining('11/2026: 95.5 cm'), findsOneWidget);
      expect(find.textContaining('09/2026: 93.0 cm'), findsOneWidget);

      // 2. Khi cả feedback và pickups đều tắt -> ẩn nút gửi yêu cầu cập nhật trên cả Health & Profile.
      expect(find.text('Đề nghị sửa hồ sơ'), findsNothing);
      await tester.pumpWidget(wrapWithAuth(const StudentProfileView()));
      await tester.pumpAndSettle();
      expect(find.text('Đề nghị cập nhật hồ sơ'), findsNothing);
      expect(find.text('Xem các yêu cầu sửa hồ sơ đã gửi'), findsNothing);

      // 3. Khi nguồn ghi nhận sức khỏe hôm nay lỗi -> hiện ptUpHealthTodayLoadError độc lập.
      when(() => healthBloc.state).thenReturn(
        const StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: monthOnlyDetail,
          todayHealthStatus: LoadStatus.failure,
          todayHealthFailure: NetworkFailure(),
        ),
      );
      await tester.pumpWidget(wrapWithAuth(const StudentHealthView()));
      await tester.pumpAndSettle();
      expect(find.text('Chưa tải được ghi nhận sức khỏe trong ngày.'), findsOneWidget);
    },
  );
}
