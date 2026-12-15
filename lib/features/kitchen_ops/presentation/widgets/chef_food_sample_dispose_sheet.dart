import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Định dạng chuỗi đếm ngược còn lại tới mốc 24 giờ lưu mẫu.
String formatSample24hRemaining(Duration remaining) {
  if (remaining <= Duration.zero) return PureL10n.pKitchSample24hReady();
  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);
  return PureL10n.pKitchSample24hRemaining(hours, minutes);
}

/// Bottom sheet xử lý / hủy mẫu thức ăn (`PUT /nutrition/food-samples/:id/dispose`) kèm bảo vệ 24h.
Future<void> showDisposeFoodSampleSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenFoodSample sample,
  DateTime? now,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _DisposeFoodSampleBody(bloc: bloc, sample: sample, now: now ?? DateTime.now()),
  );
}

class _DisposeFoodSampleBody extends StatefulWidget {
  const _DisposeFoodSampleBody({required this.bloc, required this.sample, required this.now});

  final ChefSafetyInventoryBloc bloc;
  final KitchenFoodSample sample;
  final DateTime now;

  @override
  State<_DisposeFoodSampleBody> createState() => _DisposeFoodSampleBodyState();
}

class _DisposeFoodSampleBodyState extends State<_DisposeFoodSampleBody> {
  late final bool _canDisposeNormal = widget.sample.canDisposeNormal(widget.now);
  late String _status = _canDisposeNormal ? 'disposed_normal' : 'investigating';
  final TextEditingController _notesCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final notes = _notesCtrl.text.trim();
    if (_status != 'disposed_normal' && notes.isEmpty) {
      setState(() => _error = context.l10n.kitchErrSampleIncidentReason);
      return;
    }
    widget.bloc.add(ChefFoodSampleDisposed(sampleId: widget.sample.id, status: _status, notes: notes));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final remaining = widget.sample.remainingUntil24h(widget.now);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.kitchDisposeSampleTitle(widget.sample.dishName), style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.kitchDisposeSampleSub(widget.sample.sampleCode, Formatters.dateTime(widget.sample.storedAt)),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!_canDisposeNormal)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: AppRadius.row),
              child: Text(
                l10n.kitchDisposeSampleLockedBanner(formatSample24hRemaining(remaining)),
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.warning),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (_canDisposeNormal)
                AppFilterChip(
                  label: l10n.kitchSampleOptDisposeNormal,
                  selected: _status == 'disposed_normal',
                  onSelected: (_) => setState(() => _status = 'disposed_normal'),
                ),
              AppFilterChip(
                label: l10n.kitchSampleOptSeal,
                selected: _status == 'investigating',
                onSelected: (_) => setState(() => _status = 'investigating'),
              ),
              AppFilterChip(
                label: l10n.kitchSampleOptLab,
                selected: _status == 'sent_to_lab',
                onSelected: (_) => setState(() => _status = 'sent_to_lab'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: _status == 'disposed_normal' ? l10n.kitchFieldSampleDisposeNote : l10n.kitchFieldSampleSealReason,
            controller: _notesCtrl,
            maxLines: 2,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: _status == 'disposed_normal' ? l10n.kitchBtnConfirmDispose24h : l10n.kitchBtnConfirmUpdateSample,
            icon: Icons.check_circle_outline_rounded,
            variant: _status == 'disposed_normal' ? AppButtonVariant.primary : AppButtonVariant.danger,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
