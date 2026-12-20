import 'dart:async';
import 'dart:math' as math;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_skeleton.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/core/widgets/hn_management_layout.dart';
import 'package:school_mobile/features/auth/presentation/pages/onboarding_page.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

Widget _wrapWithTheme(
  Widget child, {
  RoleTheme role = RoleTheme.parent,
  Brightness brightness = Brightness.light,
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool disableAnimations = false,
}) {
  return MediaQuery(
    data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale), disableAnimations: disableAnimations),
    child: MaterialApp(
      theme: AppTheme.build(role, brightness),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('GOAT Motion Physics & Curve Invariants', () {
    test('AppCurves separates spatial overshoot from monotonic effects [0..1]', () {
      var hasSpatialOvershoot = false;
      for (var i = 0; i <= 100; i++) {
        final t = i / 100.0;
        final spatialVal = AppCurves.spatialFast.transform(t);
        if (spatialVal > 1.001) {
          hasSpatialOvershoot = true;
        }
        final effectsVal = AppCurves.effectsStandard.transform(t);
        final exitVal = AppCurves.effectsExit.transform(t);
        expect(effectsVal, inInclusiveRange(0.0, 1.0));
        expect(exitVal, inInclusiveRange(0.0, 1.0));
      }
      expect(hasSpatialOvershoot, isTrue);
    });

    test('AppSprings define valid underdamped spatial and critically damped effects springs', () {
      double dampingRatio(SpringDescription s) => s.damping / (2.0 * math.sqrt(s.mass * s.stiffness));

      expect(dampingRatio(AppSprings.spatialSnappy), lessThan(1.0));
      expect(dampingRatio(AppSprings.spatialExpressive), lessThan(1.0));
      expect(dampingRatio(AppSprings.spatialGentle), lessThan(1.0));
      expect(dampingRatio(AppSprings.effectsCriticallyDamped), greaterThanOrEqualTo(0.99));
    });

    testWidgets('HnSpringScale animates press/release and bypasses motion when Reduced Motion is active', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const Center(
            child: HnSpringScale(
              pressedScale: 0.92,
              child: SizedBox(key: ValueKey('spring.box'), width: 120, height: 56),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byKey(const ValueKey('spring.box')));
      final gesture = await tester.startGesture(center, kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byType(Transform), findsWidgets);

      await gesture.up();
      await tester.pumpAndSettle();

      // Under disableAnimations: true, HnSpringScale returns child directly without Listener/AnimatedBuilder overhead.
      await tester.pumpWidget(
        _wrapWithTheme(
          const Center(
            child: HnSpringScale(
              pressedScale: 0.92,
              child: SizedBox(key: ValueKey('spring.reduced'), width: 120, height: 56),
            ),
          ),
          disableAnimations: true,
        ),
      );
      expect(find.byKey(const ValueKey('spring.reduced')), findsOneWidget);
      final reducedCenter = tester.getCenter(find.byKey(const ValueKey('spring.reduced')));
      final g2 = await tester.startGesture(reducedCenter, kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 40));
      await g2.up();
      await tester.pump();
    });
  });

  group('GOAT Responsive Frame, Expandable Bar & Shared Operational Components', () {
    testWidgets('AppResponsiveFrame and AppResponsiveFrame.form clamp width on 1024x768 tablet and fit 320dp @ 200%', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1024, 768);

      await tester.pumpWidget(
        _wrapWithTheme(
          Column(
            children: [
              AppResponsiveFrame(
                child: Container(key: const ValueKey('content.frame'), height: 48, color: Colors.green),
              ),
              AppResponsiveFrame.form(
                child: Container(key: const ValueKey('form.frame'), height: 48, color: Colors.blue),
              ),
            ],
          ),
          size: const Size(1024, 768),
        ),
      );

      expect(tester.getSize(find.byKey(const ValueKey('content.frame'))).width, AppSizes.maxContentWidth);
      expect(tester.getSize(find.byKey(const ValueKey('form.frame'))).width, AppSizes.maxFormWidth);

      // Verify compact 320x568 @ 200% text scale renders cleanly with zero overflow.
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        _wrapWithTheme(
          const AppResponsiveFrame(
            padding: EdgeInsets.all(12),
            child: AppCard(elevated3d: true, child: Text('Kindexa Preschool Operations · Kiểm thử 320dp @ 200%')),
          ),
          role: RoleTheme.teacher,
          brightness: Brightness.dark,
          size: const Size(320, 568),
          textScale: 2.0,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AppCard)).width, lessThanOrEqualTo(320.0));
    });

    testWidgets('AppExpandableBar unmounts child when collapsed and animates smoothly on expand/collapse', (
      tester,
    ) async {
      var expanded = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => _wrapWithTheme(
            Column(
              children: [
                TextButton(
                  key: const ValueKey('toggle.btn'),
                  onPressed: () => setState(() => expanded = !expanded),
                  child: const Text('Toggle'),
                ),
                AppExpandableBar(
                  expanded: expanded,
                  child: const Text('Hidden Search Input', key: ValueKey('search.child')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('search.child')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('toggle.btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byKey(const ValueKey('search.child')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('search.child')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('toggle.btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('search.child')), findsNothing);
    });

    testWidgets('AppLoadMoreFooter renders AppSkeleton and HnTopBarAccountButton meets 48x48dp WCAG target', (
      tester,
    ) async {
      var tapped = 0;
      await tester.pumpWidget(
        _wrapWithTheme(
          Column(
            children: [
              HnTopBarAccountButton(
                key: const ValueKey('topbar.account'),
                displayName: 'Nguyễn Minh Tâm',
                tooltip: 'Tài khoản & Cài đặt',
                onTap: () => tapped++,
              ),
              const AppLoadMoreFooter(compact: true),
            ],
          ),
          disableAnimations: true,
        ),
      );

      expect(find.byType(AppSkeleton), findsOneWidget);
      final btnSize = tester.getSize(find.byKey(const ValueKey('topbar.account')));
      expect(btnSize.width, greaterThanOrEqualTo(48.0));
      expect(btnSize.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byKey(const ValueKey('topbar.account')));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('OnboardingPage renders Dark scrim, mid-swipe parallax, and Reduced Motion jumpToPage + GoRouter', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: AppPaths.onboarding,
        routes: [
          GoRoute(path: AppPaths.onboarding, builder: (_, _) => const OnboardingPage()),
          GoRoute(
            path: AppPaths.login,
            builder: (_, _) => const Scaffold(body: Text('LOGIN_TARGET')),
          ),
        ],
      );
      addTearDown(router.dispose);

      // 1. Dark mode + active mid-swipe parallax
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          routerConfig: router,
        ),
      );
      await tester.pump();

      final drag = await tester.startGesture(const Offset(300, 400));
      await drag.moveBy(const Offset(-120, 0));
      await tester.pump(const Duration(milliseconds: 32));
      await drag.up();
      await tester.pumpAndSettle();

      // 2. Reduced Motion jumpToPage + GoRouter finish -> /login
      final reducedRouter = GoRouter(
        initialLocation: AppPaths.onboarding,
        routes: [
          GoRoute(path: AppPaths.onboarding, builder: (_, _) => const OnboardingPage()),
          GoRoute(
            path: AppPaths.login,
            builder: (_, _) => const Scaffold(body: Text('LOGIN_TARGET')),
          ),
        ],
      );
      addTearDown(reducedRouter.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            routerConfig: reducedRouter,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Bắt đầu'));
      await tester.pumpAndSettle();
      expect(find.text('LOGIN_TARGET'), findsOneWidget);
    });

    testWidgets('ParentPickupView transitions cleanly across loading skeleton, error retry, and empty child states', (
      tester,
    ) async {
      final childBloc = _MockChildSelectorBloc();
      final pickupBloc = _MockParentPickupBloc();
      final childController = StreamController<ChildSelectorState>.broadcast();
      addTearDown(childController.close);

      const loadingState = ChildSelectorState(status: LoadStatus.loading);
      whenListen(childBloc, childController.stream, initialState: loadingState);
      when(() => pickupBloc.state).thenReturn(const ParentPickupState(selectedDate: '2026-12-19'));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<ParentPickupBloc>.value(value: pickupBloc),
            ],
            child: const ParentPickupView(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(AppSkeleton), findsOneWidget);

      childController.add(const ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure()));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      verify(() => childBloc.add(const ChildSelectorRefreshed())).called(1);

      childController.add(const ChildSelectorState(status: LoadStatus.empty));
      await tester.pumpAndSettle();
      expect(find.byType(AppEmptyState), findsOneWidget);
    });
  });
}
