import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/lucian_account_popup.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/core/widgets/lucian_otp_input.dart';
import 'package:school_mobile/core/widgets/lucian_period_control.dart';
import 'package:school_mobile/core/widgets/lucian_popup_toast.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_banner.dart';
import 'package:school_mobile/core/widgets/lucian_toast_card.dart';
import 'package:school_mobile/core/widgets/lucian_trash_painter.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/bloc/change_password_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/usecases/staff_timekeeping_usecases.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChangePasswordBloc extends MockBloc<ChangePasswordEvent, ChangePasswordState>
    implements ChangePasswordBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockChangePasswordUseCase extends Mock implements ChangePasswordUseCase {}

class _MockSubmitFeedback extends Mock implements SubmitFeedback {}

class _MockSubmitLeaveRequest extends Mock implements SubmitLeaveRequest {}

class _MockCreateAnnouncement extends Mock implements CreateAnnouncement {}

class _MockStaffTasksRepo extends Mock implements StaffTasksRepository {}

class _MockGetMyTimekeeping extends Mock implements GetMyTimekeeping {}

class _MockSubmitTimekeepingCorrection extends Mock implements SubmitTimekeepingCorrection {}

class _MockPrefs extends Mock implements PreferencesStorage {}

Widget _wrap(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
  EdgeInsets viewInsets = EdgeInsets.zero,
  bool resizeToAvoidBottomInset = true,
  Size size = const Size(390, 844),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: disableAnimations, viewInsets: viewInsets),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        body: Center(child: child),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const FeedbackDraft(
        studentId: 's1',
        category: FeedbackCategory.general,
        subject: 'Góp ý',
        message: 'Nội dung góp ý hợp lệ',
      ),
    );
    registerFallbackValue(
      LeaveRequestDraft(
        studentId: 's1',
        startDate: DateTime(2026, 12, 4),
        endDate: DateTime(2026, 12, 4),
        reason: 'Bé bị cảm nhẹ ở nhà',
      ),
    );
    registerFallbackValue(
      const CorrectionRequestInput(
        workDate: '2026-12-03',
        adjustmentType: 'MISSING_CHECK_IN',
        requestedTime: '07:30',
        reason: 'Quên chấm công sáng',
      ),
    );
  });

  tearDown(() async {
    clearLucianPopupToasts();
    await sl.reset();
  });

  group('Lucian A11y & Reduced Motion (LUC-01..LUC-07)', () {
    testWidgets(
      'LUC-01: LucianRollingBanner hỗ trợ Tạm dừng/Tiếp tục, nút 48dp, tag >=12sp và tắt timer khi Reduced Motion',
      (tester) async {
        const msgs = [
          LucianBannerMessage(title: 'Tin số 1', subtitle: 'Mô tả 1', tag: 'MỚI'),
          LucianBannerMessage(title: 'Tin số 2', subtitle: 'Mô tả 2', tag: 'HOT'),
        ];

        await tester.pumpWidget(_wrap(const LucianRollingBanner(messages: msgs, autoRotate: true)));
        await tester.pump();

        // Tag đạt chuẩn cỡ chữ tối thiểu >= 12sp (HN9-011 / FR-011).
        final tagText = tester.widget<Text>(find.text('MỚI'));
        expect(tagText.style?.fontSize, 12);

        // Cả 3 nút biểu tượng (Tạm dừng, Tiếp theo, Đóng) đều đạt vùng chạm >= 48×48dp.
        for (final tip in const ['Tạm dừng tin chạy', 'Tin tiếp theo', 'Đóng dải tin']) {
          final btnFinder = find.byTooltip(tip);
          expect(btnFinder, findsOneWidget);
          final sz = tester.getSize(btnFinder);
          expect(sz.width, greaterThanOrEqualTo(48));
          expect(sz.height, greaterThanOrEqualTo(48));
        }

        // Tự động chuyển sang tin 2 sau 4 giây.
        await tester.pump(const Duration(milliseconds: 4100));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Tin số 2'), findsOneWidget);

        // Bấm Tạm dừng → đổi tooltip thành Tiếp tục và dừng xoay sau 4.5 giây.
        await tester.tap(find.byTooltip('Tạm dừng tin chạy'));
        await tester.pump();
        expect(find.byTooltip('Tiếp tục tin chạy'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 4500));
        await tester.pump();
        expect(find.text('Tin số 2'), findsOneWidget);

        // Bấm Tiếp tục → mở lại xoay; sau đó di chuyển focus bàn phím vào banner phải tạm dừng xoay.
        await tester.tap(find.byTooltip('Tiếp tục tin chạy'));
        await tester.pump();
        expect(find.byTooltip('Tạm dừng tin chạy'), findsOneWidget);

        FocusScope.of(tester.element(find.byType(LucianRollingBanner))).nextFocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 4500));
        await tester.pump();
        expect(find.text('Tin số 2'), findsOneWidget);

        // Bỏ focus và chuyển sang Reduced Motion phải hủy timer ngay.
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
        await tester.pumpWidget(
          _wrap(const LucianRollingBanner(messages: msgs, autoRotate: true), disableAnimations: true),
        );
        await tester.pump(const Duration(milliseconds: 5000));
        await tester.pumpAndSettle();
        expect(find.text('Tin số 2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('LUC-01: LucianRollingBanner khởi tạo với Reduced Motion không chạy Timer.periodic', (tester) async {
      const msgs = [
        LucianBannerMessage(title: 'Tin A', subtitle: 'Mô tả A'),
        LucianBannerMessage(title: 'Tin B', subtitle: 'Mô tả B'),
      ];

      await tester.pumpWidget(
        _wrap(const LucianRollingBanner(messages: msgs, autoRotate: true), disableAnimations: true),
      );
      await tester.pump(const Duration(milliseconds: 8500));
      await tester.pumpAndSettle();
      expect(find.text('Tin A'), findsOneWidget);
      expect(find.text('Tin B'), findsNothing);
    });

    testWidgets('LUC-02: LucianInlineAlert có nút đóng đạt vùng chạm >= 48×48dp', (tester) async {
      var dismissed = false;
      await tester.pumpWidget(
        _wrap(
          LucianInlineAlert(
            title: 'Lưu ý dị ứng',
            message: 'Kiểm tra thực đơn trước khi dùng bữa',
            dismissible: true,
            onDismissed: () => dismissed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final closeBtn = find.byTooltip('Ẩn thông báo');
      expect(closeBtn, findsOneWidget);
      final sz = tester.getSize(closeBtn);
      expect(sz.width, greaterThanOrEqualTo(48));
      expect(sz.height, greaterThanOrEqualTo(48));

      await tester.tap(closeBtn);
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    });

    testWidgets('LUC-03: LucianNotchedNavBar tôn trọng Reduced Motion và giữ nhãn Semantics', (tester) async {
      var current = 0;
      const items = [
        LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
        LucianNotchedNavItem(
          label: 'Tin nhắn',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble,
          badgeCount: 4,
        ),
      ];
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (_, setState) => LucianNotchedNavBar(
              items: items,
              selectedIndex: current,
              onSelected: (i) => setState(() => current = i),
            ),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Tin nhắn, 4 mới'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Tin nhắn, 4 mới'));
      await tester.pump();
      expect(current, 1);
    });

    testWidgets('LUC-04: LucianAccountPopup bọc mỗi mục bằng Semantics(button: true) và chiều cao >= 48dp', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showLucianAccountMenu(
                  ctx,
                  name: 'Cô Lan Phương',
                  subtitle: 'Lớp Mầm 1',
                  items: [
                    LucianAccountMenuItem(
                      label: 'Đổi mật khẩu',
                      icon: Icons.lock_outline_rounded,
                      onTap: () => tapped = true,
                    ),
                  ],
                ),
                child: const Text('Mở menu'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở menu'));
        await tester.pumpAndSettle();

        final menuItemSemantics = find.bySemanticsLabel('Đổi mật khẩu');
        expect(menuItemSemantics, findsOneWidget);
        final inkWellFinder = find.ancestor(of: find.text('Đổi mật khẩu'), matching: find.byType(InkWell));
        expect(tester.getSize(inkWellFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(menuItemSemantics);
        await tester.pumpAndSettle();
        expect(tapped, isTrue);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('LUC-05: LucianOtpInput khai báo Semantics(textField: true, label, hint)', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: LucianOtpInput(controller: controller, label: 'Mã OTP xác nhận'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final otpSemantics = find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.textField == true &&
            w.properties.label == 'Mã OTP xác nhận' &&
            w.properties.hint == 'Nhập mã OTP 6 chữ số',
      );
      expect(otpSemantics, findsOneWidget);
    });

    testWidgets('LUC-06: LucianPeriodControl cung cấp Semantics tóm tắt biểu đồ xu hướng', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Padding(
            padding: EdgeInsets.all(16),
            child: LucianPeriodControl(
              series: [
                LucianPeriodSeries(
                  key: 'w',
                  label: 'Tuần',
                  caption: 'Thực thu tuần',
                  valueText: '12,6 tr',
                  deltaText: '+6.8%',
                  points: [0.3, 0.5, 0.75],
                ),
                LucianPeriodSeries(
                  key: 'm',
                  label: 'Tháng',
                  caption: 'Thực thu tháng',
                  valueText: '54,2 tr',
                  points: [0.4, 0.6, 0.9],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.excludeSemantics && w.properties.label == 'Thực thu tuần: 12,6 tr (+6.8%)',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Tháng'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.excludeSemantics && w.properties.label == 'Thực thu tháng: 54,2 tr',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'LUC-07: showLucianPopupToast bọc Semantics liveRegion và LucianDialogBadge tắt nảy khi Reduced Motion',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (ctx) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => showLucianPopupToast(ctx, message: 'Đã lưu điểm danh'),
                    child: const Text('Hiện toast'),
                  ),
                  const LucianDialogBadge(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    surfaceColor: Colors.white,
                    destructive: true,
                    icon: Icons.delete_outline,
                    animation: AlwaysStoppedAnimation<double>(0.77),
                  ),
                ],
              ),
            ),
            disableAnimations: true,
          ),
        );

        // Khi Reduced Motion bật, dù animation = 0.77 (giữa nhịp nảy +1dp) thì offset vẫn khóa ở Offset.zero.
        final badgeTransform = tester.widget<Transform>(
          find.descendant(of: find.byType(LucianDialogBadge), matching: find.byType(Transform)),
        );
        expect(badgeTransform.transform.getTranslation().y, 0.0);

        // Khi bật toast, LucianToastCard được bọc trong Semantics(liveRegion: true, label: message).
        await tester.tap(find.text('Hiện toast'));
        await tester.pump();
        final liveRegion = find.ancestor(
          of: find.byType(LucianToastCard),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.liveRegion == true && w.properties.label == 'Đã lưu điểm danh',
          ),
        );
        expect(liveRegion, findsOneWidget);
      },
    );
  });

  group('UI/UX Pro Max & Scroll/Keyboard Safety (UX-01, 100X-02, 100X-03)', () {
    testWidgets('UX-01: ChangePasswordPage bọc AutofillGroup với đúng AutofillHints password & newPassword', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final changeBloc = _MockChangePasswordBloc();
      when(() => authBloc.state).thenReturn(const AuthState());
      when(() => changeBloc.state).thenReturn(const ChangePasswordState());
      sl.registerFactory<ChangePasswordBloc>(() => changeBloc);

      await tester.pumpWidget(_wrap(BlocProvider<AuthBloc>.value(value: authBloc, child: const ChangePasswordPage())));
      await tester.pumpAndSettle();

      expect(find.byType(AutofillGroup), findsOneWidget);
      final fields = tester
          .widgetList<TextField>(find.descendant(of: find.byType(AutofillGroup), matching: find.byType(TextField)))
          .toList();
      expect(fields, hasLength(3));
      expect(fields[0].autofillHints, contains(AutofillHints.password));
      expect(fields[1].autofillHints, contains(AutofillHints.newPassword));
      expect(fields[2].autofillHints, contains(AutofillHints.newPassword));
    });

    testWidgets('100X-02: TeacherPickupOtpSheet dùng NeverScrollableScrollPhysics trên ListView tìm kiếm', (
      tester,
    ) async {
      final bloc = _MockTeacherPickupOtpBloc();
      when(() => bloc.state).thenReturn(
        const TeacherPickupOtpState(
          searchResults: [
            PickupStudentSearchItem(id: 's1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1', studentCode: 'HS01'),
            PickupStudentSearchItem(id: 's2', fullName: 'Bé Gia Huy', className: 'Lớp Mầm 1', studentCode: 'HS02'),
          ],
        ),
      );

      await tester.pumpWidget(
        _wrap(BlocProvider<TeacherPickupOtpBloc>.value(value: bloc, child: const TeacherPickupOtpSheet())),
      );
      await tester.pumpAndSettle();

      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.shrinkWrap, isTrue);
      expect(listView.physics, isA<NeverScrollableScrollPhysics>());
    });

    testWidgets('100X-03: HandoverVerificationSheet chừa khoảng viewInsets khi bàn phím bật mà không tràn khung', (
      tester,
    ) async {
      const item = PickupRosterItem(
        studentId: 's1',
        fullName: 'Bé Minh Anh',
        studentCode: 'HS01',
        className: 'Lớp Mầm 1',
        attendanceStatus: 'present',
        isPresentToday: true,
        pickerOptions: [PickupOption(key: 'p1', pickerId: 'p1', fullName: 'Mẹ Minh Anh', relationship: 'Mẹ')],
      );

      await tester.pumpWidget(
        _wrap(
          const HandoverVerificationSheet(item: item),
          viewInsets: const EdgeInsets.only(bottom: 280),
          resizeToAvoidBottomInset: false,
        ),
      );
      await tester.pumpAndSettle();

      final padding = tester.widget<Padding>(
        find.descendant(of: find.byType(HandoverVerificationSheet), matching: find.byType(Padding)).first,
      );
      expect(padding.padding, const EdgeInsets.only(bottom: 280));
      expect(tester.takeException(), isNull);
    });
  });

  group('BLoC Concurrency & Close-Mid-Flight Safety (100X-01, 100X-04)', () {
    test('100X-01: đóng BLoC khi request đang bay không ném StateError (emit.isDone guard)', () async {
      // 1. ChangePasswordBloc
      final changeUc = _MockChangePasswordUseCase();
      final changeCompleter = Completer<Result<void>>();
      when(() => changeUc(currentPassword: 'oldPass123', newPassword: 'newPass123'))
          .thenAnswer((_) => changeCompleter.future);
      final changeBloc = ChangePasswordBloc(changeUc);
      changeBloc.add(
        const ChangePasswordSubmitted(
          currentPassword: 'oldPass123',
          newPassword: 'newPass123',
          confirmPassword: 'newPass123',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await changeBloc.close();
      changeCompleter.complete(const Result.success(null));
      await Future<void>.delayed(Duration.zero);

      // 2. FeedbackFormBloc
      final feedbackUc = _MockSubmitFeedback();
      final feedbackCompleter = Completer<Result<ParentFeedback>>();
      when(() => feedbackUc(any())).thenAnswer((_) => feedbackCompleter.future);
      final feedbackBloc = FeedbackFormBloc(feedbackUc);
      feedbackBloc.add(
        const FeedbackSubmitted(
          FeedbackDraft(
            studentId: 's1',
            category: FeedbackCategory.general,
            subject: 'Góp ý thực đơn',
            message: 'Mong nhà trường bổ sung thêm trái cây chiều.',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await feedbackBloc.close();
      feedbackCompleter.complete(const Result.failure(NetworkFailure()));
      await Future<void>.delayed(Duration.zero);

      // 3. LeaveRequestFormBloc
      final leaveUc = _MockSubmitLeaveRequest();
      final leaveCompleter = Completer<Result<LeaveRequest>>();
      when(() => leaveUc(any())).thenAnswer((_) => leaveCompleter.future);
      final leaveBloc = LeaveRequestFormBloc(leaveUc);
      leaveBloc.add(
        LeaveRequestSubmitted(
          LeaveRequestDraft(
            studentId: 's1',
            startDate: DateTime(2026, 12, 4),
            endDate: DateTime(2026, 12, 4),
            reason: 'Bé bị cảm nhẹ xin nghỉ ở nhà',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await leaveBloc.close();
      leaveCompleter.complete(const Result.failure(NetworkFailure()));
      await Future<void>.delayed(Duration.zero);

      // 4. AnnouncementFormBloc
      final annUc = _MockCreateAnnouncement();
      final annCompleter = Completer<Result<Announcement>>();
      when(() => annUc(classroomId: 'c1', title: 'Họp phụ huynh', content: 'Thứ Bảy 08:00 tại lớp Mầm 1'))
          .thenAnswer((_) => annCompleter.future);
      final annBloc = AnnouncementFormBloc(annUc);
      annBloc.add(
        const AnnouncementSubmitted(classroomId: 'c1', title: 'Họp phụ huynh', content: 'Thứ Bảy 08:00 tại lớp Mầm 1'),
      );
      await Future<void>.delayed(Duration.zero);
      await annBloc.close();
      annCompleter.complete(const Result.failure(NetworkFailure()));
      await Future<void>.delayed(Duration.zero);

      // 5. StaffTasksBloc
      final tasksRepo = _MockStaffTasksRepo();
      final tasksCompleter = Completer<Result<List<PrincipalTask>>>();
      when(
        () => tasksRepo.listTasks(
          status: any(named: 'status'),
          department: any(named: 'department'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => tasksCompleter.future);
      final tasksBloc = StaffTasksBloc(tasksRepo);
      tasksBloc.add(const StaffTasksLoaded());
      await Future<void>.delayed(Duration.zero);
      await tasksBloc.close();
      tasksCompleter.complete(const Result.success([]));
      await Future<void>.delayed(Duration.zero);

      // 6. MyTimekeepingBloc
      final getTk = _MockGetMyTimekeeping();
      final submitTk = _MockSubmitTimekeepingCorrection();
      final tkCompleter = Completer<Result<TimekeepingCorrection>>();
      when(() => submitTk(any())).thenAnswer((_) => tkCompleter.future);
      final tkBloc = MyTimekeepingBloc(getMyTimekeeping: getTk, submitCorrection: submitTk);
      tkBloc.add(
        const TimekeepingCorrectionSubmitted(
          CorrectionRequestInput(
            workDate: '2026-12-03',
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            reason: 'Quên chấm công sáng',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await tkBloc.close();
      tkCompleter.complete(const Result.failure(NetworkFailure()));
      await Future<void>.delayed(Duration.zero);
    });

    test('100X-04: SettingsBloc xử lý SettingsHapticsToggled tuần tự bằng sequential()', () async {
      final prefs = _MockPrefs();
      when(() => prefs.themeMode).thenReturn('light');
      when(() => prefs.localeCode).thenReturn('vi');
      when(() => prefs.hapticsEnabled).thenReturn(true);

      final firstWrite = Completer<void>();
      final order = <String>[];
      when(() => prefs.setHapticsEnabled(false)).thenAnswer((_) async {
        order.add('start-false');
        await firstWrite.future;
        order.add('end-false');
      });
      when(() => prefs.setHapticsEnabled(true)).thenAnswer((_) async {
        order.add('start-true');
      });

      final bloc = SettingsBloc(prefs);
      bloc
        ..add(const SettingsHapticsToggled(false))
        ..add(const SettingsHapticsToggled(true));
      await Future<void>.delayed(Duration.zero);

      // Sự kiện thứ 2 chưa được phép chạy trước khi sự kiện 1 lưu xong.
      expect(order, ['start-false']);
      firstWrite.complete();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(order, ['start-false', 'end-false', 'start-true']);
      expect(bloc.state.hapticsEnabled, isTrue);
      await bloc.close();
    });
  });
}
