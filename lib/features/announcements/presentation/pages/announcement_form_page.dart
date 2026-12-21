import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_sliding_frame_picker.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../classrooms/presentation/widgets/class_switcher.dart';
import '../../domain/usecases/announcements_usecases.dart';
import '../bloc/announcement_form_bloc.dart';
import '../widgets/announcement_preview_sheet.dart';

/// Màn hình soạn và gửi thông báo lớp mới (`/teacher/announcements/new`).
class AnnouncementFormPage extends StatelessWidget {
  const AnnouncementFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<AnnouncementFormBloc>(), child: const AnnouncementFormView());
  }
}

/// Nội dung biểu mẫu gửi thông báo lớp (tách riêng cho kiểm thử widget).
class AnnouncementFormView extends StatefulWidget {
  const AnnouncementFormView({super.key});

  @override
  State<AnnouncementFormView> createState() => _AnnouncementFormViewState();
}

class _AnnouncementFormViewState extends State<AnnouncementFormView> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String? _titleError;
  String? _contentError;

  bool get _isDirty => _titleController.text.trim().isNotEmpty || _contentController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onFieldChanged);
    _contentController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openQuickTemplatesSheet() async {
    final picked = await showAppBottomSheet<({String title, String body})>(
      context,
      builder: (_) => const _AnnouncementQuickTemplateSheet(),
    );
    if (picked == null || !mounted) return;
    await _applyQuickTemplate(title: picked.title, body: picked.body);
  }

  Future<void> _applyQuickTemplate({required String title, required String body}) async {
    if (_isDirty && (_titleController.text.trim() != title || _contentController.text.trim() != body)) {
      final l10n = context.l10n;
      final replace = await showAppConfirmDialog(
        context,
        title: l10n.commonDiscardTitle,
        message: l10n.commonDiscardMessage,
        confirmLabel: l10n.commonConfirm,
      );
      if (!replace || !mounted) return;
    }
    _titleController.value = TextEditingValue(
      text: title,
      selection: TextSelection.collapsed(offset: title.length),
    );
    _contentController.value = TextEditingValue(
      text: body,
      selection: TextSelection.collapsed(offset: body.length),
    );
    setState(() {
      _titleError = null;
      _contentError = null;
    });
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onFieldChanged)
      ..dispose();
    _contentController
      ..removeListener(_onFieldChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _onSubmit(BuildContext context, {required String classroomId, required String className}) async {
    final l10n = context.l10n;
    final title = _titleController.text;
    final content = _contentController.text;
    final titleOk = AnnouncementRules.isValidTitle(title);
    final contentOk = AnnouncementRules.isValidContent(content);
    setState(() {
      _titleError = titleOk ? null : l10n.announcementsTitleError;
      _contentError = contentOk ? null : l10n.announcementsContentError;
    });
    if (!titleOk || !contentOk || classroomId.isEmpty) return;

    // SECURITY/UX: Xem trước đầy đủ nội dung & xác nhận trước khi gửi tới toàn bộ phụ huynh lớp (T13).
    final confirmed = await showAnnouncementPreviewSheet(context, className: className, title: title, content: content);
    if (!confirmed || !context.mounted) return;
    context.read<AnnouncementFormBloc>().add(
      AnnouncementSubmitted(classroomId: classroomId, title: title, content: content),
    );
  }

  String _errorMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'CLASSROOM_REQUIRED') => l10n.classroomsNoClasses,
      ValidationFailure(code: 'TITLE_INVALID') => l10n.announcementsTitleError,
      ValidationFailure(code: 'CONTENT_INVALID') => l10n.announcementsContentError,
      _ => failureMessage(l10n, failure),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedClass = context.select<ClassSelectorBloc, ({String? id, String? name})>(
      (b) => (id: b.state.selected?.id, name: b.state.selected?.name),
    );
    final submitting = context.select<AnnouncementFormBloc, bool>((b) => b.state.status == SubmitStatus.submitting);
    final unknownLocked = context.select<AnnouncementFormBloc, bool>(
      (b) => b.state.status == SubmitStatus.failure && (b.state.failure?.isUnknownWriteOutcome ?? false),
    );
    return FormGuardScope(
      isDirty: _isDirty,
      saving: submitting || unknownLocked,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.announcementsNewTitle)),
        body: BlocConsumer<AnnouncementFormBloc, AnnouncementFormState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: (context, state) {
            if (state.status == SubmitStatus.success) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.announcementsCreatedSuccess)));
              if (context.canPop()) context.pop(true);
              return;
            }
            if (state.status == SubmitStatus.failure && state.failure != null) {
              if (state.failure!.isUnknownWriteOutcome) {
                return;
              }
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(_errorMessage(context, state.failure!))));
            }
          },
          builder: (context, state) {
            final submitting = state.status == SubmitStatus.submitting;
            final isUnknownWrite =
                state.status == SubmitStatus.failure && (state.failure?.isUnknownWriteOutcome ?? false);
            final hasClass = selectedClass.id != null && selectedClass.id!.isNotEmpty;
            final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
            return SafeArea(
              child: AppResponsiveFrame.form(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                  children: [
                    if (isUnknownWrite) ...[
                      AppUnknownWriteState(
                        title: l10n.acctUnknownWriteTitle,
                        message: l10n.acctUnknownWriteFallback,
                        reconcileLabel: l10n.attendanceReloadStatus,
                        onReconcile: () {
                          context.read<AnnouncementFormBloc>().add(const AnnouncementFormUnknownCleared());
                          final router = GoRouter.maybeOf(context);
                          if (router != null && router.canPop()) {
                            router.pop(true);
                          } else if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop(true);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xxs,
                                    children: [
                                      Text(
                                        l10n.announcementsTargetClass,
                                        style: Theme.of(context).textTheme.labelMedium
                                            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                      ),
                                      TextButton.icon(
                                        key: const ValueKey<String>('announcement.quickTemplatesBtn'),
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                          tapTargetSize: MaterialTapTargetSize.padded,
                                        ),
                                        onPressed: (submitting || isUnknownWrite) ? null : _openQuickTemplatesSheet,
                                        icon: const Icon(Icons.auto_awesome_outlined, size: 16),
                                        label: Text(l10n.announcementsQuickTemplatesLabel),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                if (hasClass) ...[
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: IgnorePointer(
                                      ignoring: submitting || isUnknownWrite,
                                      child: Opacity(
                                        opacity: (submitting || isUnknownWrite) ? 0.6 : 1.0,
                                        child: ClassSwitcher(
                                          onBeforeSwitch: (ctx) async {
                                            if (!_isDirty) return true;
                                            return showAppConfirmDialog(
                                              ctx,
                                              title: l10n.commonDiscardTitle,
                                              message: l10n.commonDiscardMessage,
                                              confirmLabel: l10n.commonConfirm,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.people_outline_rounded,
                                        size: AppSizes.iconSm,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          l10n.ptUpAnnouncementAudienceNote(selectedClass.name ?? ''),
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else
                                  Text(
                                    l10n.classroomsNoClasses,
                                    style: Theme.of(context).textTheme.bodyMedium
                                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: l10n.announcementsTitleLabel,
                      controller: _titleController,
                      errorText: _titleError,
                      counterOnFocus: true,
                      maxLength: AnnouncementRules.maxTitle,
                      enabled: !submitting && !isUnknownWrite,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_titleError != null) setState(() => _titleError = null);
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.announcementsContentLabel,
                      controller: _contentController,
                      errorText: _contentError,
                      maxLines: 6,
                      counterOnFocus: true,
                      maxLength: AnnouncementRules.maxContent,
                      enabled: !submitting && !isUnknownWrite,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) {
                        if (_contentError != null) setState(() => _contentError = null);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l10n.announcementsSubmit,
                      icon: Icons.send_rounded,
                      loading: submitting,
                      onPressed: hasClass && !isUnknownWrite
                          ? () =>
                                _onSubmit(context, classroomId: selectedClass.id!, className: selectedClass.name ?? '')
                          : null,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AnnouncementQuickTemplateSheet extends StatelessWidget {
  const _AnnouncementQuickTemplateSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final templates = [
      (
        'supplies',
        Icons.backpack_outlined,
        act.learning,
        l10n.announcementsTplSuppliesChip,
        l10n.announcementsTplSuppliesTitle,
        l10n.announcementsTplSuppliesBody,
      ),
      (
        'warmth',
        Icons.checkroom_outlined,
        act.care,
        l10n.announcementsTplWarmthChip,
        l10n.announcementsTplWarmthTitle,
        l10n.announcementsTplWarmthBody,
      ),
      (
        'growth',
        Icons.straighten_rounded,
        act.meal,
        l10n.announcementsTplGrowthChip,
        l10n.announcementsTplGrowthTitle,
        l10n.announcementsTplGrowthBody,
      ),
      (
        'activity',
        Icons.palette_outlined,
        act.sleep,
        l10n.announcementsTplActivityChip,
        l10n.announcementsTplActivityTitle,
        l10n.announcementsTplActivityBody,
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.announcementsQuickTemplatesLabel,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            LucianSlidingFramePicker(
              options: [
                for (final (keyId, icon, tone, chipLabel, tplTitle, _) in templates)
                  LucianFrameOption(
                    optionKey: ValueKey<String>('announcement.tpl.$keyId'),
                    title: chipLabel,
                    subtitle: tplTitle,
                    icon: icon,
                    accentColor: tone.foreground,
                    accentContainerColor: tone.container,
                  ),
              ],
              onSelected: (idx) {
                final picked = templates[idx];
                Navigator.of(context).pop((title: picked.$5, body: picked.$6));
              },
            ),
          ],
        ),
      ),
    );
  }
}
