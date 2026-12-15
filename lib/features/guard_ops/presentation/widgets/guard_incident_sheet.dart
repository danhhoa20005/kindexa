import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_safety_bloc.dart';

/// Danh mục loại sự cố an ninh (khớp 100% `SecurityIncident.category`).
Map<String, String> get guardIncidentCategories => {
  'unauthorized_person': PureL10n.pGuardIncidentCatUnauthorized(),
  'invalid_picker': PureL10n.pGuardIncidentCatInvalidPicker(),
  'child_safety': PureL10n.pGuardIncidentCatChildSafety(),
  'accident': PureL10n.pGuardIncidentCatAccident(),
  'lost_property': PureL10n.pGuardIncidentCatLostProperty(),
  'equipment': PureL10n.pGuardIncidentCatEquipment(),
  'fire': PureL10n.pGuardIncidentCatFire(),
  'traffic': PureL10n.pGuardIncidentCatTraffic(),
  'other': PureL10n.pGuardIncidentCatOther(),
};

/// Cảnh báo ứng cứu tại chỗ bắt buộc hiển thị trên G09 và thẻ kích hoạt khẩn cấp.
String get kGuardOnSiteEmergencyNotice => PureL10n.pGuardOnSiteEmergencyNotice();

/// **G09 — Bottom sheet báo cáo sự cố an ninh mới** (`POST /guard/incidents`).
///
/// Hỗ trợ mở từ cả Tab 4 ([bloc]) lẫn Tab 1 G01 Home ([onSubmit]).
Future<void> showGuardCreateIncidentSheet(
  BuildContext context, {
  GuardSafetyBloc? bloc,
  ValueChanged<CreateGuardIncidentParams>? onSubmit,
}) {
  assert(bloc != null || onSubmit != null, 'Either bloc or onSubmit must be provided for G09');
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateIncidentSheetBody(bloc: bloc, onSubmit: onSubmit),
  );
}

class _CreateIncidentSheetBody extends StatefulWidget {
  const _CreateIncidentSheetBody({this.bloc, this.onSubmit});

  final GuardSafetyBloc? bloc;
  final ValueChanged<CreateGuardIncidentParams>? onSubmit;

  @override
  State<_CreateIncidentSheetBody> createState() => _CreateIncidentSheetBodyState();
}

class _CreateIncidentSheetBodyState extends State<_CreateIncidentSheetBody> {
  final _locationCtrl = TextEditingController(text: PureL10n.pGuardDefaultIncidentLocation());
  final _descCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();

  String _category = 'unauthorized_person';
  String _severity = 'normal';
  bool _submitted = false;
  bool _awaitingSubmit = false;
  String? _error;

  @override
  void dispose() {
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_awaitingSubmit || (widget.bloc?.state.unknownOutcome ?? false)) return;
    final l10n = context.l10n;
    if (_locationCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty) {
      setState(() {
        _submitted = true;
        _error = l10n.commonRequiredField;
      });
      return;
    }
    final params = CreateGuardIncidentParams(
      category: _category,
      severity: _severity,
      location: _locationCtrl.text,
      description: _descCtrl.text,
      actionTaken: _actionCtrl.text,
    );
    if (widget.onSubmit != null) {
      widget.onSubmit!(params);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitted = false;
      _error = null;
      _awaitingSubmit = true;
    });
    widget.bloc?.add(GuardIncidentCreated(params));
  }

  Widget _buildForm(
    BuildContext context, {
    required bool busy,
    bool unknownOutcome = false,
    VoidCallback? onReconcile,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardReportIncidentSheetTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          if (unknownOutcome && onReconcile != null) ...[
            AppUnknownWriteState(
              title: l10n.guardUnknownOutcomeTitle,
              message: l10n.guardUnknownOutcomeFallback,
              reconcileLabel: l10n.guardReloadStatusBtn,
              onReconcile: onReconcile,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.local_hospital_outlined,
            title: l10n.guardOnSiteEmergencyAlertTitle,
            message: kGuardOnSiteEmergencyNotice,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.guardIncidentCategoryField),
            items: [
              for (final entry in guardIncidentCategories.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: busy
                ? null
                : (v) {
                    if (v != null) setState(() => _category = v);
                  },
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _severity,
            decoration: InputDecoration(labelText: l10n.guardIncidentSeverityField),
            items: [
              DropdownMenuItem(value: 'normal', child: Text(l10n.guardIncidentSeverityNormalOpt)),
              DropdownMenuItem(value: 'serious', child: Text(l10n.guardIncidentSeveritySeriousOpt)),
              DropdownMenuItem(value: 'emergency', child: Text(l10n.guardIncidentSeverityEmergencyOpt)),
            ],
            onChanged: busy
                ? null
                : (v) {
                    if (v != null) setState(() => _severity = v);
                  },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentLocationField,
            controller: _locationCtrl,
            enabled: !busy,
            errorText: _submitted && _locationCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_submitted || _error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentDescField,
            controller: _descCtrl,
            enabled: !busy,
            maxLines: 3,
            maxLength: 2000,
            errorText: _submitted && _descCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_submitted || _error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardIncidentActionTakenLabel,
            controller: _actionCtrl,
            enabled: !busy,
            maxLines: 2,
            maxLength: 1000,
          ),
          if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.guardIncidentSubmitBtn,
            icon: Icons.report_problem_outlined,
            variant: _severity == 'normal' ? AppButtonVariant.primary : AppButtonVariant.danger,
            loading: busy,
            onPressed: (busy || unknownOutcome) ? null : _handleSubmit,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) {
      return _buildForm(context, busy: false);
    }
    final l10n = context.l10n;
    return BlocConsumer<GuardSafetyBloc, GuardSafetyState>(
      bloc: bloc,
      listenWhen: (a, b) => _awaitingSubmit && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSubmit = false;
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          if (state.unknownOutcome) {
            setState(() {
              _awaitingSubmit = false;
              _error = null;
            });
            return;
          }
          final fail = state.submitFailure;
          final msg = fail != null ? failureMessage(l10n, fail) : l10n.errorServer;
          final codeSuffix = (fail?.code != null && fail!.code!.isNotEmpty) ? ' [${fail.code}]' : '';
          setState(() {
            _awaitingSubmit = false;
            _error = '$msg$codeSuffix';
          });
        }
      },
      builder: (context, state) {
        final busy = _awaitingSubmit && state.submitStatus == SubmitStatus.submitting;
        return _buildForm(
          context,
          busy: busy,
          unknownOutcome: state.unknownOutcome,
          onReconcile: () {
            bloc.add(const GuardSafetyRefreshed());
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}
