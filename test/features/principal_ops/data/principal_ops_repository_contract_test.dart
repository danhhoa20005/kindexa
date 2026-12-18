import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_drilldown_repository_impl.dart';
import 'package:school_mobile/features/principal_ops/data/repositories/principal_ops_repository_impl.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late PrincipalOpsRepositoryImpl opsRepo;
  late PrincipalDrilldownRepositoryImpl drillRepo;

  setUp(() {
    api = _MockApiClient();
    opsRepo = PrincipalOpsRepositoryImpl(api);
    drillRepo = PrincipalDrilldownRepositoryImpl(api);
  });

  group('PrincipalOpsRepositoryImpl — Tổng quan, Phê duyệt & Chống gửi đúp (Idempotency / requestId)', () {
    test('Tab 1 & Tab 2: executiveSummary, alerts, emergency resolve, directive requestId & approvals', () async {
      when(
        () => api.get(
          '/reports/executive-summary',
          query: {'month': '2026-12'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'month': '2026-12', 'totalStudents': 120, 'presentToday': 115},
        },
      );
      expect((await opsRepo.getExecutiveSummary(month: '2026-12')).isSuccess, isTrue);

      when(() => api.get('/reports/principal-work', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'pendingLeaves': 2, 'pendingMenus': 1, 'pendingExpenses': 3},
        },
      );
      expect((await opsRepo.getPrincipalWork()).isSuccess, isTrue);

      when(() => api.get('/reports/principal-alerts', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'teacherShortages': const <Object?>[], 'nearExpiryCount': 1},
        },
      );
      expect((await opsRepo.getPrincipalAlerts()).isSuccess, isTrue);

      when(() => api.get('/guard/emergency-mode', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'data': null});
      expect((await opsRepo.getActiveEmergencyMode()).valueOrNull, isNull);

      when(() => api.patch('/guard/emergency-mode/em-1/resolve', body: {'resolutionNote': 'Đã an toàn'}))
          .thenAnswer((_) async => {'message': 'Đã kết thúc khẩn cấp'});
      expect((await opsRepo.resolveEmergencyMode(id: 'em-1', resolutionNote: 'Đã an toàn')).isSuccess, isTrue);

      when(() => api.post('/hr/internal/announcements', body: any(named: 'body'))).thenAnswer((inv) async {
        final body = inv.namedArguments[#body]! as Map<String, Object?>;
        expect((body['requestId']! as String).length, greaterThanOrEqualTo(16));
        expect(body['location'], 'Hội trường A');
        expect(body['eventAt'], isA<String>());
        return {'message': 'Đã gửi chỉ đạo'};
      });
      final sentDirective = await opsRepo.sendInternalAnnouncement(
        category: 'directive',
        priority: 'high',
        title: 'Họp hội đồng tháng 12',
        message: 'Đúng 16h30',
        roles: const ['teacher', 'hr'],
        location: 'Hội trường A',
        eventAt: DateTime.utc(2026, 12, 8, 9, 30),
      );
      expect(sentDirective.isSuccess, isTrue);

      // Finance approvals
      when(
        () => api.get(
          '/hr/payroll',
          query: {'month': 12, 'year': 2026},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'payrolls': [
              {'_id': 'p1', 'employeeName': 'Cô Lan', 'month': 12, 'year': 2026, 'netSalary': 9500000},
            ],
          },
        },
      );
      expect((await opsRepo.getPayrolls(month: 12, year: 2026)).valueOrNull?.single.netSalary, 9500000);

      when(() => api.patch('/hr/payroll/p1/status', body: {'status': 'confirmed'}))
          .thenAnswer((_) async => {'message': 'Đã chốt lương'});
      expect((await opsRepo.confirmPayroll('p1')).isSuccess, isTrue);

      when(() => api.patch('/hr/payroll/p1/reopen', body: {'reason': 'Điều chỉnh phụ cấp'}))
          .thenAnswer((_) async => {'message': 'Đã mở lại'});
      expect((await opsRepo.reopenPayroll(id: 'p1', reason: 'Điều chỉnh phụ cấp')).isSuccess, isTrue);

      when(
        () => api.get(
          '/finance/operating-expense-requests',
          query: {'status': 'active'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'oe1', 'category': 'utilities', 'payee': 'EVN', 'amount': 4500000, 'status': 'pending'},
          ],
        },
      );
      expect((await opsRepo.getOperatingExpenseRequests()).valueOrNull?.single.amount, 4500000);

      when(
        () => api.patch(
          '/finance/operating-expense-requests/oe1/review',
          body: {'decision': 'approved', 'reviewNote': 'Duyệt chi'},
        ),
      ).thenAnswer((_) async => {'message': 'OK'});
      expect(
        (await opsRepo.reviewOperatingExpense(id: 'oe1', decision: 'approved', reviewNote: 'Duyệt chi')).isSuccess,
        isTrue,
      );

      when(
        () => api.get(
          '/finance/refund-requests',
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'rf1', 'invoiceId': 'inv1', 'amount': 800000, 'reason': 'Nghỉ ốm dài ngày'},
          ],
        },
      );
      expect((await opsRepo.getRefundRequests()).valueOrNull?.single.amount, 800000);

      when(
        () => api.patch(
          '/finance/refund-requests/rf1/review',
          body: {'decision': 'rejected', 'reviewNote': 'Thiếu hồ sơ'},
        ),
      ).thenAnswer((_) async => {'message': 'Đã từ chối'});
      expect(
        (await opsRepo.reviewRefundRequest(id: 'rf1', decision: 'rejected', reviewNote: 'Thiếu hồ sơ')).isSuccess,
        isTrue,
      );

      when(() => api.get('/finance/accounting-period/2026-12', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'month': '2026-12', 'status': 'open', 'revision': 2},
        },
      );
      expect((await opsRepo.getAccountingPeriod('2026-12')).valueOrNull?.status, 'open');

      when(() => api.post('/finance/accounting-period/2026-12/close', body: {'reason': 'Chốt sổ tháng'}))
          .thenAnswer((_) async => {'message': 'Closed'});
      expect((await opsRepo.closeAccountingPeriod(month: '2026-12', reason: 'Chốt sổ tháng')).isSuccess, isTrue);

      when(() => api.post('/finance/accounting-period/2026-12/reopen', body: {'reason': 'Bổ sung hóa đơn'}))
          .thenAnswer((_) async => {'message': 'Reopened'});
      expect((await opsRepo.reopenAccountingPeriod(month: '2026-12', reason: 'Bổ sung hóa đơn')).isSuccess, isTrue);

      // HR, Menu & Procurement approvals
      when(
        () => api.get(
          '/hr/leave-requests',
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'sl1', 'employeeName': 'Cô Mai', 'leaveType': 'annual', 'totalDays': 1.5},
          ],
        },
      );
      expect((await opsRepo.getStaffLeaveRequests()).valueOrNull?.single.totalDays, 1.5);

      when(
        () => api.patch(
          '/hr/leave-requests/sl1/review',
          body: {'approved': false, 'rejectionReason': 'Thiếu GV đứng lớp'},
        ),
      ).thenAnswer((_) async => {'message': 'Từ chối'});
      expect(
        (await opsRepo.reviewStaffLeave(id: 'sl1', approved: false, rejectionReason: 'Thiếu GV đứng lớp')).isSuccess,
        isTrue,
      );

      when(() => api.get('/timekeeping/corrections/pending', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'tc1', 'employeeName': 'Thầy Nam', 'requestedTime': '07:30', 'version': 3},
          ],
        },
      );
      expect((await opsRepo.getPendingTimekeepingCorrections()).valueOrNull?.single.version, 3);

      when(() => api.patch('/timekeeping/corrections/tc1/approve', body: {'version': 3, 'reviewNote': 'Đúng camera'}))
          .thenAnswer((_) async => {'message': 'Approved'});
      expect(
        (await opsRepo.approveTimekeepingCorrection(id: 'tc1', version: 3, reviewNote: 'Đúng camera')).isSuccess,
        isTrue,
      );

      when(() => api.patch('/timekeeping/corrections/tc1/reject', body: {'version': 3, 'reviewNote': 'Sai giờ'}))
          .thenAnswer((_) async => {'message': 'Rejected'});
      expect(
        (await opsRepo.rejectTimekeepingCorrection(id: 'tc1', version: 3, reviewNote: 'Sai giờ')).isSuccess,
        isTrue,
      );

      when(
        () => api.get(
          '/nutrition/menus',
          query: {'status': 'pending_approval'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'm1', 'className': 'Mầm 1', 'weekNumber': 12},
          ],
        },
      );
      expect((await opsRepo.getPendingMenus()).valueOrNull?.single.id, 'm1');

      when(() => api.post('/nutrition/menus/m1/approve', body: {'note': 'Thực đơn cân đối'}))
          .thenAnswer((_) async => {'message': 'Approved'});
      expect((await opsRepo.approveMenu(id: 'm1', note: 'Thực đơn cân đối')).isSuccess, isTrue);

      when(() => api.post('/nutrition/menus/m1/return', body: {'reason': 'Giảm đường bữa xế'}))
          .thenAnswer((_) async => {'message': 'Returned'});
      expect((await opsRepo.returnMenu(id: 'm1', reason: 'Giảm đường bữa xế')).isSuccess, isTrue);

      when(
        () => api.get(
          '/nutrition/requests',
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'kr1', 'requestCode': 'YC-1', 'title': 'Thực phẩm tươi', 'totalEstimatedCost': 900000},
          ],
        },
      );
      expect((await opsRepo.getKitchenRequests()).valueOrNull?.single.id, 'kr1');

      when(() => api.put('/nutrition/requests/kr1/approve', body: {'status': 'approved', 'approvalNotes': 'OK'}))
          .thenAnswer((_) async => {'message': 'OK'});
      expect(
        (await opsRepo.reviewKitchenRequest(id: 'kr1', status: 'approved', approvalNotes: 'OK')).isSuccess,
        isTrue,
      );

      when(() => api.get('/procurement/requests', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'pr1', 'status': 'pending', 'reason': 'Vật tư y tế'},
            {'_id': 'pr2', 'status': 'purchased', 'reason': 'Đã mua xong'},
          ],
        },
      );
      // Chỉ giữ hồ sơ pending hoặc approved_l1 trong hàng đợi duyệt
      expect((await opsRepo.getProcurementRequests()).valueOrNull?.map((e) => e.id).toList(), ['pr1']);

      when(() => api.put('/procurement/requests/pr1/approve', body: {'level': 2}))
          .thenAnswer((_) async => {'message': 'Duyệt cấp 2'});
      expect((await opsRepo.reviewProcurementRequest(id: 'pr1', status: 'approved')).isSuccess, isTrue);

      when(
        () => api.put(
          '/procurement/requests/pr1/approve',
          body: {'status': 'rejected', 'rejectionReason': 'Vượt định mức'},
        ),
      ).thenAnswer((_) async => {'message': 'Từ chối'});
      expect(
        (await opsRepo.reviewProcurementRequest(
          id: 'pr1',
          status: 'rejected',
          rejectionReason: 'Vượt định mức',
        )).isSuccess,
        isTrue,
      );
    });

    test('Tab 3, Tab 4 & Drilldown: điều hành lớp/HS (kèm Idempotency-Key chuyển lớp), báo cáo & drilldown', () async {
      when(() => api.get('/classrooms', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'c1', 'name': 'Mầm 1', 'ageGroup': '3-4'},
          ],
        },
      );
      expect((await opsRepo.getClassrooms()).valueOrNull?.single.id, 'c1');

      when(() => api.post('/classrooms', body: any(named: 'body'))).thenAnswer((_) async => {'message': 'Đã tạo lớp'});
      expect(
        (await opsRepo.createClassroom(
          name: 'Chồi 1',
          ageGroup: '4-5',
          maxSize: 25,
          schoolYear: '2026-2027',
          fullName: 'Lớp Chồi 1',
          campus: 'Cơ sở 1',
        )).isSuccess,
        isTrue,
      );

      when(() => api.get('/classrooms/teacher-candidates', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 't1', 'fullName': 'Cô Hương'},
          ],
        },
      );
      expect((await opsRepo.getTeacherCandidates()).valueOrNull?.length, 1);

      when(() => api.put('/classrooms/c1/homeroom-teacher', body: {'teacherId': 't1'}))
          .thenAnswer((_) async => {'message': 'Đã phân công'});
      expect((await opsRepo.assignHomeroomTeacher(classroomId: 'c1', teacherId: 't1')).isSuccess, isTrue);

      when(
        () => api.get(
          '/students',
          query: {'classroomId': 'c1', 'search': 'An', 'status': 'all', 'limit': 60},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé Minh An', 'status': 'studying'},
          ],
        },
      );
      expect((await opsRepo.getStudents(classroomId: 'c1', search: 'An')).valueOrNull?.single.id, 's1');

      when(() => api.patch('/students/s1/status', body: {'status': 'reserved', 'reason': 'Bảo lưu 1 tháng'}))
          .thenAnswer((_) async => {'message': 'OK'});
      expect(
        (await opsRepo.changeStudentStatus(studentId: 's1', status: 'reserved', reason: 'Bảo lưu 1 tháng')).isSuccess,
        isTrue,
      );

      when(
        () => api.post(
          '/students/s1/transfer',
          headers: any(named: 'headers'),
          body: {'toClassroomId': 'c2', 'reason': 'Chuyển theo độ tuổi'},
        ),
      ).thenAnswer((inv) async {
        final headers = inv.namedArguments[#headers]! as Map<String, String>;
        expect(headers['Idempotency-Key']?.length, greaterThanOrEqualTo(16));
        return {'message': 'Đã chuyển lớp'};
      });
      expect(
        (await opsRepo.transferStudent(studentId: 's1', toClassroomId: 'c2', reason: 'Chuyển theo độ tuổi')).isSuccess,
        isTrue,
      );

      when(
        () => api.get(
          '/attendance/leave-requests',
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await opsRepo.getStudentLeaveRequests(status: 'pending')).isSuccess, isTrue);

      when(
        () => api.patch('/attendance/leave-requests/lr1/review', body: {'decision': 'approved', 'reviewNote': 'Duyệt'}),
      ).thenAnswer((_) async => {'message': 'OK'});
      expect(
        (await opsRepo.reviewStudentLeave(id: 'lr1', decision: 'approved', reviewNote: 'Duyệt')).isSuccess,
        isTrue,
      );

      when(
        () => api.get(
          '/parent-feedback',
          query: {'status': 'open'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await opsRepo.getParentFeedback(status: 'open')).isSuccess, isTrue);

      when(
        () => api.patch('/parent-feedback/fb1/respond', body: {'response': 'Cảm ơn phụ huynh', 'status': 'responded'}),
      ).thenAnswer((_) async => {'message': 'OK'});
      expect((await opsRepo.respondParentFeedback(id: 'fb1', response: 'Cảm ơn phụ huynh')).isSuccess, isTrue);

      when(
        () => api.get(
          '/student-profile-change-requests',
          query: {'status': 'pending'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await opsRepo.getProfileChangeRequests(status: 'pending')).isSuccess, isTrue);

      when(
        () => api.patch(
          '/student-profile-change-requests/pr1/review',
          body: {'decision': 'approved', 'reviewNote': 'Đã cập nhật'},
        ),
      ).thenAnswer((_) async => {'message': 'OK'});
      expect(
        (await opsRepo.reviewProfileChangeRequest(
          id: 'pr1',
          decision: 'approved',
          reviewNote: 'Đã cập nhật',
        )).isSuccess,
        isTrue,
      );

      when(() => api.get('/guard/dashboard', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'arrivalsToday': 80, 'visitorsInside': 2},
        },
      );
      expect((await opsRepo.getGuardDashboard()).isSuccess, isTrue);

      when(() => api.get('/guard/incidents', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await opsRepo.getSecurityIncidents()).isSuccess, isTrue);

      when(() => api.patch('/guard/incidents/inc1/acknowledge')).thenAnswer((_) async => {'message': 'Đã tiếp nhận'});
      expect((await opsRepo.acknowledgeIncident('inc1')).isSuccess, isTrue);

      when(() => api.patch('/guard/incidents/inc1', body: {'status': 'closed', 'resolutionNote': 'Đã khắc phục'}))
          .thenAnswer((_) async => {'message': 'Đã đóng'});
      expect((await opsRepo.closeIncident(id: 'inc1', resolutionNote: 'Đã khắc phục')).isSuccess, isTrue);

      // Reports (Tab 4)
      when(
        () => api.get(
          '/reports/accounting-summary',
          query: {'month': '2026-12'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'month': '2026-12',
            'period': '12-2026',
            'invoicePeriod': {
              'count': 45,
              'billed': 180000000,
              'paidToDate': 150000000,
              'remaining': 30000000,
              'overdue': 5000000,
              'byClass': [
                {
                  'className': 'Mầm 1',
                  'invoices': 20,
                  'billed': 80000000,
                  'paidToDate': 70000000,
                  'remaining': 10000000,
                },
              ],
            },
            'payrollPeriod': {'count': 12, 'totalNet': 98000000},
            'cashFlow': {'tuitionIncome': 150000000, 'payrollOutflow': 98000000, 'recordedNet': 52000000},
          },
        },
      );
      final accSummary = await opsRepo.getAccountingSummary('2026-12');
      expect(accSummary.valueOrNull?.billed, 180000000);
      expect(accSummary.valueOrNull?.byClass.single.className, 'Mầm 1');

      when(
        () => api.get(
          '/reports/finance',
          query: {'period': '12-2026'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'period': '12-2026',
            'totalInvoices': 45,
            'totalAmount': 180000000,
            'totalPaid': 150000000,
            'totalRemaining': 30000000,
            'statusCounts': {'paid': 38, 'partial': 4, 'unpaid': 3},
          },
        },
      );
      expect((await opsRepo.getFinanceReport('12-2026')).valueOrNull?.paidCount, 38);

      when(
        () => api.get(
          '/reports/class-quality',
          query: {'startDate': '2026-12-01', 'endDate': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'period': {'startDate': '2026-12-01', 'endDate': '2026-12-08'},
            'classes': [
              {
                'classroomId': 'c1',
                'className': 'Mầm 1',
                'totalEnrolled': 20,
                'attendance': {'attendanceRate': '96%', 'schoolDaysCount': 6, 'presentCount': 115},
                'careSummary': {'totalCareReports': 6, 'flaggedNotesCount': 0},
                'parentFeedback': {'total': 2, 'pending': 0},
              },
            ],
          },
        },
      );
      expect(
        (await opsRepo.getClassQualityReport(
          startDate: '2026-12-01',
          endDate: '2026-12-08',
        )).valueOrNull?.classes.single.attendanceRateLabel,
        '96%',
      );

      when(
        () => api.get(
          '/guard/reports',
          query: {'startDate': '2026-12-01', 'endDate': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'totals': {'arrivals': 420, 'pickups': 415, 'otpPickups': 8},
          },
        },
      );
      expect((await opsRepo.getGuardReport(startDate: '2026-12-01', endDate: '2026-12-08')).valueOrNull?.pickups, 415);

      when(
        () => api.get(
          '/hr/audit',
          query: {'fromDate': '2026-12-01', 'toDate': '2026-12-08', 'page': 1},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'rows': [
              {'_id': 'au1', 'actorName': 'Hiệu trưởng', 'action': 'CONFIRM_PAYROLL', 'category': 'payroll'},
            ],
          },
        },
      );
      expect(
        (await opsRepo.getHrAudit(fromDate: '2026-12-01', toDate: '2026-12-08')).valueOrNull?.single.action,
        'CONFIRM_PAYROLL',
      );

      when(
        () => api.get(
          '/attendance/reports/absence',
          query: {'startDate': '2026-12-01', 'endDate': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'totals': {'absent': 3, 'permitted': 5, 'late': 2},
            'students': [
              {'studentName': 'Bé An', 'className': 'Mầm 1', 'absent': 1, 'permitted': 2, 'late': 0, 'total': 3},
            ],
          },
        },
      );
      expect(
        (await opsRepo.getAbsenceReport(startDate: '2026-12-01', endDate: '2026-12-08')).valueOrNull?.totalPermitted,
        5,
      );

      when(
        () => api.get(
          '/nutrition/servings/daily',
          query: {'date': '2026-12-08'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            'dateKey': '2026-12-08',
            'totalEnrolledStudents': 120,
            'totalStudentsPresent': 115,
            'totalRecommendedServings': 115,
            'classBreakdown': [
              {
                'className': 'Mầm 1',
                'totalEnrolledStudents': 20,
                'actualPresentStudents': 19,
                'recommendedServings': 19,
              },
            ],
          },
        },
      );
      expect((await opsRepo.getDailyServings('2026-12-08')).valueOrNull?.totalPresent, 115);

      // Drilldown repository
      when(() => api.get('/nutrition/menus/m1')).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'm1',
            'className': 'Mầm 1',
            'days': [
              {
                'dayOfWeek': 'monday',
                'breakfast': {'dishName': 'Cháo yến mạch'},
                'lunch': {
                  'mainDishes': [
                    {'dishName': 'Cá hồi áp chảo'},
                  ],
                },
              },
            ],
          },
        },
      );
      expect((await drillRepo.getMenuDetail('m1')).valueOrNull?.days.single.breakfast, ['Cháo yến mạch']);

      when(() => api.get('/reports/principal-decisions', query: {'limit': 20})).thenAnswer(
        (_) async => {
          'data': [
            {'id': 'dec1', 'type': 'payroll', 'title': 'Duyệt lương T12', 'status': 'confirmed'},
          ],
        },
      );
      expect((await drillRepo.getPrincipalDecisions(limit: 20)).valueOrNull?.single.id, 'dec1');

      when(() => api.patch('/guard/incidents/inc1/management-instruction', body: {'note': 'Kiểm tra khóa cổng phụ'}))
          .thenAnswer(
            (_) async => {
              'data': {'_id': 'inc1', 'status': 'in_progress'},
            },
          );
      expect((await drillRepo.addIncidentInstruction(id: 'inc1', note: 'Kiểm tra khóa cổng phụ')).isSuccess, isTrue);

      when(() => api.get('/reports/class/c1', query: {'date': '2026-12-08'})).thenAnswer(
        (_) async => {
          'data': {
            'className': 'Mầm 1',
            'totalStudents': 20,
            'present': 19,
            'details': [
              {'studentId': 's1', 'studentName': 'Bé An', 'status': 'present'},
            ],
          },
        },
      );
      expect(
        (await drillRepo.getClassAttendanceReport(classroomId: 'c1', date: '2026-12-08')).valueOrNull?.present,
        19,
      );

      when(() => api.get('/hr/staffing', query: {'date': '2026-12-08'})).thenAnswer(
        (_) async => {
          'data': {'date': '2026-12-08', 'classrooms': const <Object?>[]},
        },
      );
      expect((await drillRepo.getHrStaffingSnapshot(date: '2026-12-08')).isSuccess, isTrue);

      when(() => api.get('/timekeeping/daily', query: {'date': '2026-12-08'})).thenAnswer(
        (_) async => {
          'data': {
            'date': '2026-12-08',
            'rows': [
              {
                'employeeId': 'e1',
                'employeeName': 'Cô Lan',
                'shift': {'name': 'Ca sáng', 'startTime': '07:00', 'endTime': '16:30'},
                'record': {'status': 'on_time', 'isLate': false},
              },
            ],
          },
        },
      );
      expect((await drillRepo.getDailyTimekeeping(date: '2026-12-08')).valueOrNull?.rows.length, 1);

      when(() => api.get('/finance/debts', query: {'limit': 50, 'period': '12-2026'})).thenAnswer(
        (_) async => {
          'data': const <Object?>[],
          'summary': {'totalDebt': 0, 'overdueDebt': 0},
        },
      );
      expect((await drillRepo.getFinanceDebts(period: '12-2026')).isSuccess, isTrue);

      when(() => api.get('/nutrition/servings/operations', query: {'date': '2026-12-08'}))
          .thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await drillRepo.getMealServingOperations(date: '2026-12-08')).isSuccess, isTrue);

      when(() => api.get('/nutrition/servings/reconciliation', query: {'date': '2026-12-08'})).thenAnswer(
        (_) async => {
          'data': {'dateKey': '2026-12-08'},
        },
      );
      expect((await drillRepo.getKitchenReconciliation(date: '2026-12-08')).isSuccess, isTrue);

      when(() => api.get('/nutrition/inventory/alerts')).thenAnswer((_) async => {'data': const <String, Object?>{}});
      expect((await drillRepo.getInventoryAlerts()).isSuccess, isTrue);

      when(() => api.get('/reports', query: {'limit': 30, 'reportType': 'monthly'}))
          .thenAnswer((_) async => {'data': const <Object?>[]});
      expect((await drillRepo.getSavedReports(reportType: 'monthly')).isSuccess, isTrue);

      when(() => api.get('/reports/rep1')).thenAnswer(
        (_) async => {
          'data': {'_id': 'rep1', 'title': 'Báo cáo tháng 12'},
        },
      );
      expect((await drillRepo.getSavedReportDetail('rep1')).isSuccess, isTrue);

      when(() => api.get('/hr/internal', query: {'announcementPage': 1})).thenAnswer(
        (_) async => {
          'data': {'announcements': const <Object?>[]},
        },
      );
      expect((await drillRepo.getInternalAnnouncements()).isSuccess, isTrue);

      when(() => api.get('/hr/internal/announcements/ann1/receipts')).thenAnswer(
        (_) async => {
          'data': {'totalRecipients': 10, 'readCount': 8, 'recipients': const <Object?>[]},
        },
      );
      expect((await drillRepo.getAnnouncementReceipts('ann1')).isSuccess, isTrue);

      // Fail-closed khi báo cáo tài chính trả tiền lẻ float
      when(
        () => api.get(
          '/reports/finance',
          query: {'period': '01-2027'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'period': '01-2027', 'totalAmount': 123.45},
        },
      );
      expect((await opsRepo.getFinanceReport('01-2027')).failureOrNull, isA<MalformedResponseFailure>());
    });
  });
}
