import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_otp_cards.dart';
import 'guard_pickup_sheets.dart';

/// Phân đoạn 3 của Tab 2: Kiểm tra mã QR đón trẻ (`POST /guard/qr/resolve`) và
/// tạo / xác thực mã OTP đón hộ (`POST /pickups/pickup-otp`, `.../verify`).
class GuardQrOtpTab extends StatefulWidget {
  const GuardQrOtpTab({super.key, required this.state, this.readOnly = false});

  final GuardGatePickupState state;
  final bool readOnly;

  @override
  State<GuardQrOtpTab> createState() => _GuardQrOtpTabState();
}

class _GuardQrOtpTabState extends State<GuardQrOtpTab> {
  final _qrCtrl = TextEditingController();
  final _pickerNameCtrl = TextEditingController();
  final _pickerPhoneCtrl = TextEditingController();
  final _pickerRelationCtrl = TextEditingController();
  final _pickerIdLast4Ctrl = TextEditingController();
  final _pickerPlateCtrl = TextEditingController();
  final _otpCodeCtrl = TextEditingController();

  String _selectedStudentId = '';
  GuardStudentSummary? _selectedStudent;
  bool _qrSubmitted = false;
  bool _otpRequestSubmitted = false;
  bool _otpVerifySubmitted = false;

  @override
  void dispose() {
    _qrCtrl.dispose();
    _pickerNameCtrl.dispose();
    _pickerPhoneCtrl.dispose();
    _pickerRelationCtrl.dispose();
    _pickerIdLast4Ctrl.dispose();
    _pickerPlateCtrl.dispose();
    _otpCodeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardGatePickupBloc>();
    final state = widget.state;
    final theme = Theme.of(context);
    final students = state.students;
    if (_selectedStudentId.isEmpty && students.isNotEmpty) {
      _selectedStudentId = students.first.id;
      _selectedStudent = students.first;
    } else if (_selectedStudent == null && _selectedStudentId.isNotEmpty) {
      for (final s in students) {
        if (s.id == _selectedStudentId) {
          _selectedStudent = s;
          break;
        }
      }
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          title: l10n.guardOtpSectionTitle,
          message: l10n.guardOtpFirstGuideNote,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.ptUpGuardLegacyCodeLookupTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.guardQrCardSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.guardQrInputLabel,
                controller: _qrCtrl,
                hint: l10n.guardQrInputHint,
                prefixIcon: Icons.qr_code_scanner_rounded,
                textCapitalization: TextCapitalization.characters,
                errorText: _qrSubmitted && _qrCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: (_) {
                  if (_qrSubmitted) setState(() {});
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.guardQrCheckBtn,
                icon: Icons.search_rounded,
                loading: state.isSubmitting,
                onPressed: state.isSubmitting
                    ? null
                    : () {
                        if (_qrCtrl.text.trim().isEmpty) {
                          setState(() => _qrSubmitted = true);
                          return;
                        }
                        setState(() => _qrSubmitted = false);
                        bloc.add(GuardGateQrResolved(_qrCtrl.text));
                      },
              ),
              if (state.qrResult != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _QrResultCard(
                  result: state.qrResult!,
                  bloc: bloc,
                  busy: state.isSubmitting,
                  readOnly: widget.readOnly || state.unknownOutcome,
                ),
              ],
            ],
          ),
        ),
        AppSectionHeader(title: l10n.guardOtpSectionTitle),
        if (state.verifiedOtpPickup != null)
          GuardVerifiedOtpPickupCard(
            record: state.verifiedOtpPickup!,
            bloc: bloc,
            busy: state.isSubmitting,
            readOnly: widget.readOnly || state.unknownOutcome,
          )
        else if (state.otpChallenge != null)
          GuardOtpVerifyCard(
            challenge: state.otpChallenge!,
            otpCtrl: _otpCodeCtrl,
            busy: state.isSubmitting,
            readOnly: widget.readOnly || state.unknownOutcome,
            errorText: _otpVerifySubmitted && _otpCodeCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onChanged: (_) {
              if (_otpVerifySubmitted) setState(() {});
            },
            onVerify: () {
              if (_otpCodeCtrl.text.trim().isEmpty) {
                setState(() => _otpVerifySubmitted = true);
                return;
              }
              setState(() => _otpVerifySubmitted = false);
              bloc.add(GuardGateOtpVerified(challengeId: state.otpChallenge!.challengeId, otp: _otpCodeCtrl.text));
            },
            onReset: () {
              _otpCodeCtrl.clear();
              setState(() => _otpVerifySubmitted = false);
              bloc.add(const GuardGateOtpReset());
            },
          )
        else
          GuardOtpRequestCard(
            students: students,
            selectedStudentId: _selectedStudentId,
            selectedStudent: _selectedStudent,
            onSelectStudent: (s) => setState(() {
              _selectedStudentId = s.id;
              _selectedStudent = s;
            }),
            nameCtrl: _pickerNameCtrl,
            phoneCtrl: _pickerPhoneCtrl,
            relationCtrl: _pickerRelationCtrl,
            idLast4Ctrl: _pickerIdLast4Ctrl,
            plateCtrl: _pickerPlateCtrl,
            busy: state.isSubmitting,
            readOnly: widget.readOnly || state.unknownOutcome,
            studentError: _otpRequestSubmitted && _selectedStudentId.isEmpty ? l10n.commonRequiredField : null,
            nameError: _otpRequestSubmitted && _pickerNameCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            phoneError: _otpRequestSubmitted && _pickerPhoneCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
            onFieldChanged: () {
              if (_otpRequestSubmitted) setState(() {});
            },
            onSubmit: () {
              if (_selectedStudentId.isEmpty ||
                  _pickerNameCtrl.text.trim().isEmpty ||
                  _pickerPhoneCtrl.text.trim().isEmpty) {
                setState(() => _otpRequestSubmitted = true);
                showLucianPopupToast(context, message: l10n.commonRequiredField, tone: LucianToastTone.warning);
                return;
              }
              setState(() => _otpRequestSubmitted = false);
              bloc.add(
                GuardGateOtpRequested(
                  GuardRequestOtpParams(
                    studentId: _selectedStudentId,
                    fullName: _pickerNameCtrl.text,
                    phone: _pickerPhoneCtrl.text,
                    relationship: _pickerRelationCtrl.text,
                    identityCardLast4: _pickerIdLast4Ctrl.text,
                    vehiclePlate: _pickerPlateCtrl.text,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _QrResultCard extends StatelessWidget {
  const _QrResultCard({required this.result, required this.bloc, required this.busy, this.readOnly = false});

  final GuardQrResolveResult result;
  final GuardGatePickupBloc bloc;
  final bool busy;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (result.isPickup && result.pickup != null) {
      final rec = result.pickup!;
      return Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer, borderRadius: AppRadius.input),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCardHeader(
              title: Text(l10n.guardQrPickupResultTitle(rec.studentName), style: theme.textTheme.titleSmall),
              subtitle: Text(
                '${l10n.guardPickerPrefix(rec.picker.fullName)} · ${rec.className}',
                style: theme.textTheme.bodySmall,
              ),
              trailing: AppStatusChip(label: l10n.guardQrValidChip, tone: StatusTone.success, dense: true),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardVerifyConfirmHandoverBtn,
              icon: Icons.verified_user_rounded,
              loading: busy,
              onPressed: busy || readOnly ? null : () => showGuardConfirmPickupSheet(context, bloc: bloc, record: rec),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer, borderRadius: AppRadius.input),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(result.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text('${result.studentCode} · ${result.className}', style: theme.textTheme.bodySmall),
            trailing: AppStatusChip(
              label: result.gateStatus == 'arrival'
                  ? l10n.guardGateStatusArrived
                  : result.gateStatus == 'departure'
                  ? l10n.statusConfirmed
                  : l10n.guardGateStatusNotRecorded,
              tone: result.gateStatus == 'arrival' ? StatusTone.info : StatusTone.neutral,
              dense: true,
            ),
          ),
          if (result.gateStatus == 'not_recorded') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardRecordArrivalBtn,
              icon: Icons.login_rounded,
              loading: busy,
              onPressed: busy || readOnly
                  ? null
                  : () => bloc.add(
                      GuardGateArrivalRecorded(
                        studentId: result.studentId,
                        studentName: result.studentName,
                        method: 'qr',
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
