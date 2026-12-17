import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/app_readable_text.dart';
import '../../core/widgets/lucian_notched_nav_bar.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

/// Một mục điều hướng của shell.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon, this.badgeCount = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Đọc an toàn `AuthSession` cho 7 shell (trả `null` khi dựng cô lập trong unit test).
AuthSession? watchAuthSessionForShell(BuildContext context) {
  try {
    return context.select<AuthBloc, AuthSession?>((b) => b.state.session);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Khung shell chuẩn di động hiện đại (Facebook + Kindexa):
/// - Thanh đáy thích ứng có chỉ báo trượt mượt ([LucianNotchedNavBar]) trên điện thoại.
/// - `NavigationRail` bọc cuộn thích ứng trên màn hình rộng (≥ 840dp) và màn ngang 852×393 + 200% chữ.
/// - Hỗ trợ [visibleBranchIndices] động theo `RoleNavRegistry` và tự chuyển về branch hợp lệ đầu tiên
///   sau frame khi phiên làm mới tắt module của tab đang mở (HN-019).
class RoleShellScaffold extends StatefulWidget {
  const RoleShellScaffold({super.key, required this.shell, required this.destinations, this.visibleBranchIndices});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  /// Danh sách chỉ số branch thực tế tương ứng với từng mục hiển thị trên thanh điều hướng.
  /// Khi `null`, ánh xạ 1-1 theo thứ tự `0..destinations.length - 1`.
  final List<int>? visibleBranchIndices;

  /// Điều hướng lùi về tab trước đó trong shell (nếu có); trả `true` khi đã chuyển tab.
  static bool maybeNavigateBack(BuildContext context) {
    final state = context.findAncestorStateOfType<_RoleShellScaffoldState>();
    return state != null && state._navigateBackBranchOnly();
  }

  @override
  State<RoleShellScaffold> createState() => _RoleShellScaffoldState();
}

class _RoleShellScaffoldState extends State<RoleShellScaffold> {
  static const Duration _doubleBackExitWindow = Duration(seconds: 2);
  static const Duration _accessibleDoubleBackExitWindow = Duration(seconds: 5);
  static const int _maxBranchHistory = 8;

  final List<int> _branchHistory = <int>[];
  late int _lastBranchIndex;
  bool _isPoppingBranchHistory = false;
  DateTime? _lastRootBackAt;
  int? _pendingSyncBranch;

  @override
  void initState() {
    super.initState();
    _lastBranchIndex = widget.shell.currentIndex;
    _syncCurrentBranchIfHidden();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(SystemNavigator.setFrameworkHandlesBack(true));
    });
  }

  @override
  void didUpdateWidget(covariant RoleShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prevBranch = _lastBranchIndex;
    _recordBranchTransition(widget.shell.currentIndex);
    if (widget.shell.currentIndex != prevBranch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _clearTransientOverlays();
      });
    }
    _syncCurrentBranchIfHidden();
  }

  void _clearTransientOverlays() {
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    clearLucianPopupToasts();
  }

  int get _homeBranchIndex {
    final indices = widget.visibleBranchIndices;
    return (indices != null && indices.isNotEmpty) ? indices.first : 0;
  }

  bool _isBranchVisible(int branchIndex) {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      return branchIndex >= 0 && branchIndex < widget.destinations.length;
    }
    return indices.contains(branchIndex);
  }

  void _recordBranchTransition(int nextBranch) {
    if (nextBranch == _lastBranchIndex) return;
    _lastRootBackAt = null;
    final prevBranch = _lastBranchIndex;
    _lastBranchIndex = nextBranch;
    if (_isPoppingBranchHistory) {
      _isPoppingBranchHistory = false;
      return;
    }
    if (nextBranch == _homeBranchIndex) {
      _branchHistory.clear();
      return;
    }
    _branchHistory.remove(nextBranch);
    if (_branchHistory.isEmpty || _branchHistory.last != prevBranch) {
      _branchHistory.add(prevBranch);
    }
    if (_branchHistory.length > _maxBranchHistory) {
      _branchHistory.removeAt(0);
    }
  }

  int? _takePreviousVisibleBranch() {
    final current = widget.shell.currentIndex;
    while (_branchHistory.isNotEmpty) {
      final candidate = _branchHistory.removeLast();
      if (candidate != current && _isBranchVisible(candidate)) {
        return candidate;
      }
    }
    return null;
  }

  bool _navigateBackBranchOnly() {
    final previousBranch = _takePreviousVisibleBranch();
    if (previousBranch != null) {
      _lastRootBackAt = null;
      _isPoppingBranchHistory = true;
      _clearTransientOverlays();
      widget.shell.goBranch(previousBranch);
      return true;
    }
    final homeBranch = _homeBranchIndex;
    if (widget.shell.currentIndex != homeBranch) {
      _lastRootBackAt = null;
      _isPoppingBranchHistory = true;
      _clearTransientOverlays();
      widget.shell.goBranch(homeBranch);
      return true;
    }
    return false;
  }

  void _onShellPopInvoked(bool didPop, Object? _) {
    if (didPop) return;
    if (_navigateBackBranchOnly()) return;
    final exitWindow = MediaQuery.accessibleNavigationOf(context)
        ? _accessibleDoubleBackExitWindow
        : _doubleBackExitWindow;
    final now = DateTime.now();
    if (_lastRootBackAt != null && now.difference(_lastRootBackAt!) <= exitWindow) {
      _lastRootBackAt = null;
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      unawaited(SystemNavigator.pop());
      return;
    }
    _lastRootBackAt = now;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.shellBackAgainToExit),
          behavior: SnackBarBehavior.floating,
          duration: exitWindow,
        ),
      );
  }

  void _syncCurrentBranchIfHidden() {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      _pendingSyncBranch = null;
      return;
    }
    if (indices.contains(widget.shell.currentIndex)) {
      _pendingSyncBranch = null;
      return;
    }
    final target = indices.first;
    if (_pendingSyncBranch == target) return;
    _pendingSyncBranch = target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pendingSyncBranch = null;
      final currentIndices = widget.visibleBranchIndices;
      if (currentIndices != null && currentIndices.isNotEmpty && !currentIndices.contains(widget.shell.currentIndex)) {
        widget.shell.goBranch(currentIndices.first);
      }
    });
  }

  List<ShellDestination> get _visibleDestinations {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) return widget.destinations;
    if (widget.destinations.length == indices.length) return widget.destinations;
    return [
      for (final bi in indices)
        if (bi >= 0 && bi < widget.destinations.length) widget.destinations[bi],
    ];
  }

  int _branchIndexFor(int barIndex) {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) return barIndex;
    final clamped = barIndex.clamp(0, indices.length - 1);
    return indices[clamped];
  }

  int _selectedBarIndex(int itemCount) {
    if (itemCount <= 0) return 0;
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      return widget.shell.currentIndex.clamp(0, itemCount - 1);
    }
    final mapped = indices.indexOf(widget.shell.currentIndex);
    return mapped >= 0 && mapped < itemCount ? mapped : 0;
  }

  void _onSelect(int barIndex, {bool haptic = true}) {
    final branchIndex = _branchIndexFor(barIndex);
    if (branchIndex != widget.shell.currentIndex) {
      _clearTransientOverlays();
    }
    if (haptic) AppHaptics.selection();
    widget.shell.goBranch(branchIndex, initialLocation: branchIndex == widget.shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    _recordBranchTransition(widget.shell.currentIndex);
    _syncCurrentBranchIfHidden();
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.expandedMin;
    final visible = _visibleDestinations;
    final selectedIndex = _selectedBarIndex(visible.length);

    // Chặn NavigationNotification(canHandlePop: false) phát ra từ 5 Navigator nhánh trong IndexedStack
    // để không ghi đè SystemNavigator.setFrameworkHandlesBack(true) trên Android 14–16 Predictive Back.
    final guardedShell = NotificationListener<NavigationNotification>(
      onNotification: (notification) {
        if (!notification.canHandlePop) {
          unawaited(SystemNavigator.setFrameworkHandlesBack(true));
          return true;
        }
        return false;
      },
      child: widget.shell,
    );

    final Widget scaffold;
    if (wide) {
      scaffold = Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        selectedIndex: selectedIndex,
                        onDestinationSelected: _onSelect,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final d in visible)
                            NavigationRailDestination(
                              icon: d.badgeCount > 0
                                  ? Badge(
                                      label: Text(d.badgeCount > 99 ? '99+' : '${d.badgeCount}'),
                                      child: Icon(d.icon),
                                    )
                                  : Icon(d.icon),
                              selectedIcon: d.badgeCount > 0
                                  ? Badge(
                                      label: Text(d.badgeCount > 99 ? '99+' : '${d.badgeCount}'),
                                      child: Icon(d.selectedIcon),
                                    )
                                  : Icon(d.selectedIcon),
                              label: AppReadableText(d.label, textAlign: TextAlign.center),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: context.tactile.outlineSubtle),
            Expanded(child: guardedShell),
          ],
        ),
      );
    } else {
      scaffold = Scaffold(
        body: guardedShell,
        bottomNavigationBar: LucianNotchedNavBar(
          selectedIndex: selectedIndex,
          onSelected: (index) => _onSelect(index, haptic: false),
          items: [
            for (final d in visible)
              LucianNotchedNavItem(
                label: d.label,
                icon: d.icon,
                selectedIcon: d.selectedIcon,
                badgeCount: d.badgeCount,
              ),
          ],
        ),
      );
    }

    return PopScope(canPop: false, onPopInvokedWithResult: _onShellPopInvoked, child: scaffold);
  }
}
