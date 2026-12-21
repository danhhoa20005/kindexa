import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/parent_feedback.dart';
import '../bloc/feedback_form_bloc.dart';
import '../widgets/feedback_card.dart';

/// `/parent/feedback/new` — gửi góp ý cho con đang chọn. Thành công → pop(true).
class FeedbackFormPage extends StatelessWidget {
  const FeedbackFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.feedbackNewTitle)),
      body: ChildScope(
        builder: (context, child) => BlocProvider(
          key: ValueKey('feedback-form-bloc-${child.id}'),
          create: (_) => sl<FeedbackFormBloc>(),
          child: _FeedbackForm(key: ValueKey(child.id), child: child),
        ),
      ),
    );
  }
}

class _FeedbackForm extends StatefulWidget {
  const _FeedbackForm({super.key, required this.child});

  final StudentSummary child;

  @override
  State<_FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<_FeedbackForm> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  FeedbackCategory _category = FeedbackCategory.general;
  bool _showErrors = false;

  bool get _dirty => _subject.text.trim().isNotEmpty || _message.text.trim().isNotEmpty;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final draft = FeedbackDraft(
      studentId: widget.child.id,
      category: _category,
      subject: _subject.text,
      message: _message.text,
    );
    if (!draft.isValid) {
      setState(() => _showErrors = true);
      return;
    }
    context.read<FeedbackFormBloc>().add(FeedbackSubmitted(draft));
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
    if (discard && mounted) context.pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<FeedbackFormBloc, FeedbackFormState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == SubmitStatus.success) context.pop(true);
        if (state.status == SubmitStatus.failure && state.failure != null) {
          if (state.isUnknownWrite) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
        }
      },
      builder: (context, state) {
        final isUnknownWrite = state.isUnknownWrite;
        final locked = state.isSubmitting || isUnknownWrite;
        final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
        return PopScope(
          canPop: (!_dirty && !locked) || state.status == SubmitStatus.success,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !locked) _confirmDiscard();
          },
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
                      context.read<FeedbackFormBloc>().add(const FeedbackFormUnknownCleared());
                      final router = GoRouter.maybeOf(context);
                      if (router != null && router.canPop()) {
                        router.pop(false);
                      } else if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop(false);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(l10n.feedbackForChild(widget.child.fullName), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.feedbackCategory, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final category in FeedbackCategory.values)
                      ChoiceChip(
                        label: Text(feedbackCategoryLabel(context, category)),
                        selected: _category == category,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (state.isSubmitting || isUnknownWrite)
                            ? null
                            : (_) => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.feedbackSubject,
                  controller: _subject,
                  counterOnFocus: true,
                  maxLength: FeedbackDraft.subjectMax,
                  enabled: !locked,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  errorText: _showErrors && !FeedbackDraft.isValidSubject(_subject.text)
                      ? l10n.feedbackSubjectError
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.feedbackMessage,
                  controller: _message,
                  minLines: 2,
                  maxLines: 5,
                  counterOnFocus: true,
                  maxLength: FeedbackDraft.messageMax,
                  enabled: !locked,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  errorText: _showErrors && !FeedbackDraft.isValidMessage(_message.text)
                      ? l10n.feedbackMessageError
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: l10n.feedbackSubmit,
                  icon: Icons.send_rounded,
                  loading: state.isSubmitting,
                  onPressed: isUnknownWrite ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
