import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/auth_interceptor.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/core/widgets/lucian_morph_bar_chart.dart';
import 'package:school_mobile/core/widgets/lucian_period_control.dart';
import 'package:school_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/notifications/data/datasources/http_push_device_binding_gateway.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_report_mapper.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_report_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/reports_academic_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/reports_executive_section.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePushMessagingAdapter implements PushMessagingAdapter {
  final _regCtrl = StreamController<String>.broadcast();
  final _unregCtrl = StreamController<String>.broadcast();
  int unregisterCalls = 0;

  @override
  PushConfigStatus get initialConfigStatus => PushConfigStatus.productionApproved;

  @override
  Stream<String> get onRegisteredFid => _regCtrl.stream;

  @override
  Stream<String> get onUnregisteredFid => _unregCtrl.stream;

  @override
  Stream<RawPushMessage> get onForegroundMessage => const Stream<RawPushMessage>.empty();

  @override
  Stream<RawPushMessage> get onMessageOpenedApp => const Stream<RawPushMessage>.empty();

  @override
  Future<PushConfigStatus> ensureInitialized() async => PushConfigStatus.productionApproved;

  @override
  Future<RawPushMessage?> consumeInitialMessage() async => null;

  @override
  Future<PushSdkRegistrationStatus> registerInstallation() async {
    scheduleMicrotask(() {
      if (!_regCtrl.isClosed) _regCtrl.add('fid_valid_installation_1234');
    });
    return PushSdkRegistrationStatus.registering;
  }

  @override
  Future<void> unregisterInstallation() async {
    unregisterCalls++;
  }

  @override
  Future<void> dispose() async {
    await _regCtrl.close();
    await _unregCtrl.close();
  }
}

class _MockNotificationService extends Mock implements SystemNotificationService {}

class _CallbackHttpAdapter implements HttpClientAdapter {
  _CallbackHttpAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    var cancelled = false;
    Object? cancelError;
    unawaited(
      cancelFuture?.then((_) {
        cancelled = true;
        cancelError = options.cancelToken?.cancelError;
      }),
    );
    final res = await _handler(options);
    if (cancelled || (options.cancelToken?.isCancelled ?? false)) {
      throw DioException.requestCancelled(requestOptions: options, reason: cancelError);
    }
    return res;
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, Object?> body, {int statusCode = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  statusCode,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Widget _localizedHost(Widget child, {Locale locale = const Locale('vi'), Size size = const Size(390, 844)}) {
  return MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: true),
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KX-05 (AT-13..AT-15): Thứ tự logout thu hồi push binding bằng credential hợp lệ trước khi xóa JWT', () {
    late PreferencesStorage preferences;
    late InMemoryTokenStorage tokens;
    late SessionEvents sessionEvents;
    late _FakePushMessagingAdapter messaging;
    late _MockNotificationService notifService;
    late List<({String method, String path, String? authHeader})> recordedCalls;

    Future<
      ({
        ApiClient apiClient,
        HttpPushDeviceBindingGateway gateway,
        PushNotificationBloc pushBloc,
        AuthRepositoryImpl authRepo,
      })
    >
    buildHarness({
      required Future<ResponseBody> Function(RequestOptions options) httpHandler,
      Duration logoutTimeout = const Duration(seconds: 2),
      Duration pushRevokeTimeout = const Duration(milliseconds: 200),
    }) async {
      SharedPreferences.setMockInitialValues({'push_enabled': true});
      preferences = await SharedPreferencesStorage.open(await SharedPreferences.getInstance());
      tokens = InMemoryTokenStorage();
      sessionEvents = SessionEvents();
      messaging = _FakePushMessagingAdapter();
      notifService = _MockNotificationService();
      recordedCalls = [];

      when(() => notifService.onNotificationTapRoute).thenAnswer((_) => const Stream<String>.empty());
      when(() => notifService.getPermissionStatus()).thenAnswer((_) async => SystemNotificationPermission.granted);
      when(() => notifService.consumeInitialRoute()).thenAnswer((_) async => null);
      when(() => notifService.cancelAll()).thenAnswer((_) async {});

      const baseUrl = 'https://api.kindexa.vn/api/v1';
      final dio = Dio(BaseOptions(baseUrl: baseUrl))
        ..httpClientAdapter = _CallbackHttpAdapter((options) async {
          recordedCalls.add((
            method: options.method.toUpperCase(),
            path: options.path,
            authHeader: options.headers['Authorization']?.toString(),
          ));
          return httpHandler(options);
        });
      dio.interceptors.add(AuthInterceptor(tokenStorage: tokens, apiUri: Uri.parse(baseUrl)));

      final apiClient = ApiClient(dio);
      final gateway = HttpPushDeviceBindingGateway(apiClient, platformOverride: TargetPlatform.android);
      final pushBloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: preferences,
        messagingAdapter: messaging,
        bindingGateway: gateway,
        bindingTimeout: pushRevokeTimeout,
      );

      sessionEvents.registerPreLogoutTeardown(({required timeout}) async {
        if (!pushBloc.isClosed) {
          final done = Completer<PushBackendRevocationStatus>();
          pushBloc.add(PushNotificationSessionCleared(onTeardownCompleted: done, teardownTimeout: timeout));
          await done.future.timeout(timeout);
        }
      });

      final authRepo = AuthRepositoryImpl(
        remote: AuthRemoteDataSource(apiClient),
        tokenStorage: tokens,
        preferences: preferences,
        apiClient: apiClient,
        sessionEvents: sessionEvents,
        logoutTimeout: logoutTimeout,
        pushRevokeTimeout: pushRevokeTimeout,
      );

      addTearDown(() async {
        await pushBloc.close();
        await sessionEvents.dispose();
        dio.close(force: true);
      });

      return (apiClient: apiClient, gateway: gateway, pushBloc: pushBloc, authRepo: authRepo);
    }

    Future<void> waitForPushState(
      PushNotificationBloc bloc,
      bool Function(PushNotificationState state) predicate,
    ) async {
      if (predicate(bloc.state)) return;
      await bloc.stream.firstWhere(predicate).timeout(const Duration(seconds: 3));
    }

    test(
      'AT-13: Online logout gửi DELETE /push/devices/:id bằng JWT phiên A rồi mới gọi /auth/logout và xóa JWT',
      () async {
        final h = await buildHarness(
          httpHandler: (options) async {
            if (options.method == 'PUT' && options.path == '/push/devices/current') {
              return _jsonBody({
                'success': true,
                'data': {'bindingId': 'bind-user-a'},
              });
            }
            if (options.method == 'DELETE' && options.path == '/push/devices/bind-user-a') {
              return _jsonBody({'success': true});
            }
            if (options.method == 'POST' && options.path == '/auth/logout') {
              return _jsonBody({'success': true});
            }
            return _jsonBody({'success': true});
          },
        );

        await tokens.writeToken('jwt-user-a');
        h.pushBloc
          ..add(const PushNotificationStarted())
          ..add(
            const PushNotificationSessionUpdated(
              PushSessionContext(
                tenantId: 'tenant-1',
                userId: 'user-a',
                role: UserRole.teacher,
                position: 'teacher',
                enabledModules: {'notifications', 'chat'},
                moduleGateConfigured: true,
                childScopeVerified: true,
              ),
            ),
          );
        await waitForPushState(h.pushBloc, (s) => s.backendBindingStatus == PushBackendBindingStatus.linked);
        expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.linked);
        expect(h.gateway.activeBindingId, 'bind-user-a');

        // Tắt/bật kênh và master toggle thu hồi binding rồi đăng ký lại trên cùng phiên hợp lệ.
        h.pushBloc
          ..add(const PushNotificationPromptDismissed())
          ..add(const PushNotificationChannelToggled(chatEnabled: false, schoolEnabled: true));
        await waitForPushState(h.pushBloc, (s) => s.promptDismissed && !s.chatPushEnabled);
        expect(h.pushBloc.state.promptDismissed, isTrue);
        expect(h.pushBloc.state.chatPushEnabled, isFalse);

        h.pushBloc.add(const PushNotificationMasterToggled(false));
        await waitForPushState(
          h.pushBloc,
          (s) => !s.pushEnabled && s.backendBindingStatus == PushBackendBindingStatus.unlinked,
        );
        expect(h.pushBloc.state.pushEnabled, isFalse);
        expect(h.gateway.activeBindingId, isNull);

        recordedCalls.clear();
        messaging.unregisterCalls = 0;
        h.pushBloc.add(const PushNotificationMasterToggled(true));
        await waitForPushState(
          h.pushBloc,
          (s) => s.pushEnabled && s.backendBindingStatus == PushBackendBindingStatus.linked,
        );
        expect(h.pushBloc.state.pushEnabled, isTrue);
        expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.linked);
        expect(h.gateway.activeBindingId, 'bind-user-a');

        final outcome = await h.authRepo.logout();
        await waitForPushState(h.pushBloc, (s) => s.backendBindingStatus == PushBackendBindingStatus.unlinked);

        expect(outcome.localSessionCleared, isTrue);
        expect(outcome.remoteRevocation, RemoteRevocationStatus.confirmed);
        expect(await tokens.readToken(), isNull);
        expect(h.gateway.activeBindingId, isNull);
        expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.unlinked);
        expect(messaging.unregisterCalls, 1);

        final deleteIndex = recordedCalls.indexWhere(
          (c) => c.method == 'DELETE' && c.path == '/push/devices/bind-user-a',
        );
        final logoutIndex = recordedCalls.indexWhere((c) => c.method == 'POST' && c.path == '/auth/logout');
        expect(deleteIndex, isNonNegative);
        expect(logoutIndex, greaterThan(deleteIndex));
        expect(recordedCalls[deleteIndex].authHeader, 'Bearer jwt-user-a');
        expect(recordedCalls[logoutIndex].authHeader, 'Bearer jwt-user-a');

        // Sự kiện PushNotificationSessionCleared thứ hai từ listener AuthState không bắn thêm DELETE hay nháy pending.
        h.pushBloc.add(const PushNotificationSessionCleared());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.unlinked);
        expect(recordedCalls.where((c) => c.method == 'DELETE' && c.path == '/push/devices/bind-user-a').length, 1);
      },
    );

    test('AT-14 & AT-15: Offline/timeout logout giữ revocationPending trung thực, xóa sạch JWT A và không dùng JWT B thu hồi A', () async {
      final neverCompletes = Completer<ResponseBody>();
      var failNetwork = false;
      final h = await buildHarness(
        pushRevokeTimeout: const Duration(milliseconds: 80),
        logoutTimeout: const Duration(milliseconds: 120),
        httpHandler: (options) async {
          if (options.method == 'PUT' && options.path == '/push/devices/current') {
            return _jsonBody({
              'success': true,
              'data': {'bindingId': failNetwork ? 'bind-user-b' : 'bind-user-a'},
            });
          }
          if (failNetwork) {
            return neverCompletes.future;
          }
          return _jsonBody({'success': true});
        },
      );

      await tokens.writeToken('jwt-user-a');
      h.pushBloc
        ..add(const PushNotificationStarted())
        ..add(
          const PushNotificationSessionUpdated(
            PushSessionContext(
              tenantId: 'tenant-1',
              userId: 'user-a',
              role: UserRole.parent,
              position: '',
              enabledModules: {'notifications'},
              moduleGateConfigured: true,
              childScopeVerified: true,
            ),
          ),
        );
      await waitForPushState(h.pushBloc, (s) => s.backendBindingStatus == PushBackendBindingStatus.linked);
      expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.linked);

      // Ngắt mạng khi User A bấm đăng xuất.
      failNetwork = true;
      final outcome = await h.authRepo.logout();
      await waitForPushState(h.pushBloc, (s) => s.backendBindingStatus == PushBackendBindingStatus.revocationPending);

      expect(outcome.localSessionCleared, isTrue);
      expect(outcome.remoteRevocation, RemoteRevocationStatus.unconfirmed);
      expect(await tokens.readToken(), isNull);
      expect(h.pushBloc.state.backendBindingStatus, PushBackendBindingStatus.revocationPending);

      // AT-15: User B đăng nhập trên cùng thiết bị; tuyệt đối không có lệnh DELETE bind-user-a mang Bearer jwt-user-b.
      failNetwork = false;
      recordedCalls.clear();
      await tokens.writeToken('jwt-user-b');
      h.pushBloc.add(
        const PushNotificationSessionUpdated(
          PushSessionContext(
            tenantId: 'tenant-1',
            userId: 'user-b',
            role: UserRole.teacher,
            position: 'teacher',
            enabledModules: {'notifications'},
            moduleGateConfigured: true,
            childScopeVerified: true,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(recordedCalls.where((c) => c.method == 'DELETE' && c.path.contains('bind-user-a')), isEmpty);
      expect(
        recordedCalls.where((c) => c.authHeader == 'Bearer jwt-user-b' && c.path.contains('bind-user-a')),
        isEmpty,
      );
    });
  });

  group('KX-06 (AT-16..AT-17): Báo cáo chuyên cần không biến thiếu dữ liệu thành 0% và bảo toàn 0% thực tế', () {
    test('Mapper phân biệt null / nhãn thiếu dữ liệu với 0% thực và hỗ trợ số thập phân dấu phẩy "92,5%"', () {
      final report = PrincipalReportMapper.classQualityFromJson({
        'period': {'startDate': '2026-12-01', 'endDate': '2026-12-10'},
        'classes': [
          {
            'classroomId': 'c1',
            'className': 'Lớp Mầm 1',
            'totalEnrolled': 20,
            'attendance': {'attendanceRate': 100, 'schoolDaysCount': 8, 'presentCount': 20},
          },
          {
            'classroomId': 'c2',
            'className': 'Lớp Mầm 2',
            'totalEnrolled': 18,
            'attendance': {'attendanceRate': null, 'schoolDaysCount': 0},
          },
          {
            'classroomId': 'c3',
            'className': 'Lớp Chồi 1',
            'totalEnrolled': 15,
            'attendance': {'attendanceRate': '0%', 'schoolDaysCount': 8, 'totalAbsent': 15},
          },
          {
            'classroomId': 'c4',
            'className': 'Lớp Lá 1',
            'totalEnrolled': 22,
            'attendance': {'attendanceRate': '92,5%', 'schoolDaysCount': 8, 'presentCount': 20},
          },
        ],
      });

      expect(report.classes[0].attendanceRate, 100.0);
      expect(report.classes[1].attendanceRate, isNull);
      expect(report.classes[1].resolvedAttendanceRate, isNull);
      expect(report.classes[2].attendanceRate, 0.0);
      expect(report.classes[2].resolvedAttendanceRate, 0.0);
      expect(report.classes[3].attendanceRate, 92.5);
      expect(report.classes[3].attendanceRateLabel, '92.5%');
    });

    testWidgets(
      'AT-16 & AT-17: [100%, null] hiển thị trung bình 100% trên 1/2 lớp có dữ liệu (không bị kéo xuống 50%)',
      (tester) async {
        final partialReport = PrincipalReportMapper.classQualityFromJson({
          'period': {'startDate': '2026-12-01', 'endDate': '2026-12-10'},
          'classes': [
            {
              'classroomId': 'c1',
              'className': 'Lớp Mầm 1',
              'totalEnrolled': 20,
              'attendance': {'attendanceRate': '100%', 'schoolDaysCount': 8, 'presentCount': 20},
            },
            {
              'classroomId': 'c2',
              'className': 'Lớp Mầm 2',
              'totalEnrolled': 18,
              'attendance': {'schoolDaysCount': 0},
            },
          ],
        });

        await tester.pumpWidget(_localizedHost(ReportsClassQualitySection(report: partialReport)));
        await tester.pumpAndSettle();

        expect(find.text('50%'), findsNothing);
        expect(find.text('100%'), findsWidgets);
        expect(find.textContaining('1/2 lớp có dữ liệu'), findsWidgets);
        expect(find.text('Chưa đủ dữ liệu'), findsOneWidget);
      },
    );

    testWidgets('AT-17: Khi toàn bộ lớp chưa có dữ liệu điểm danh, hiển thị Chưa đủ dữ liệu thay vì 0%', (
      tester,
    ) async {
      final unknownOnlyReport = PrincipalReportMapper.classQualityFromJson({
        'period': {'startDate': '2026-12-01', 'endDate': '2026-12-10'},
        'classes': [
          {
            'classroomId': 'c1',
            'className': 'Lớp Mầm 1',
            'totalEnrolled': 20,
            'attendance': {'schoolDaysCount': 0},
          },
        ],
      });

      await tester.pumpWidget(_localizedHost(ReportsClassQualitySection(report: unknownOnlyReport)));
      await tester.pumpAndSettle();

      expect(find.text('0%'), findsNothing);
      expect(find.text('Chưa đủ dữ liệu'), findsWidgets);
      expect(find.byKey(const ValueKey('lucian-period-empty-trend')), findsOneWidget);
    });
  });

  group('KX-07 (AT-18..AT-20): Hình học biểu đồ trung thực — không bịa điểm, 0 tại gốc 0 và số âm xuyên trục 0', () {
    testWidgets('AT-18: Báo cáo tài chính có < 2 lớp không bịa dãy điểm [0.35, 0.5] giả tạo', (tester) async {
      const reportNoClasses = AccountingSummaryReport(
        month: '2026-12',
        period: '2026-12',
        invoiceCount: 0,
        billed: 0,
        paidToDate: 0,
        remaining: 0,
        overdue: 0,
        payrollCount: 0,
        payrollTotalNet: 0,
        tuitionIncome: 0,
        payrollOutflow: 0,
        operatingOutflow: 0,
        purchaseOutflow: 0,
        refundOutflow: 0,
        recordedNet: 0,
      );

      await tester.pumpWidget(_localizedHost(const ReportsAccountingFinanceSection(accounting: reportNoClasses)));
      await tester.pumpAndSettle();

      // Tab Thực thu khi không có hóa đơn nào hiển thị trạng thái trống trung thực, không vẽ đường cong giả.
      expect(find.byKey(const ValueKey('lucian-period-empty-trend')), findsOneWidget);

      // Khi có đúng 1 lớp có hóa đơn, hiển thị đúng 1 điểm thực trên gốc 0 thay vì bịa điểm thứ 2.
      const reportOneClass = AccountingSummaryReport(
        month: '2026-12',
        period: '2026-12',
        invoiceCount: 10,
        billed: 20000000,
        paidToDate: 15000000,
        remaining: 5000000,
        overdue: 0,
        payrollCount: 0,
        payrollTotalNet: 0,
        tuitionIncome: 15000000,
        payrollOutflow: 0,
        operatingOutflow: 0,
        purchaseOutflow: 0,
        refundOutflow: 0,
        recordedNet: 15000000,
        byClass: [
          ClassFinanceBreakdown(
            className: 'Lớp Mầm 1',
            invoices: 10,
            billed: 20000000,
            paidToDate: 15000000,
            remaining: 5000000,
          ),
        ],
      );

      await tester.pumpWidget(_localizedHost(const ReportsAccountingFinanceSection(accounting: reportOneClass)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lucian-period-single-point')), findsOneWidget);
    });

    testWidgets('AT-19 & AT-20: Giá trị 0 nằm đúng tại baseline (0 diện tích dương) và giá trị âm xuyên qua trục 0', (
      tester,
    ) async {
      const deficitReport = AccountingSummaryReport(
        month: '2026-12',
        period: '2026-12',
        invoiceCount: 10,
        billed: 20000000,
        paidToDate: 10000000,
        remaining: 10000000,
        overdue: 0,
        payrollCount: 4,
        payrollTotalNet: 25000000,
        tuitionIncome: 10000000,
        payrollOutflow: 25000000,
        operatingOutflow: 5000000,
        purchaseOutflow: 0,
        refundOutflow: 0,
        recordedNet: -20000000,
      );

      await tester.pumpWidget(
        _localizedHost(
          const Column(
            children: [
              ReportsAccountingFinanceSection(accounting: deficitReport),
              SizedBox(height: 16),
              LucianMorphBarChart(
                key: ValueKey('target-morph-chart'),
                title: 'Đối chiếu biến động',
                summaryValueText: '-20 tr',
                bars: [
                  LucianBarDatum(shortLabel: 'Thu', fullLabel: 'Thu học phí', value: 100, formattedValue: '+100'),
                  LucianBarDatum(shortLabel: 'Mua', fullLabel: 'Mua sắm', value: 0, formattedValue: '0'),
                  LucianBarDatum(shortLabel: 'Ròng', fullLabel: 'Dòng tiền ròng', value: -50, formattedValue: '-50'),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chuyển sang tab Dòng tiền ròng (Net) trên LucianPeriodControl -> điểm cuối âm phải nằm DƯỚI trục zeroY.
      await tester.tap(find.text('Ròng').first);
      await tester.pumpAndSettle();

      final customPaintFinder = find.descendant(
        of: find.byKey(const ValueKey('lucian-period-trend-plot')),
        matching: find.byType(CustomPaint),
      );
      final customPaint = tester.widget<CustomPaint>(customPaintFinder);
      final painter = customPaint.painter! as LucianTrendLinePainter;
      final geo = painter.geometryForSize(const Size(320, 112));
      expect(geo.hasNegative, isTrue);
      expect(geo.offsets.first.dy, lessThan(geo.zeroY)); // Thu dương nằm trên trục 0
      expect(geo.offsets.last.dy, greaterThan(geo.zeroY)); // Net âm nằm dưới trục 0

      // Trên LucianMorphBarChart: cột giữa có value = 0 chỉ vẽ vạch zero (không có khối cột dương),
      // cột đầu nằm trên trục 0 và cột âm nằm dưới trục 0.
      final targetChart = find.byKey(const ValueKey('target-morph-chart'));
      expect(
        find.descendant(of: targetChart, matching: find.byKey(const ValueKey('lucian-bar-zero-1'))),
        findsOneWidget,
      );
      expect(find.descendant(of: targetChart, matching: find.byKey(const ValueKey('lucian-bar-fill-1'))), findsNothing);

      final zeroRect = tester.getRect(
        find.descendant(of: targetChart, matching: find.byKey(const ValueKey('lucian-morph-zero-baseline'))),
      );
      final posBarRect = tester.getRect(
        find.descendant(of: targetChart, matching: find.byKey(const ValueKey('lucian-bar-fill-0'))),
      );
      final negBarRect = tester.getRect(
        find.descendant(of: targetChart, matching: find.byKey(const ValueKey('lucian-bar-fill-2'))),
      );
      expect(posBarRect.bottom, closeTo(zeroRect.bottom, 2.0));
      expect(posBarRect.top, lessThan(zeroRect.top));
      expect(negBarRect.top, closeTo(zeroRect.top, 2.0));
      expect(negBarRect.bottom, greaterThan(zeroRect.bottom));
    });
  });
}
