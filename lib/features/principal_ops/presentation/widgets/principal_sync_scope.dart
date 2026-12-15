import 'package:flutter/material.dart';

/// Phạm vi đồng bộ số liệu liên tab cho Ban Giám hiệu (`S-22`):
/// khi Hiệu trưởng / Phó Hiệu trưởng duyệt hồ sơ ở tab **Phê duyệt** hoặc cập nhật ở tab **Điều hành**,
/// phát tín hiệu làm mới để tab **Tổng quan** trong `IndexedStack` tự động cập nhật số chờ duyệt và tổng tiền.
class PrincipalSyncHost extends StatefulWidget {
  const PrincipalSyncHost({super.key, required this.activeBranchIndex, required this.child});

  final int activeBranchIndex;
  final Widget child;

  @override
  State<PrincipalSyncHost> createState() => _PrincipalSyncHostState();
}

class _PrincipalSyncHostState extends State<PrincipalSyncHost> {
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);
  bool _dirtyForOverview = false;

  @override
  void didUpdateWidget(covariant PrincipalSyncHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeBranchIndex != 0 && widget.activeBranchIndex == 0 && _dirtyForOverview) {
      _dirtyForOverview = false;
      _revision.value++;
    }
  }

  void _notifyMutated() {
    _dirtyForOverview = widget.activeBranchIndex != 0;
    _revision.value++;
  }

  @override
  void dispose() {
    _revision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrincipalSyncScope(revision: _revision, onMutated: _notifyMutated, child: widget.child);
  }
}

class PrincipalSyncScope extends InheritedNotifier<ValueNotifier<int>> {
  const PrincipalSyncScope({
    super.key,
    required ValueNotifier<int> revision,
    required this.onMutated,
    required super.child,
  }) : super(notifier: revision);

  final VoidCallback onMutated;

  static int watchRevision(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PrincipalSyncScope>();
    return scope?.notifier?.value ?? 0;
  }

  static void notifyMutated(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<PrincipalSyncScope>();
    final scope = element?.widget;
    if (scope is PrincipalSyncScope) {
      scope.onMutated();
    }
  }
}
