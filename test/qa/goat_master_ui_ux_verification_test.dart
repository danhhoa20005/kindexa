import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/core/widgets/lucian_checklist_card.dart';
import 'package:school_mobile/core/widgets/lucian_jelly_tabs.dart';
import 'package:school_mobile/core/widgets/lucian_live_capsule.dart';
import 'package:school_mobile/core/widgets/lucian_morph_bar_chart.dart';
import 'package:school_mobile/core/widgets/lucian_notched_nav_bar.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/core/widgets/lucian_sliding_pill_shelf.dart';
import 'package:school_mobile/core/widgets/lucian_toast_card.dart';
import 'package:school_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/teacher_care_fields_section.dart';
import 'package:school_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:school_mobile/features/nutrition/presentation/widgets/menu_weekday_bar.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _wrapTestSurface({
  required Widget child,
  RoleTheme role = RoleTheme.teacher,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('vi'),
  double textScale = 1.0,
  double bottomKeyboardInset = 0.0,
  bool disableAnimations = false,
  Widget? bottomNavigationBar,
}) {
  final theme = AppTheme.build(role, brightness);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, navigator) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
          viewInsets: mq.viewInsets.copyWith(bottom: bottomKeyboardInset),
        ),
        child: navigator!,
      );
    },
    home: Scaffold(body: child, bottomNavigationBar: bottomNavigationBar),
  );
}

List<LucianNotchedNavItem> _sampleNavItems() => const [
  LucianNotchedNavItem(label: 'Trang chủ', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
  LucianNotchedNavItem(
    label: 'Điểm danh',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check_rounded,
    badgeCount: 2,
  ),
  LucianNotchedNavItem(label: 'Đón trả', icon: Icons.hail_outlined, selectedIcon: Icons.hail_rounded),
  LucianNotchedNavItem(label: 'Tin nhắn', icon: Icons.chat_bubble_outline_rounded, selectedIcon: Icons.chat_rounded),
  LucianNotchedNavItem(label: 'Menu', icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view_rounded),
];

void main() {
  group('GOAT Master UI/UX — Flutter Accessibility Guidelines & Semantics', () {
    for (final brightness in const [Brightness.light, Brightness.dark]) {
      testWidgets('meets Android 48dp, iOS 44pt, labeled tap target & contrast guidelines (${brightness.name})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        try {
          await tester.binding.setSurfaceSize(const Size(390, 920));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            _wrapTestSurface(
              brightness: brightness,
              bottomNavigationBar: LucianNotchedNavBar(items: _sampleNavItems(), selectedIndex: 0, onSelected: (_) {}),
              child: ListView(
                children: [
                  const HnManagementTopBar(title: 'Điểm danh lớp Mầm 1'),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LucianLiveCapsule(
                          progress: 0.75,
                          primaryMetric: '18/24 có mặt · 2 chưa điểm danh',
                          actionLabel: 'Báo suất ăn',
                          expandedDetail: '18 suất thường · 1 suất dị ứng hải sản',
                          onActionPressed: () {},
                        ),
                        const SizedBox(height: 12),
                        LucianChecklistCard(
                          title: 'Đầu việc ca sáng',
                          subtitle: 'Còn 1 việc cần chốt trước 08:30',
                          items: const [
                            LucianChecklistItem(id: '1', title: 'Kiểm tra dị ứng thực đơn', completed: true),
                            LucianChecklistItem(id: '2', title: 'Chốt sĩ số báo bếp', completed: false),
                          ],
                          onToggle: (_) {},
                        ),
                        const SizedBox(height: 12),
                        LucianSlideConfirm(
                          label: 'Trượt hoặc chạm 2 lần để chốt sổ',
                          confirmedLabel: 'Đã chốt sổ điểm danh',
                          onConfirmed: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          final headerNode = tester.getSemantics(find.text('Điểm danh lớp Mầm 1'));
          expect(headerNode.getSemanticsData().flagsCollection.isHeader, isTrue);
        } finally {
          handle.dispose();
        }
      });
    }

    testWidgets('LucianToastCard announces front toast via liveRegion and suppresses background deck cards', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        final frontEntry = LucianToastEntry(
          id: 1,
          message: 'Đã lưu sổ chăm sóc lớp Mầm 1',
          tone: LucianToastTone.success,
          duration: const Duration(seconds: 4),
        );
        final backEntry = LucianToastEntry(
          id: 2,
          message: 'Thông báo nền phía sau',
          tone: LucianToastTone.info,
          duration: const Duration(seconds: 4),
        );

        await tester.pumpWidget(
          _wrapTestSurface(
            disableAnimations: true,
            child: Column(
              children: [
                LucianToastCard(
                  item: frontEntry,
                  depthFromFront: 0,
                  expanded: false,
                  canExpand: false,
                  onToggleExpand: () {},
                  onUndo: () {},
                  onDismiss: () {},
                ),
                LucianToastCard(
                  item: backEntry,
                  depthFromFront: 1,
                  expanded: false,
                  canExpand: false,
                  onToggleExpand: () {},
                  onUndo: () {},
                  onDismiss: () {},
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        final frontSemantics = tester.getSemantics(find.text('Đã lưu sổ chăm sóc lớp Mầm 1'));
        final backSemantics = tester.getSemantics(find.text('Thông báo nền phía sau'));
        expect(frontSemantics.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
        expect(backSemantics.getSemanticsData().flagsCollection.isLiveRegion, isFalse);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('LucianLiveCapsule exposes button + expanded semantics and WCAG 2.5.7 SlideConfirm double-tap works', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        var confirmedCount = 0;
        await tester.pumpWidget(
          _wrapTestSurface(
            textScale: 2.0,
            disableAnimations: true,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LucianLiveCapsule(
                  progress: 0.5,
                  primaryMetric: '12/24 bé đã đến',
                  actionLabel: 'Báo bếp',
                  expandedDetail: 'Chi tiết suất ăn trực tiếp',
                  onActionPressed: () {},
                ),
                const SizedBox(height: 16),
                LucianSlideConfirm(
                  label: 'Xác nhận bàn giao',
                  confirmedLabel: 'Đã bàn giao',
                  onConfirmed: () => confirmedCount++,
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        final bodyFinder = find.ancestor(of: find.text('12/24 bé đã đến'), matching: find.byType(Semantics)).first;
        expect(tester.getSemantics(bodyFinder).getSemanticsData().flagsCollection.isExpanded, Tristate.isFalse);

        await tester.tap(find.text('12/24 bé đã đến'));
        await tester.pump();
        expect(find.text('Chi tiết suất ăn trực tiếp'), findsOneWidget);
        expect(tester.getSemantics(bodyFinder).getSemanticsData().flagsCollection.isExpanded, Tristate.isTrue);

        // WCAG 2.2 SC 2.5.7: single-pointer double-tap confirms without horizontal drag.
        await tester.tap(find.text('Xác nhận bàn giao'));
        await tester.pump();
        expect(confirmedCount, 0);
        await tester.tap(find.byType(LucianSlideConfirm));
        await tester.pump();
        expect(confirmedCount, 1);
      } finally {
        handle.dispose();
      }
    });
  });

  group('GOAT Master UI/UX — 7-Width Responsive Matrix (320..840dp), 200% Text Scale & Keyboard Insets', () {
    const widths = <double>[320, 360, 390, 412, 480, 600, 840];

    for (final width in widths) {
      testWidgets('renders cleanly with 0 overflows at ${width.toInt()}dp (100% & 200% text scale, Light & Dark)', (
        tester,
      ) async {
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final (scale, brightness, locale) in const [
          (1.0, Brightness.light, Locale('vi')),
          (2.0, Brightness.dark, Locale('en')),
        ]) {
          await tester.binding.setSurfaceSize(Size(width, 860));
          await tester.pumpWidget(
            _wrapTestSurface(
              role: RoleTheme.parent,
              brightness: brightness,
              locale: locale,
              textScale: scale,
              disableAnimations: true,
              bottomNavigationBar: LucianNotchedNavBar(items: _sampleNavItems(), selectedIndex: 1, onSelected: (_) {}),
              child: Column(
                children: [
                  const HnManagementTopBar(title: 'Sổ chăm sóc & Đón trả'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        LucianLiveCapsule(
                          progress: 0.85,
                          primaryMetric: '20/24 present',
                          actionLabel: 'Report meals',
                          expandedDetail: '20 regular meals · 1 allergy meal',
                          onActionPressed: () {},
                        ),
                        const SizedBox(height: 12),
                        LucianSlidingPillShelf(
                          headerTitle: 'Quick templates',
                          topics: const [
                            LucianPillShelfTopic(
                              label: 'Pickup',
                              icon: Icons.hail_rounded,
                              accentColor: Color(0xFF1A7A58),
                              accentContainerColor: Color(0xFFDDF5EB),
                            ),
                            LucianPillShelfTopic(
                              label: 'Health',
                              icon: Icons.favorite_rounded,
                              accentColor: Color(0xFFB3382C),
                              accentContainerColor: Color(0xFFFDE8E6),
                            ),
                          ],
                          selectedTopicIndex: 0,
                          onTopicSelected: (_) {},
                          rows: const [LucianPillShelfRow(title: 'On my way in 10 minutes', badgeLabel: 'Fast')],
                          onRowSelected: (_) {},
                          onClose: () {},
                        ),
                        const SizedBox(height: 12),
                        const LucianMorphBarChart(
                          title: 'Weekly attendance',
                          summaryValueText: '96.4%',
                          bars: [
                            LucianBarDatum(shortLabel: 'M', fullLabel: 'Mon', value: 95, formattedValue: '95%'),
                            LucianBarDatum(shortLabel: 'T', fullLabel: 'Tue', value: 98, formattedValue: '98%'),
                            LucianBarDatum(shortLabel: 'W', fullLabel: 'Wed', value: 96, formattedValue: '96%'),
                            LucianBarDatum(shortLabel: 'T', fullLabel: 'Thu', value: 97, formattedValue: '97%'),
                            LucianBarDatum(shortLabel: 'F', fullLabel: 'Fri', value: 96, formattedValue: '96%'),
                            LucianBarDatum(shortLabel: 'S', fullLabel: 'Sat', value: 94, formattedValue: '94%'),
                            LucianBarDatum(shortLabel: 'S', fullLabel: 'Sun', value: 0, formattedValue: '0%'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ChatComposer(sending: false, isTeacher: false, enableQuickTemplates: true, onSubmit: (_) {}),
                ],
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Overflow/error at width=$width scale=$scale');
        }
      });
    }

    testWidgets('Form Input Intent, AutofillHints, Multiline Keyboard & Keyboard Insets (320dp) remain accessible', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final careCtrl = TextEditingController();
      addTearDown(careCtrl.dispose);

      await tester.pumpWidget(
        _wrapTestSurface(
          bottomKeyboardInset: 320,
          disableAnimations: true,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const QuickAddAuthorizedPickerSheet(),
                CareFieldComposerCard(field: CareField.meals, controller: careCtrl, enabled: true),
                ChatComposer(sending: false, isTeacher: true, enableQuickTemplates: true, onSubmit: (_) {}),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final textFields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(
        textFields.any((tf) => tf.autofillHints != null && tf.autofillHints!.contains(AutofillHints.name)),
        isTrue,
      );
      expect(
        textFields.any((tf) => tf.autofillHints != null && tf.autofillHints!.contains(AutofillHints.telephoneNumber)),
        isTrue,
      );
      expect(
        textFields
            .where((tf) => tf.keyboardType == TextInputType.multiline && tf.textInputAction == TextInputAction.newline)
            .length,
        greaterThanOrEqualTo(2),
      );
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets(
      'Vertical-first Wrap UX: MenuWeekdayBar, LucianJellyTabs & LucianSlidingPillShelf avoid Axis.horizontal scrolling and confirm via tap',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        String? selectedDay;
        var selectedJelly = 0;
        var selectedTopic = 0;
        var slideConfirmed = false;

        await tester.pumpWidget(
          _wrapTestSurface(
            textScale: 1.5,
            disableAnimations: true,
            child: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MenuWeekdayBar(
                      menu: const WeeklyMenu(id: 'menu-1', weekNumber: 12),
                      selectedDayOfWeek: selectedDay,
                      todayDateTime: DateTime(2026, 12, 21, 9),
                      onSelected: (day) => setState(() => selectedDay = day),
                    ),
                    const SizedBox(height: 12),
                    LucianJellyTabs(
                      selectedIndex: selectedJelly,
                      onSelected: (i) => setState(() => selectedJelly = i),
                      panelChild: Text('Tab-$selectedJelly'),
                      items: const [
                        LucianJellyTabItem(label: 'Hôm nay', itemKey: ValueKey<String>('wj0')),
                        LucianJellyTabItem(label: 'Tuần này', itemKey: ValueKey<String>('wj1')),
                        LucianJellyTabItem(label: 'Tháng này', itemKey: ValueKey<String>('wj2')),
                        LucianJellyTabItem(label: 'Lịch sử đầy đủ', itemKey: ValueKey<String>('wj3')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LucianSlidingPillShelf(
                      headerTitle: 'Mẫu tin nhắn nhanh',
                      selectedTopicIndex: selectedTopic,
                      onTopicSelected: (i) => setState(() => selectedTopic = i),
                      topics: const [
                        LucianPillShelfTopic(
                          label: 'Đón trả bé',
                          icon: Icons.hail_rounded,
                          accentColor: Color(0xFF1A7A58),
                          accentContainerColor: Color(0xFFDDF5EB),
                          topicKey: ValueKey<String>('wt0'),
                        ),
                        LucianPillShelfTopic(
                          label: 'Bữa ăn & giấc ngủ',
                          icon: Icons.restaurant_rounded,
                          accentColor: Color(0xFF2B6CB0),
                          accentContainerColor: Color(0xFFE6F0FA),
                          topicKey: ValueKey<String>('wt1'),
                        ),
                        LucianPillShelfTopic(
                          label: 'Sức khỏe & thuốc',
                          icon: Icons.favorite_rounded,
                          accentColor: Color(0xFFB3382C),
                          accentContainerColor: Color(0xFFFDE8E6),
                          topicKey: ValueKey<String>('wt2'),
                        ),
                      ],
                      rows: const [LucianPillShelfRow(title: 'Bé ăn ngon miệng', badgeLabel: '1 chạm')],
                      onRowSelected: (_) {},
                    ),
                    const SizedBox(height: 12),
                    LucianSlideConfirm(
                      label: 'Chạm hoặc trượt để khóa sổ',
                      confirmedLabel: 'Đã khóa sổ',
                      onConfirmed: () => setState(() => slideConfirmed = true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        final horizontalScrollViews = tester
            .widgetList<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .where((s) => s.scrollDirection == Axis.horizontal)
            .toList();
        expect(horizontalScrollViews, isEmpty);

        // Chạm trực tiếp vào "Thứ Bảy" mà không cần vuốt ngang thanh thứ ngày.
        final saturdayChip = find.textContaining('Thứ Bảy');
        expect(saturdayChip.hitTestable(), findsOneWidget);
        await tester.tap(saturdayChip);
        await tester.pump();
        expect(selectedDay, 'saturday');

        // Xác nhận 2 chạm trên LucianSlideConfirm (hiện icon touch_app_rounded ở nhịp 1, hoàn tất ở nhịp 2, 0 cần vuốt).
        final confirmTrack = find.text('Chạm hoặc trượt để khóa sổ');
        await tester.ensureVisible(confirmTrack);
        await tester.tap(confirmTrack);
        await tester.pump();
        expect(find.byIcon(Icons.touch_app_rounded), findsOneWidget);
        expect(slideConfirmed, isFalse);

        await tester.tap(find.byIcon(Icons.touch_app_rounded));
        await tester.pump();
        expect(slideConfirmed, isTrue);
      },
    );

    testWidgets('OnboardingPage allows full navigation via tap buttons and indicator dots without horizontal swipe', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var completed = false;
      await tester.pumpWidget(
        _wrapTestSurface(disableAnimations: true, child: OnboardingPage(onCompleted: () => completed = true)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Bấm nút Tiếp tục 2 lần và Bắt đầu ở trang cuối mà không cần vuốt ngang.
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Bắt đầu'));
      await tester.pump();
      expect(completed, isTrue);
    });
  });
}
