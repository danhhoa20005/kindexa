import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

const _child = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockParentPickupBloc pickupBloc;

  setUpAll(() {
    registerFallbackValue(const ParentPickupRefreshed());
    registerFallbackValue(const ChildSelectorRefreshed());
  });

  setUp(() {
    childBloc = _MockChildSelectorBloc();
    pickupBloc = _MockParentPickupBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 's1'));
  });

  Widget buildApp() => MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        BlocProvider<ParentPickupBloc>.value(value: pickupBloc),
      ],
      child: const ParentPickupView(),
    ),
  );

  testWidgets('Chọn ngày đón theo giờ trường từ thanh tiêu đề', (tester) async {
    when(() => pickupBloc.state)
        .thenReturn(ParentPickupState(studentId: 's1', todayKey: SchoolTime.todayKey(), status: LoadStatus.success));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_month_outlined).first);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(ParentPickupDateChanged(SchoolTime.todayKey()))).called(1);
  });

  testWidgets('hiển thị người được phép đón, lịch sắp tới/lịch sử, chỉ hủy khi scheduled và KHÔNG có QR/OTP', (
    tester,
  ) async {
    when(() => pickupBloc.state).thenReturn(
      const ParentPickupState(
        studentId: 's1',
        todayKey: '2026-11-30',
        status: LoadStatus.success,
        authorizedPickers: [
          AuthorizedPicker(id: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ', phone: '0909'),
        ],
        records: [
          PickupRecord(
            id: 'p1',
            studentId: 's1',
            pickupDate: '2026-11-30',
            expectedPickupTime: '16:45',
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ'),
            status: 'scheduled',
          ),
          PickupRecord(
            id: 'p2',
            studentId: 's1',
            pickupDate: '2026-11-29',
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ'),
            status: 'confirmed',
            confirmedByName: 'Cô Mai',
          ),
        ],
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sắp tới'), findsOneWidget);
    expect(find.text('Lịch đón và bàn giao'), findsOneWidget);
    expect(find.text('Hủy lịch đón'), findsOneWidget);
    expect(find.text('Đăng ký người đón'), findsOneWidget);

    await tester.tap(find.text('Hôm nay'));
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(const ParentPickupDateChanged('2026-11-30'))).called(1);
    await tester.tap(find.text('Hủy lịch đón'));
    await tester.pumpAndSettle();
    final confirm = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
      'Thay đổi lịch',
    );
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(const ParentPickupCancelRequested(pickupId: 'p1', reason: 'Thay đổi lịch'))).called(1);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Cô Mai'), 200, scrollable: scrollable);
    expect(find.text('Lịch sử bàn giao gần đây'), findsOneWidget);
    expect(find.text('Cô Mai'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Yêu cầu đổi danh sách đón'), 200, scrollable: scrollable);
    expect(find.text('Người được phép đón'), findsOneWidget);
    expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
    expect(find.text('Yêu cầu đổi danh sách đón'), findsOneWidget);

    // SECURITY: tuyệt đối không hiển thị QR/OTP trên lịch thường
    expect(find.textContaining('QR'), findsNothing);
    expect(find.textContaining('OTP'), findsNothing);
    expect(find.byIcon(Icons.qr_code), findsNothing);
  });

  testWidgets('P2-18: CreatePickupView hỏi xác nhận bỏ thay đổi khi rời màn lúc form đang dirty', (tester) async {
    final createBloc = _MockCreatePickupBloc();
    when(() => createBloc.state).thenReturn(
      const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [AuthorizedPicker(id: 'pk1', fullName: 'Chị Ngọc', relationship: 'Mẹ')],
        selectedPickerId: 'pk1',
        initialPickerId: 'pk1',
        pickupDate: '2026-11-30',
        initialDate: '2026-11-30',
        note: 'Đón sớm ở cổng phụ',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                      BlocProvider<CreatePickupBloc>.value(value: createBloc),
                    ],
                    child: const CreatePickupView(),
                  ),
                ),
              ),
              child: const Text('Mở form'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở form'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Mở form'), findsOneWidget);
  });
}
