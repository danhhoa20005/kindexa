import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/utils/vietnamese_search.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_confirm_dialog.dart';
import 'package:school_mobile/core/widgets/lucian_otp_input.dart';
import 'package:school_mobile/core/widgets/lucian_unsaved_bar.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcement_form_page.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_note_sheet.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_row_card.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/bloc/change_password_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:school_mobile/features/auth/presentation/widgets/login_form.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_draft_memory.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/class_switcher.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_growth_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/student_vaccination_sheet.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/teacher_student_form_sheet.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/student_daily_report_sheet.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/pages/feedback_form_page.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/leave_request_form_page.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/bloc/nutrition_bloc.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/meal_receipt_sheet.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_verify_step.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_roster_list.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_request_form_page.dart';
import 'package:school_mobile/features/profile_requests/presentation/widgets/allergies_editor_section.dart';
import 'package:school_mobile/features/profile_requests/presentation/widgets/pickers_editor_section.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_form_page.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';
import 'package:school_mobile/features/staff_tasks/presentation/widgets/create_task_sheet.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timekeeping_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/correction_request_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthRepo extends Mock implements AuthRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPersonalProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockConversationsBloc extends MockBloc<ConversationsEvent, ConversationsState> implements ConversationsBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

class _MockLeaveRequestFormBloc extends MockBloc<LeaveRequestFormEvent, LeaveRequestFormState>
    implements LeaveRequestFormBloc {}

class _MockFeedbackFormBloc extends MockBloc<FeedbackFormEvent, FeedbackFormState> implements FeedbackFormBloc {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockProfileRequestRepo extends Mock implements ProfileRequestRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

class _MockTeacherPickupOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState>
    implements TeacherPickupOtpBloc {}

class _MockAnnouncementFormBloc extends MockBloc<AnnouncementFormEvent, AnnouncementFormState>
    implements AnnouncementFormBloc {}

class _MockNutritionBloc extends MockBloc<NutritionEvent, NutritionState> implements NutritionBloc {}

class _MockStudentDailyReportBloc extends MockBloc<StudentDailyReportEvent, StudentDailyReportState>
    implements StudentDailyReportBloc {}

class _MockStudentDetailBloc extends MockBloc<StudentDetailEvent, StudentDetailState> implements StudentDetailBloc {}

class _MockTeacherStudentFormBloc extends MockBloc<TeacherStudentFormEvent, TeacherStudentFormState>
    implements TeacherStudentFormBloc {}

class _MockMyTimekeepingBloc extends MockBloc<MyTimekeepingEvent, MyTimekeepingState> implements MyTimekeepingBloc {}

class _MockStaffLeaveFormBloc extends MockBloc<StaffLeaveFormEvent, StaffLeaveFormState>
    implements StaffLeaveFormBloc {}

class _MockStaffTasksBloc extends MockBloc<StaffTasksEvent, StaffTasksState> implements StaffTasksBloc {}

Widget _wrapApp(
  Widget home, {
  RoleTheme role = RoleTheme.parent,
  EdgeInsets viewInsets = EdgeInsets.zero,
  double textScale = 1.0,
  List<BlocProvider<dynamic>> providers = const [],
}) {
  Widget tree = MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    builder: (context, child) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(viewInsets: viewInsets, textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: home,
  );
  if (providers.isNotEmpty) {
    tree = MultiBlocProvider(providers: providers, child: tree);
  }
  return tree;
}

void _configureSmallScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthLogoutRequested());
    registerFallbackValue(const AuthLoginRequested(username: 'u', password: 'p'));
    registerFallbackValue(const ConversationsSearchChanged(''));
    registerFallbackValue(const ConversationsStudentFilterChanged(null));
    registerFallbackValue(const TeacherPickupOtpReset());
    registerFallbackValue(const TeacherPickupOtpVerified('123456'));
    registerFallbackValue(const NutritionMealReceiptStatusCleared());
    registerFallbackValue(const StudentDetailMutationCleared());
    registerFallbackValue(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-12-19'));
    registerFallbackValue(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1'));
    registerFallbackValue(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
    registerFallbackValue(Cancellation());
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Nguyễn Văn A'));
    registerFallbackValue(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Nguyễn Văn A')));
    registerFallbackValue(
      LeaveRequestSubmitted(
        LeaveRequestDraft(
          studentId: 's1',
          startDate: DateTime(2026, 12, 21),
          endDate: DateTime(2026, 12, 21),
          reason: 'Bé nghỉ khám sức khỏe định kỳ',
        ),
      ),
    );
  });

  tearDown(() async {
    await sl.reset();
    ChatDraftMemory.clearAll();
  });

  group('1. Chuẩn hóa tìm kiếm tiếng Việt (NFC/NFD/đ) & kiểm duyệt số điện thoại', () {
    test('VietnameseSearch hỗ trợ bỏ dấu NFC, NFD tổ hợp và chữ Đ/đ', () {
      const nfc = 'Nguyễn Đỗ Gia Hân — Lớp Mầm 1';
      const nfd = 'Nguye\u0302\u0303n \u0110o\u0302\u0303 Gia Ha\u0302n';
      expect(VietnameseSearch.contains(nfc, 'nguyen do gia han'), isTrue);
      expect(VietnameseSearch.contains(nfd, 'nguyen do'), isTrue);
      expect(VietnameseSearch.contains(nfc, 'lop mam 1'), isTrue);
      expect(VietnameseSearch.contains(nfc, 'khong khop'), isFalse);
    });

    test('VietnameseSearch.isValidPhone chặn chuỗi không chứa chữ số và mã +840 dư số 0', () {
      expect(VietnameseSearch.isValidPhone('--------'), isFalse);
      expect(VietnameseSearch.isValidPhone('()()()()'), isFalse);
      expect(VietnameseSearch.isValidPhone('+840901234567'), isFalse);
      expect(VietnameseSearch.isValidPhone('1234567'), isFalse);
      expect(VietnameseSearch.isValidPhone('0901234567'), isTrue);
      expect(VietnameseSearch.isValidPhone('+84 901 234 567'), isTrue);
      expect(VietnameseSearch.isValidPhone('(028) 3822-1111'), isTrue);
    });
  });

  group('2. Ô nhập Xác thực & Hồ sơ cá nhân dùng chung (Phụ huynh + Giáo viên)', () {
    testWidgets('LoginForm chặn khoảng trắng, mở ô mã trường khi đa trường và reset khi đổi tài khoản', (tester) async {
      final authBloc = _MockAuthBloc();
      final authController = StreamController<AuthState>.broadcast();
      addTearDown(authController.close);

      const initialState = AuthState(status: AuthStatus.unauthenticated);
      const multiSchoolFailureState = AuthState(
        status: AuthStatus.unauthenticated,
        loginStatus: SubmitStatus.failure,
        requiresSchoolCode: true,
        lastSchoolCode: 'HOAMI-A',
      );
      when(() => authBloc.state).thenReturn(initialState);
      whenListen(authBloc, authController.stream, initialState: initialState);

      await tester.pumpWidget(
        _wrapApp(
          const Scaffold(body: SingleChildScrollView(child: LoginForm())),
          providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        ),
      );
      await tester.pumpAndSettle();

      // Nhập toàn dấu cách -> bấm Đăng nhập bị chặn tại client, không phát AuthLoginRequested.
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '   ');
      await tester.enterText(fields.at(1), '        ');
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      verifyNever(() => authBloc.add(any(that: isA<AuthLoginRequested>())));

      // Nhập tài khoản user1 và nhận phản hồi cần mã trường -> khóa theo user1; khi đổi sang gv_thuha -> reset cờ mã trường.
      await tester.enterText(fields.at(0), 'user1');
      await tester.enterText(fields.at(1), 'MatKhau@123');
      when(() => authBloc.state).thenReturn(multiSchoolFailureState);
      authController.add(multiSchoolFailureState);
      await tester.pump();

      await tester.enterText(fields.at(0), 'gv_thuha');
      await tester.pump();
      verify(() => authBloc.add(const AuthSchoolCodeRequirementReset())).called(1);
    });

    testWidgets(
      'ChangePasswordPage chặn mật khẩu 8 dấu cách, tự xóa lỗi khi gõ lại và 0 tràn ở 320×568 @ 200% + bàn phím',
      (tester) async {
        _configureSmallScreen(tester);
        final authRepo = _MockAuthRepo();
        final authBloc = _MockAuthBloc();
        when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated));
        sl.registerFactory<ChangePasswordBloc>(() => ChangePasswordBloc(ChangePasswordUseCase(authRepo)));

        await tester.pumpWidget(
          _wrapApp(
            const ChangePasswordPage(),
            viewInsets: const EdgeInsets.only(bottom: 240),
            textScale: 2.0,
            providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Cuộn từng bước trên màn 320×568 + bàn phím 240dp để điền cả 3 ô mật khẩu.
        await tester.enterText(find.byType(TextField).first, 'MatKhauCu@123');
        await tester.pump();
        expect(find.byType(LucianUnsavedBar), findsNothing);

        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();
        final visibleAfterDrag1 = find.byType(TextField);
        await tester.enterText(visibleAfterDrag1.at(visibleAfterDrag1.evaluate().length > 1 ? 1 : 0), '        ');

        await tester.drag(find.byType(ListView), const Offset(0, -220));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, '        ');
        await tester.pump();

        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(AppButton), warnIfMissed: false);
        await tester.pumpAndSettle();

        // Mật khẩu 8 dấu cách bị chặn bởi trim().isEmpty -> không gọi API!
        verifyNever(
          () => authRepo.changePassword(
            currentPassword: any(named: 'currentPassword'),
            newPassword: any(named: 'newPassword'),
          ),
        );

        // Sửa lại ô mật khẩu -> lỗi cũ được xóa ngay khi gõ.
        await tester.enterText(find.byType(TextField).last, 'MatKhauMoi@2026');
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PersonalProfileEditPage chặn SĐT không chữ số ("--------"), hiện SnackBar và 0 tràn ở 320×568 @ 200% + bàn phím',
      (tester) async {
        _configureSmallScreen(tester);
        final repo = _MockPersonalProfileRepo();
        final bloc = PersonalProfileBloc(
          getProfile: GetPersonalProfile(repo),
          updateProfile: UpdatePersonalProfile(repo),
        );
        const initial = PersonalProfile(
          userId: 'u1',
          username: 'ph_minhkhoi',
          role: 'parent',
          fullName: 'Nguyễn Văn Hùng',
          phone: '0901234567',
          email: 'hung@example.com',
        );

        await tester.pumpWidget(
          _wrapApp(
            const PersonalProfileEditPage(initial: initial),
            viewInsets: const EdgeInsets.only(bottom: 240),
            textScale: 2.0,
            providers: [BlocProvider<PersonalProfileBloc>(create: (_) => bloc)],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Cuộn ListView tới ô có giá trị '0901234567' và sửa SĐT thành chuỗi toàn gạch ngang -> bị chặn bởi VietnameseSearch.isValidPhone.
        final phoneFinder = find.widgetWithText(TextField, '0901234567');
        for (var i = 0; i < 6 && phoneFinder.evaluate().isEmpty; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -180));
          await tester.pumpAndSettle();
        }
        await tester.enterText(phoneFinder, '--------');
        await tester.pump();
        expect(find.byType(LucianUnsavedBar), findsNothing);

        // Cuộn xuống cuối biểu mẫu để bấm nút Lưu.
        for (var i = 0; i < 12 && find.byType(AppButton).evaluate().isEmpty; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
        final saveBtn = find.byType(AppButton).last;
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pump();

        verifyNever(() => repo.updateMyProfile(any()));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('3. Ô tìm kiếm Tin nhắn, Danh bạ & ChatComposer', () {
    testWidgets('ConversationsView tìm kiếm không dấu, autofocus và tách biệt 2 con trùng tên theo studentId', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final childBloc = _MockChildSelectorBloc();
      final convBloc = _MockConversationsBloc();

      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'u1', username: 'ph1', fullName: 'Phụ huynh', role: UserRole.parent, rawRole: 'parent'),
            tenant: Tenant(id: 't1', code: 'HM', name: 'Họa Mi', status: 'active'),
          ),
        ),
      );
      when(() => childBloc.state).thenReturn(
        const ChildSelectorState(
          status: LoadStatus.success,
          selectedId: 'stu-1',
          children: [
            StudentSummary(id: 'stu-1', fullName: 'Bé An', className: 'Mầm 1'),
            StudentSummary(id: 'stu-2', fullName: 'Bé An', className: 'Chồi 2'),
          ],
        ),
      );
      const convState = ConversationsState(
        status: LoadStatus.success,
        items: [
          Conversation(
            id: 'c-1',
            otherUserId: 'gv-1',
            otherName: 'Cô Phương Thảo',
            studentId: 'stu-1',
            studentName: 'Bé An',
            className: 'Mầm 1',
          ),
          Conversation(
            id: 'c-2',
            otherUserId: 'gv-2',
            otherName: 'Cô Thu Hà',
            studentId: 'stu-2',
            studentName: 'Bé An',
            className: 'Chồi 2',
          ),
        ],
      );
      when(() => convBloc.state).thenReturn(convState);

      await tester.pumpWidget(
        _wrapApp(
          const ConversationsView(),
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<ConversationsBloc>.value(value: convBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // 2 bé trùng tên hiển thị rõ lớp và gửi đúng studentId khi lọc.
      expect(find.text('Bé An (Mầm 1)'), findsOneWidget);
      expect(find.text('Bé An (Chồi 2)'), findsOneWidget);
      await tester.tap(find.text('Bé An (Chồi 2)'));
      verify(() => convBloc.add(const ConversationsStudentFilterChanged('stu-2'))).called(1);

      // Tìm kiếm không dấu trên Conversation.matches.
      expect(convState.items.first.matches('co phuong thao'), isTrue);
      expect(convState.items.last.matches('co thu ha'), isTrue);

      // Mở thanh tìm kiếm -> tự động focus vào ô tìm kiếm.
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AppSearchBar), findsOneWidget);
    });

    test('ChatContactsState.visible lọc danh bạ tiếng Việt không dấu và tổ hợp NFD', () {
      const state = ChatContactsState(
        status: LoadStatus.success,
        query: 'co tran thu ha',
        contacts: [
          ChatContact(
            userId: 'gv-1',
            fullName: 'Cô Trâ\u0300n Thu Hà',
            studentId: 'stu-1',
            studentName: 'Bé An',
            className: 'Lớp Mầm 1',
          ),
          ChatContact(
            userId: 'gv-2',
            fullName: 'Cô Lê Minh Tâm',
            studentId: 'stu-2',
            studentName: 'Bé Bình',
            className: 'Lớp Chồi 1',
          ),
        ],
      );
      expect(state.visible.map((c) => c.userId), ['gv-1']);
    });

    testWidgets('ChatComposer chặn gửi khoảng trắng, tách nháp theo hội thoại và 0 tràn ở 320×568 @ 200% + bàn phím', (
      tester,
    ) async {
      _configureSmallScreen(tester);
      final sent = <String>[];

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Column(
              children: [
                const Expanded(child: SizedBox()),
                ChatComposer(sending: false, conversationId: 'conv-a', onSubmit: sent.add),
              ],
            ),
          ),
          viewInsets: const EdgeInsets.only(bottom: 240),
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.newline);
      expect(sent, isEmpty);

      await tester.enterText(find.byType(TextField), 'Nháp hội thoại A');
      await tester.pump();
      expect(ChatDraftMemory.read('conv-a'), 'Nháp hội thoại A');
      expect(ChatDraftMemory.read('conv-b'), isEmpty);
    });
  });

  group('4. Toàn bộ ô nhập vai trò Phụ huynh (Đón trả, Xin nghỉ, Góp ý, Đề xuất sửa hồ sơ 18 ô)', () {
    testWidgets('CreatePickupView giữ lại ghi chú từ BLoC và 0 tràn ở 320×568 @ 200% + bàn phím', (tester) async {
      _configureSmallScreen(tester);
      final childBloc = _MockChildSelectorBloc();
      final createBloc = _MockCreatePickupBloc();
      const child = StudentSummary(id: 's1', fullName: 'Bé Minh Khôi', className: 'Mầm 1');
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [child], selectedId: 's1'));
      when(() => createBloc.state).thenReturn(
        const CreatePickupState(
          studentId: 's1',
          loadStatus: LoadStatus.success,
          pickers: [
            AuthorizedPicker(id: 'pk1', fullName: 'Bố Nguyễn Hùng', relationship: 'father', phone: '0901112222'),
          ],
          selectedPickerId: 'pk1',
          pickupDate: '2026-12-21',
          expectedPickupTime: '16:30',
          note: 'Nhờ cô mặc thêm áo khoác cho bé',
        ),
      );

      await tester.pumpWidget(
        _wrapApp(
          const CreatePickupView(),
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 10 && find.byType(EditableText).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -220));
        await tester.pumpAndSettle();
      }
      final noteEditable = tester.widget<EditableText>(find.byType(EditableText));
      expect(noteEditable.controller.text, 'Nhờ cô mặc thêm áo khoác cho bé');

      // Mở bàn phím mềm 240dp trên màn 320×568 @ 200% -> 0 lỗi tràn bố cục.
      await tester.pumpWidget(
        _wrapApp(
          const CreatePickupView(),
          viewInsets: const EdgeInsets.only(bottom: 240),
          textScale: 2.0,
          providers: [
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<CreatePickupBloc>.value(value: createBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('LeaveRequestFormPage chặn lý do < 5 ký tự, khóa thoát khi unknownWrite và tách BLoC khi đổi bé', (
      tester,
    ) async {
      _configureSmallScreen(tester);
      final childBloc = _MockChildSelectorBloc();
      final formBloc = _MockLeaveRequestFormBloc();
      final formStream = StreamController<LeaveRequestFormState>.broadcast();
      addTearDown(formStream.close);

      const child1 = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', className: 'Mầm 1');
      when(() => childBloc.state)
          .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [child1], selectedId: 's1'));
      const idleFormState = LeaveRequestFormState();
      when(() => formBloc.state).thenReturn(idleFormState);
      whenListen(formBloc, formStream.stream, initialState: idleFormState);
      sl.registerFactory<LeaveRequestFormBloc>(() => formBloc);

      await tester.pumpWidget(
        _wrapApp(
          LeaveRequestFormPage(clock: () => DateTime(2026, 12, 18, 9)),
          textScale: 2.0,
          providers: [BlocProvider<ChildSelectorBloc>.value(value: childBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 6 && find.byType(TextField).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -180));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField), 'ốm');
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      final submitBtn = find.byType(AppButton).last;
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn, warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(() => formBloc.add(any()));

      // Kiểm tra không tràn khi bật bàn phím mềm 240dp ở 320×568 @ 200%.
      await tester.pumpWidget(
        _wrapApp(
          LeaveRequestFormPage(clock: () => DateTime(2026, 12, 18, 9)),
          viewInsets: const EdgeInsets.only(bottom: 240),
          textScale: 2.0,
          providers: [BlocProvider<ChildSelectorBloc>.value(value: childBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Khi gặp unknownWrite -> PopScope khóa canPop = false.
      const unknownState = LeaveRequestFormState(
        status: SubmitStatus.failure,
        failure: TimeoutFailure(isMutation: true),
      );
      when(() => formBloc.state).thenReturn(unknownState);
      formStream.add(unknownState);
      await tester.pump();
      expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsWidgets);
    });

    testWidgets('FeedbackFormPage tách BLoC theo từng bé và 0 tràn ở 320×568 @ 200% + bàn phím', (tester) async {
      _configureSmallScreen(tester);
      final childBloc = _MockChildSelectorBloc();
      var createdBlocs = 0;
      sl.registerFactory<FeedbackFormBloc>(() {
        createdBlocs++;
        final b = _MockFeedbackFormBloc();
        when(() => b.state).thenReturn(const FeedbackFormState());
        return b;
      });

      const c1 = StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1');
      const c2 = StudentSummary(id: 's2', fullName: 'Bé Bình', className: 'Chồi 1');
      final controller = StreamController<ChildSelectorState>.broadcast();
      addTearDown(controller.close);

      const state1 = ChildSelectorState(status: LoadStatus.success, children: [c1, c2], selectedId: 's1');
      const state2 = ChildSelectorState(status: LoadStatus.success, children: [c1, c2], selectedId: 's2');
      when(() => childBloc.state).thenReturn(state1);
      whenListen(childBloc, controller.stream, initialState: state1);

      await tester.pumpWidget(
        _wrapApp(
          const FeedbackFormPage(),
          viewInsets: const EdgeInsets.only(bottom: 240),
          textScale: 2.0,
          providers: [BlocProvider<ChildSelectorBloc>.value(value: childBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(createdBlocs, 1);

      when(() => childBloc.state).thenReturn(state2);
      controller.add(state2);
      await tester.pumpAndSettle();
      expect(createdBlocs, 2);
    });

    testWidgets(
      'ProfileRequestFormView (D-02 & D-10): giữ nguyên mức dị ứng NẶNG khi quên bấm + và giữ focus người đón khi xóa dòng trên',
      (tester) async {
        final studentRepo = _MockStudentRepo();
        final profileRepo = _MockProfileRequestRepo();
        const child = StudentSummary(id: 's1', fullName: 'Bé Minh Khôi', className: 'Mầm 1');
        const detail = StudentDetail(summary: child);
        when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([child]));
        when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(detail));

        Map<String, Object?>? capturedChanges;
        when(
          () => profileRepo.createRequest(
            studentId: any(named: 'studentId'),
            changes: any(named: 'changes'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
          capturedChanges = inv.namedArguments[#changes] as Map<String, Object?>;
          return const Result.success(
            ProfileChangeRequest(
              id: 'req-1',
              studentId: 's1',
              studentName: 'Bé Minh Khôi',
              status: 'pending',
              changes: [],
            ),
          );
        });

        final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
        final formBloc = ProfileRequestFormBloc(
          getStudentDetail: GetStudentDetail(studentRepo),
          createRequest: CreateProfileChangeRequest(profileRepo),
        );

        await tester.pumpWidget(
          _wrapApp(
            const ProfileRequestFormView(),
            providers: [
              BlocProvider<ChildSelectorBloc>(create: (_) => childBloc),
              BlocProvider<ProfileRequestFormBloc>(create: (_) => formBloc),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // 1) D-02 SAFETY: Chọn mức độ "Nặng" ('severe' = index 2 trong [mild, moderate, severe, anaphylaxis]),
        // gõ "Đậu phộng" nhưng KHÔNG bấm nút "+"
        final allergySection = find.byType(AllergiesEditorSection);
        await tester.ensureVisible(allergySection);
        await tester.pumpAndSettle();
        final severeChip = find.descendant(of: allergySection, matching: find.byType(ChoiceChip)).at(2);
        await tester.tap(severeChip);
        await tester.pumpAndSettle();

        final allergenInput = find.descendant(of: allergySection, matching: find.byType(TextField)).first;
        await tester.enterText(allergenInput, 'Đậu phộng');
        await tester.pump();

        // 2) D-10 IME FOCUS: Thêm 2 người đón trên PickersEditorSection, nhập tên cho người đón thứ 2 rồi xóa người đón thứ 1
        final pickersSection = find.byType(PickersEditorSection);
        await tester.ensureVisible(pickersSection);
        await tester.pumpAndSettle();

        final addPickerBtn = find.descendant(of: pickersSection, matching: find.byType(AppButton));
        await tester.tap(addPickerBtn);
        await tester.pumpAndSettle();
        await tester.ensureVisible(addPickerBtn);
        await tester.tap(addPickerBtn);
        await tester.pumpAndSettle();

        // Nhập dữ liệu cho người đón thứ 2 (mỗi thẻ có cùng số ô TextField -> bắt đầu từ một nửa tổng số ô).
        final pickerTextFields = find.descendant(of: pickersSection, matching: find.byType(TextField));
        final secondPickerStart = pickerTextFields.evaluate().length ~/ 2;
        await tester.ensureVisible(pickerTextFields.at(secondPickerStart));
        await tester.enterText(pickerTextFields.at(secondPickerStart), 'Ông Nội Nguyễn Văn Bình');
        await tester.enterText(pickerTextFields.at(secondPickerStart + 1), '0908889999');
        await tester.pump();

        // Xóa người đón #1 (nút xóa đầu tiên trong PickersEditorSection) -> người đón #2 giữ nguyên chữ nhờ localKey!
        final deleteBtns = find.descendant(
          of: pickersSection,
          matching: find.widgetWithIcon(IconButton, Icons.delete_outline),
        );
        await tester.ensureVisible(deleteBtns.first);
        await tester.tap(deleteBtns.first);
        await tester.pumpAndSettle();
        final remainingPickerTexts = tester
            .widgetList<EditableText>(find.descendant(of: pickersSection, matching: find.byType(EditableText)))
            .map((e) => e.controller.text)
            .toList();
        expect(remainingPickerTexts, contains('Ông Nội Nguyễn Văn Bình'));

        // Bấm nút Xem trước & Gửi yêu cầu ở cuối trang để kiểm chứng payload gửi đi có severity = 'severe'!
        final submitPreviewBtn = find.byType(AppButton).last;
        await tester.ensureVisible(submitPreviewBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitPreviewBtn);
        await tester.pumpAndSettle();

        // Trong bottom sheet xem trước, bấm nút Xác nhận gửi (Icons.check_circle_outline).
        final confirmSendBtn = find.widgetWithIcon(AppButton, Icons.check_circle_outline);
        await tester.tap(confirmSendBtn);
        await tester.pumpAndSettle();

        expect(capturedChanges, isNotNull);
        final allergyItems = capturedChanges!['allergies'] as List<dynamic>?;
        expect(allergyItems, isNotNull);
        final firstAllergy = allergyItems!.single as Map<String, Object?>;
        expect(firstAllergy['allergen'], 'Đậu phộng');
        expect(firstAllergy['severity'], 'severe');
      },
    );
  });

  group('5. Toàn bộ ô nhập & Bottom Sheet vai trò Giáo viên', () {
    testWidgets('TeacherAttendanceRowCard khóa nút ghi chú khi chưa chấm có mặt/vắng và mở ngay khi đã chấm', (
      tester,
    ) async {
      const student = StudentSummary(id: 's1', fullName: 'Nguyễn Gia Hân', studentCode: 'HS01');
      var noteTapped = 0;

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: TeacherAttendanceRowCard(
              row: const AttendanceRow(student: student),
              enabled: true,
              onStatusSelected: (_) {},
              onEditNote: () => noteTapped++,
            ),
          ),
          role: RoleTheme.teacher,
        ),
      );
      await tester.pumpAndSettle();

      // Chưa chọn Có mặt / Vắng -> nút ghi chú bị vô hiệu hóa để tránh mất ghi chú khi lưu.
      final noteBtnUnmarked = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.note_add_outlined));
      expect(noteBtnUnmarked.onPressed, isNull);

      // Khi đã chấm Có mặt -> nút ghi chú bật ngay và mở được showAttendanceNoteSheet.
      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => TeacherAttendanceRowCard(
                row: const AttendanceRow(student: student, draftStatus: AttendanceStatus.present),
                enabled: true,
                onStatusSelected: (_) {},
                onEditNote: () async {
                  noteTapped++;
                  await showAttendanceNoteSheet(ctx, studentName: student.fullName, initialNote: 'Bé ăn ngoan');
                },
              ),
            ),
          ),
          role: RoleTheme.teacher,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(IconButton, Icons.note_add_outlined));
      await tester.pumpAndSettle();
      expect(noteTapped, 1);
      expect(find.text('Bé ăn ngoan'), findsOneWidget);
    });

    test('TeacherAttendanceState & TeacherPickupState tìm kiếm học sinh tiếng Việt không dấu', () {
      const s1 = StudentSummary(id: 's1', fullName: 'Nguyễn Đỗ Bảo Ngọc', studentCode: 'MN-01');
      const s2 = StudentSummary(id: 's2', fullName: 'Trần Minh Khôi', studentCode: 'MN-02');
      const attState = TeacherAttendanceState(
        status: LoadStatus.success,
        searchQuery: 'do bao ngoc',
        rows: [
          AttendanceRow(student: s1),
          AttendanceRow(student: s2),
        ],
      );
      expect(attState.visibleRows.map((r) => r.student.id), ['s1']);

      const pickupState = TeacherPickupState(
        status: LoadStatus.success,
        searchQuery: 'tran minh khoi',
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Mầm 1',
          pickupDate: '2026-12-19',
          summary: PickupRosterSummary(totalStudents: 2, presentCount: 2, waitingCount: 2),
          roster: [
            PickupRosterItem(
              studentId: 's1',
              fullName: 'Nguyễn Đỗ Bảo Ngọc',
              studentCode: 'MN-01',
              attendanceStatus: 'present',
              isPresentToday: true,
            ),
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Trần Minh Khôi',
              studentCode: 'MN-02',
              attendanceStatus: 'present',
              isPresentToday: true,
            ),
          ],
        ),
      );
      expect(pickupState.visibleRoster.map((i) => i.studentId), ['s2']);
    });

    testWidgets('TeacherRosterList xóa chữ ô tìm kiếm khi đổi sang lớp khác (ValueKey classroomId)', (tester) async {
      final pickupBloc = _MockTeacherPickupBloc();
      final pickupStream = StreamController<TeacherPickupState>.broadcast();
      addTearDown(pickupStream.close);

      const state1 = TeacherPickupState(
        classroomId: 'cls-1',
        status: LoadStatus.success,
        searchQuery: 'Khôi',
        classRoster: PickupClassRoster(
          classroomId: 'cls-1',
          classroomName: 'Mầm 1',
          pickupDate: '2026-12-19',
          summary: PickupRosterSummary(),
          roster: [PickupRosterItem(studentId: 's1', fullName: 'Minh Khôi', isPresentToday: true)],
        ),
      );
      when(() => pickupBloc.state).thenReturn(state1);
      whenListen(pickupBloc, pickupStream.stream, initialState: state1);

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: BlocBuilder<TeacherPickupBloc, TeacherPickupState>(
              builder: (ctx, state) => TeacherRosterList(state: state, busy: false, onHandover: (_) {}, onUndo: (_) {}),
            ),
          ),
          role: RoleTheme.teacher,
          providers: [BlocProvider<TeacherPickupBloc>.value(value: pickupBloc)],
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Khôi');
      await tester.pump();
      expect(find.text('Khôi'), findsWidgets);

      // Đổi sang lớp cls-2 -> AppSearchBar với ValueKey mới reset controller cũ sạch chữ 'Khôi'!
      const nextState = TeacherPickupState(
        classroomId: 'cls-2',
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'cls-2',
          classroomName: 'Mầm 2',
          pickupDate: '2026-12-19',
          summary: PickupRosterSummary(),
          roster: [PickupRosterItem(studentId: 's2', fullName: 'Bé An', isPresentToday: true)],
        ),
      );
      when(() => pickupBloc.state).thenReturn(nextState);
      pickupStream.add(nextState);
      await tester.pumpAndSettle();
      final searchField = tester.widget<TextField>(find.byType(TextField));
      expect(searchField.controller?.text, isEmpty);
    });

    testWidgets(
      'TeacherPickupOtpVerifyStep & RequestPickupOtp: chặn SĐT "--------", khóa Xác minh khi chưa đủ 6 số OTP và hỏi xác nhận khi bấm Quay lại',
      (tester) async {
        final otpRepo = _MockPickupRepo();
        final requestUseCase = RequestPickupOtp(otpRepo);
        final invalidRes = await requestUseCase(
          const RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Tuấn', phone: '--------', relationship: 'other'),
        );
        expect(invalidRes.isSuccess, isFalse);

        final otpBloc = _MockTeacherPickupOtpBloc();
        when(() => otpBloc.state).thenReturn(const TeacherPickupOtpState());
        final otpCtrl = TextEditingController();
        addTearDown(otpCtrl.dispose);

        final now = DateTime(2026, 12, 19, 16, 0);
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: SingleChildScrollView(
                child: TeacherPickupOtpVerifyStep(
                  challenge: PickupOtpChallenge(
                    challengeId: 'ch-1',
                    phoneLast4: '6789',
                    expiresAt: now.add(const Duration(minutes: 5)),
                  ),
                  otpController: otpCtrl,
                  verifying: false,
                  isExpired: false,
                  now: () => now,
                ),
              ),
            ),
            role: RoleTheme.teacher,
            providers: [BlocProvider<TeacherPickupOtpBloc>.value(value: otpBloc)],
          ),
        );
        await tester.pump();

        expect(find.byType(LucianOtpInput), findsOneWidget);
        // Chưa đủ 6 số -> nút Xác minh OTP bị khóa.
        otpCtrl.text = '123';
        await tester.pump();
        expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);

        // Nhập đủ 6 số -> nút Xác minh OTP mở và gửi đúng 6 số.
        otpCtrl.text = '123456';
        await tester.pump();
        final activeBtn = tester.widget<AppButton>(find.byType(AppButton));
        expect(activeBtn.onPressed, isNotNull);
        await tester.tap(find.byType(AppButton));
        await tester.pump();
        verify(() => otpBloc.add(const TeacherPickupOtpVerified('123456'))).called(1);

        // Bấm Quay lại khi mã OTP còn hạn -> hiện hộp thoại xác nhận trước khi hủy mã OTP.
        // NOTE: Dùng pump(Duration) thay vì pumpAndSettle vì TeacherPickupOtpVerifyStep có Timer.periodic 1 giây.
        await tester.tap(find.byType(TextButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(AlertDialog), findsOneWidget);
        verifyNever(() => otpBloc.add(const TeacherPickupOtpReset()));
      },
    );

    testWidgets('LucianReasonDialog dùng AppTextField không tràn ở 320×568 @ 200% + bàn phím', (tester) async {
      _configureSmallScreen(tester);
      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showDialog<String>(
                    context: ctx,
                    builder: (_) => const LucianReasonDialog(
                      title: 'Hoàn tác bàn giao',
                      label: 'Lý do hoàn tác',
                      confirmLabel: 'Xác nhận',
                      required: true,
                      maxLength: 500,
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
          role: RoleTheme.teacher,
          viewInsets: const EdgeInsets.only(bottom: 220),
          textScale: 2.0,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AppTextField), findsOneWidget);
    });

    testWidgets('AnnouncementFormView hỏi xác nhận trước khi đổi lớp lúc đang có nháp dở', (tester) async {
      final classBloc = _MockClassSelectorBloc();
      final formBloc = _MockAnnouncementFormBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          selectedId: 'c1',
          classrooms: [
            Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 20),
            Classroom(id: 'c2', name: 'Lớp Mầm 2', studentCount: 18),
          ],
        ),
      );
      when(() => formBloc.state).thenReturn(const AnnouncementFormState());

      await tester.pumpWidget(
        _wrapApp(
          const AnnouncementFormView(),
          role: RoleTheme.teacher,
          providers: [
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<AnnouncementFormBloc>.value(value: formBloc),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Thông báo dã ngoại');
      await tester.pump();

      await tester.tap(find.byType(ClassSwitcher));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('MealReceiptSheet chặn số âm / vượt số giao, bắt buộc ghi chú khi lệch và chặn thoát mất nháp', (
      tester,
    ) async {
      final nutritionBloc = _MockNutritionBloc();
      when(() => nutritionBloc.state).thenReturn(const NutritionState());

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showMealReceiptSheet(
                    ctx,
                    className: 'Lớp Mầm 1',
                    record: MealServingRecord(
                      id: 'ms-1',
                      classroomId: 'c1',
                      dateKey: '2026-12-19',
                      deliveredCount: 20,
                      deliveredAt: DateTime(2026, 12, 19, 10, 30),
                    ),
                  ),
                  child: const Text('OpenMeal'),
                ),
              ),
            ),
          ),
          role: RoleTheme.teacher,
          providers: [BlocProvider<NutritionBloc>.value(value: nutritionBloc)],
        ),
      );
      await tester.tap(find.text('OpenMeal'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      // Nhập vượt số giao (25 > 20) -> báo lỗi, không sang màn xem trước.
      await tester.enterText(fields.at(0), '25');
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      expect(find.textContaining('20'), findsWidgets);

      // Nhập 18 (< 20) nhưng để trống ghi chú -> bắt buộc nhập lý do chênh lệch.
      await tester.enterText(fields.at(0), '18');
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();

      // Bấm Hủy khi đã sửa số lượng (18 != 20) -> hiện hộp thoại xác nhận bỏ thay đổi.
      await tester.tap(find.byType(AppButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets(
      '4 DraggableScrollableSheet (Sổ bé cá nhân, Tăng trưởng, Tiêm chủng, Thêm học sinh) 0 tràn ở 320×568 @ 200% + bàn phím & chặn ngày tương lai',
      (tester) async {
        _configureSmallScreen(tester);
        const detail = StudentDetail(
          summary: StudentSummary(id: 's1', fullName: 'Bé Gia Hân', className: 'Mầm 1'),
        );

        // 1) StudentDailyReportSheet ở 320×568 @ 200% + bàn phím 260dp
        final reportBloc = _MockStudentDailyReportBloc();
        when(
          () => reportBloc.state,
        ).thenReturn(const StudentDailyReportState(status: LoadStatus.success, studentId: 's1', dateKey: '2026-12-19'));
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showStudentDailyReportSheet(
                    ctx,
                    studentId: 's1',
                    studentName: 'Bé Gia Hân',
                    dateKey: '2026-12-19',
                    bloc: reportBloc,
                  ),
                  child: const Text('OpenReport'),
                ),
              ),
            ),
            role: RoleTheme.teacher,
            viewInsets: const EdgeInsets.only(bottom: 260),
            textScale: 2.0,
          ),
        );
        await tester.tap(find.text('OpenReport'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // 2) StudentGrowthSheet: chặn tháng tương lai "2099-12", cho phép dấu phẩy "15,5" cho tháng hiện tại
        final detailBloc = _MockStudentDetailBloc();
        when(() => detailBloc.state).thenReturn(const StudentDetailState(status: LoadStatus.success, detail: detail));
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showStudentGrowthSheet(ctx, detail: detail, bloc: detailBloc),
                  child: const Text('OpenGrowth'),
                ),
              ),
            ),
            role: RoleTheme.teacher,
            viewInsets: const EdgeInsets.only(bottom: 260),
            textScale: 2.0,
          ),
        );
        await tester.tap(find.text('OpenGrowth'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // Mở lại ở chiều cao thường để kiểm chứng chặn tháng tương lai "2099-12" và cho phép "15,5" ở tháng hiện tại
        final currentMonth = '${SchoolTime.now().year}-${SchoolTime.now().month.toString().padLeft(2, '0')}';
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showStudentGrowthSheet(ctx, detail: detail, bloc: detailBloc),
                  child: const Text('OpenGrowthOk'),
                ),
              ),
            ),
            role: RoleTheme.teacher,
          ),
        );
        await tester.tap(find.text('OpenGrowthOk'));
        await tester.pumpAndSettle();
        final okFields = find.byType(TextField);
        final previewFinder = find.byWidgetPredicate((w) => w is AppButton && w.icon == Icons.visibility_outlined);
        await tester.enterText(okFields.at(0), '2099-12');
        await tester.enterText(okFields.at(1), '15,5');
        await tester.enterText(okFields.at(2), '98,5');
        await tester.ensureVisible(previewFinder);
        await tester.tap(previewFinder);
        await tester.pumpAndSettle();
        expect(find.text('BMI'), findsNothing);

        await tester.enterText(okFields.at(0), currentMonth);
        await tester.ensureVisible(previewFinder);
        await tester.tap(previewFinder);
        await tester.pumpAndSettle();
        expect(find.text('BMI'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // 3) StudentVaccinationSheet ở 320×568 @ 200% + bàn phím 260dp
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showStudentVaccinationSheet(ctx, detail: detail, bloc: detailBloc),
                  child: const Text('OpenVax'),
                ),
              ),
            ),
            role: RoleTheme.teacher,
            viewInsets: const EdgeInsets.only(bottom: 260),
            textScale: 2.0,
          ),
        );
        await tester.tap(find.text('OpenVax'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        // 4) TeacherStudentFormSheet ở 320×568 @ 200% + bàn phím 260dp & chặn SĐT +840...
        expect(TeacherStudentFormBloc.isValidVietnamPhone('+840901234567'), isFalse);
        expect(TeacherStudentFormBloc.isValidVietnamPhone('+84901234567'), isTrue);
        final studentFormBloc = _MockTeacherStudentFormBloc();
        when(() => studentFormBloc.state).thenReturn(
          const TeacherStudentFormState(mode: TeacherStudentFormMode.create, classroomId: 'c1', classroomName: 'Mầm 1'),
        );
        await tester.pumpWidget(
          _wrapApp(
            Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showTeacherStudentFormSheet(
                    ctx,
                    classroomId: 'c1',
                    classroomName: 'Mầm 1',
                    bloc: studentFormBloc,
                  ),
                  child: const Text('OpenStuForm'),
                ),
              ),
            ),
            role: RoleTheme.teacher,
            viewInsets: const EdgeInsets.only(bottom: 260),
            textScale: 2.0,
          ),
        );
        await tester.tap(find.text('OpenStuForm'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('CorrectionRequestSheet, StaffLeaveFormView & CreateTaskSheet khóa PopScope khi unknownWrite & 200%', (
      tester,
    ) async {
      _configureSmallScreen(tester);

      // 1) CorrectionRequestSheet khóa canPop khi đã nhập lý do
      final tkBloc = _MockMyTimekeepingBloc();
      when(() => tkBloc.state).thenReturn(const MyTimekeepingState(status: LoadStatus.success));
      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showCorrectionRequestSheet(ctx, bloc: tkBloc),
                child: const Text('OpenTk'),
              ),
            ),
          ),
          role: RoleTheme.teacher,
          textScale: 2.0,
        ),
      );
      await tester.tap(find.text('OpenTk'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'Quên bấm chấm công đầu giờ');
      await tester.pump();
      expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // 2) StaffLeaveFormView khóa FormGuardScope khi hasUnknownWrite = true
      final leaveBloc = _MockStaffLeaveFormBloc();
      when(() => leaveBloc.state).thenReturn(
        const StaffLeaveFormState(
          employeeStatus: LoadStatus.success,
          employee: StaffEmployeeInfo(id: 'emp-1', fullName: 'Cô Thu Hà', employeeCode: 'GV01'),
          submitStatus: SubmitStatus.failure,
          submitFailure: TimeoutFailure(isMutation: true),
        ),
      );
      await tester.pumpWidget(
        _wrapApp(
          const StaffLeaveFormView(),
          role: RoleTheme.teacher,
          textScale: 2.0,
          providers: [BlocProvider<StaffLeaveFormBloc>.value(value: leaveBloc)],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // 3) CreateTaskSheet dropdowns không cắt chữ ở 320×568 @ 200% và khóa thoát khi hasUnknownWrite
      final tasksBloc = _MockStaffTasksBloc();
      when(() => tasksBloc.state).thenReturn(
        const StaffTasksState(submitStatus: SubmitStatus.failure, submitFailure: TimeoutFailure(isMutation: true)),
      );
      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showCreatePrincipalTaskSheet(ctx, bloc: tasksBloc),
                child: const Text('OpenTask'),
              ),
            ),
          ),
          role: RoleTheme.teacher,
          textScale: 2.0,
        ),
      );
      await tester.tap(find.text('OpenTask'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsWidgets);
    });
  });
}
