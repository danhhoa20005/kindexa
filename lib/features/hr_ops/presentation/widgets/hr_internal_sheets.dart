import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';

/// Mở bottom sheet phát hành bảng công tháng (`POST /hr/internal/timesheets`) với **Lucian #462**.
Future<({String employeeId, String period})?> showHrPublishTimesheetSheet(
  BuildContext context, {
  required List<HrActiveStaffRef> employees,
  required String defaultPeriod,
}) {
  return showAppBottomSheet<({String employeeId, String period})>(
    context,
    builder: (_) => _PublishTimesheetSheet(employees: employees, defaultPeriod: defaultPeriod),
  );
}

/// Mở bottom sheet gửi thông báo nội bộ (`POST /hr/internal/announcements`) với **Lucian #438**.
///
/// SECURITY: Chỉ cung cấp loại thông báo HR được phép (`general`, `meeting`, `shift`)
/// và cố định mức độ ưu tiên `normal` (tránh 403 từ backend).
Future<InternalAnnouncementInput?> showHrSendAnnouncementSheet(BuildContext context) {
  return showAppBottomSheet<InternalAnnouncementInput>(context, builder: (_) => const _SendAnnouncementSheet());
}

class _PublishTimesheetSheet extends StatefulWidget {
  const _PublishTimesheetSheet({required this.employees, required this.defaultPeriod});

  final List<HrActiveStaffRef> employees;
  final String defaultPeriod;

  @override
  State<_PublishTimesheetSheet> createState() => _PublishTimesheetSheetState();
}

class _PublishTimesheetSheetState extends State<_PublishTimesheetSheet> {
  late String? _employeeId = widget.employees.isNotEmpty ? widget.employees.first.employeeId : null;
  late final _periodCtrl = TextEditingController(text: widget.defaultPeriod);

  @override
  void dispose() {
    _periodCtrl.dispose();
    super.dispose();
  }

  String? _validationError(AppLocalizations l10n) {
    final period = _periodCtrl.text.trim();
    if (_employeeId == null || !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(period)) {
      return l10n.hrOpsPubTsValidationErr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final err = _validationError(l10n);
    return SingleChildScrollView(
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
            l10n.hrOpsPubTsTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            title: l10n.hrOpsPubTsRuleTitle,
            message: l10n.hrOpsPubTsRuleMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.employees.isEmpty)
            Text(l10n.hrOpsPubTsNoStaff)
          else ...[
            DropdownButtonFormField<String>(
              initialValue: _employeeId,
              decoration: InputDecoration(labelText: l10n.hrOpsPubTsStaffLabel),
              items: [
                for (final e in widget.employees)
                  DropdownMenuItem(value: e.employeeId, child: Text('${e.fullName} (${e.employeeCode})')),
              ],
              onChanged: (v) => setState(() => _employeeId = v),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.hrOpsPubTsPeriodLabel,
              controller: _periodCtrl,
              hint: '2026-11',
              errorText: err,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            LucianSlideConfirm(
              label: l10n.hrOpsPubTsSlideLabel,
              confirmedLabel: l10n.hrOpsPubTsSlideDone,
              enabled: err == null,
              onConfirmed: () {
                if (_validationError(context.l10n) != null) return;
                Navigator.of(context).pop((employeeId: _employeeId!, period: _periodCtrl.text.trim()));
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SendAnnouncementSheet extends StatefulWidget {
  const _SendAnnouncementSheet();

  @override
  State<_SendAnnouncementSheet> createState() => _SendAnnouncementSheetState();
}

class _SendAnnouncementSheetState extends State<_SendAnnouncementSheet> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  late final String _requestId = generateIdempotencyKey();
  String _category = HrAnnouncementGuard.allowedCategories.first;
  final Set<String> _selectedRoles = {'teacher'};
  DateTime? _eventAt;
  String? _error;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickEventAt() async {
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentSchool = _eventAt == null ? null : SchoolTime.toSchool(_eventAt!);
    final date = await pickAppDate(
      context,
      initial: currentSchool ?? DateTime(today.year, today.month, today.day + 1),
      first: today,
      last: DateTime(today.year + 1, today.month, today.day),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentSchool ?? now.add(const Duration(hours: 2))),
    );
    if (time == null || !mounted) return;
    setState(() => _eventAt = SchoolTime.fromSchoolWallClock(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _submit() {
    final l10n = context.l10n;
    if (_titleCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      setState(() => _error = l10n.hrOpsSendAnnErrContent);
      return;
    }
    if (_selectedRoles.isEmpty) {
      setState(() => _error = l10n.hrOpsSendAnnErrRoles);
      return;
    }
    if (HrAnnouncementGuard.requiresEventAt(_category) &&
        (_eventAt == null || !_eventAt!.isAfter(DateTime.now().toUtc()))) {
      setState(() => _error = l10n.hrOpsSendAnnErrEventAt);
      return;
    }
    Navigator.of(context).pop(
      InternalAnnouncementInput(
        category: _category,
        priority: HrAnnouncementGuard.allowedPriority,
        title: _titleCtrl.text.trim(),
        message: _messageCtrl.text.trim(),
        roles: _selectedRoles.toList(growable: false),
        location: _locationCtrl.text.trim(),
        eventAt: _eventAt,
        requestId: _requestId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final needsEvent = HrAnnouncementGuard.requiresEventAt(_category);
    return SingleChildScrollView(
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
            l10n.hrOpsSendAnnTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            LucianInlineAlert(tone: LucianAlertTone.danger, title: l10n.hrOpsSendAnnMissingInfo, message: _error!),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.hrOpsSendAnnCategoryLabel),
            items: [
              for (final cat in HrAnnouncementGuard.allowedCategories)
                DropdownMenuItem(value: cat, child: Text(HrAnnouncementGuard.categoryLabel(cat))),
            ],
            onChanged: (v) => setState(() => _category = v ?? 'general'),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsSendAnnTitleLabel, controller: _titleCtrl, maxLength: 160),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.hrOpsSendAnnBodyLabel, controller: _messageCtrl, maxLines: 3, maxLength: 2000),
          if (needsEvent) ...[
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: _pickEventAt,
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _eventAt == null
                    ? l10n.hrOpsSendAnnPickEventAt
                    : l10n.hrOpsCommEventAtPrefix(Formatters.dateTime(_eventAt)),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.hrOpsSendAnnLocationLabel, controller: _locationCtrl),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.hrOpsSendAnnRecipientsLabel, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final role in HrAnnouncementGuard.targetRoleOptions)
                FilterChip(
                  label: Text(HrHierarchyGuard.roleLabel(role)),
                  selected: _selectedRoles.contains(role),
                  onSelected: (sel) => setState(() => sel ? _selectedRoles.add(role) : _selectedRoles.remove(role)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(label: l10n.hrOpsSendAnnTitle, icon: Icons.send_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}
