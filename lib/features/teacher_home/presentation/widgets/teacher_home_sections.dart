import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/session_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';

/// Điều hướng từ màn Hôm nay sang route con và làm mới `TeacherHomeBloc` ngay khi quay về (`T-01`).
Future<void> pushFromTeacherHome(BuildContext context, String path) async {
  await context.push<void>(path);
  if (!context.mounted) return;
  refreshUnreadBadges(context);
  try {
    context.read<TeacherHomeBloc>().add(const TeacherHomeRefreshed());
  } on ProviderNotFoundException {
    // NOTE: widget dựng độc lập trong test không có TeacherHomeBloc.
  }
}

/// Khung hiển thị độc lập cho từng khối dữ liệu trên màn hình Hôm nay.
///
/// SAFETY (`PT-04` / `T-03`): Kiểm tra `slice.failure != null` TRƯỚC khi hiển thị dữ liệu cũ
/// hoặc trạng thái rỗng để lỗi làm mới không bao giờ bị che lấp.
class TeacherSectionFrame<T> extends StatelessWidget {
  const TeacherSectionFrame({
    super.key,
    required this.slice,
    required this.onRetry,
    required this.builder,
    this.emptyMessage,
    this.skeletonLines = 2,
  });

  final SectionSlice<T> slice;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final String? emptyMessage;
  final int skeletonLines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget child;
    if (slice.status == LoadStatus.initial || (slice.status == LoadStatus.loading && !slice.hasData)) {
      child = KeyedSubtree(
        key: const ValueKey('loading'),
        child: AppSkeleton(itemCount: 1, lines: skeletonLines, showAvatar: false),
      );
    } else if (slice.failure != null && !slice.hasData) {
      child = KeyedSubtree(
        key: const ValueKey('error'),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: AppErrorState(failure: slice.failure!, compact: true, onRetry: onRetry),
        ),
      );
    } else {
      final data = slice.data;
      final Widget body;
      if (slice.status == LoadStatus.empty && emptyMessage != null) {
        body = AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(emptyMessage!, style: Theme.of(context).textTheme.bodyMedium),
        );
      } else if (data != null) {
        body = builder(context, data);
      } else {
        body = const SizedBox.shrink();
      }

      if (slice.failure != null) {
        child = KeyedSubtree(
          key: const ValueKey('stale-error'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LucianInlineAlert(
                tone: LucianAlertTone.warning,
                icon: Icons.sync_problem_rounded,
                title: l10n.ptUpSectionRefreshFailed,
                message: failureMessage(l10n, slice.failure!),
                action: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
                ),
              ),
              if (data != null || (slice.status == LoadStatus.empty && emptyMessage != null)) ...[
                const SizedBox(height: AppSpacing.xs),
                body,
              ],
            ],
          ),
        );
      } else {
        final keyName = slice.status == LoadStatus.empty && emptyMessage != null
            ? 'empty'
            : (data == null ? 'none' : 'content');
        child = KeyedSubtree(key: ValueKey(keyName), child: body);
      }
    }
    return LucianSectionSwitcher(child: child);
  }
}

/// Khối đón trả hôm nay dạng thẻ nhóm sắc nét ([HnGroupedCard]).
class PickupOverviewSection extends StatelessWidget {
  const PickupOverviewSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<PickupOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    return TeacherSectionFrame<PickupOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, data) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final hasPendingPickup = data.waitingCount > 0 || data.unmarkedCount > 0;
        void openPickups() => pushFromTeacherHome(context, TeacherHomePaths.pickups);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              color: hasPendingPickup
                  ? Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.24 : 0.34)
                  : Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.22 : 0.32),
              borderColor: hasPendingPickup ? semantic.danger : semantic.success,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              child: HnGroupedRow(
                icon: Icons.hourglass_top_rounded,
                tintContainer: hasPendingPickup ? semantic.dangerContainer : semantic.successContainer,
                tintForeground: hasPendingPickup ? semantic.danger : semantic.success,
                title: l10n.teacherHomePickupWaiting,
                trailing: AppStatusChip(
                  label: '${data.waitingCount}',
                  tone: hasPendingPickup ? StatusTone.danger : StatusTone.success,
                  dense: true,
                ),
                showChevron: true,
                onTap: openPickups,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              color: Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.30 : 0.44),
              borderColor: semantic.success,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              child: HnGroupedRow(
                icon: Icons.verified_outlined,
                tintContainer: semantic.successContainer,
                tintForeground: semantic.success,
                title: l10n.teacherHomePickupDeparted,
                trailing: AppStatusChip(label: '${data.departedCount}', tone: StatusTone.success, dense: true),
                showChevron: true,
                onTap: openPickups,
              ),
            ),
          ],
        );
      },
    );
  }
}
