import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_home_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/pages/guard_incidents_handover_page.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_confirm_pickup_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_emergency_banner.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_home_sections.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockGuardDashboardBloc extends MockBloc<GuardDashboardEvent, GuardDashboardState>
    implements GuardDashboardBloc {}

class _MockGuardSafetyBloc extends MockBloc<GuardSafetyEvent, GuardSafetyState> implements GuardSafetyBloc {}

class _MockGuardGatePickupBloc extends MockBloc<GuardGatePickupEvent, GuardGatePickupState>
    implements GuardGatePickupBloc {}

class _MockGuardOpsRepository extends Mock implements GuardOpsRepository {}

const _activeEmergency = GuardEmergencyMode(
  id: 'em1',
  level: GuardEmergencyLevel.lockdown,
  title: 'Phong tỏa cổng chính',
  instructions: 'Đóng toàn bộ cổng trường và kiểm tra người ra vào.',
  status: 'active',
  activatedByName: 'Bảo vệ Hùng',
);

const _securityUser = AuthUser(
  id: 'u-sec',
  username: 'baove01',
  role: UserRole.guard,
  rawRole: 'guard',
  fullName: 'Trần Văn Hùng',
  position: 'security',
);

const _nurseUser = AuthUser(
  id: 'u-nurse',
  username: 'yte01',
  role: UserRole.guard,
  rawRole: 'guard',
  fullName: 'Nguyễn Thị Mai',
  position: 'nurse',
  employeeCode: 'NV-YT01',
  campus: 'Cơ sở 1',
);

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const GuardGateQrCleared());
  });

  testWidgets('Không báo ổn định khi khẩn cấp hoặc thiếu dữ liệu an ninh', (tester) async {
    const summary = GuardDashboardSummary(dateKey: '2026-12-03');
    for (final (state, label) in const [
      (GuardDashboardState(summary: summary, activeEmergency: _activeEmergency), 'Khẩn cấp'),
      (GuardDashboardState(summary: summary, emergencyFailure: NetworkFailure()), 'Cần chú ý'),
      (GuardDashboardState(summary: summary, failure: NetworkFailure()), 'Cần chú ý'),
      (GuardDashboardState(), 'Cần chú ý'),
      (GuardDashboardState(summary: summary, status: LoadStatus.success), 'Ổn định'),
    ]) {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(child: GuardKpiGrid(state: state)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
      if (label != 'Ổn định') expect(find.text('Ổn định'), findsNothing);
    }
  });

  testWidgets(
    'GuardHomeView chế độ Bảo vệ hiển thị KPI, khách đang trong trường, quét mặt và biểu ngữ khẩn cấp KHÔNG có nút kết thúc',
    (tester) async {
      final bloc = _MockGuardDashboardBloc();
      when(() => bloc.state).thenReturn(
        const GuardDashboardState(
          status: LoadStatus.success,
          dateKey: '2026-12-03',
          activeEmergency: _activeEmergency,
          summary: GuardDashboardSummary(dateKey: '2026-12-03', visitorsInsideCount: 1, openIncidentsCount: 1),
          visitorsInside: [
            GuardVisitor(
              id: 'v1',
              fullName: 'Lê Minh Khách',
              purpose: 'Sửa mạng trường',
              hostName: 'Văn phòng',
              visitDate: '2026-12-03',
              status: 'inside',
            ),
          ],
          liveEvents: [
            GuardLiveScanEvent(
              id: 'ev1',
              type: 'STUDENT_GATE_SCAN',
              title: 'Quét mặt cổng chính',
              message: 'Bé Minh Anh vừa vào cổng',
              fullName: 'Bé Minh Anh',
              deviceName: 'Hikvision Cổng 1',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<GuardDashboardBloc>.value(
            value: bloc,
            child: const GuardHomeView(user: _securityUser),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GuardEmergencyBanner), findsOneWidget);
      expect(find.text('CHẾ ĐỘ KHẨN CẤP ĐANG BẬT'), findsOneWidget);
      expect(find.text('Liên hệ Ban Giám hiệu để kết thúc chế độ khẩn cấp.'), findsOneWidget);
      expect(find.text('Kết thúc chế độ khẩn cấp'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(GuardEmergencyBanner),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton || w is IconButton),
        ),
        findsNothing,
      );
      expect(find.text('Khách đang ở trong trường'), findsAtLeastNWidgets(1));

      await tester.scrollUntilVisible(find.text('Lê Minh Khách'), 250);
      expect(find.text('Lê Minh Khách'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Bé Minh Anh'), 250);
      expect(find.text('Bé Minh Anh'), findsOneWidget);

      // Checklist trực ca mặc định đóng gọn ở cuối trang, chạm 1 lần mở rộng đầy đủ
      final checklistToggle = find.byKey(const ValueKey('guard_checklist_collapsible'));
      await tester.scrollUntilVisible(checklistToggle, 250);
      await tester.ensureVisible(checklistToggle);
      await tester.pumpAndSettle();
      await tester.tap(checklistToggle);
      await tester.pumpAndSettle();
      expect(find.text('Kiểm tra khóa cổng, rào chắn & khu vực đón trả'), findsOneWidget);
    },
  );

  testWidgets(
    'GuardHomeView chế độ Nhân viên hỗ trợ (nurse) hiển thị Không gian nhân viên hỗ trợ & huy hiệu Y tế học đường',
    (tester) async {
      final bloc = _MockGuardDashboardBloc();
      when(() => bloc.state).thenReturn(
        const GuardDashboardState(
          status: LoadStatus.success,
          dateKey: '2026-12-03',
          supportStaffOnly: true,
          activeEmergency: _activeEmergency,
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<GuardDashboardBloc>.value(
            value: bloc,
            child: const GuardHomeView(user: _nurseUser),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không gian nhân viên hỗ trợ'), findsOneWidget);
      expect(find.text('Y tế học đường'), findsOneWidget);
      expect(find.text('Chấm công cá nhân'), findsOneWidget);
      expect(find.text('Trực cổng hôm nay'), findsNothing);
      expect(find.byType(GuardEmergencyBanner), findsOneWidget);
      expect(find.text('Liên hệ Ban Giám hiệu để kết thúc chế độ khẩn cấp.'), findsOneWidget);
      expect(find.text('Kết thúc chế độ khẩn cấp'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(GuardEmergencyBanner),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton || w is IconButton),
        ),
        findsNothing,
      );

      await tester.scrollUntilVisible(find.text('Nhiệm vụ Ban Giám hiệu'), 250);
      expect(find.text('Nhiệm vụ Ban Giám hiệu'), findsOneWidget);
    },
  );

  test('GuardDashboardBloc với supportStaffOnly=true chỉ gọi getEmergencyMode, không gọi API an ninh cổng', () async {
    final repo = _MockGuardOpsRepository();
    when(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success(null));

    final bloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 2, 0));
    bloc.add(const GuardDashboardLoaded(supportStaffOnly: true));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    verify(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation'))).called(1);
    verifyNever(
      () => repo.getDashboard(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    );
    verifyNever(
      () => repo.getVisitors(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    );
    verifyNever(() => repo.getIncidents(cancellation: any(named: 'cancellation')));
    verifyNever(
      () => repo.getDeliveries(
        dateKey: any(named: 'dateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    );
    verifyNever(() => repo.getLiveScanEvents(cancellation: any(named: 'cancellation')));
    await bloc.close();
  });

  testWidgets('GuardIncidentsHandoverView không hiển thị nút đóng (closed) và khóa sửa sự cố đã handed_over', (
    tester,
  ) async {
    final bloc = _MockGuardSafetyBloc();
    when(() => bloc.state).thenReturn(
      const GuardSafetyState(
        status: LoadStatus.success,
        dateKey: '2026-12-03',
        activeEmergency: _activeEmergency,
        incidents: [
          GuardIncident(
            id: 'inc-open',
            incidentDate: '2026-12-03',
            category: 'traffic',
            severity: 'normal',
            location: 'Cổng chính',
            description: 'Xe đậu chắn lối ra vào',
            status: 'open',
          ),
          GuardIncident(
            id: 'inc-ho',
            incidentDate: '2026-12-03',
            category: 'unauthorized_person',
            severity: 'serious',
            location: 'Cổng sau',
            description: 'Đã bàn giao cho hiệu trưởng',
            status: 'handed_over',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<GuardSafetyBloc>.value(
          value: bloc,
          child: const GuardIncidentsHandoverView(currentUserId: 'u-sec'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đang xử lý'), findsOneWidget);
    expect(find.text('Bàn giao quản lý'), findsOneWidget);
    expect(find.text('Đóng sự cố'), findsNothing);
    // SECURITY (guardController.js:979): Chỉ admin/principal được kết thúc chế độ khẩn cấp (403 với guard).
    expect(find.text('Kết thúc chế độ khẩn cấp'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Sự cố đã bàn giao cho Ban Giám hiệu xử lý — không thể chỉnh sửa.'),
      250,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down),
    );
    expect(find.text('Sự cố đã bàn giao cho Ban Giám hiệu xử lý — không thể chỉnh sửa.'), findsOneWidget);
  });

  test(
    'GuardDashboardBloc với supportStaffOnly=true tự ẩn ForbiddenFailure RBAC không hiển thị cảnh báo lỗi',
    () async {
      final repo = _MockGuardOpsRepository();
      when(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.failure(
          ForbiddenFailure(
            message: 'Chức năng trực cổng an ninh và xác thực đón trả trẻ chỉ dành cho Nhân viên Bảo vệ',
          ),
        ),
      );

      final bloc = GuardDashboardBloc(repo, clock: () => DateTime.utc(2026, 12, 3, 2, 0));
      bloc.add(const GuardDashboardLoaded(supportStaffOnly: true, guardModuleEnabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.emergencyFailure, isNull);
      expect(bloc.state.activeEmergency, isNull);
      await bloc.close();
    },
  );

  testWidgets(
    'ConfirmPickupSheet yêu cầu tích đủ identityVerified, photoCompared và vehicleCompared mới bật nút xác nhận',
    (tester) async {
      final gateBloc = _MockGuardGatePickupBloc();
      when(() => gateBloc.state).thenReturn(
        const GuardGatePickupState(status: LoadStatus.success, dateKey: '2026-12-03', todayKey: '2026-12-03'),
      );
      const rec = GuardPickupRecord(
        id: 'rec1',
        studentId: 's1',
        studentName: 'Bé An',
        className: 'Lớp Mầm 1',
        pickupDate: '2026-12-03',
        status: 'scheduled',
        picker: GuardPickupPicker(
          pickerId: 'p1',
          fullName: 'Anh Tuấn',
          photoUrl: 'https://cdn.kindexa.vn/tuan.jpg',
          vehiclePlate: '51G-99999',
        ),
      );

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showGuardConfirmPickupSheet(ctx, bloc: gateBloc, record: rec),
                child: const Text('Mở đối chiếu'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở đối chiếu'));
      await tester.pumpAndSettle();

      expect(find.text('Đã đối chiếu danh tính & giấy tờ người đón (Bắt buộc)'), findsOneWidget);
      expect(find.text('Đã đối chiếu ảnh chân dung người đón (Bắt buộc)'), findsOneWidget);
      expect(find.text('Đã đối chiếu phương tiện & biển số 51G-99999 (Bắt buộc)'), findsOneWidget);

      await tester.ensureVisible(find.text('Xác nhận giao trẻ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận giao trẻ'));
      await tester.pump();
      verifyNever(() => gateBloc.add(any()));

      await tester.ensureVisible(find.text('Đã đối chiếu danh tính & giấy tờ người đón (Bắt buộc)'));
      await tester.tap(find.text('Đã đối chiếu danh tính & giấy tờ người đón (Bắt buộc)'));
      await tester.ensureVisible(find.text('Đã đối chiếu ảnh chân dung người đón (Bắt buộc)'));
      await tester.tap(find.text('Đã đối chiếu ảnh chân dung người đón (Bắt buộc)'));
      await tester.ensureVisible(find.text('Đã đối chiếu phương tiện & biển số 51G-99999 (Bắt buộc)'));
      await tester.tap(find.text('Đã đối chiếu phương tiện & biển số 51G-99999 (Bắt buộc)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Xác nhận giao trẻ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận giao trẻ'));
      await tester.pumpAndSettle();

      verify(
        () => gateBloc.add(
          const GuardGatePickupConfirmed(
            pickupId: 'rec1',
            expectedDateKey: '2026-12-03',
            identityVerified: true,
            requiresPhoto: true,
            photoCompared: true,
            requiresVehicle: true,
            vehicleCompared: true,
          ),
        ),
      ).called(1);
    },
  );

  testWidgets(
    'GuardIncidentsHandoverView hiển thị nút kích hoạt khẩn cấp khi chưa bật và xác nhận nhận ca đúng người',
    (tester) async {
      final bloc = _MockGuardSafetyBloc();
      when(() => bloc.state).thenReturn(
        const GuardSafetyState(
          status: LoadStatus.success,
          segment: GuardSafetySegment.handovers,
          dateKey: '2026-12-03',
          handovers: [
            GuardShiftHandover(
              id: 'ho-recv',
              handoverDate: '2026-12-03',
              shiftName: GuardShiftName.morning,
              receiverId: 'u-sec',
              receiverName: 'Trần Văn Hùng',
              handedOverBy: 'u-other',
              handedOverByName: 'Nguyễn Văn Nam',
              status: 'pending',
              visitorsRemaining: 1,
              openIncidents: 0,
            ),
            GuardShiftHandover(
              id: 'ho-mine',
              handoverDate: '2026-12-03',
              shiftName: GuardShiftName.afternoon,
              receiverId: 'u-other',
              receiverName: 'Nguyễn Văn Nam',
              handedOverBy: 'u-sec',
              handedOverByName: 'Trần Văn Hùng',
              status: 'pending',
              visitorsRemaining: 0,
              openIncidents: 0,
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<GuardSafetyBloc>.value(
            value: bloc,
            child: const GuardIncidentsHandoverView(currentUserId: 'u-sec'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GuardEmergencyBanner), findsNothing);
      expect(find.text('Kích hoạt chế độ khẩn cấp'), findsOneWidget);
      expect(find.text('Tạo bàn giao ca'), findsOneWidget);
      // Chỉ hiển thị nút "Xác nhận nhận ca" cho biên bản có receiverId == currentUserId
      expect(find.text('Xác nhận nhận ca'), findsOneWidget);
    },
  );
}
