import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/session_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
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

/// Khối đón trả hôm nay dạng cặp thẻ chỉ số gọn 2 cột cho thao tác nhanh 1 chạm.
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
        final waitingCard = _PickupStatCard(
          cardColor: hasPendingPickup
              ? Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.24 : 0.34)
              : Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.22 : 0.32),
          borderColor: hasPendingPickup ? semantic.danger : semantic.success,
          icon: Icons.hourglass_top_rounded,
          tintContainer: hasPendingPickup ? semantic.dangerContainer : semantic.successContainer,
          tintForeground: hasPendingPickup ? semantic.danger : semantic.success,
          title: l10n.teacherHomePickupWaiting,
          countLabel: '${data.waitingCount}',
          chipTone: hasPendingPickup ? StatusTone.danger : StatusTone.success,
          onTap: openPickups,
        );
        final departedCard = _PickupStatCard(
          cardColor: Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.30 : 0.44),
          borderColor: semantic.success,
          icon: Icons.verified_outlined,
          tintContainer: semantic.successContainer,
          tintForeground: semantic.success,
          title: l10n.teacherHomePickupDeparted,
          countLabel: '${data.departedCount}',
          chipTone: StatusTone.success,
          onTap: openPickups,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final stack = constraints.maxWidth < 330 || MediaQuery.textScalerOf(context).scale(1) >= 1.45;
            if (stack) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  waitingCard,
                  const SizedBox(height: AppSpacing.xs),
                  departedCard,
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: waitingCard),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: departedCard),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PickupStatCard extends StatelessWidget {
  const _PickupStatCard({
    required this.cardColor,
    required this.borderColor,
    required this.icon,
    required this.tintContainer,
    required this.tintForeground,
    required this.title,
    required this.countLabel,
    required this.chipTone,
    required this.onTap,
  });

  final Color? cardColor;
  final Color borderColor;
  final IconData icon;
  final Color tintContainer;
  final Color tintForeground;
  final String title;
  final String countLabel;
  final StatusTone chipTone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      color: cardColor,
      borderColor: borderColor,
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: tintContainer, borderRadius: AppRadius.statusChip),
                child: Icon(icon, size: 18, color: tintForeground),
              ),
              const Spacer(),
              AppStatusChip(label: countLabel, tone: chipTone, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppReadableText(
            title,
            preferSingleLine: true,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
