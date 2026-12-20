import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem, thêm/cập nhật và xóa ánh xạ ID máy chấm công ↔ nhân sự / học sinh.
Future<void> showHrDeviceMappingsSheet(
  BuildContext context, {
  required HrAttendanceBloc bloc,
  required BiometricDevice device,
  required List<QuickLinkCandidate> candidates,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<HrAttendanceBloc>.value(
      value: bloc,
      child: _DeviceMappingsSheet(device: device, candidates: candidates),
    ),
  );
}

class _DeviceMappingsSheet extends StatefulWidget {
  const _DeviceMappingsSheet({required this.device, required this.candidates});

  final BiometricDevice device;
  final List<QuickLinkCandidate> candidates;

  @override
  State<_DeviceMappingsSheet> createState() => _DeviceMappingsSheetState();
}

class _DeviceMappingsSheetState extends State<_DeviceMappingsSheet> {
  final _externalIdCtrl = TextEditingController();
  final _subjectIdCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _subjectType = 'EMPLOYEE';
  QuickLinkCandidate? _selectedCandidate;
  String? _error;
  bool _awaitingSave = false;

  @override
  void dispose() {
    _externalIdCtrl.dispose();
    _subjectIdCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save(HrAttendanceBloc bloc) {
    final extId = _externalIdCtrl.text.trim();
    final subjectId = _selectedCandidate?.effectiveMappingId ?? _subjectIdCtrl.text.trim();
    if (extId.isEmpty || subjectId.isEmpty) {
      setState(() => _error = context.l10n.hrOpsMapValidationErr);
      return;
    }
    setState(() {
      _error = null;
      _awaitingSave = true;
    });
    bloc.add(
      HrDeviceMappingSaved(
        deviceId: widget.device.id,
        externalPersonId: extId,
        subjectType: _selectedCandidate?.subjectType ?? _subjectType,
        subjectId: subjectId,
        displayName: _selectedCandidate?.fullName ?? '',
        note: _noteCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final filteredCandidates = widget.candidates.where((c) => c.subjectType == _subjectType).toList(growable: false);

    return BlocListener<HrAttendanceBloc, HrAttendanceState>(
      listenWhen: (p, c) => p.submitStatus != c.submitStatus,
      listener: (context, state) {
        if (!_awaitingSave) return;
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSave = false;
          _externalIdCtrl.clear();
          _subjectIdCtrl.clear();
          _noteCtrl.clear();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _awaitingSave = false;
            if (state.actionFailure != null) {
              _error = failureMessage(context.l10n, state.actionFailure!);
            }
          });
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.hrOpsMapSheetTitle(widget.device.name),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_error != null) ...[
              Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              const SizedBox(height: AppSpacing.xs),
            ],
            DropdownButtonFormField<String>(
              initialValue: _subjectType,
              decoration: InputDecoration(labelText: l10n.hrOpsMapSubjectTypeLabel),
              items: [
                DropdownMenuItem(value: 'EMPLOYEE', child: Text(l10n.hrOpsMapSubjectEmployee)),
                DropdownMenuItem(value: 'STUDENT', child: Text(l10n.hrOpsMapSubjectStudent)),
              ],
              onChanged: (v) => setState(() {
                _subjectType = v ?? 'EMPLOYEE';
                _selectedCandidate = null;
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.hrOpsMapExternalIdLabel, controller: _externalIdCtrl),
            const SizedBox(height: AppSpacing.xs),
            if (filteredCandidates.isNotEmpty)
              DropdownButtonFormField<QuickLinkCandidate?>(
                initialValue: _selectedCandidate,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.hrOpsMapSelectProfileLabel),
                items: [
                  for (final c in filteredCandidates)
                    DropdownMenuItem(
                      value: c,
                      child: AppReadableText(
                        '${c.fullName} (${c.personCode})',
                        preferSingleLine: true,
                        minSingleLineScale: 0.88,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _selectedCandidate = v),
              )
            else
              AppTextField(label: l10n.hrOpsMapObjectIdLabel, controller: _subjectIdCtrl),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.hrOpsMapNoteLabel, controller: _noteCtrl),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: l10n.hrOpsMapSaveBtn, icon: Icons.add_link_rounded, onPressed: () => _save(bloc)),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.hrOpsMapListHeader, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<HrAttendanceBloc, HrAttendanceState>(
              buildWhen: (p, c) =>
                  p.selectedDeviceId != c.selectedDeviceId ||
                  p.mappingsStatus != c.mappingsStatus ||
                  p.deviceMappings != c.deviceMappings ||
                  p.mappingsFailure != c.mappingsFailure,
              builder: (context, state) {
                if (state.selectedDeviceId == widget.device.id && state.mappingsStatus == LoadStatus.loading) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: AppSkeleton(itemCount: 2, showAvatar: false),
                  );
                }
                if (state.mappingsStatus == LoadStatus.failure || state.selectedDeviceId != widget.device.id) {
                  return AppErrorState(
                    failure: state.mappingsFailure ?? state.actionFailure ?? const UnknownFailure(),
                    compact: true,
                    onRetry: () => bloc.add(HrDeviceMappingsRequested(widget.device.id)),
                  );
                }
                if (state.deviceMappings.isEmpty) {
                  return AppEmptyState(title: l10n.hrOpsMapEmpty, icon: Icons.link_off_rounded);
                }
                return Column(
                  children: [
                    for (final m in state.deviceMappings) ...[
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ID ${m.externalPersonId} → ${m.displayName}',
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${HrStatusDisplay.biometricSubjectLabel(m.subjectType)}'
                                    '${m.personCode.isNotEmpty ? ' · ${m.personCode}' : ''}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppStatusChip(
                              label: m.subjectType == 'STUDENT' ? l10n.hrOpsStudentShort : l10n.hrOpsStaffShort,
                              tone: StatusTone.info,
                              dense: true,
                            ),
                            IconButton(
                              tooltip: l10n.hrOpsMapDeleteBtn,
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                final ok = await showAppConfirmDialog(
                                  context,
                                  title: l10n.hrOpsMapDeleteTitle,
                                  message: l10n.hrOpsMapDeleteMsg(m.externalPersonId, m.displayName),
                                  confirmLabel: l10n.hrOpsMapDeleteBtn,
                                  destructive: true,
                                );
                                if (ok && context.mounted) {
                                  bloc.add(HrDeviceMappingDeleted(deviceId: widget.device.id, mappingId: m.id));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
