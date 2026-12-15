import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_banner.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_tuition_datasource.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/teacher_attendance_page.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:school_mobile/features/chat/data/mappers/chat_mapper.dart';
import 'package:school_mobile/features/chat/presentation/widgets/conversation_tile.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_otp_cards.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/widgets/chef_safety_step_sheet.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/pickup_record_card.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_dashboard_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_sync_scope.dart';
import 'package:school_mobile/features/staff_tasks/data/mappers/staff_tasks_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChefSafetyInventoryBloc extends MockBloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState>
    implements ChefSafetyInventoryBloc {}

class _MockTeacherAttendanceBloc extends MockBloc<TeacherAttendanceEvent, TeacherAttendanceState>
    implements TeacherAttendanceBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockPrincipalDashboardBloc extends MockBloc<PrincipalDashboardEvent, PrincipalDashboardState>
    implements PrincipalDashboardBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockSearchPickupStudents extends Mock implements SearchPickupStudents {}

class _MockRequestPickupOtp extends Mock implements RequestPickupOtp {}

class _MockVerifyPickupOtp extends Mock implements VerifyPickupOtp {}

Widget _wrap(Widget child, {MediaQueryData? mediaQuery}) {
  final app = MaterialApp(
    theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: child,
  );
  if (mediaQuery == null) return app;
  return MediaQuery(data: mediaQuery, child: app);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const ChefSafetyStepSubmitted(mealType: KitchenMealSlot.lunch, step: 1, checks: {}));
    registerFallbackValue(const GuardGateStudentSearchChanged(''));
  });

  group('Báo cáo test Kindexa Mobile (Android) — Kiểm thử hồi quy toàn diện', () {
    testWidgets(
      'S-24 (High): Kiểm thực 3 bước mặc định toàn bộ công tắc OFF và khóa nút Xác nhận đạt cho đến khi bật đủ',
      (tester) async {
        final bloc = _MockChefSafetyInventoryBloc();
        const idleState = ChefSafetyInventoryState(status: LoadStatus.success);
        whenListen(bloc, const Stream<ChefSafetyInventoryState>.empty(), initialState: idleState);

        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showChefSafetyStepSheet(ctx, bloc: bloc, mealType: KitchenMealSlot.lunch, step: 1),
                  child: const Text('Mở Bước 1'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở Bước 1'));
        await tester.pumpAndSettle();

        final initialTiles = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).toList();
        expect(initialTiles.length, 3);
        expect(initialTiles.every((tile) => !tile.value), isTrue);

        // Chưa bật đủ công tắc -> bấm nút Xác nhận đạt Bước 1 không gửi submit.
        await tester.tap(find.text('Xác nhận đạt Bước 1'), warnIfMissed: false);
        await tester.pumpAndSettle();
        verifyNever(() => bloc.add(any()));

        // Bật đủ 3 công tắc -> nút Xác nhận đạt Bước 1 mở khóa và gửi đúng payload passed=true.
        for (var i = 0; i < initialTiles.length; i++) {
          await tester.tap(find.byType(SwitchListTile).at(i));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Xác nhận đạt Bước 1'));
        await tester.pump();
        verify(
          () => bloc.add(
            any(
              that: isA<ChefSafetyStepSubmitted>()
                  .having((e) => e.checks.values.every((v) => v == true), 'allChecksPassed', isTrue)
                  .having((e) => e.step, 'step', 1),
            ),
          ),
        ).called(1);
      },
    );

    testWidgets(
      'S-12 (Medium): Banner Hoàn tác điểm danh tự ẩn sau 6s kể cả khi accessibleNavigation=true và xóa sạch nháp khi đăng xuất',
      (tester) async {
        final teacherBloc = _MockTeacherAttendanceBloc();
        final classBloc = _MockClassSelectorBloc();
        when(() => classBloc.state).thenReturn(
          const ClassSelectorState(
            status: LoadStatus.success,
            classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 2)],
            selectedId: 'c1',
          ),
        );
        when(() => teacherBloc.state).thenReturn(
          const TeacherAttendanceState(
            classroomId: 'c1',
            dateKey: '2026-12-11',
            status: LoadStatus.success,
            rows: [
              AttendanceRow(
                student: StudentSummary(id: 's1', fullName: 'Bé Gia Hân'),
                draftStatus: AttendanceStatus.present,
              ),
              AttendanceRow(
                student: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi'),
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          _wrap(
            MediaQuery(
              data: const MediaQueryData(size: Size(360, 800), accessibleNavigation: true),
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                  BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
                ],
                child: const TeacherAttendanceView(),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Đánh dấu Có mặt (1 bé chưa ghi)'));
        await tester.pump();

        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Hoàn tác'), findsOneWidget);

        // Sau 6 giây banner nội cục tự đóng, không treo vĩnh viễn che bottom nav.
        await tester.pump(const Duration(seconds: 7));
        expect(find.text('Hoàn tác'), findsNothing);

        // Khi đăng xuất / đổi phiên, bộ nhớ tạm chỉ đạo BGH và OTP giáo viên bị dọn sạch.
        PrincipalDirectiveDraftMemory.title = 'Nháp cũ';
        TeacherPickupOtpSessionMemory.save(
          const PickupStudentSearchItem(id: 'stu-1', fullName: 'Trần Bảo An'),
          PickupOtpChallenge(challengeId: 'ch-1', expiresAt: DateTime.now().add(const Duration(minutes: 9))),
        );
        purgeSessionImageCaches();
        expect(PrincipalDirectiveDraftMemory.title, isEmpty);
        expect(TeacherPickupOtpSessionMemory.latestUnexpired(), isNull);
      },
    );

    testWidgets('S-15 (Medium): GuardOtpRequestCard mở danh sách tìm kiếm + phân trang vượt giới hạn 10 học sinh đầu', (
      tester,
    ) async {
      final bloc = _MockGuardGatePickupBloc();
      final studentsPage1 = List<GuardStudentSummary>.generate(
        10,
        (i) => GuardStudentSummary(id: 's-$i', fullName: 'Học sinh $i', className: 'Mầm 1'),
      );
      const targetStudent = GuardStudentSummary(id: 's-22', fullName: 'Trần Bảo An', className: 'Lá 2');
      final controller = StreamController<GuardGatePickupState>.broadcast();
      addTearDown(controller.close);

      final initialState = GuardGatePickupState(
        status: LoadStatus.success,
        students: studentsPage1,
        studentsHasMore: true,
        studentsPage: 1,
      );
      whenListen(bloc, controller.stream, initialState: initialState);

      GuardStudentSummary? chosen;
      final nameCtrl = TextEditingController();
      final phoneCtrl = TextEditingController();
      final relCtrl = TextEditingController();
      final idCtrl = TextEditingController();
      final plateCtrl = TextEditingController();
      addTearDown(() {
        nameCtrl.dispose();
        phoneCtrl.dispose();
        relCtrl.dispose();
        idCtrl.dispose();
        plateCtrl.dispose();
      });

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: BlocProvider<GuardGatePickupBloc>.value(
              value: bloc,
              child: GuardOtpRequestCard(
                students: studentsPage1,
                selectedStudentId: 's-0',
                onSelectStudent: (s) => chosen = s,
                nameCtrl: nameCtrl,
                phoneCtrl: phoneCtrl,
                relationCtrl: relCtrl,
                idLast4Ctrl: idCtrl,
                plateCtrl: plateCtrl,
                busy: false,
                onSubmit: () {},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.textContaining('Học sinh 0'));
      await tester.pumpAndSettle();

      // Tìm học sinh ngoài 10 bé đầu tiên.
      await tester.enterText(find.byType(TextField).last, 'Trần Bảo An');
      await tester.pump(const Duration(milliseconds: 300));
      verify(() => bloc.add(const GuardGateStudentSearchChanged('Trần Bảo An'))).called(1);

      final searchedState = initialState.copyWith(
        students: const [targetStudent],
        studentsHasMore: false,
        searchQuery: 'Trần Bảo An',
      );
      when(() => bloc.state).thenReturn(searchedState);
      controller.add(searchedState);
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Trần Bảo An').last);
      await tester.pumpAndSettle();
      expect(chosen, targetStudent);
    });

    testWidgets(
      'S-25 (Low + Hình 15): Chỉ đạo BGH giữ nguyên nháp khi lỗi mạng và LucianRollingBanner 15 mục không ép chữ dọc',
      (tester) async {
        PrincipalDirectiveDraftMemory.clear();
        final bloc = _MockPrincipalDashboardBloc();
        final controller = StreamController<PrincipalDashboardState>.broadcast();
        addTearDown(controller.close);
        const idle = PrincipalDashboardState(status: LoadStatus.success);
        whenListen(bloc, controller.stream, initialState: idle);

        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showInternalDirectiveSheet(ctx, bloc: bloc),
                  child: const Text('Soạn chỉ đạo'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Soạn chỉ đạo'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).at(0), 'Họp khẩn an toàn cổng trường');
        await tester.enterText(find.byType(TextField).at(1), 'Rà soát toàn bộ sổ khách chưa checkout trước 17h00.');
        await tester.pump();

        // Giả lập rớt mạng -> sheet KHÔNG tự đóng và giữ nguyên nội dung nháp.
        const failed = PrincipalDashboardState(
          status: LoadStatus.success,
          submitStatus: SubmitStatus.failure,
          submitFailure: NetworkFailure(),
        );
        when(() => bloc.state).thenReturn(failed);
        controller.add(failed);
        await tester.pumpAndSettle();

        expect(find.text('Họp khẩn an toàn cổng trường'), findsOneWidget);
        expect(PrincipalDirectiveDraftMemory.title, 'Họp khẩn an toàn cổng trường');
        expect(PrincipalDirectiveDraftMemory.requestId, isNotEmpty);

        // Đóng sheet trước khi kiểm tra dải LucianRollingBanner.
        Navigator.of(tester.element(find.text('Họp khẩn an toàn cổng trường'))).pop();
        await tester.pumpAndSettle();

        // Hình 15: 15 thông báo AN NINH trên màn 360dp không bóp chữ thành 1 từ/dòng.
        await tester.binding.setSurfaceSize(const Size(360, 800));
        try {
          final messages = List<LucianBannerMessage>.generate(
            15,
            (i) => LucianBannerMessage(
              tag: 'AN NINH',
              title: 'Khách Lê Văn B chưa checkout quá giờ quy định #${i + 1}',
              subtitle: 'Vui lòng kiểm tra cổng chính và xác nhận giờ ra thực tế.',
            ),
          );

          await tester.pumpWidget(
            _wrap(
              Scaffold(
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LucianRollingBanner(messages: messages),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('1/15'), findsOneWidget);
          final titleBox = tester.renderObject<RenderBox>(
            find.text('Khách Lê Văn B chưa checkout quá giờ quy định #1'),
          );
          expect(titleBox.size.width, greaterThan(220));
        } finally {
          await tester.binding.setSurfaceSize(null);
        }
      },
    );

    testWidgets(
      'L-02, L-03 & S-04: LoginForm ẩn mặc định Mã trường (tự dò trường), cố định vị trí 0.0px khi báo lỗi và hiển thị 2 cột khi xoay ngang',
      (tester) async {
        final authBloc = _MockAuthBloc();
        whenListen(
          authBloc,
          const Stream<AuthState>.empty(),
          initialState: const AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: 'HOANANG-A'),
        );

        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: BlocProvider<AuthBloc>.value(
                value: authBloc,
                child: const SingleChildScrollView(child: LoginForm(initialSchoolCode: 'HOANANG-A')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Mặc định ẩn hoàn toàn ô và nút Mã trường (chỉ có Tên đăng nhập & Mật khẩu).
        expect(find.text('Mã trường'), findsNothing);
        expect(find.byType(TextField), findsNWidgets(2));

        final passwordTopBefore = tester.getTopLeft(find.byType(TextField).at(1)).dy;
        final submitTopBefore = tester.getTopLeft(find.text('Đăng nhập')).dy;

        // Bấm Đăng nhập khi bỏ trống tài khoản/mật khẩu -> thông báo lỗi hiện bên dưới, vị trí nút không nhảy.
        await tester.tap(find.text('Đăng nhập'));
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(find.byType(TextField).at(1)).dy, passwordTopBefore);
        expect(tester.getTopLeft(find.text('Đăng nhập')).dy, submitTopBefore);

        // S-04: Khi server báo trùng tài khoản đa trường (requiresSchoolCode), nút xóa nhanh Mã trường xóa sạch 'HOANANG-A'.
        final multiTenantBloc = _MockAuthBloc();
        whenListen(
          multiTenantBloc,
          const Stream<AuthState>.empty(),
          initialState: const AuthState(status: AuthStatus.unauthenticated, requiresSchoolCode: true),
        );
        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: BlocProvider<AuthBloc>.value(
                value: multiTenantBloc,
                child: const SingleChildScrollView(child: LoginForm(initialSchoolCode: 'HOANANG-A')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.cancel_outlined));
        await tester.pump();
        final schoolField = tester.widget<TextField>(find.byType(TextField).at(2));
        expect(schoolField.controller?.text, isEmpty);

        // L-03: Xoay ngang 820x360 hiển thị 2 cột song song (thương hiệu bên trái, form bên phải) ngay trên khung đầu.
        await tester.binding.setSurfaceSize(const Size(820, 360));
        try {
          await tester.pumpWidget(_wrap(BlocProvider<AuthBloc>.value(value: authBloc, child: const LoginPage())));
          await tester.pump(const Duration(milliseconds: 120));

          expect(tester.takeException(), isNull);
          final formLeft = tester.getTopLeft(find.byType(LoginForm)).dx;
          expect(formLeft, greaterThan(300));
          expect(tester.getBottomRight(find.text('Đăng nhập')).dy, lessThanOrEqualTo(360));
        } finally {
          await tester.binding.setSurfaceSize(null);
        }
      },
    );

    testWidgets('S-23: LucianSlideConfirm nhận vuốt ngang toàn dải và hỗ trợ chạm 2 lần kèm chỉ dẫn rõ ràng', (
      tester,
    ) async {
      var dragConfirmed = false;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: LucianSlideConfirm(
                label: 'Trượt để xác nhận khóa kỳ',
                confirmedLabel: 'Đã khóa kỳ',
                onConfirmed: () => dragConfirmed = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Kéo sang phải hoặc chạm 2 lần liên tiếp để xác nhận'), findsOneWidget);
      await tester.drag(find.text('Trượt để xác nhận khóa kỳ'), const Offset(280, 0));
      await tester.pumpAndSettle();
      expect(dragConfirmed, isTrue);

      var tapConfirmed = false;
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: LucianSlideConfirm(
                key: const ValueKey('tap-mode'),
                label: 'Trượt để duyệt bảng lương',
                confirmedLabel: 'Đã duyệt',
                onConfirmed: () => tapConfirmed = true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('tap-mode')));
      await tester.pump();
      expect(tapConfirmed, isFalse);
      expect(find.text('Chạm lần nữa để xác nhận'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tap-mode')));
      await tester.pumpAndSettle();
      expect(tapConfirmed, isTrue);
    });

    testWidgets(
      'S-16, S-17 & S-22: Xác minh che SĐT đón trẻ, GV phụ trách lớp trong chat và đồng bộ số liệu liên tab BGH',
      (tester) async {
        // S-16: PickupRecordCard che số điện thoại người đón hộ trên thẻ danh sách.
        await tester.pumpWidget(
          _wrap(
            const Scaffold(
              body: PickupRecordCard(
                record: PickupRecord(
                  id: 'p1',
                  studentId: 's1',
                  studentName: 'Bé Gia Hân',
                  pickupDate: '2026-12-11',
                  status: 'scheduled',
                  picker: PickerInfo(fullName: 'Chú Hùng', relationship: 'uncle', phone: '0912345002'),
                ),
              ),
            ),
          ),
        );
        expect(find.textContaining('0912345002'), findsNothing);
        expect(find.textContaining('091****002'), findsOneWidget);

        // S-17: ChatMapper & ConversationTile phân biệt Giáo viên phụ trách lớp (isHomeroom=false) với GV chủ nhiệm.
        final supportConv = ChatMapper.conversation({
          '_id': 'conv-1',
          'isHomeroom': false,
          'otherUser': {
            '_id': 't-2',
            'profile': {'fullName': 'Cô Thu Hà'},
          },
          'student': {'_id': 's-1', 'fullName': 'Bé Gia Hân', 'className': 'Mầm 1'},
        });
        expect(supportConv.isHomeroom, isFalse);

        await tester.pumpWidget(
          _wrap(
            Scaffold(
              body: ConversationTile(conversation: supportConv, isParentViewer: true, onTap: () {}),
            ),
          ),
        );
        expect(find.textContaining('Giáo viên phụ trách lớp'), findsOneWidget);
        expect(find.textContaining('Giáo viên chủ nhiệm'), findsNothing);

        // S-22: PrincipalSyncHost phát tín hiệu làm mới khi duyệt ở tab Phê duyệt (branch 1) rồi quay về Tổng quan (branch 0).
        var observedRevision = 0;
        var branch = 1;
        late StateSetter setHostState;
        late BuildContext innerCtx;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (ctx, setState) {
              setHostState = setState;
              return PrincipalSyncHost(
                activeBranchIndex: branch,
                child: Builder(
                  builder: (c) {
                    innerCtx = c;
                    observedRevision = PrincipalSyncScope.watchRevision(c);
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        );
        expect(observedRevision, 0);
        PrincipalSyncScope.notifyMutated(innerCtx);
        await tester.pump();
        final afterMutate = observedRevision;
        expect(afterMutate, 1);

        setHostState(() => branch = 0);
        await tester.pump();
        expect(observedRevision, greaterThan(afterMutate));
      },
    );

    test('S-03, S-19 & S-21: Phân biệt nhân sự trùng tên, khôi phục OTP giáo viên 10 phút và lập học phí bù cho học sinh còn thiếu', () async {
      // S-03: Phân biệt 2 nhân sự trùng tên Lê Hoàng Nam bằng mã nhân viên.
      final guard1 = StaffTasksMapper.staffOption({
        '_id': 'u1',
        'name': 'Lê Hoàng Nam',
        'role': 'guard',
        'employeeCode': 'NV-BV01',
      });
      final guard2 = StaffTasksMapper.staffOption({
        '_id': 'u2',
        'name': 'Lê Hoàng Nam',
        'role': 'guard',
        'employeeCode': 'NV-BV02',
      });
      expect(guard1.displayLabel, 'Lê Hoàng Nam (NV-BV01)');
      expect(guard2.displayLabel, 'Lê Hoàng Nam (NV-BV02)');

      // S-19: TeacherPickupOtpBloc khôi phục phiên chờ OTP 10 phút khi đóng/mở lại modal.
      final otpBloc = TeacherPickupOtpBloc(
        searchStudents: _MockSearchPickupStudents(),
        requestOtp: _MockRequestPickupOtp(),
        verifyOtp: _MockVerifyPickupOtp(),
        debounceDuration: Duration.zero,
      );
      try {
        const otpStudent = PickupStudentSearchItem(id: 'stu-9', fullName: 'Trần Bảo An', className: 'Lá 2');
        final challenge = PickupOtpChallenge(
          challengeId: 'chal-99',
          phoneLast4: '5002',
          expiresAt: DateTime.now().add(const Duration(minutes: 8)),
        );
        otpBloc.add(TeacherPickupOtpChallengeRestored(student: otpStudent, challenge: challenge));
        await Future<void>.delayed(Duration.zero);
        expect(otpBloc.state.isWaitingOtp, isTrue);
        expect(otpBloc.state.challenge?.challengeId, 'chal-99');
      } finally {
        await otpBloc.close();
      }

      // S-21: Lập học phí hàng loạt khi lớp 9 bé đã có 4 hóa đơn -> lập tiếp cho 5 bé còn thiếu (kể cả fallback 409 legacy).
      final preview = TuitionOpsMapper.bulkPreviewFromJson({
        'period': '2026-12',
        'perStudent': 3500000,
        'studentCount': 9,
        'existingCount': 4,
        'totalAmount': 17500000,
        'canCreate': false,
      });
      expect(preview.creatableCount, 5);
      expect(preview.hasCreatableStudents, isTrue);

      final apiClient = _MockApiClient();
      final createdStudents = <String>[];
      when(() => apiClient.post(ApiEndpoints.financeTuitionBulk, body: any(named: 'body')))
          .thenThrow(const AppException(ConflictFailure(message: '4 học sinh đã có hóa đơn')));
      when(() => apiClient.post(ApiEndpoints.financeTuitionBulkPreview, body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {
            'studentCredits': [
              {'studentId': 'st-1', 'hasExistingInvoice': true},
              {'studentId': 'st-2', 'hasExistingInvoice': false},
              {'studentId': 'st-3', 'hasExistingInvoice': false},
            ],
          },
        },
      );
      when(() => apiClient.get(ApiEndpoints.financeInvoices, query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'data': [
            {
              '_id': 'inv-1',
              'invoiceNumber': 'HD-001',
              'studentId': 'st-1',
              'period': '2026-12',
              'tuitionBase': 3000000,
              'totalAmount': 3000000,
              'paidAmount': 0,
              'status': 'unpaid',
            },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 1, 'totalPages': 1},
        },
      );
      when(
        () => apiClient.post(
          ApiEndpoints.financeTuition,
          body: any(named: 'body'),
          headers: any(named: 'headers'),
        ),
      ).thenAnswer((inv) async {
        final body = inv.namedArguments[#body] as Map<String, Object?>;
        createdStudents.add(body['studentId']! as String);
        return {'success': true};
      });

      final ds = AccountingTuitionDatasource(apiClient);
      await ds.createBulkTuition(
        const BulkTuitionInput(
          classroomId: 'cls-1',
          period: '2026-12',
          tuitionBase: 3000000,
          mealFee: 500000,
          busFee: 0,
          extraFee: 0,
          discount: 0,
          dueDateKey: '2026-12-20',
        ),
      );
      expect(createdStudents, ['st-2', 'st-3']);
    });
  });
}
