import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_sheets.dart';

/// Thẻ bước 1: nhập thông tin người đón hộ và gửi OTP tới phụ huynh (`POST /pickups/pickup-otp`).
class GuardOtpRequestCard extends StatelessWidget {
  const GuardOtpRequestCard({
    super.key,
    required this.students,
    required this.selectedStudentId,
    this.selectedStudent,
    required this.onSelectStudent,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.relationCtrl,
    required this.idLast4Ctrl,
    required this.plateCtrl,
    required this.busy,
    this.readOnly = false,
    required this.onSubmit,
    this.studentError,
    this.nameError,
    this.phoneError,
    this.onFieldChanged,
  });

  final List<GuardStudentSummary> students;
  final String selectedStudentId;
  final GuardStudentSummary? selectedStudent;
  final ValueChanged<GuardStudentSummary> onSelectStudent;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController relationCtrl;
  final TextEditingController idLast4Ctrl;
  final TextEditingController plateCtrl;
  final bool busy;
  final bool readOnly;
  final VoidCallback onSubmit;
  final String? studentError;
  final String? nameError;
  final String? phoneError;
  final VoidCallback? onFieldChanged;

  GuardStudentSummary? _resolveSelected() {
    if (selectedStudent != null && selectedStudent!.id == selectedStudentId) {
      return selectedStudent;
    }
    for (final s in students) {
      if (s.id == selectedStudentId) return s;
    }
    return students.isNotEmpty && selectedStudentId.isEmpty ? students.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final resolved = _resolveSelected();
    final bloc = context.read<GuardGatePickupBloc>();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.guardOtpStep1Title, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            button: true,
            enabled: !busy && !readOnly,
            label: l10n.guardSelectStudentField,
            value: resolved == null ? '' : '${resolved.fullName} (${resolved.className})',
            child: InkWell(
              borderRadius: AppRadius.input,
              onTap: busy || readOnly
                  ? null
                  : () async {
                      final picked = await showGuardOtpStudentPickerSheet(
                        context,
                        bloc: bloc,
                        selectedId: resolved?.id ?? selectedStudentId,
                      );
                      if (picked != null) {
                        onSelectStudent(picked);
                      }
                    },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.guardSelectStudentField,
                  errorText: studentError,
                  prefixIcon: const Icon(Icons.child_care_rounded),
                  suffixIcon: const Icon(Icons.manage_search_rounded),
                ),
                isEmpty: resolved == null,
                child: resolved == null
                    ? Text(
                        l10n.guardArrivalSearchHint,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      )
                    : Text(
                        '${resolved.fullName} (${resolved.className})'
                        '${resolved.studentCode.isEmpty ? '' : ' · ${resolved.studentCode}'}',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardOtpProxyNameField,
            controller: nameCtrl,
            errorText: nameError,
            onChanged: onFieldChanged == null ? null : (_) => onFieldChanged!(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardOtpProxyPhoneField,
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            errorText: phoneError,
            onChanged: onFieldChanged == null ? null : (_) => onFieldChanged!(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardPickerRelationField, controller: relationCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardOtpIdLast4Field,
            controller: idLast4Ctrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardOtpPlateField,
            controller: plateCtrl,
            textCapitalization: TextCapitalization.characters,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOtpSendBtn,
            icon: Icons.sms_outlined,
            loading: busy,
            onPressed: busy || readOnly ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

/// Mở bảng chọn học sinh có tìm kiếm thời gian thực & phân trang tải thêm (`S-15`)
/// cho bước gửi OTP đón hộ của Bảo vệ (`GET /guard/students?search=...&page=...`).
Future<GuardStudentSummary?> showGuardOtpStudentPickerSheet(
  BuildContext context, {
  required GuardGatePickupBloc bloc,
  required String selectedId,
}) {
  return showAppBottomSheet<GuardStudentSummary>(
    context,
    builder: (_) => BlocProvider<GuardGatePickupBloc>.value(
      value: bloc,
      child: _GuardOtpStudentPickerSheet(selectedId: selectedId),
    ),
  );
}

class _GuardOtpStudentPickerSheet extends StatefulWidget {
  const _GuardOtpStudentPickerSheet({required this.selectedId});

  final String selectedId;

  @override
  State<_GuardOtpStudentPickerSheet> createState() => _GuardOtpStudentPickerSheetState();
}

class _GuardOtpStudentPickerSheetState extends State<_GuardOtpStudentPickerSheet> {
  late final TextEditingController _searchCtrl;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<GuardGatePickupBloc>().state.searchQuery;
    _searchCtrl = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      context.read<GuardGatePickupBloc>().add(GuardGateStudentSearchChanged(raw.trim()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
          builder: (context, state) {
            final bloc = context.read<GuardGatePickupBloc>();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.guardSelectStudentField,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AppSearchBar(controller: _searchCtrl, hint: l10n.guardArrivalSearchHint, onChanged: _onQueryChanged),
                const SizedBox(height: AppSpacing.xs),
                if (state.studentsLoading)
                  const Flexible(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: AppSkeleton(itemCount: 3),
                      ),
                    ),
                  )
                else if (state.students.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: AppEmptyState(
                      icon: Icons.person_search_rounded,
                      title: l10n.guardQuickSearchEmptyTitle,
                      message: state.searchQuery.isNotEmpty
                          ? l10n.guardArrivalEmptySearchMsg
                          : l10n.guardOtpNoStudentsHint,
                    ),
                  )
                else
                  Flexible(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 100 &&
                            state.studentsHasMore &&
                            !state.studentsLoadingMore) {
                          bloc.add(GuardGateStudentSearchChanged(state.searchQuery, loadMore: true));
                        }
                        return false;
                      },
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: state.students.length + (state.studentsHasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          if (index >= state.students.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                              child: AppButton(
                                label: l10n.guardLoadMore,
                                icon: Icons.expand_more_rounded,
                                variant: AppButtonVariant.outlined,
                                loading: state.studentsLoadingMore,
                                onPressed: state.studentsLoadingMore
                                    ? null
                                    : () => bloc.add(GuardGateStudentSearchChanged(state.searchQuery, loadMore: true)),
                              ),
                            );
                          }
                          final student = state.students[index];
                          final selected = student.id == widget.selectedId;
                          return ListTile(
                            minVerticalPadding: AppSpacing.xs,
                            selected: selected,
                            leading: Icon(
                              selected ? Icons.check_circle_rounded : Icons.person_outline_rounded,
                              color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                            ),
                            title: Text(
                              '${student.fullName} (${student.className})',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                            subtitle: student.studentCode.isEmpty ? null : Text(student.studentCode),
                            onTap: () => Navigator.of(context).pop(student),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Thẻ bước 2: nhập mã OTP 6 chữ số để xác thực (`POST /pickups/pickup-otp/:id/verify`).
class GuardOtpVerifyCard extends StatelessWidget {
  const GuardOtpVerifyCard({
    super.key,
    required this.challenge,
    required this.otpCtrl,
    required this.busy,
    this.readOnly = false,
    required this.onVerify,
    required this.onReset,
    this.errorText,
    this.onChanged,
  });

  final GuardPickupOtpChallenge challenge;
  final TextEditingController otpCtrl;
  final bool busy;
  final bool readOnly;
  final VoidCallback onVerify;
  final VoidCallback onReset;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.guardOtpStep2Title, style: theme.textTheme.titleSmall),
            trailing: AppStatusChip(label: l10n.guardOtpWaitingChip, tone: StatusTone.warning, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${l10n.guardOtpPickerPhoneLine(challenge.phoneLast4)}'
            '${challenge.expiresAt == null ? '' : l10n.guardOtpExpiresAtSuffix(Formatters.time(challenge.expiresAt))}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.guardOtpSixDigitsField,
            controller: otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            errorText: errorText,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOtpVerifyBtn,
            icon: Icons.lock_open_rounded,
            loading: busy,
            onPressed: busy || readOnly ? null : onVerify,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.guardOtpNewRequestBtn,
            variant: AppButtonVariant.text,
            onPressed: busy || readOnly ? null : onReset,
          ),
        ],
      ),
    );
  }
}

/// Thẻ lịch đón OTP đã được xác thực — cho phép mở sheet đối chiếu & bàn giao trẻ ngay.
class GuardVerifiedOtpPickupCard extends StatelessWidget {
  const GuardVerifiedOtpPickupCard({
    super.key,
    required this.record,
    required this.bloc,
    required this.busy,
    this.readOnly = false,
  });

  final GuardPickupRecord record;
  final GuardGatePickupBloc bloc;
  final bool busy;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.guardOtpValidCardTitle(record.studentName), style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.guardOtpProxyPickerLine(record.picker.fullName), style: theme.textTheme.bodySmall),
            trailing: AppStatusChip(label: l10n.guardOtpVerifiedChip, tone: StatusTone.success, dense: true),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardOtpConfirmNowBtn,
            icon: Icons.verified_user_rounded,
            loading: busy,
            onPressed: busy || readOnly
                ? null
                : () => showGuardConfirmPickupSheet(
                    context,
                    bloc: bloc,
                    record: record,
                    isStudentAbsent: record.isStudentAbsent,
                  ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.guardOtpResetBtn,
            variant: AppButtonVariant.text,
            onPressed: busy || readOnly ? null : () => bloc.add(const GuardGateOtpReset()),
          ),
        ],
      ),
    );
  }
}
