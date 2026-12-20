import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/create_pickup_bloc.dart';
import '../widgets/pickup_record_card.dart';
import '../widgets/pickup_review_sheet.dart';

/// Màn đăng ký người đón mới (`/parent/pickups/new`).
///
/// SECURITY: TUYỆT ĐỐI không hiển thị/sinh QR hay OTP.
class CreatePickupPage extends StatelessWidget {
  const CreatePickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<CreatePickupBloc>(), child: const CreatePickupView());
  }
}

class CreatePickupView extends StatefulWidget {
  const CreatePickupView({super.key});

  @override
  State<CreatePickupView> createState() => _CreatePickupViewState();
}

class _CreatePickupViewState extends State<CreatePickupView> {
  static const _profileRequestNewPath = '/parent/profile-requests/new';
  final _noteController = TextEditingController();
  bool _isReviewOpen = false;

  @override
  void initState() {
    super.initState();
    final initialNote = context.read<CreatePickupBloc>().state.note;
    if (initialNote.isNotEmpty) {
      _noteController.text = initialNote;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = context.read<ChildSelectorBloc>().state.selectedId;
      if (selected != null) context.read<CreatePickupBloc>().add(CreatePickupStarted(studentId: selected));
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(String currentDateKey) async {
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = SchoolTime.parseDateKey(currentDateKey) ?? today;
    final picked = await pickAppDate(
      context,
      initial: initial.isBefore(today) ? today : initial,
      first: today,
      last: today.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) {
      context.read<CreatePickupBloc>().add(CreatePickupDateChanged(SchoolTime.dateKey(picked)));
    }
  }

  Future<void> _pickTime(String? currentHm) async {
    TimeOfDay initial = const TimeOfDay(hour: 16, minute: 30);
    if (currentHm != null && currentHm.contains(':')) {
      final parts = currentHm.split(':');
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null) initial = TimeOfDay(hour: h, minute: m);
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) =>
          MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked != null && mounted) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      context.read<CreatePickupBloc>().add(CreatePickupTimeChanged('$hh:$mm'));
    }
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  Future<void> _reviewAndSubmit(StudentSummary child, CreatePickupState state) async {
    if (_isReviewOpen || state.studentId != child.id) return;
    FocusScope.of(context).unfocus();
    final picker = state.pickers.where((p) => p.id == state.selectedPickerId).firstOrNull;
    if (picker == null) return;
    _isReviewOpen = true;
    final bool confirmed;
    try {
      confirmed = await showPickupReviewSheet(
        context,
        childName: child.fullName,
        picker: picker,
        pickupDate: state.pickupDate,
        expectedPickupTime: state.expectedPickupTime,
        note: state.note,
      );
    } finally {
      _isReviewOpen = false;
    }
    if (!confirmed || !mounted) return;
    final activeId = context.read<ChildSelectorBloc>().state.selectedId;
    final currentBloc = context.read<CreatePickupBloc>();
    if (activeId != child.id || currentBloc.state.studentId != child.id) return;
    currentBloc.add(const CreatePickupSubmitted());
  }

  static bool _isUnknownWriteFailure(Failure? failure) => CreatePickupState.isUnknownWriteFailure(failure);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canProfileRequest = isAnyTenantModuleEnabled(context, TenantModules.profileRequestsAnyOf);

    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && (b.selectedId == null || b.selectedId!.isEmpty),
          listener: (ctx, _) {
            _noteController.clear();
            ctx.read<CreatePickupBloc>().add(const CreatePickupReset());
          },
        ),
        BlocListener<CreatePickupBloc, CreatePickupState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus,
          listener: (ctx, state) {
            if (state.submitStatus == SubmitStatus.success && state.createdRecord != null) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(ctx.l10n.pickupsCreateSuccess)));
              Navigator.of(ctx).pop(state.createdRecord!.pickupDate);
            } else if (state.submitStatus == SubmitStatus.failure &&
                state.submitFailure != null &&
                !_isUnknownWriteFailure(state.submitFailure)) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(pickupFailureMessage(ctx.l10n, state.submitFailure!)),
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<CreatePickupBloc, CreatePickupState>(
        builder: (context, state) {
          final submitting = state.submitStatus == SubmitStatus.submitting;
          final writeLocked = submitting || state.hasUnknownWrite;
          return PopScope(
            canPop: !state.isDirty && !writeLocked,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && !writeLocked) _confirmDiscard();
            },
            child: Scaffold(
              appBar: AppBar(title: Text(l10n.pickupsCreateTitle)),
              body: ChildScope(
                onChanged: (nextChild) {
                  _noteController.clear();
                  context.read<CreatePickupBloc>().add(CreatePickupStarted(studentId: nextChild.id));
                },
                builder: (context, child) {
                  final hasUnknownWrite = state.hasUnknownWrite;
                  final locked = submitting || hasUnknownWrite;
                  final isSyncedChild = state.studentId == child.id;
                  final date = SchoolTime.parseDateKey(state.pickupDate);
                  final locale = Localizations.localeOf(context).languageCode;
                  return AsyncContent(
                    status: !isSyncedChild
                        ? LoadStatus.loading
                        : (state.loadStatus == LoadStatus.empty ? LoadStatus.success : state.loadStatus),
                    failure: isSyncedChild ? state.loadFailure : null,
                    onRetry: () => context.read<CreatePickupBloc>().add(CreatePickupStarted(studentId: child.id)),
                    emptyTitle: l10n.pickupsAuthorizedEmpty,
                    emptyMessage: l10n.pickupsAuthorizedGuide,
                    emptyIcon: Icons.person_off_outlined,
                    builder: (ctx) {
                      final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(ctx).width);
                      return AppResponsiveFrame.form(
                        child: Column(
                          children: [
                            Expanded(
                              child: ListView(
                                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                                children: [
                                  if (hasUnknownWrite) ...[
                                    AppUnknownWriteState(
                                      title: l10n.acctUnknownWriteTitle,
                                      message: l10n.acctUnknownWriteFallback,
                                      reconcileLabel: l10n.attendanceReloadStatus,
                                      onReconcile: () => ctx.read<CreatePickupBloc>().add(
                                        CreatePickupStarted(studentId: child.id, preserveDraft: true),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                  ],
                                  AppCard(
                                    padding: const EdgeInsets.all(AppSpacing.sm),
                                    child: Row(
                                      children: [
                                        AppAvatar(name: child.fullName, size: AppSizes.avatarSm),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(child.fullName, style: theme.textTheme.titleSmall),
                                              if (child.className.isNotEmpty)
                                                Text(child.className, style: theme.textTheme.bodySmall),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(l10n.pickupsSelectPickerPrompt, style: theme.textTheme.titleSmall),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (state.pickers.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                                      child: AppCard(
                                        child: Text(
                                          l10n.pickupsAuthorizedEmpty,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    RadioGroup<String>(
                                      groupValue: state.selectedPickerId,
                                      onChanged: (value) {
                                        if (!locked && value != null) {
                                          ctx.read<CreatePickupBloc>().add(CreatePickupPickerSelected(value));
                                        }
                                      },
                                      child: Column(
                                        children: [
                                          for (final picker in state.pickers)
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                                              child: AppCard(
                                                padding: EdgeInsets.zero,
                                                child: RadioListTile<String>(
                                                  value: picker.id,
                                                  title: Text(picker.fullName),
                                                  subtitle: Text(
                                                    [
                                                      if (picker.relationship.isNotEmpty)
                                                        PreschoolEnums.pickerRelationLabel(
                                                          formatPickerRelationLabel(picker.relationship, 'vi'),
                                                          locale,
                                                        ),
                                                      if (picker.phone.isNotEmpty) picker.phone,
                                                    ].join(' · '),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (canProfileRequest)
                                    _NewPickerGuideCard(
                                      enabled: !locked,
                                      onRegisterNewPicker: () => ctx.push('$_profileRequestNewPath?section=pickers'),
                                    ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Builder(
                                    builder: (context) {
                                      final nowSchool = SchoolTime.now();
                                      final baseDate =
                                          SchoolTime.parseDateKey(state.initialDate) ??
                                          DateTime(nowSchool.year, nowSchool.month, nowSchool.day);
                                      final todayKey = SchoolTime.dateKey(baseDate);
                                      final tomorrowKey = SchoolTime.dateKey(
                                        DateTime(baseDate.year, baseDate.month, baseDate.day + 1),
                                      );
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                                        child: Wrap(
                                          spacing: AppSpacing.xs,
                                          runSpacing: AppSpacing.xxs,
                                          children: [
                                            AppFilterChip(
                                              label: l10n.ptFastPickupDateToday,
                                              selected: state.pickupDate == todayKey,
                                              onSelected: locked
                                                  ? null
                                                  : (_) => ctx.read<CreatePickupBloc>().add(
                                                      CreatePickupDateChanged(todayKey),
                                                    ),
                                            ),
                                            AppFilterChip(
                                              label: l10n.ptFastPickupDateTomorrow,
                                              selected: state.pickupDate == tomorrowKey,
                                              onSelected: locked
                                                  ? null
                                                  : (_) => ctx.read<CreatePickupBloc>().add(
                                                      CreatePickupDateChanged(tomorrowKey),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  AppCard(
                                    padding: EdgeInsets.zero,
                                    child: ListTile(
                                      leading: const Icon(Icons.event_outlined),
                                      title: Text(l10n.pickupsDateLabel),
                                      subtitle: Text(Formatters.date(date)),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: locked ? null : () => _pickDate(state.pickupDate),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xxs,
                                    children: [
                                      for (final slot in const ['16:00', '16:30', '17:00', '17:30'])
                                        AppFilterChip(
                                          label: slot,
                                          selected: state.expectedPickupTime == slot,
                                          onSelected: locked
                                              ? null
                                              : (_) => ctx.read<CreatePickupBloc>().add(
                                                  CreatePickupTimeChanged(
                                                    state.expectedPickupTime == slot ? null : slot,
                                                  ),
                                                ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xxs),
                                  AppCard(
                                    padding: EdgeInsets.zero,
                                    child: ListTile(
                                      leading: const Icon(Icons.schedule_outlined),
                                      title: Text(l10n.pickupsExpectedTimeLabel),
                                      subtitle: Text(state.expectedPickupTime ?? l10n.pickupsExpectedTimeHint),
                                      trailing: state.expectedPickupTime == null
                                          ? const Icon(Icons.chevron_right)
                                          : IconButton(
                                              tooltip: l10n.pickupsClearTime,
                                              onPressed: locked
                                                  ? null
                                                  : () => ctx.read<CreatePickupBloc>().add(
                                                      const CreatePickupTimeChanged(null),
                                                    ),
                                              icon: const Icon(Icons.clear),
                                            ),
                                      onTap: locked ? null : () => _pickTime(state.expectedPickupTime),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AppTextField(
                                    label: l10n.pickupsNoteLabel,
                                    controller: _noteController,
                                    minLines: 1,
                                    maxLines: 3,
                                    counterOnFocus: true,
                                    maxLength: kPickupNoteMaxLength,
                                    enabled: !locked,
                                    onChanged: (v) => ctx.read<CreatePickupBloc>().add(CreatePickupNoteChanged(v)),
                                  ),
                                ],
                              ),
                            ),
                            SafeArea(
                              top: false,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.md),
                                child: AppButton(
                                  label: l10n.pickupsSubmitCreate,
                                  icon: Icons.check_rounded,
                                  loading: submitting,
                                  onPressed: state.canSubmit && isSyncedChild && !hasUnknownWrite
                                      ? () => _reviewAndSubmit(child, state)
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NewPickerGuideCard extends StatelessWidget {
  const _NewPickerGuideCard({required this.enabled, required this.onRegisterNewPicker});

  final bool enabled;
  final VoidCallback onRegisterNewPicker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_add_alt_1_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.rdPickupNewPickerHint,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.rdPickupNewPickerBtn,
            icon: Icons.edit_note_rounded,
            variant: AppButtonVariant.tonal,
            onPressed: enabled ? onRegisterNewPicker : null,
          ),
        ],
      ),
    );
  }
}
