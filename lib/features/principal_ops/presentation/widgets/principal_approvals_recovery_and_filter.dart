import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_approvals_state.dart';
import 'principal_approval_labels.dart';

/// Kiểm tra lỗi thao tác phê duyệt có cần biểu ngữ đối soát bền vững hay không.
bool isPrincipalWriteRecoveryFailure(Failure? failure) =>
    failure is TimeoutFailure ||
    failure is NetworkFailure ||
    failure is MalformedResponseFailure ||
    failure is ConflictFailure;

/// Biểu ngữ khôi phục bền vững ở đầu trang Phê duyệt khi gặp timeout, mất mạng hoặc xung đột 409.
class PrincipalWriteRecoveryBanner extends StatelessWidget {
  const PrincipalWriteRecoveryBanner({super.key, required this.failure, required this.onReload});

  final Failure? failure;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final err = failure;
    if (!isPrincipalWriteRecoveryFailure(err)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final isVi = l10n.localeName.startsWith('vi');

    if (err is ConflictFailure) {
      final detail = isVi ? err.message?.trim() : null;
      return AppConflictState(
        title: l10n.prinRecoveryConflictTitle,
        message: (detail != null && detail.isNotEmpty) ? detail : l10n.prinRecoveryConflictMessage,
        reloadLabel: l10n.prinReloadStatus,
        onReload: onReload,
      );
    }

    final detail = isVi ? err?.message?.trim() : null;
    return AppUnknownWriteState(
      title: l10n.prinRecoveryUnknownTitle,
      message: (detail != null && detail.isNotEmpty)
          ? l10n.prinRecoveryUnknownWithDetail(detail)
          : l10n.prinRecoveryUnknownMessage,
      reconcileLabel: l10n.prinReloadStatus,
      onReconcile: onReload,
    );
  }
}

/// Bộ lọc tìm kiếm nhanh phía client cho các hàng đợi trong Trung tâm Phê duyệt (< 5 giây tìm hồ sơ).
abstract final class PrincipalApprovalsFilter {
  static bool _matches(String query, List<String> fields) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(q));
  }

  static List<PayrollApprovalItem> payrolls(List<PayrollApprovalItem> items, String query) => items
      .where((p) => _matches(query, [p.employeeName, p.employeeCode, p.departmentName, p.payrollRole]))
      .toList(growable: false);

  static List<OperatingExpenseApprovalItem> expenses(List<OperatingExpenseApprovalItem> items, String query) => items
      .where(
        (e) => _matches(query, [
          e.payee,
          e.requestedByName,
          e.description,
          e.category,
          PrincipalApprovalLabels.operatingExpenseCategory(e.category),
        ]),
      )
      .toList(growable: false);

  static List<RefundApprovalItem> refunds(List<RefundApprovalItem> items, String query) => items
      .where((r) => _matches(query, [r.studentName, r.className, r.requestedByName, r.reason, r.period]))
      .toList(growable: false);

  static List<StaffLeaveApprovalItem> staffLeaves(List<StaffLeaveApprovalItem> items, String query) => items
      .where(
        (l) => _matches(query, [
          l.employeeName,
          l.reason,
          l.leaveType,
          PrincipalApprovalLabels.staffLeaveType(l.leaveType),
        ]),
      )
      .toList(growable: false);

  static List<TimekeepingCorrectionItem> corrections(List<TimekeepingCorrectionItem> items, String query) => items
      .where(
        (c) => _matches(query, [
          c.employeeName,
          c.reason,
          c.adjustmentType,
          PrincipalApprovalLabels.adjustmentType(c.adjustmentType),
        ]),
      )
      .toList(growable: false);

  static List<WeeklyMenuApprovalItem> menus(List<WeeklyMenuApprovalItem> items, String query) => items
      .where(
        (m) =>
            _matches(query, [m.className, m.createdByName, m.schoolYear, PureL10n.pPrinWeekSearchTerm(m.weekNumber)]),
      )
      .toList(growable: false);

  static List<KitchenRequestApprovalItem> kitchenRequests(List<KitchenRequestApprovalItem> items, String query) =>
      items.where((k) => _matches(query, [k.requestCode, k.title, k.requestedByName])).toList(growable: false);

  static List<ProcurementRequestApprovalItem> procurements(List<ProcurementRequestApprovalItem> items, String query) =>
      items
          .where(
            (p) => _matches(query, [
              p.requesterName,
              p.requesterDepartment,
              p.reason,
              p.category,
              PrincipalApprovalLabels.procurementCategory(p.category),
            ]),
          )
          .toList(growable: false);

  static List<StudentLeaveItem> studentLeaves(List<StudentLeaveItem> items, String query) => items
      .where((s) => _matches(query, [s.studentName, s.className, s.requesterName, s.reason]))
      .toList(growable: false);

  static List<ParentFeedbackItem> parentFeedbacks(List<ParentFeedbackItem> items, String query) => items
      .where((f) => _matches(query, [f.studentName, f.className, f.parentName, f.subject, f.message]))
      .toList(growable: false);

  static List<ProfileChangeRequestItem> profileChanges(List<ProfileChangeRequestItem> items, String query) => items
      .where((p) => _matches(query, [p.studentName, p.className, p.requesterName, p.changedFields.join(' ')]))
      .toList(growable: false);
}

/// Dải thống kê số lượng hồ sơ chờ duyệt theo từng phân mục của Hiệu trưởng / Phó Hiệu trưởng.
class PrincipalApprovalsStatStrip extends StatelessWidget {
  const PrincipalApprovalsStatStrip({super.key, required this.isVicePrincipal, required this.state});

  final bool isVicePrincipal;
  final PrincipalApprovalsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    if (isVicePrincipal) {
      final leaveCount = state.staffLeaves.length + state.studentLeaves.where((e) => e.status == 'pending').length;
      final parentCount =
          state.parentFeedbacks.where((e) => e.status != 'closed').length +
          state.profileChanges.where((e) => e.status == 'pending').length;
      return HnStatStrip(
        items: [
          HnStatItem(
            label: l10n.prinTabMenus,
            value: '${state.menus.length}',
            accentColor: state.menus.isNotEmpty ? sem.warning : sem.success,
          ),
          HnStatItem(
            label: l10n.prinTabLeaves,
            value: '$leaveCount',
            accentColor: leaveCount > 0 ? sem.warning : sem.success,
          ),
          HnStatItem(
            label: l10n.prinTabParentsStudents,
            value: '$parentCount',
            accentColor: parentCount > 0 ? sem.info : sem.success,
          ),
        ],
      );
    }

    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => HnStatStrip(
        items: [
          HnStatItem(
            label: l10n.prinFilterPayroll,
            value: '${state.payrolls.where((p) => p.status == 'reviewed').length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: l10n.prinFilterExpense,
            value: '${state.operatingExpenses.where((e) => e.status == 'pending').length}',
            accentColor: sem.danger,
          ),
          HnStatItem(
            label: l10n.prinFilterRefund,
            value: '${state.refunds.where((r) => r.status == 'pending').length}',
            accentColor: sem.info,
          ),
        ],
      ),
      PrincipalApprovalSegment.hr => HnStatStrip(
        items: [
          HnStatItem(label: l10n.prinTabLeaves, value: '${state.staffLeaves.length}', accentColor: sem.warning),
          HnStatItem(
            label: l10n.prinFilterTimekeeping,
            value: '${state.timekeepingCorrections.length}',
            accentColor: sem.info,
          ),
          HnStatItem(
            label: l10n.prinStatTotalPending,
            value: '${state.staffLeaves.length + state.timekeepingCorrections.length}',
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
      PrincipalApprovalSegment.kitchen => HnStatStrip(
        items: [
          HnStatItem(label: l10n.prinTabMenus, value: '${state.menus.length}', accentColor: sem.success),
          HnStatItem(
            label: l10n.prinFilterKitchenReq,
            value: '${state.kitchenRequests.length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: l10n.prinFilterProcurement,
            value: '${state.procurementRequests.length}',
            accentColor: sem.info,
          ),
        ],
      ),
    };
  }
}

/// Dải chip lọc danh mục/độ ưu tiên trong từng phân mục của Trung tâm Phê duyệt (`PR02`).
class PrincipalApprovalsSubFilterBar extends StatelessWidget {
  const PrincipalApprovalsSubFilterBar({
    super.key,
    required this.isVicePrincipal,
    required this.state,
    required this.selected,
    required this.onChanged,
  });

  final bool isVicePrincipal;
  final PrincipalApprovalsState state;
  final String selected;
  final ValueChanged<String> onChanged;

  List<(String, String)> _options(AppLocalizations l10n) {
    if (isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalApprovalSegment.menus => [('all', l10n.prinFilterAll), ('urgent', l10n.prinFilterHasAllergy)],
        VicePrincipalApprovalSegment.leaves => [
          ('all', l10n.prinFilterAll),
          ('leave', l10n.prinFilterTeachers),
          ('student', l10n.prinStatStudents),
        ],
        VicePrincipalApprovalSegment.parents => [
          ('all', l10n.prinFilterAll),
          ('feedback', l10n.prinFilterFeedback),
          ('profile', l10n.prinStatProfileChanges),
        ],
      };
    }
    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => [
        ('all', l10n.prinFilterAll),
        ('payroll', l10n.prinFilterPayroll),
        ('expense', l10n.prinFilterExpense),
        ('refund', l10n.prinFilterRefund),
      ],
      PrincipalApprovalSegment.hr => [
        ('all', l10n.prinFilterAll),
        ('leave', l10n.prinTabLeaves),
        ('correction', l10n.prinFilterTimekeeping),
      ],
      PrincipalApprovalSegment.kitchen => [
        ('all', l10n.prinFilterAll),
        ('menu', l10n.prinTabMenus),
        ('kitchen', l10n.prinFilterKitchenReq),
        ('procurement', l10n.prinFilterProcurement),
        ('urgent', l10n.prinFilterUrgentAllergy),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final opts = _options(context.l10n);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (key, label) in opts) ...[
            AppFilterChip(label: label, selected: selected == key, onSelected: (_) => onChanged(key)),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}
