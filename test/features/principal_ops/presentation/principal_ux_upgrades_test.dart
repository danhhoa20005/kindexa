import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/app_inputs.dart';
import 'package:school_mobile/core/widgets/app_status_chip.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_alert_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_approval_entities.dart';
import 'package:school_mobile/features/principal_ops/domain/entities/principal_operations_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/bloc/principal_approvals_bloc.dart';
import 'package:school_mobile/features/principal_ops/presentation/pages/principal_approvals_page.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_finance_cards.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_hr_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_kitchen_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/approval_vice_principal_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_classes_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/ops_security_section.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_labels.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApprovalsBloc extends MockBloc<PrincipalApprovalsEvent, PrincipalApprovalsState>
    implements PrincipalApprovalsBloc {}

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const ApprovalsRefreshed());
  });

  test('PrincipalApprovalLabels dịch đầy đủ enum HR, chi vận hành, mua sắm, an ninh và bảng lương', () {
    expect(PrincipalApprovalLabels.staffLeaveType('annual'), 'Nghỉ phép năm');
    expect(PrincipalApprovalLabels.staffLeaveType('sick'), 'Nghỉ ốm');
    expect(PrincipalApprovalLabels.staffLeaveType('unpaid'), 'Nghỉ không lương');
    expect(PrincipalApprovalLabels.staffLeaveType('maternity'), 'Nghỉ thai sản');
    expect(PrincipalApprovalLabels.staffLeaveType('personal'), 'Việc riêng');
    expect(PrincipalApprovalLabels.staffLeaveType('unknown_code'), 'Khác');

    expect(PrincipalApprovalLabels.operatingExpenseCategory('utilities'), 'Điện nước & Tiện ích');
    expect(PrincipalApprovalLabels.operatingExpenseCategory('rent'), 'Mặt bằng');
    expect(PrincipalApprovalLabels.operatingExpenseCategory('maintenance'), 'Bảo trì & Sửa chữa');
    expect(PrincipalApprovalLabels.operatingExpenseCategory('supplies'), 'Vật tư & Văn phòng phẩm');
    expect(PrincipalApprovalLabels.operatingExpenseCategory('marketing'), 'Tuyển sinh & Truyền thông');
    expect(PrincipalApprovalLabels.operatingExpenseCategory('other'), 'Chi khác');

    expect(PrincipalApprovalLabels.procurementCategory('food'), 'Thực phẩm');
    expect(PrincipalApprovalLabels.procurementCategory('ingredients'), 'Thực phẩm');
    expect(PrincipalApprovalLabels.procurementCategory('equipment'), 'Thiết bị');
    expect(PrincipalApprovalLabels.procurementCategory('supplies'), 'Vật tư');
    expect(PrincipalApprovalLabels.procurementCategory('cleaning'), 'Vệ sinh');

    expect(
      PrincipalApprovalLabels.overdueHeadline(
        const OverdueAlertItem(
          id: 't1',
          type: 'task',
          typeLabel: 'Nhiệm vụ (ACCOUNTANT)',
          title: 'Đối soát công nợ tháng 11',
          daysOverdue: 5,
        ),
      ),
      'Nhiệm vụ (Kế toán): Đối soát công nợ tháng 11',
    );
    expect(
      PrincipalApprovalLabels.overdueHeadline(
        const OverdueAlertItem(
          id: 'l1',
          type: 'leave',
          typeLabel: 'Nghỉ phép',
          title: 'Đơn nghỉ phép: Phạm Thị Thu Hà (GVCN)',
          daysOverdue: 2,
        ),
      ),
      'Đơn nghỉ phép: Phạm Thị Thu Hà (GVCN)',
    );
    expect(PrincipalApprovalLabels.ageGroupDisplay('3-4', (r) => '$r tuổi'), '3-4 tuổi');
    expect(PrincipalApprovalLabels.ageGroupDisplay('3-4 tuổi', (r) => '$r tuổi'), '3-4 tuổi');
    expect(PrincipalApprovalLabels.procurementCategory('other'), 'Khác');

    expect(PrincipalApprovalLabels.securityIncidentCategory('unauthorized_person'), 'Người lạ xâm nhập');
    expect(PrincipalApprovalLabels.securityIncidentStatus('open'), ('Mới ghi nhận', StatusTone.warning));
    expect(PrincipalApprovalLabels.securityIncidentStatus('in_progress'), ('Đang xử lý', StatusTone.info));
    expect(PrincipalApprovalLabels.securityIncidentStatus('handed_over'), ('Đã bàn giao', StatusTone.primary));
    expect(PrincipalApprovalLabels.securityIncidentStatus('closed'), ('Đã đóng', StatusTone.success));

    expect(PrincipalApprovalLabels.payrollStatus('draft'), 'Bản nháp');
    expect(PrincipalApprovalLabels.payrollStatus('reviewed'), 'Đã đối soát');
    expect(PrincipalApprovalLabels.payrollStatus('confirmed'), 'Đã xác nhận');
    expect(PrincipalApprovalLabels.payrollStatus('paid'), 'Đã chi trả');
  });

  testWidgets('Các section phê duyệt & an ninh dịch enum tiếng Việt chuẩn (không rò enum tiếng Anh)', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                ApprovalHrSection(
                  currentUserId: 'p1',
                  busy: false,
                  staffLeaves: [
                    StaffLeaveApprovalItem(
                      id: 'l1',
                      employeeCode: 'GV01',
                      employeeName: 'Cô Mai',
                      departmentName: 'Chuyên môn',
                      leaveType: 'annual',
                      startDate: DateTime.utc(2026, 12, 4),
                      endDate: DateTime.utc(2026, 12, 5),
                      totalDays: 2,
                      reason: 'Việc gia đình',
                      status: 'pending',
                    ),
                  ],
                  corrections: const [],
                  onReviewLeave: (_, _) {},
                ),
                ExpenseApprovalCard(
                  item: const OperatingExpenseApprovalItem(
                    id: 'op1',
                    category: 'utilities',
                    payee: 'EVN TP.HCM',
                    description: 'Tiền điện tháng 11',
                    amount: 5400000,
                    status: 'pending',
                    requestedById: 'acc1',
                    requestedByName: 'Kế toán An',
                  ),
                  isSelf: false,
                  busy: false,
                  onApprove: () {},
                  onReject: () {},
                ),
                ApprovalKitchenProcurementSection(
                  currentUserId: 'p1',
                  busy: false,
                  menus: const [],
                  procurementRequests: const [
                    ProcurementRequestApprovalItem(
                      id: 'pr1',
                      category: 'food',
                      urgency: 'normal',
                      requesterName: 'Bếp trưởng Hùng',
                      requesterDepartment: 'Nhà bếp',
                      reason: 'Mua rau củ tuần 49',
                      totalEstimatedCost: 3200000,
                      itemCount: 5,
                      status: 'pending',
                    ),
                  ],
                  onReviewMenu: (_, _) {},
                  onReviewProcurementRequest: (_, _) {},
                ),
                OpsSecuritySection(
                  busy: false,
                  incidents: const [
                    SecurityIncidentItem(
                      id: 'inc1',
                      incidentDate: '2026-12-03',
                      category: 'unauthorized_person',
                      severity: 'serious',
                      location: 'Cổng chính',
                      description: 'Người lạ hỏi vào khu lớp học',
                      status: 'handed_over',
                      reportedByName: 'Bảo vệ Sơn',
                    ),
                  ],
                  onAcknowledgeIncident: (_) {},
                  onCloseIncident: (_) {},
                  onResolveEmergency: (_) {},
                ),
                ParentFeedbackListSection(
                  items: const [
                    ParentFeedbackItem(
                      id: 'fb1',
                      studentName: 'Bé Minh An',
                      className: 'Mầm 1',
                      parentName: 'Phụ huynh Nam',
                      category: 'care',
                      subject: 'Góp ý đã hủy',
                      message: 'Phụ huynh đã thu hồi góp ý',
                      status: 'cancelled',
                    ),
                    ParentFeedbackItem(
                      id: 'fb2',
                      studentName: 'Bé Bảo Ngọc',
                      className: 'Chồi 1',
                      parentName: 'Phụ huynh Hoa',
                      category: 'care',
                      subject: 'Đang theo dõi',
                      message: 'Đang xử lý phản hồi',
                      status: 'in_progress',
                    ),
                    ParentFeedbackItem(
                      id: 'fb3',
                      studentName: 'Bé Gia Bảo',
                      className: 'Lá 1',
                      parentName: 'Phụ huynh Minh',
                      category: 'care',
                      subject: 'Trạng thái lạ',
                      message: 'Kiểm tra fallback',
                      status: 'weird_unknown',
                    ),
                  ],
                  busy: false,
                  onRespond: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nghỉ phép năm'), findsOneWidget);
    expect(find.text('annual'), findsNothing);
    expect(find.textContaining('Điện nước & Tiện ích'), findsOneWidget);
    expect(find.textContaining('utilities'), findsNothing);
    expect(find.textContaining('Thực phẩm · Bếp trưởng Hùng'), findsOneWidget);
    expect(find.textContaining('FOOD'), findsNothing);
    expect(find.text('Cổng chính · Người lạ xâm nhập'), findsOneWidget);
    expect(find.text('Đã bàn giao'), findsOneWidget);
    expect(find.textContaining('unauthorized_person'), findsNothing);
    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.text('Đang xử lý'), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);

    // Chip trạng thái 'cancelled' dùng StatusTone.neutral (không phải danger)
    final cancelledChips = tester
        .widgetList<AppStatusChip>(find.byType(AppStatusChip))
        .where((c) => c.label == 'Đã hủy')
        .toList();
    expect(cancelledChips, isNotEmpty);
    expect(cancelledChips.first.tone, StatusTone.neutral);

    final inProgressChips = tester
        .widgetList<AppStatusChip>(find.byType(AppStatusChip))
        .where((c) => c.label == 'Đang xử lý')
        .toList();
    expect(inProgressChips, isNotEmpty);
    expect(inProgressChips.first.tone, StatusTone.info);
  });

  testWidgets('PrincipalApprovalsView hiển thị AppConflictState bền vững, tìm kiếm nhanh & AppFilterEmptyState', (
    tester,
  ) async {
    final bloc = _MockApprovalsBloc();
    when(() => bloc.state).thenReturn(
      const PrincipalApprovalsState(
        status: LoadStatus.success,
        month: '2026-12',
        principalSegment: PrincipalApprovalSegment.hr,
        writeRecoveryFailure: ConflictFailure(message: 'Phiếu đã đổi phiên bản, vui lòng tải lại'),
        staffLeaves: [
          StaffLeaveApprovalItem(
            id: 'l1',
            employeeCode: 'GV02',
            employeeName: 'Cô Hồng Nhung',
            departmentName: 'Chuyên môn',
            leaveType: 'annual',
            totalDays: 1,
            reason: 'Việc gia đình',
            status: 'pending',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _wrap(
        BlocProvider<PrincipalApprovalsBloc>.value(
          value: bloc,
          child: const PrincipalApprovalsView(isVicePrincipal: false, currentUserId: 'p1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppConflictState), findsOneWidget);
    expect(find.text('Tải lại trạng thái'), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    verify(() => bloc.add(const ApprovalsRefreshed())).called(1);

    expect(find.byType(AppSearchBar), findsOneWidget);
    expect(find.text('Cô Hồng Nhung'), findsOneWidget);

    await tester.enterText(find.byType(AppSearchBar), 'không có ai');
    await tester.pumpAndSettle();
    expect(find.text('Cô Hồng Nhung'), findsNothing);
    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    expect(find.text('Xóa bộ lọc'), findsOneWidget);

    await tester.ensureVisible(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Cô Hồng Nhung'), findsOneWidget);
  });

  testWidgets('OpsClassesSection hiển thị AppFilterEmptyState với nút Xóa bộ lọc khi lọc học sinh rỗng', (
    tester,
  ) async {
    final ctrl = TextEditingController(text: 'Bé XYZ');
    addTearDown(ctrl.dispose);
    var cleared = false;

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SingleChildScrollView(
            child: OpsClassesSection(
              classrooms: const [
                PrincipalClassroom(
                  id: 'c1',
                  name: 'Mầm 1',
                  fullName: 'Lớp Mầm 1',
                  ageGroup: '3-4 tuổi',
                  schoolYear: '2026-2027',
                  campus: 'Chính',
                  maxSize: 25,
                  currentStudents: 20,
                  status: 'active',
                ),
              ],
              students: const [],
              selectedClassroomId: 'c1',
              searchQuery: 'Bé XYZ',
              searchController: ctrl,
              busy: false,
              onSelectClassroomFilter: (_) {},
              onSearchChanged: (_) {},
              onClearStudentFilters: () => cleared = true,
              onAssignHomeroom: (_) {},
              onChangeStudentStatus: (_) {},
              onTransferStudent: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppFilterEmptyState), findsOneWidget);
    expect(find.text('Xóa bộ lọc'), findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    expect(cleared, isTrue);
  });
}
