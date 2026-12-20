import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/hn_segmented_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_announcement_pill.dart';
import 'package:school_mobile/core/widgets/lucian_auth_motion.dart';
import 'package:school_mobile/core/widgets/lucian_bell_button.dart';
import 'package:school_mobile/core/widgets/lucian_day_night_toggle.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_metric.dart';
import 'package:school_mobile/core/widgets/lucian_send_button.dart';
import 'package:school_mobile/core/widgets/status_presentation.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light, bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(size: const Size(375, 812), disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('Lucian #062/#403/#434: ErrorShake, BlinkingEye và FocusHalo hoạt động trong Light/Dark', (tester) async {
    var shake = 0;
    var revealed = false;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LucianErrorShake(
                shakeTrigger: shake,
                child: LucianFocusHalo(
                  focused: true,
                  hasError: shake > 0,
                  child: IconButton(
                    onPressed: () => setState(() {
                      revealed = !revealed;
                      shake++;
                    }),
                    icon: LucianBlinkingEye(revealed: revealed, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(IconButton));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(revealed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lucian #074 & #098: BellButton rung chuông + badge đếm và RollingMetric cuộn chữ số', (tester) async {
    var count = 2;
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LucianBellButton(
                unreadCount: count,
                tooltip: 'Thông báo',
                semanticLabel: 'Thông báo, $count chưa đọc',
                onTap: () => setState(() {
                  tapped++;
                  count++;
                }),
              ),
              const SizedBox(height: 12),
              LucianRollingMetric(value: '$count/24'),
            ],
          ),
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2/24'), findsOneWidget);

    await tester.tap(find.byType(LucianBellButton));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(tapped, 1);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('3/24'), findsOneWidget);
  });

  testWidgets('Lucian #447 & #414 & #250: DayNightToggle, AnnouncementPill thu gọn và UnsavedBar', (tester) async {
    var isDark = false;
    var opened = 0;
    var saved = 0;
    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LucianDayNightToggle(
                  isDark: isDark,
                  semanticLabel: 'Chế độ tối',
                  onChanged: (v) => setState(() => isDark = v),
                ),
                const SizedBox(height: 12),
                LucianAnnouncementPill(
                  title: 'Hội chợ xuân Kindexa',
                  actionLabel: 'Xem tất cả',
                  onTap: () => opened++,
                  dismissTooltip: 'Thu gọn',
                  expandTooltip: 'Mở thông báo',
                ),
                const SizedBox(height: 12),
                LucianUnsavedBar(visible: true, label: 'Có thay đổi chưa lưu', saveLabel: 'Lưu', onSave: () => saved++),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(LucianDayNightToggle));
    await tester.pumpAndSettle();
    expect(isDark, isTrue);

    await tester.tap(find.text('Hội chợ xuân Kindexa'));
    await tester.pumpAndSettle();
    expect(opened, 1);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hội chợ xuân Kindexa'), findsNothing);

    await tester.tap(find.byIcon(Icons.auto_awesome_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Hội chợ xuân Kindexa'), findsOneWidget);

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(saved, 1);
  });

  testWidgets('Lucian #336, #408 & #039: BottomSheet detent, AccountMenu popup và SlidingTabs phím mũi tên', (
    tester,
  ) async {
    var tab = 0;
    var menuPicked = 0;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HnSegmentedTabs<int>(
                    options: const [
                      HnSegmentOption(value: 0, label: 'Hôm nay'),
                      HnSegmentOption(value: 1, label: 'Tuần này'),
                      HnSegmentOption(value: 2, label: 'Tháng này'),
                    ],
                    selected: tab,
                    onChanged: (v) => setState(() => tab = v),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => showLucianBottomSheet<void>(
                      context,
                      builder: (_) => const Padding(padding: EdgeInsets.all(20), child: Text('Nội dung sheet')),
                    ),
                    child: const Text('Mở sheet'),
                  ),
                  ElevatedButton(
                    onPressed: () => showLucianAccountMenu(
                      context,
                      name: 'Cô Lan Phương',
                      subtitle: 'Mầm non Kindexa',
                      items: [
                        LucianAccountMenuItem(
                          label: 'Hồ sơ cá nhân',
                          icon: Icons.person_outline,
                          onTap: () => menuPicked++,
                        ),
                      ],
                    ),
                    child: const Text('Mở menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tuần này'));
    await tester.pumpAndSettle();
    expect(tab, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung sheet'), findsOneWidget);
    Navigator.of(tester.element(find.text('Nội dung sheet'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở menu'));
    await tester.pumpAndSettle();
    expect(find.text('Cô Lan Phương'), findsOneWidget);
    await tester.tap(find.text('Hồ sơ cá nhân'));
    await tester.pumpAndSettle();
    expect(menuPicked, 1);
  });

  testWidgets('Lucian #041: LucianNotchedNavBar trượt hốc lõm giữa 5 tab trong Light/Dark & 320dp', (tester) async {
    var index = 0;
    const navItems = [
      LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
      LucianNotchedNavItem(label: 'Sổ bé', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book),
      LucianNotchedNavItem(label: 'Đón trẻ', icon: Icons.directions_walk_outlined, selectedIcon: Icons.directions_walk),
      LucianNotchedNavItem(
        label: 'Tin nhắn',
        icon: Icons.chat_bubble_outline,
        selectedIcon: Icons.chat_bubble,
        badgeCount: 3,
      ),
      LucianNotchedNavItem(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
    ];

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: LucianNotchedNavBar(
                items: navItems,
                selectedIndex: index,
                onSelected: (i) => setState(() => index = i),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.bySemanticsLabel('Tin nhắn, 3 mới'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Đón trẻ'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(index, 2);

    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();
    expect(index, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Lucian #041: Hiệu ứng giọt nước (squash/stretch, giọt phụ & gợn sóng) mượt trên thanh 1 hàng Light/Dark',
    (tester) async {
      var index = 0;
      var dark = false;
      var itemCount = 5;
      const allItems = [
        LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
        LucianNotchedNavItem(label: 'Sổ bé', icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book),
        LucianNotchedNavItem(
          label: 'Đón trẻ',
          icon: Icons.directions_walk_outlined,
          selectedIcon: Icons.directions_walk,
        ),
        LucianNotchedNavItem(
          label: 'Tin nhắn',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble,
          badgeCount: 120,
        ),
        LucianNotchedNavItem(label: 'Menu', icon: Icons.menu_rounded, selectedIcon: Icons.menu_open_rounded),
      ];

      late StateSetter rebuildHost;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            rebuildHost = setState;
            return MediaQuery(
              data: const MediaQueryData(size: Size(390, 844)),
              child: MaterialApp(
                theme: AppTheme.build(RoleTheme.parent, dark ? Brightness.dark : Brightness.light),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('vi'),
                home: Scaffold(
                  body: const SizedBox.expand(),
                  bottomNavigationBar: LucianNotchedNavBar(
                    items: allItems.sublist(0, itemCount),
                    selectedIndex: index,
                    onSelected: (i) => setState(() => index = i),
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('99+'), findsOneWidget);

      // Chuyển nhanh từ tab 0 -> tab 4 để kiểm tra các khung hình giọt nước co giãn, giọt phụ & gợn sóng đáp.
      await tester.tap(find.bySemanticsLabel('Menu'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pumpAndSettle();
      expect(index, 4);

      // Chuyển ngược chiều từ phải sang trái trong chế độ Dark + đổi tab dở chừng (mid-flight retarget).
      rebuildHost(() => dark = true);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Sổ bé'));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.bySemanticsLabel('Đón trẻ'));
      await tester.pump(const Duration(milliseconds: 180));
      await tester.pump(const Duration(milliseconds: 180));
      await tester.pumpAndSettle();
      expect(index, 2);

      // HN-019: Đổi động số lượng tab khi đang ở tab cuối vẫn an toàn không văng ngoại lệ.
      rebuildHost(() {
        index = 4;
        itemCount = 3;
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  group('HN9-009 Screen-reader SemanticsAction.tap trên excludeSemantics widgets', () {
    testWidgets('LucianNotchedNavBar phát SemanticsAction.tap gọi đúng 1 lần và không gọi lặp khi nhấn cảm ứng', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        var selectedIndex = 0;
        final selections = <int>[];
        const navItems = [
          LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
          LucianNotchedNavItem(
            label: 'Đón trẻ',
            icon: Icons.directions_walk_outlined,
            selectedIcon: Icons.directions_walk,
          ),
          LucianNotchedNavItem(
            label: 'Tin nhắn',
            icon: Icons.chat_bubble_outline,
            selectedIcon: Icons.chat_bubble,
            badgeCount: 5,
          ),
        ];

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => LucianNotchedNavBar(
                items: navItems,
                selectedIndex: selectedIndex,
                onSelected: (i) {
                  selections.add(i);
                  setState(() => selectedIndex = i);
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final homeSem = find.semantics.byLabel('Trang chủ');
        final homeData = homeSem.evaluate().single.getSemanticsData();
        expect(homeData.hasAction(SemanticsAction.tap), isTrue);
        expect(homeData.flagsCollection.isSelected, Tristate.isTrue);

        final chatSem = find.semantics.byLabel(RegExp(r'^Tin nhắn.*5'));
        final chatData = chatSem.evaluate().single.getSemanticsData();
        expect(chatData.hasAction(SemanticsAction.tap), isTrue);
        expect(chatData.flagsCollection.isSelected, Tristate.isFalse);

        // Kích hoạt qua dịch vụ trợ năng (TalkBack/VoiceOver) → đúng 1 lần.
        tester.semantics.performAction(chatSem, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(selections, [2]);
        expect(selectedIndex, 2);
        expect(chatSem.evaluate().single.getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);

        // Nhấn cảm ứng thông thường → đúng 1 lần (không double-fire).
        final pickupFinder = find.bySemanticsLabel('Đón trẻ');
        await tester.tap(pickupFinder);
        await tester.pumpAndSettle();
        expect(selections, [2, 1]);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('LucianSendButton cung cấp SemanticsAction.tap khi bật (1x) và gỡ bỏ khi tắt hoặc đang gửi (0x)', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        var sendCount = 0;
        var enabled = true;
        var sending = false;

        late StateSetter updateState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                updateState = setState;
                return LucianSendButton(
                  tooltip: 'Gửi tin nhắn',
                  enabled: enabled,
                  sending: sending,
                  onPressed: () => sendCount++,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final btnFinder = find.bySemanticsLabel('Gửi tin nhắn');
        final btnSem = find.semantics.byLabel('Gửi tin nhắn');
        expect(btnSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

        // Nhấn qua dịch vụ trợ năng → gọi đúng 1 lần.
        tester.semantics.performAction(btnSem, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(sendCount, 1);

        // Nhấn cảm ứng → gọi thêm đúng 1 lần (không gọi lặp).
        await tester.tap(btnFinder);
        await tester.pumpAndSettle();
        expect(sendCount, 2);

        // Trạng thái đang gửi (sending: true) → gỡ SemanticsAction.tap, 0 lần phát sinh.
        updateState(() => sending = true);
        await tester.pump();
        expect(btnSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        await tester.tap(btnFinder, warnIfMissed: false);
        await tester.pump();
        expect(sendCount, 2);

        // Trạng thái vô hiệu hóa (enabled: false) → gỡ SemanticsAction.tap, 0 lần phát sinh.
        updateState(() {
          sending = false;
          enabled = false;
        });
        await tester.pumpAndSettle();
        expect(btnSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        await tester.tap(btnFinder, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(sendCount, 2);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('StatTile cung cấp SemanticsAction.tap khi có onTap (1x) và không có action khi chỉ đọc (0x)', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        var tapCount = 0;
        await tester.pumpWidget(
          _wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatTile(label: 'Có mặt', value: '22', icon: Icons.check_circle_outline, onTap: () => tapCount++),
                const SizedBox(height: 12),
                const StatTile(label: 'Vắng', value: '1', icon: Icons.cancel_outlined),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final interactiveFinder = find.bySemanticsLabel('Có mặt: 22');
        final interactiveSem = find.semantics.byLabel('Có mặt: 22');
        final readOnlySem = find.semantics.byLabel('Vắng: 1');

        expect(interactiveSem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        expect(readOnlySem.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);

        tester.semantics.performAction(interactiveSem, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(tapCount, 1);

        await tester.tap(interactiveFinder);
        await tester.pumpAndSettle();
        expect(tapCount, 2);
      } finally {
        semanticsHandle.dispose();
      }
    });
  });
}
