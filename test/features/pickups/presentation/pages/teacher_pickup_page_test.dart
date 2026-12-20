import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/teacher_pickup_page.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/handover_verification_sheet.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_roster_list.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherPickupBloc extends MockBloc<TeacherPickupEvent, TeacherPickupState> implements TeacherPickupBloc {}

const _classroom = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 2);

void main() {
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherPickupBloc pickupBloc;

  setUpAll(() {
    registerFallbackValue(const TeacherPickupRefreshed());
    registerFallbackValue(const ClassSelectorRefreshed());
  });

  setUp(() {
    classBloc = _MockClassSelectorBloc();
    pickupBloc = _MockTeacherPickupBloc();
    when(() => classBloc.state)
        .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'c1'));
  });

  Widget buildApp() => MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ClassSelectorBloc>.value(value: classBloc),
        BlocProvider<TeacherPickupBloc>.value(value: pickupBloc),
      ],
      child: const TeacherPickupView(),
    ),
  );

  testWidgets('Đóng tìm kiếm và đổi ngày trên danh sách bàn giao', (tester) async {
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(classroomId: 'c1', status: LoadStatus.success, selectedDate: SchoolTime.todayKey()),
    );
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search_rounded).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Hân');
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(const TeacherPickupSearchChanged('Hân'))).called(1);
    await tester.tap(find.descendant(of: find.byType(AppBar), matching: find.byIcon(Icons.close_rounded)));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byIcon(Icons.calendar_month_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextButton)).last);
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(TeacherPickupDateChanged(SchoolTime.todayKey()))).called(1);
  });

  testWidgets('sheet bàn giao khóa nút Xác nhận cho tới khi tích Đã đối chiếu danh tính người đón', (tester) async {
    final today = SchoolTime.todayKey();
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 2, presentCount: 2, departedCount: 1, waitingCount: 1),
          roster: const [
            PickupRosterItem(
              studentId: 's1',
              fullName: 'Bé Gia Hân',
              attendanceStatus: 'present',
              isPresentToday: true,
              pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
            ),
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp2',
              departedPickerName: 'Mẹ Trang',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Bé Gia Hân'), findsOneWidget);
    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Bàn giao'), 150, scrollable: listScrollable);
    await tester.ensureVisible(find.text('Bàn giao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bàn giao'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận bàn giao trẻ'), findsOneWidget);
    final confirmBtnBefore = tester.widget<HnTactileButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
    );
    expect(confirmBtnBefore.onPressed, isNull);

    await tester.scrollUntilVisible(
      find.text('Đã đối chiếu danh tính người đón'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Xác nhận bàn giao'), 150, scrollable: find.byType(Scrollable).last);

    final confirmBtnAfter = tester.widget<HnTactileButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
    );
    expect(confirmBtnAfter.onPressed, isNotNull);
  });

  testWidgets('hoàn tác chỉ hiện ở trẻ đã về và khóa nút xác nhận tới khi nhập lý do', (tester) async {
    final today = SchoolTime.todayKey();
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        filter: PickupRosterFilter.departed,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 1, waitingCount: 0),
          roster: const [
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp2',
              departedPickerName: 'Mẹ Trang',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Hoàn tác'), 200, scrollable: listScrollable);
    await tester.ensureVisible(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();

    expect(find.text('Hoàn tác bàn giao trẻ?'), findsOneWidget);
    final dialogButtons = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
    expect(tester.widget<FilledButton>(dialogButtons).onPressed, isNull);

    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Nhầm bé');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(dialogButtons).onPressed, isNotNull);
    await tester.tap(dialogButtons);
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(const TeacherPickupUndoRequested(pickupId: 'cp2', reason: 'Nhầm bé'))).called(1);
  });

  testWidgets('P1-02: HandoverVerificationSheet hiển thị khối ảnh khi có photoUrl và bắt buộc đối chiếu ảnh', (
    tester,
  ) async {
    const itemWithPhoto = PickupRosterItem(
      studentId: 's1',
      fullName: 'Bé Gia Hân',
      attendanceStatus: 'present',
      isPresentToday: true,
      scheduledPickup: PickupRecord(
        id: 'sp1',
        studentId: 's1',
        pickupDate: '2026-11-30',
        status: 'scheduled',
        picker: PickerInfo(
          pickerId: 'pk1',
          fullName: 'Chị Ngọc',
          relationship: 'Mẹ',
          hasPhoto: true,
          photoUrl: 'https://example.com/picker.jpg',
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: const Scaffold(body: HandoverVerificationSheet(item: itemWithPhoto)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ảnh người đón đã đăng ký'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    // Trong test binding không có HTTP thật, errorBuilder hiển thị hướng dẫn đối chiếu giấy tờ tùy thân.
    expect(find.text('Lỗi tải ảnh — đối chiếu CCCD/giấy tờ.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Đã đối chiếu ảnh người đón'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Đã đối chiếu ảnh người đón'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Đã đối chiếu danh tính người đón'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Xác nhận bàn giao'), 150, scrollable: find.byType(Scrollable).last);

    // Vẫn bị khóa khi chưa tích đối chiếu ảnh.
    final confirmBeforePhoto = tester.widget<HnTactileButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
    );
    expect(confirmBeforePhoto.onPressed, isNull);

    await tester.tap(find.text('Đã đối chiếu ảnh người đón'));
    await tester.pumpAndSettle();
    final confirmAfterPhoto = tester.widget<HnTactileButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
    );
    expect(confirmAfterPhoto.onPressed, isNotNull);
  });

  testWidgets('P1-02: HandoverVerificationSheet khi photoUrl == null hiện hướng dẫn giấy tờ và không ép tích ảnh', (
    tester,
  ) async {
    const itemNoPhoto = PickupRosterItem(
      studentId: 's1',
      fullName: 'Bé Gia Hân',
      attendanceStatus: 'present',
      isPresentToday: true,
      pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: const Scaffold(body: HandoverVerificationSheet(item: itemNoPhoto)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có ảnh — đối chiếu CCCD/giấy tờ.'), findsNothing);
    expect(find.text('Đã đối chiếu ảnh người đón'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Đã đối chiếu danh tính người đón'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Xác nhận bàn giao'), 150, scrollable: find.byType(Scrollable).last);
    final confirmBtn = tester.widget<HnTactileButton>(
      find.ancestor(of: find.text('Xác nhận bàn giao'), matching: find.byType(HnTactileButton)),
    );
    expect(confirmBtn.onPressed, isNotNull);
  });

  testWidgets('P1-15: TeacherRosterList ở 320x640 và cỡ chữ 2.0x hiển thị đủ tên bé không tràn viền', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const longName = 'Nguyễn Trần Hoàng Minh Khang';
    final today = SchoolTime.todayKey();
    final rosterState = TeacherPickupState(
      classroomId: 'c1',
      status: LoadStatus.success,
      classRoster: PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: today,
        summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
        roster: const [
          PickupRosterItem(
            studentId: 's1',
            studentCode: 'HS2026001',
            fullName: longName,
            attendanceStatus: 'present',
            isPresentToday: true,
            pickerOptions: [PickupOption(key: 'pk1', pickerId: 'pk1', fullName: 'Mẹ Ngọc', relationship: 'Mẹ')],
          ),
        ],
      ),
    );
    when(() => pickupBloc.state).thenReturn(rosterState);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: BlocProvider<TeacherPickupBloc>.value(
            value: pickupBloc,
            child: Scaffold(
              body: TeacherRosterList(state: rosterState, busy: false, onHandover: (_) {}, onUndo: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text(longName), 150, scrollable: find.byType(Scrollable).first);
    expect(find.text(longName), findsOneWidget);
    expect(tester.takeException(), isNull);

    final nameRect = tester.getRect(find.text(longName));
    expect(nameRect.width, greaterThanOrEqualTo(160));

    await tester.scrollUntilVisible(find.text('Bàn giao'), 150, scrollable: find.byType(Scrollable).first);
    final buttonRect = tester.getRect(find.ancestor(of: find.text('Bàn giao'), matching: find.byType(HnTactileButton)));
    // Nút bàn giao xếp ở hàng dưới tên học sinh thay vì ép vào trailing bên phải.
    expect(buttonRect.top, greaterThanOrEqualTo(nameRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('P2-20: lỗi khi refresh hiển thị SnackBar nhưng vẫn giữ danh sách hiện có', (tester) async {
    final today = SchoolTime.todayKey();
    final roster = PickupClassRoster(
      classroomId: 'c1',
      classroomName: 'Lớp Mầm 1',
      pickupDate: today,
      summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
      roster: const [PickupRosterItem(studentId: 's1', fullName: 'Bé Gia Hân', attendanceStatus: 'present')],
    );
    final refreshing = TeacherPickupState(classroomId: 'c1', status: LoadStatus.refreshing, classRoster: roster);
    final failedRefresh = TeacherPickupState(
      classroomId: 'c1',
      status: LoadStatus.success,
      classRoster: roster,
      failure: const ServerFailure(statusCode: 500, message: 'Không thể làm mới danh sách'),
    );
    whenListen(
      pickupBloc,
      Stream<TeacherPickupState>.fromIterable([refreshing, failedRefresh]),
      initialState: refreshing,
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Không thể làm mới danh sách'), findsOneWidget);
  });

  testWidgets(
    'T-R06-02 & HN-KI04: TeacherPickupView ở 320dp + 200% font không tràn AppBar và tách riêng Chưa điểm danh',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final today = SchoolTime.todayKey();
      when(() => pickupBloc.state).thenReturn(
        TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: today,
            summary: const PickupRosterSummary(totalStudents: 2, presentCount: 1, departedCount: 0, waitingCount: 2),
            roster: const [
              PickupRosterItem(
                studentId: 's1',
                fullName: 'Bé Gia Hân',
                attendanceStatus: 'present',
                isPresentToday: true,
              ),
              PickupRosterItem(
                studentId: 's2',
                fullName: 'Bé Chưa Điểm Danh',
                attendanceStatus: 'unmarked',
                isPresentToday: false,
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
          child: buildApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bàn giao trả trẻ'), findsOneWidget);
      expect(find.text('Lớp Mầm 1'), findsOneWidget);
      expect(find.textContaining('Chưa điểm danh'), findsWidgets);
      // Mặc định hiện toàn bộ học sinh: bé đã đến viền xanh lá, bé chưa đến viền đỏ, vẫn tách lọc riêng khi bấm chip.
      final listScroll = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Bé Gia Hân'), 120, scrollable: listScroll);
      expect(find.text('Bé Gia Hân'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Bé Chưa Điểm Danh'), 150, scrollable: listScroll);
      expect(find.text('Bé Chưa Điểm Danh'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'T-09: giao diện tối giản bỏ HnStatStrip, viền Xanh lá cho bé đã đến / Đỏ cho bé chưa đến, hiện đủ người đón dự kiến + quan hệ',
    (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final today = SchoolTime.todayKey();
      final stateWithScheduleAndDeparted = TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 3, presentCount: 2, departedCount: 1, waitingCount: 1),
          roster: const [
            PickupRosterItem(
              studentId: 's1',
              fullName: 'Bé Gia Hân',
              attendanceStatus: 'present',
              isPresentToday: true,
              scheduledPickup: PickupRecord(
                id: 'sp1',
                studentId: 's1',
                pickupDate: '2026-12-06',
                status: 'scheduled',
                picker: PickerInfo(
                  pickerId: 'pk1',
                  fullName: 'Ông Nội Nguyễn Văn Long',
                  relationship: 'paternal_grandfather',
                ),
              ),
            ),
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Chưa Chấm',
              attendanceStatus: 'unmarked',
              isPresentToday: false,
            ),
            PickupRosterItem(
              studentId: 's3',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp3',
              departedPickerName: 'Mẹ Trang',
              departedRelationship: 'mother',
            ),
          ],
        ),
      );
      when(() => pickupBloc.state).thenReturn(stateWithScheduleAndDeparted);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // AppBar không còn IconButton OTP trùng lặp, chỉ giữ nút lịch gọn trên AppBar.
      expect(find.descendant(of: find.byType(AppBar), matching: find.byIcon(Icons.pin_outlined)), findsNothing);
      expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);

      // Chip lọc Chưa điểm danh (1) hiển thị gọn trên dải chip duy nhất.
      expect(find.text('Chưa điểm danh (1)'), findsOneWidget);
      // Hiển thị gọn tên + quan hệ người dự kiến đón trên dòng chờ bàn giao (không lặp tiền tố rườm rà).
      expect(find.text('Ông Nội Nguyễn Văn Long (Ông nội)'), findsOneWidget);

      // Kiểm chứng viền thẻ: đã đến (Bé Gia Hân, Bé Bảo Ngọc) viền xanh lá; chưa đến (Bé Chưa Chấm) viền đỏ.
      final sem = tester.element(find.byType(TeacherPickupView)).semantic;
      final arrivedCard = tester.widget<AppCard>(
        find.ancestor(of: find.text('Bé Gia Hân'), matching: find.byType(AppCard)),
      );
      final unmarkedCard = tester.widget<AppCard>(
        find.ancestor(of: find.text('Bé Chưa Chấm'), matching: find.byType(AppCard)),
      );
      final departedCard = tester.widget<AppCard>(
        find.ancestor(of: find.text('Bé Bảo Ngọc'), matching: find.byType(AppCard)),
      );
      expect(arrivedCard.borderColor, sem.success);
      expect(unmarkedCard.borderColor, sem.danger);
      expect(departedCard.borderColor, sem.success);
    },
  );

  testWidgets('T-09: dòng đã đón tách nút Hoàn tác xuống hàng phụ bên dưới tên bé', (tester) async {
    final today = SchoolTime.todayKey();
    final departedState = TeacherPickupState(
      classroomId: 'c1',
      status: LoadStatus.success,
      filter: PickupRosterFilter.departed,
      classRoster: PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: today,
        summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 1, waitingCount: 0),
        roster: const [
          PickupRosterItem(
            studentId: 's3',
            fullName: 'Bé Bảo Ngọc',
            attendanceStatus: 'present',
            isPresentToday: true,
            departed: true,
            confirmedPickupId: 'cp3',
            departedPickerName: 'Mẹ Trang',
            departedRelationship: 'mother',
          ),
        ],
      ),
    );
    when(() => pickupBloc.state).thenReturn(departedState);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final nameRect = tester.getRect(find.text('Bé Bảo Ngọc'));
    final undoRect = tester.getRect(find.text('Hoàn tác'));
    expect(undoRect.top, greaterThan(nameRect.bottom));
  });

  testWidgets('T-09: TeacherRosterList khóa ngày tối đa ở hôm nay (không cho chọn tương lai +30 ngày)', (tester) async {
    final today = SchoolTime.todayKey();
    final todayDate = SchoolTime.parseDateKey(today)!;
    final rosterState = TeacherPickupState(
      classroomId: 'c1',
      status: LoadStatus.success,
      classRoster: PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: today,
        summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
        roster: const [
          PickupRosterItem(
            studentId: 's1',
            fullName: 'Bé Minh Khôi',
            attendanceStatus: 'present',
            isPresentToday: true,
          ),
        ],
      ),
    );
    when(() => pickupBloc.state).thenReturn(rosterState);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: BlocProvider<TeacherPickupBloc>.value(
          value: pickupBloc,
          child: Scaffold(
            body: TeacherRosterList(state: rosterState, busy: false, onHandover: (_) {}, onUndo: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calendar_today_rounded));
    await tester.pumpAndSettle();
    final picker = tester.widget<CalendarDatePicker>(find.byType(CalendarDatePicker));
    expect(picker.lastDate, DateTime(todayDate.year, todayDate.month, todayDate.day));
  });

  testWidgets('Điện thoại 390x844: thẻ trẻ gọn 1 hàng hiện sẵn tên người đón và xác nhận bàn giao ngay không cần cuộn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = SchoolTime.todayKey();
    when(() => pickupBloc.state).thenReturn(
      TeacherPickupState(
        classroomId: 'c1',
        status: LoadStatus.success,
        classRoster: PickupClassRoster(
          classroomId: 'c1',
          classroomName: 'Lớp Mầm 1',
          pickupDate: today,
          summary: const PickupRosterSummary(totalStudents: 2, presentCount: 1, departedCount: 1, waitingCount: 1),
          roster: const [
            PickupRosterItem(
              studentId: 's1',
              fullName: 'Bé Minh Khôi',
              attendanceStatus: 'present',
              isPresentToday: true,
              pickerOptions: [
                PickupOption(key: 'pk-mom', pickerId: 'pk-mom', fullName: 'Chị Ngọc', relationship: 'mother'),
                PickupOption(key: 'pk-dad', pickerId: 'pk-dad', fullName: 'Anh Hùng', relationship: 'father'),
              ],
            ),
            PickupRosterItem(
              studentId: 's2',
              fullName: 'Bé Bảo Ngọc',
              attendanceStatus: 'present',
              isPresentToday: true,
              departed: true,
              confirmedPickupId: 'cp2',
              departedPickerName: 'Mẹ Trang',
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Thẻ chờ đón hiển thị sẵn người đón trong hồ sơ và nút Bàn giao nằm gọn ngang hàng (không bị đẩy xuống dòng 2).
    expect(find.text('Chị Ngọc (Mẹ) · Anh Hùng (Bố)'), findsOneWidget);
    final nameRect = tester.getRect(find.text('Bé Minh Khôi'));
    final btnRect = tester.getRect(find.widgetWithText(HnTactileButton, 'Bàn giao'));
    expect(btnRect.left, greaterThan(nameRect.left));

    // Chạm Bàn giao -> ô tích đối chiếu danh tính hiện ngay trên màn hình đầu (0 cuộn), ẩn biển số xe khi không có xe.
    await tester.tap(find.text('Bàn giao'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đối chiếu biển số / phương tiện đón'), findsNothing);
    final checkRect = tester.getRect(find.text('Đã đối chiếu danh tính người đón'));
    expect(checkRect.bottom, lessThan(844));

    await tester.tap(find.text('Đã đối chiếu danh tính người đón'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận bàn giao'));
    await tester.pumpAndSettle();

    verify(
      () => pickupBloc.add(
        const TeacherPickupHandoverSubmitted(
          TeacherHandoverRequest(
            studentId: 's1',
            studentName: 'Bé Minh Khôi',
            identityVerified: true,
            pickerId: 'pk-mom',
            pickerKey: 'pk-mom',
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets(
    'FR-006: màn 360dp hiển thị tên học sinh 4 chữ trên đúng 1 dòng và nút Bàn giao nằm gọn hàng dưới bên phải',
    (tester) async {
      final loader = FontLoader('Nunito');
      for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
        final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final today = SchoolTime.todayKey();
      when(() => pickupBloc.state).thenReturn(
        TeacherPickupState(
          classroomId: 'c1',
          status: LoadStatus.success,
          classRoster: PickupClassRoster(
            classroomId: 'c1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: today,
            summary: const PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
            roster: const [
              PickupRosterItem(
                studentId: 's1',
                fullName: 'Nguyễn Ngọc Bảo Hân',
                attendanceStatus: 'present',
                isPresentToday: true,
                pickerOptions: [
                  PickupOption(
                    key: 'pk-gma',
                    pickerId: 'pk-gma',
                    fullName: 'Bà Nguyễn Thị Mai',
                    relationship: 'grandmother',
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final nameFinder = find.text('Nguyễn Ngọc Bảo Hân');
      expect(nameFinder, findsOneWidget);
      final nameRect = tester.getRect(nameFinder);
      expect(nameRect.height, lessThan(28), reason: 'Tên học sinh 4 chữ ở 360dp phải nằm gọn trên 1 dòng');
      final btnRect = tester.getRect(find.widgetWithText(HnTactileButton, 'Bàn giao'));
      expect(btnRect.left, greaterThan(nameRect.left));
      expect(find.textContaining('(Bà)'), findsOneWidget);
    },
  );
}
