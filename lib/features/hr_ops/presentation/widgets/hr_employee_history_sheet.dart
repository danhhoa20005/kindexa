import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../bloc/hr_directory_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem lịch sử biến động hồ sơ nhân sự (`GET /hr/employees/:id/history`).
Future<void> showHrEmployeeHistorySheet(
  BuildContext context, {
  required HrDirectoryBloc bloc,
  required HrEmployee employee,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<HrDirectoryBloc>.value(
      value: bloc,
      child: _HrEmployeeHistorySheet(employee: employee),
    ),
  );
}

class _HrEmployeeHistorySheet extends StatelessWidget {
  const _HrEmployeeHistorySheet({required this.employee});

  final HrEmployee employee;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsHistorySheetTitle(employee.fullName),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<HrDirectoryBloc, HrDirectoryState>(
            buildWhen: (p, c) => p.historyStatus != c.historyStatus || p.historyEntries != c.historyEntries,
            builder: (context, state) {
              if (state.historyStatus == LoadStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: AppSkeleton(itemCount: 2, showAvatar: false),
                );
              }
              if (state.historyStatus == LoadStatus.failure) {
                return AppErrorState(
                  failure: state.actionFailure ?? state.failure ?? const UnknownFailure(),
                  onRetry: () => context.read<HrDirectoryBloc>().add(HrEmployeeHistoryRequested(employee.id)),
                );
              }
              if (state.historyEntries.isEmpty) {
                return AppEmptyState(
                  title: l10n.hrOpsNoHistoryTitle,
                  message: l10n.hrOpsHistoryEmptyMsg,
                  icon: Icons.history_rounded,
                );
              }
              return Column(
                children: [
                  for (final entry in state.historyEntries) ...[
                    Builder(
                      builder: (_) {
                        final (actionTitle, actionBadge, actionTone) = HrStatusDisplay.employeeHistoryAction(
                          entry.action,
                        );
                        return AppCard(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppCardHeader(
                                title: Text(actionTitle, style: theme.textTheme.titleSmall),
                                subtitle: Text(
                                  l10n.hrOpsByActorAt(entry.actorUsername, Formatters.dateTime(entry.occurredAt)),
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                                trailing: AppStatusChip(label: actionBadge, tone: actionTone, dense: true),
                              ),
                              if (entry.reason.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(l10n.hrOpsReasonPrefix(entry.reason), style: theme.textTheme.bodySmall),
                              ],
                              if (entry.changedFields.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  l10n.hrOpsHistoryChangedFields(entry.changedFields.join(', ')),
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
