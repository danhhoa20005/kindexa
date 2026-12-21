import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/shell/home_widget_sync.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/platform/home_screen_widget_service.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/home_widget_pin_sheet.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:school_mobile/l10n/gen/app_localizations_en.dart';
import 'package:school_mobile/l10n/gen/app_localizations_vi.dart';

class _FakeHomeScreenWidgetService implements HomeScreenWidgetService {
  bool pinSupported = true;
  bool pinResult = true;
  final List<HomeWidgetSnapshot> snapshots = <HomeWidgetSnapshot>[];
  final List<HomeWidgetKind> pinnedKinds = <HomeWidgetKind>[];
  int clearCalls = 0;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {
    snapshots.add(snapshot);
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    snapshots.clear();
  }

  @override
  Future<bool> isPinSupported() async => pinSupported;

  @override
  Future<bool> requestPinWidget(HomeWidgetKind kind) async {
    pinnedKinds.add(kind);
    return pinResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  tearDown(() async {
    AppLocale.setLanguageCode('vi');
    if (sl.isRegistered<HomeScreenWidgetService>()) {
      sl.unregister<HomeScreenWidgetService>();
    }
  });

  group('Làm sạch dữ liệu & đường dẫn tiện ích ngoài màn hình', () {
    test('Che dãy số OTP 6 số và SĐT 10 số, đồng thời chặn đường dẫn không an toàn', () {
      final cleaned = sanitizeHomeWidgetFreeText(
        'Ăn hết cháo\nMã OTP đón trẻ 482915 - gọi 0912345678 khi tới cổng',
        maxLength: 78,
      );
      expect(cleaned, isNot(contains('482915')));
      expect(cleaned, isNot(contains('0912345678')));
      expect(cleaned, contains('•••'));

      expect(sanitizeHomeWidgetRoute('/parent/pickup'), '/parent/pickup');
      expect(sanitizeHomeWidgetRoute('https://evil.example/phish'), '/login');
      expect(sanitizeHomeWidgetRoute('//evil.example/phish'), '/login');
      expect(sanitizeHomeWidgetRoute('/parent/../admin'), '/login');
      expect(sanitizeHomeWidgetRoute('/admin/users'), '/login');
      expect(sanitizeHomeWidgetRoute('javascript:alert(1)'), '/login');
    });

    test('MethodChannelHomeScreenWidgetService khử trùng gói giống nhau và xóa sạch khi đăng xuất', () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('vn.kindexa.app/test_home_widgets');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'isPinWidgetSupported') return true;
        if (call.method == 'requestPinWidget') return true;
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      });

      final service = MethodChannelHomeScreenWidgetService(channel: channel);
      final snap = HomeWidgetSnapshot(
        roleKind: 'parent',
        title: 'Bé Minh Anh',
        subtitle: 'Lớp Mầm 1',
        badgeLabel: 'Có mặt',
        tone: HomeWidgetTone.positive,
        metricText: 'Có mặt',
        primaryLine: 'Giờ đến: 07:35',
        secondaryLine: 'Ăn/Ngủ: Ăn hết suất',
        updatedLabel: 'Cập nhật 08:00',
        cardRoute: AppPaths.parentHome,
        action1Label: 'Đón trẻ',
        action1Route: AppPaths.parentPickup,
      );

      await service.updateSnapshot(snap);
      await service.updateSnapshot(snap);
      expect(calls.where((c) => c.method == 'updateHomeWidgets'), hasLength(1));

      expect(await service.isPinSupported(), isTrue);
      expect(await service.requestPinWidget(HomeWidgetKind.compactTile), isTrue);
      expect(calls.last.arguments, <String, Object?>{'kind': 'compact'});

      await service.clear();
      expect(calls.last.method, 'clearHomeWidgets');

      // Sau khi clear(), đẩy lại cùng snapshot phải gửi xuống native bình thường.
      await service.updateSnapshot(snap);
      expect(calls.where((c) => c.method == 'updateHomeWidgets'), hasLength(2));
    });
  });

  group('Ánh xạ snapshot Phụ huynh, Giáo viên & Nhân sự', () {
    const child = StudentSummary(id: 'stu-1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1');

    test('Phụ huynh: ẩn ghi chú y tế/riêng tư và không gán nhầm người đón dự kiến vào giờ về chưa xác nhận', () {
      final l10n = AppLocalizationsVi();
      final stateScheduled = ParentHomeState(
        studentId: 'stu-1',
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 12, 19, 0, 35)),
        ),
        todayPickup: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayPickupStatus(status: 'scheduled', pickerName: 'Ông Nội', expectedPickupTime: '16:30'),
        ),
        personalCare: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayPersonalCare(
            dateKey: '2026-12-19',
            meals: 'Ăn hết suất cháo',
            sleep: 'Ngủ sâu 90 phút',
            health: 'Dị ứng tôm cua nghiêm trọng - thuốc mang theo',
          ),
        ),
        classCare: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayClassCare(dateKey: '2026-12-19', privateNote: 'Lưu ý nhạy cảm riêng của phụ huynh'),
        ),
      );

      // Mặc định (includePersonalDetails = false): không ghi bất kỳ PII trẻ/lớp/người đón xuống đĩa.
      final redactedSnap = buildParentHomeWidgetSnapshot(
        l10n: l10n,
        locale: 'vi',
        child: child,
        schoolName: 'Mầm non Kindexa',
        state: stateScheduled,
        showAttendance: true,
        showPickup: true,
        showCare: true,
        now: DateTime.utc(2026, 12, 19, 2, 0),
      );
      expect(redactedSnap.title, 'Kindexa');
      expect(redactedSnap.toChannelMap().values.join(' '), isNot(contains('Bé Minh Anh')));
      expect(redactedSnap.toChannelMap().values.join(' '), isNot(contains('Ông Nội')));

      final snap = buildParentHomeWidgetSnapshot(
        l10n: l10n,
        locale: 'vi',
        child: child,
        schoolName: 'Mầm non Kindexa',
        state: stateScheduled,
        showAttendance: true,
        showPickup: true,
        showCare: true,
        includePersonalDetails: true,
        now: DateTime.utc(2026, 12, 19, 2, 0),
      );

      expect(snap.roleKind, 'parent');
      expect(snap.tone, HomeWidgetTone.positive);
      expect(snap.primaryLine, contains('07:35'));
      expect(snap.primaryLine, contains('Ông Nội'));
      expect(snap.secondaryLine, contains('Ăn hết suất cháo'));
      expect(snap.secondaryLine, isNot(contains('Dị ứng')));
      expect(snap.secondaryLine, isNot(contains('nhạy cảm')));
      expect(snap.action1Route, AppPaths.parentPickup);
      expect(snap.action2Route, AppPaths.parentCare);

      // Khi đã có giờ check-out nhưng pickup vẫn là 'scheduled' (chưa xác nhận bàn giao), KHÔNG gán tên Ông Nội.
      final stateUnconfirmedCheckout = stateScheduled.copyWith(
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(
            status: 'present',
            checkInTime: DateTime.utc(2026, 12, 19, 0, 35),
            checkOutTime: DateTime.utc(2026, 12, 19, 9, 40),
          ),
        ),
      );
      final checkoutSnap = buildParentHomeWidgetSnapshot(
        l10n: l10n,
        locale: 'vi',
        child: child,
        schoolName: 'Mầm non Kindexa',
        state: stateUnconfirmedCheckout,
        showAttendance: true,
        showPickup: true,
        showCare: true,
        includePersonalDetails: true,
        now: DateTime.utc(2026, 12, 19, 9, 45),
      );
      expect(checkoutSnap.badgeLabel, l10n.ptUpHandoverConfirmedTitle);
      expect(checkoutSnap.primaryLine, isNot(contains('Ông Nội')));
      expect(checkoutSnap.primaryLine, contains('16:40'));
    });

    test('Giáo viên & Nhân sự: tổng hợp chuẩn sĩ số, đón trả và không rò rỉ danh sách trẻ dị ứng', () {
      final l10nEn = AppLocalizationsEn();
      const room = Classroom(id: 'cls-1', name: 'Class Sprout 1', studentCount: 24);
      const teacherState = TeacherHomeState(
        classroomId: 'cls-1',
        classOverview: SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Class Sprout 1',
            totalStudents: 24,
            present: 21,
            late: 0,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        pickup: SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(
            totalStudents: 24,
            presentCount: 21,
            departedCount: 4,
            waitingCount: 17,
            unmarkedCount: 2,
            absentCount: 1,
          ),
        ),
        todayCare: SectionSlice(status: LoadStatus.success, data: TodayCareOverview(hasSentClassReport: true)),
        dietaryAlerts: SectionSlice(
          status: LoadStatus.success,
          data: DietaryAlertsOverview(
            classroomName: 'Class Sprout 1',
            count: 1,
            alerts: [
              StudentDietaryAlert(studentId: 's1', studentName: 'Secret Child Allergy', allergens: ['Shrimp']),
            ],
          ),
        ),
      );

      final redactedTeacher = buildTeacherHomeWidgetSnapshot(
        l10n: l10nEn,
        locale: 'en',
        classroom: room,
        schoolName: 'Kindexa Preschool',
        state: teacherState,
        showAttendance: true,
        showPickup: true,
        showCare: true,
        now: DateTime.utc(2026, 12, 19, 3, 15),
      );
      expect(redactedTeacher.title, 'Kindexa');
      expect(redactedTeacher.toChannelMap().values.join(' '), isNot(contains('Class Sprout 1')));

      final snap = buildTeacherHomeWidgetSnapshot(
        l10n: l10nEn,
        locale: 'en',
        classroom: room,
        schoolName: 'Kindexa Preschool',
        state: teacherState,
        showAttendance: true,
        showPickup: true,
        showCare: true,
        includePersonalDetails: true,
        now: DateTime.utc(2026, 12, 19, 3, 15),
      );

      expect(snap.roleKind, 'teacher');
      expect(snap.metricText, '21/24');
      expect(snap.tone, HomeWidgetTone.warning); // Còn 2 bé chưa điểm danh.
      expect(snap.primaryLine, contains('Waiting: 17'));
      expect(snap.secondaryLine, contains('2 students not marked yet'));
      expect(snap.toChannelMap().toString(), isNot(contains('Secret Child Allergy')));
      expect(snap.action1Route, AttendancePaths.teacher);
      expect(snap.action2Route, ClassroomsPaths.teacherPickups);

      AppLocale.setLanguageCode('en');
      const staffSession = AuthSession(
        user: AuthUser(id: 'u-chef', username: 'bep_thao', fullName: 'Chef Thao', role: UserRole.chef, rawRole: 'chef'),
        tenant: Tenant(id: 't-1', code: 'KINDEXA', name: 'Kindexa Preschool', status: 'active'),
      );
      final staffSnap = buildStaffHomeWidgetSnapshot(
        session: staffSession,
        l10n: l10nEn,
        locale: 'en',
        now: DateTime.utc(2026, 12, 19, 3, 15),
      );
      expect(staffSnap.roleKind, 'staff');
      expect(staffSnap.cardRoute, AppPaths.chefHome);
    });
  });

  testWidgets('HomeWidgetPreferencesTile mở bảng ghim Thẻ Hôm nay (4x2) & Ô Gọn nhẹ (2x2) chuẩn ở 320dp @ 200%', (
    tester,
  ) async {
    final fakeService = _FakeHomeScreenWidgetService();
    sl.registerSingleton<HomeScreenWidgetService>(fakeService);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: SingleChildScrollView(child: HomeWidgetPreferencesTile())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tiện ích màn hình chính'), findsOneWidget);
    await tester.tap(find.text('Tiện ích màn hình chính'));
    await tester.pumpAndSettle();

    expect(find.text('Thẻ Hôm nay (4×2)'), findsOneWidget);
    expect(find.text('Ô Gọn nhẹ (2×2)'), findsOneWidget);
    final pinButtons = find.text('Ghim ra màn hình');
    expect(pinButtons, findsNWidgets(2));

    await tester.ensureVisible(pinButtons.first);
    await tester.tap(pinButtons.first);
    await tester.pumpAndSettle();
    expect(fakeService.pinnedKinds, [HomeWidgetKind.todayCard]);

    await tester.ensureVisible(pinButtons.last);
    await tester.tap(pinButtons.last);
    await tester.pumpAndSettle();
    expect(fakeService.pinnedKinds, [HomeWidgetKind.todayCard, HomeWidgetKind.compactTile]);
    expect(tester.takeException(), isNull);
  });
}
