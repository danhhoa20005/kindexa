import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_quick_search_bloc.dart';

/// **G10 — Tra cứu nhanh học sinh & người đón toàn trường** (mở trực tiếp từ G01 Home).
///
/// SECURITY:
/// - Chỉ hiển thị trường tối giản đã che (`phoneLast4`, `identityCardLast4`, `emergencyPhoneLast4`).
/// - Chỉ cho ghi nhận chiều **đến cổng** (`arrival`) hoặc chuyển sang `/guard/gate` để xác minh đón trẻ.
Future<void> showGuardQuickSearchSheet(BuildContext context, {GuardQuickSearchBloc? bloc, VoidCallback? onOpenGate}) {
  return showAppBottomSheet<void>(
    context,
    builder: (sheetCtx) {
      final body = _GuardQuickSearchBody(
        onOpenGate: () {
          Navigator.of(sheetCtx).pop();
          if (onOpenGate != null) {
            onOpenGate();
          } else if (context.mounted) {
            context.go(AppPaths.guardGate);
          }
        },
      );
      if (bloc != null) {
        return BlocProvider<GuardQuickSearchBloc>.value(value: bloc, child: body);
      }
      return BlocProvider<GuardQuickSearchBloc>(
        create: (_) => sl<GuardQuickSearchBloc>()..add(const GuardQuickSearchStarted()),
        child: body,
      );
    },
  );
}

class _GuardQuickSearchBody extends StatefulWidget {
  const _GuardQuickSearchBody({required this.onOpenGate});

  final VoidCallback onOpenGate;

  @override
  State<_GuardQuickSearchBody> createState() => _GuardQuickSearchBodyState();
}

class _GuardQuickSearchBodyState extends State<_GuardQuickSearchBody> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<GuardQuickSearchBloc>();

    return BlocListener<GuardQuickSearchBloc, GuardQuickSearchState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.guardQuickSearchTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.guardQuickSearchSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSearchBar(
              controller: _searchCtrl,
              hint: l10n.guardQuickSearchHint,
              onChanged: (q) => bloc.add(GuardQuickSearchQueryChanged(q)),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: BlocBuilder<GuardQuickSearchBloc, GuardQuickSearchState>(
                builder: (context, state) {
                  if (state.status == LoadStatus.loading) {
                    return const SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: AppSkeleton(itemCount: 3),
                      ),
                    );
                  }
                  if (state.status == LoadStatus.failure && state.failure != null) {
                    return SingleChildScrollView(
                      child: AppErrorState(
                        failure: state.failure!,
                        onRetry: () => bloc.add(GuardQuickSearchQueryChanged(state.query)),
                      ),
                    );
                  }
                  if (state.students.isEmpty && state.query.trim().isNotEmpty) {
                    return SingleChildScrollView(
                      child: AppFilterEmptyState(
                        title: l10n.guardNoMatchingStudentsTitle,
                        message: l10n.guardQuickSearchFilterEmptyMsg,
                        clearLabel: l10n.commonClearFilter,
                        onClearFilter: () {
                          _searchCtrl.clear();
                          bloc.add(const GuardQuickSearchQueryChanged(''));
                        },
                      ),
                    );
                  }
                  if (state.students.isEmpty) {
                    return SingleChildScrollView(
                      child: AppEmptyState(
                        icon: Icons.person_search_outlined,
                        title: l10n.guardQuickSearchEmptyTitle,
                        message: l10n.guardQuickSearchEmptyMsg,
                      ),
                    );
                  }

                  return ListView.separated(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: state.students.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (_, index) {
                      if (index >= state.students.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: AppButton(
                            label: l10n.guardLoadMore,
                            icon: Icons.expand_more_rounded,
                            variant: AppButtonVariant.outlined,
                            loading: state.loadingMore,
                            onPressed: state.loadingMore
                                ? null
                                : () => bloc.add(const GuardQuickSearchNextPageRequested()),
                          ),
                        );
                      }
                      final student = state.students[index];
                      return _QuickSearchStudentCard(
                        student: student,
                        busy: state.isSubmitting && state.submittingStudentId == student.id,
                        onRecordArrival: () => bloc.add(
                          GuardQuickSearchArrivalRecorded(studentId: student.id, studentName: student.fullName),
                        ),
                        onOpenGate: widget.onOpenGate,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSearchStudentCard extends StatelessWidget {
  const _QuickSearchStudentCard({
    required this.student,
    required this.busy,
    required this.onRecordArrival,
    required this.onOpenGate,
  });

  final GuardStudentSummary student;
  final bool busy;
  final VoidCallback onRecordArrival;
  final VoidCallback onOpenGate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final emergencyContact =
        '${student.emergencyContactName}'
        '${student.emergencyContactRelation.isEmpty ? '' : ' (${student.emergencyContactRelation})'}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(student.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              [
                if (student.studentCode.isNotEmpty) student.studentCode,
                if (student.className.isNotEmpty) student.className,
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          if (student.emergencyPhoneLast4.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.guardEmergencyContactLine(emergencyContact, student.emergencyPhoneLast4),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (student.authorizedPickers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final picker in student.authorizedPickers)
                  AppStatusChip(
                    label: [
                      picker.fullName,
                      if (picker.phoneLast4.isNotEmpty) '***${picker.phoneLast4}',
                      if (picker.identityCardLast4.isNotEmpty) l10n.guardIdLast4Chip(picker.identityCardLast4),
                    ].join(' · '),
                    tone: StatusTone.neutral,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: l10n.guardRecordArrivalShortBtn,
                icon: Icons.login_rounded,
                expand: false,
                loading: busy,
                onPressed: busy ? null : onRecordArrival,
              ),
              AppButton(
                label: l10n.guardOpenGatePickupBtn,
                icon: Icons.qr_code_scanner_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: onOpenGate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
