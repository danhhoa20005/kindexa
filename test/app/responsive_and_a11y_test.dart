import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_offline_banner.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/core/widgets/hn_quick_tile_grid.dart';
import 'package:school_mobile/core/widgets/hn_status_cards.dart';
import 'package:school_mobile/core/widgets/lucian_inline_alert.dart';
import 'package:school_mobile/core/widgets/lucian_segmented_meter.dart';
import 'package:school_mobile/core/widgets/status_presentation.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/attendance_tally_grid.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_cards.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_catalog.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _FakeNetworkInfo implements NetworkInfo {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  void emit(bool online) => _controller.add(online);

  Future<void> dispose() => _controller.close();

  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;
}

Widget _app(
  Widget child, {
  RoleTheme role = RoleTheme.parent,
  ThemeMode mode = ThemeMode.light,
  double scale = 1.0,
  bool reducedMotion = false,
}) {
  return MaterialApp(
    theme: AppTheme.build(role, Brightness.light),
    darkTheme: AppTheme.build(role, Brightness.dark),
    themeMode: mode,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, w) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reducedMotion),
      child: w!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('Menu quản lý giữ hàng ngang dễ đọc và chuyển cột theo khoảng trống thực', (tester) async {
    var taps = 0;
    for (final (width, scale, split) in [
      (358.0, 1.0, false),
      (760.0, 1.0, true),
      (592.0, 1.0, true),
      (760.0, 2.0, false),
      (288.0, 2.0, false),
    ]) {
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: width,
              child: FacebookShortcutCardGrid(
                items: [
                  for (final name in ['Điểm danh lớp', 'Đơn xin nghỉ học sinh'])
                    FacebookMenuShortcut(
                      title: name,
                      group: 'Lớp',
                      icon: Icons.book,
                      accentColor: Colors.blue,
                      onTap: () => taps++,
                    ),
                ],
              ),
            ),
          ),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final first = find.text('Điểm danh lớp');
      final other = find.text('Đơn xin nghỉ học sinh');
      final row = find.ancestor(of: first, matching: find.byType(InkWell)).first;
      final secondRow = find.ancestor(of: other, matching: find.byType(InkWell)).first;
      expect(tester.getTopLeft(row).dy == tester.getTopLeft(secondRow).dy, split);
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      await tester.tap(first);
      await tester.pumpAndSettle();
    }
    expect(taps, 5);
  });

  testWidgets('Phê duyệt ở 320dp và chữ 200% không chồng số chờ lên biểu tượng', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            width: 288,
            child: HnQuickTileGrid(
              items: [
                HnQuickTileItem(label: 'Phê duyệt', icon: Icons.fact_check_rounded, badge: '125', onTap: () => taps++),
                HnQuickTileItem(label: 'Báo cáo', icon: Icons.bar_chart_rounded, onTap: () {}),
              ],
            ),
          ),
        ),
        scale: 2,
      ),
    );
    final icon = tester.getRect(find.byIcon(Icons.fact_check_rounded));
    expect(icon.overlaps(tester.getRect(find.text('125'))), isFalse);
    expect(find.bySemanticsLabel('Phê duyệt, 125'), findsOneWidget);
    await tester.tap(find.text('125'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    tester.semantics.performAction(find.semantics.byLabel('Phê duyệt, 125'), SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(taps, 2);
  });

  testWidgets('Thẻ tổng quan cho phép nhãn dài xuống dòng mà không ép tiêu đề ở chữ 200%', (tester) async {
    await tester.pumpWidget(
      _app(
        const SingleChildScrollView(
          child: SizedBox(
            width: 288,
            child: HnStatusHeroCard(
              eyebrow: 'Trực cổng',
              headline: 'Ca buổi sáng',
              badge: AppStatusChip(label: 'Nhân viên hỗ trợ', tone: StatusTone.info, dense: true),
            ),
          ),
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('TRỰC CỔNG')).width, greaterThan(100));
    expect(
      tester.getTopLeft(find.byType(AppStatusChip)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('TRỰC CỔNG')).dy),
    );
  });

  testWidgets('Chú thích biểu đồ đủ cao để chọn và bỏ chọn từng nhóm', (tester) async {
    await tester.pumpWidget(
      _app(
        const SingleChildScrollView(
          child: LucianSegmentedMeter(
            title: 'Sĩ số',
            summaryText: '12 bé',
            segments: [
              LucianMeterSegment(label: 'Có mặt', value: 11, valueText: '11', color: Colors.green),
              LucianMeterSegment(label: 'Đi muộn', value: 1, valueText: '1', color: Colors.orange),
            ],
          ),
        ),
      ),
    );
    final target = find.ancestor(of: find.text('Đi muộn (1)'), matching: find.byType(InkWell));
    expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.textContaining('8%'), findsOneWidget);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.text('12 bé'), findsOneWidget);
  });

  testWidgets('Mục xem thêm trong Menu không tràn khi phóng chữ 200% ở 320dp', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            width: 288,
            child: FacebookMoreButton(expanded: false, hiddenCount: 12, onTap: () => tapped = true),
          ),
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(FacebookMoreButton));
    expect(tapped, isTrue);
  });

  testWidgets('Nút mở cảnh báo y tế có vùng chạm 48dp và mở được chi tiết', (tester) async {
    await tester.pumpWidget(
      _app(
        const LucianInlineAlert(
          title: 'Cảnh báo',
          message: 'Dị ứng',
          detailsLabel: 'Xem danh sách',
          details: 'Chi tiết',
          tone: LucianAlertTone.danger,
        ),
        reducedMotion: true,
      ),
    );
    final control = find.ancestor(of: find.text('Xem danh sách'), matching: find.byType(InkWell));
    expect(tester.getSize(control).height, greaterThanOrEqualTo(48));
    await tester.tap(control);
    await tester.pumpAndSettle();
    expect(find.text('Thu gọn'), findsOneWidget);
  });

  testWidgets('AppOfflineBanner hiện khi mất kết nối và ẩn khi có mạng', (tester) async {
    final net = _FakeNetworkInfo();
    addTearDown(net.dispose);

    await tester.pumpWidget(_app(AppOfflineBanner(networkInfo: net)));
    expect(find.textContaining('Mất kết nối mạng'), findsNothing);

    net.emit(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mất kết nối mạng'), findsOneWidget);

    net.emit(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mất kết nối mạng'), findsNothing);
  });

  testWidgets('AppSkeleton tôn trọng Reduced Motion và không gây lỗi trong Dark Mode', (tester) async {
    await tester.pumpWidget(
      _app(const SingleChildScrollView(child: AppSkeleton()), mode: ThemeMode.dark, reducedMotion: true),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppStatusChip + AppErrorState chịu được màn 320dp, font 200%, Dark Mode (Teacher)', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            children: [
              Builder(builder: (ctx) => StatusPresentation.attendance(ctx, 'absent_permission').chip()),
              Builder(builder: (ctx) => StatusPresentation.request(ctx, 'unknown_enum_v2').chip()),
              AppErrorState(
                failure: const ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN'),
                onRetry: () {},
              ),
              AppErrorState(failure: const TimeoutFailure(isMutation: true), onRetry: () {}),
            ],
          ),
        ),
        role: RoleTheme.teacher,
        mode: ThemeMode.dark,
        scale: 2.0,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vắng'), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);
    // 403 module disabled không hiển thị nút thử lại vô nghĩa; timeout mutation có nút thử lại.
    expect(find.text('Thử lại'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'StatusPresentation.attendance ánh xạ unmarked -> Chưa điểm danh và AttendanceTallyGrid gộp 2 ô mầm non',
    (tester) async {
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: Column(
              children: [
                Builder(builder: (ctx) => StatusPresentation.attendance(ctx, 'unmarked').chip()),
                const AttendanceTallyGrid(tally: AttendanceTally(present: 3, late: 1, absent: 1, absentPermission: 1)),
              ],
            ),
          ),
          role: RoleTheme.teacher,
          mode: ThemeMode.light,
          scale: 1.0,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa điểm danh'), findsOneWidget);
      expect(find.text('Không xác định'), findsNothing);
      expect(find.text('Có mặt'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Vắng'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Đi muộn'), findsNothing);
      expect(find.text('Nghỉ có phép'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AppButton(expand: false) co gọn theo nội dung để xếp ngang trên cùng 1 hàng Wrap', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(label: 'Lịch', variant: AppButtonVariant.outlined, expand: false, onPressed: () {}),
              AppButton(label: 'Sửa', variant: AppButtonVariant.outlined, expand: false, onPressed: () {}),
            ],
          ),
        ),
        role: RoleTheme.teacher,
        mode: ThemeMode.light,
        scale: 1.0,
      ),
    );
    await tester.pumpAndSettle();
    final firstRect = tester.getRect(find.widgetWithText(AppButton, 'Lịch'));
    final secondRect = tester.getRect(find.widgetWithText(AppButton, 'Sửa'));
    expect(firstRect.width, lessThan(220));
    expect(secondRect.width, lessThan(220));
    expect((firstRect.top - secondRect.top).abs(), lessThan(1.0));
    expect(tester.takeException(), isNull);
  });
}
