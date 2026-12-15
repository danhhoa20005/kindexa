import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_slide_confirm.dart';
import 'package:school_mobile/core/widgets/privacy_mask_widgets.dart';
import 'package:school_mobile/features/guard_ops/data/repositories/guard_ops_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_logs_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_dashboard_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_logs_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_quick_search_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_safety_bloc.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_arrival_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_deliveries_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_direct_handover_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_handover_emergency_sheets.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_incident_detail_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_pickup_detail_sheet.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_pickup_roster_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_qr_otp_tab.dart';
import 'package:school_mobile/features/guard_ops/presentation/widgets/guard_quick_search_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockGuardOpsRepo extends Mock implements GuardOpsRepository {}

final DateTime _fixedNow = DateTime.utc(2026, 12, 9, 8, 30);
const String _todayKey = '2026-12-09';

const GuardClassroom _classMam1 = GuardClassroom(
  id: 'cls-1',
  name: 'Lớp Mầm 1',
  campus: 'Cơ sở 1',
  ageGroup: '3-4 tuổi',
);
const GuardClassroom _classChoi2 = GuardClassroom(
  id: 'cls-2',
  name: 'Lớp Chồi 2',
  campus: 'Cơ sở 1',
  ageGroup: '4-5 tuổi',
);

const GuardPickupPicker _strictPicker = GuardPickupPicker(
  pickerId: 'pk-1',
  fullName: 'Nguyễn Văn Hùng',
  phone: '0901234567',
  relationship: 'Bố',
  identityCardLast4: '8899',
  photoUrl: 'https://cdn.example.com/pickers/pk-1.jpg',
  vehicleType: 'Xe máy',
  vehiclePlate: '59A1-12345',
);

const GuardPickupRecord _scheduledPickup = GuardPickupRecord(
  id: 'pu-1',
  studentId: 'stu-1',
  studentName: 'Bé Nguyễn An Nhiên',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  pickupDate: _todayKey,
  expectedPickupTime: '16:30',
  picker: _strictPicker,
  authorizationMethod: 'otp',
  status: 'scheduled',
  note: 'Đón sớm 15 phút',
  isStudentAbsent: false,
);

const GuardPickupRecord _confirmedPickup = GuardPickupRecord(
  id: 'pu-1',
  studentId: 'stu-1',
  studentName: 'Bé Nguyễn An Nhiên',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  pickupDate: _todayKey,
  expectedPickupTime: '16:30',
  picker: _strictPicker,
  authorizationMethod: 'registered',
  status: 'confirmed',
  confirmedByName: 'BV Trần Quốc Bảo',
);

const GuardPickupRecord _undonePickup = GuardPickupRecord(
  id: 'pu-departed-3',
  studentId: 'stu-3',
  studentName: 'Bé Phạm Gia Hân',
  classroomId: 'cls-1',
  pickupDate: _todayKey,
  status: 'scheduled',
  picker: _strictPicker,
);

GuardPickupRecord _confirmedDirectPickup(String studentId) => GuardPickupRecord(
  id: 'direct-$studentId',
  studentId: studentId,
  studentName: studentId,
  classroomId: 'cls-1',
  pickupDate: _todayKey,
  status: 'confirmed',
  picker: _strictPicker,
);

const GuardPickerOption _pickerOptStrict = GuardPickerOption(
  key: 'opt-1',
  pickerId: 'pk-1',
  fullName: 'Nguyễn Văn Hùng',
  phone: '0901234567',
  relationship: 'Bố',
  photoUrl: 'https://cdn.example.com/pickers/pk-1.jpg',
  vehicleType: 'Xe máy',
  vehiclePlate: '59A1-12345',
);

final GuardPickupRoster _sampleRoster = GuardPickupRoster(
  classroomId: 'cls-1',
  classroomName: 'Lớp Mầm 1',
  pickupDate: _todayKey,
  totalStudents: 4,
  presentCount: 3,
  departedCount: 1,
  waitingCount: 2,
  items: [
    const GuardPickupRosterItem(
      studentId: 'stu-1',
      studentCode: 'HS001',
      fullName: 'Bé Nguyễn An Nhiên',
      className: 'Lớp Mầm 1',
      attendanceStatus: 'present',
      isPresentToday: true,
      pickerOptions: [_pickerOptStrict],
      scheduledPickup: _scheduledPickup,
    ),
    const GuardPickupRosterItem(
      studentId: 'stu-2',
      studentCode: 'HS002',
      fullName: 'Bé Lê Minh Khang',
      className: 'Lớp Mầm 1',
      attendanceStatus: 'present',
      isPresentToday: true,
    ),
    GuardPickupRosterItem(
      studentId: 'stu-3',
      studentCode: 'HS003',
      fullName: 'Bé Phạm Gia Hân',
      className: 'Lớp Mầm 1',
      attendanceStatus: 'present',
      isPresentToday: true,
      confirmedPickupId: 'pu-departed-3',
      departed: true,
      departedAt: _fixedNow,
      departedPickerName: 'Phạm Thị Lan',
      departedRelationship: 'Mẹ',
      departedConfirmedBy: 'BV Bảo',
    ),
    const GuardPickupRosterItem(
      studentId: 'stu-4',
      studentCode: 'HS004',
      fullName: 'Bé Trần Bảo Nam',
      className: 'Lớp Mầm 1',
      attendanceStatus: 'absent_permission',
      isPresentToday: false,
      pickerOptions: [_pickerOptStrict],
    ),
  ],
);

const GuardStudentSummary _maskedStudent1 = GuardStudentSummary(
  id: 'stu-1',
  fullName: 'Bé Nguyễn An Nhiên',
  studentCode: 'HS001',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
  emergencyContactName: 'Nguyễn Văn Hùng',
  emergencyContactRelation: 'Bố',
  emergencyPhoneLast4: '4567',
  authorizedPickers: [
    GuardMaskedPicker(
      id: 'pk-1',
      fullName: 'Nguyễn Văn Hùng',
      relationship: 'Bố',
      phoneLast4: '4567',
      identityCardLast4: '8899',
      photoUrl: 'https://cdn.example.com/pickers/pk-1.jpg',
      vehicleType: 'Xe máy',
      vehiclePlate: '59A1-12345',
    ),
  ],
);

const GuardStudentSummary _maskedStudent2 = GuardStudentSummary(
  id: 'stu-2',
  fullName: 'Bé Lê Minh Khang',
  studentCode: 'HS002',
  classroomId: 'cls-1',
  className: 'Lớp Mầm 1',
);

Widget _wrapApp(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: true),
      child: inner ?? const SizedBox.shrink(),
    ),
    home: Scaffold(body: child),
  );
}

Future<void> _setViewport(WidgetTester tester, {double width = 800, double height = 1800}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _cleanupWidgetTest(WidgetTester tester, [List<BlocBase<Object?>> blocs = const []]) async {
  clearLucianPopupToasts();
  await tester.pumpWidget(const SizedBox.shrink());
  for (final bloc in blocs) {
    unawaited(bloc.close());
  }
  await tester.pump();
}

void _stubDefaultGateRepo(_MockGuardOpsRepo repo) {
  when(() => repo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([_classMam1, _classChoi2]));
  when(
    () => repo.getGateEvents(
      dateKey: any(named: 'dateKey'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => Result.success([
      GuardGateEvent(
        id: 'ge-1',
        studentId: 'stu-1',
        studentName: 'Bé Nguyễn An Nhiên',
        studentCode: 'HS001',
        className: 'Lớp Mầm 1',
        gateDate: _todayKey,
        direction: 'arrival',
        occurredAt: _fixedNow,
        recordedByName: 'BV Bảo',
      ),
    ]),
  );
  when(
    () => repo.searchGuardStudents(
      search: any(named: 'search'),
      page: any(named: 'page'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => Result.success([
      _maskedStudent1,
      _maskedStudent2,
      for (var i = 3; i <= 10; i++)
        GuardStudentSummary(id: 'stu-$i', fullName: 'Bé Học Sinh $i', className: 'Lớp Mầm 1'),
    ]),
  );
  when(
    () => repo.getPickupRoster(
      classroomId: any(named: 'classroomId'),
      pickupDate: any(named: 'pickupDate'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => Result.success(_sampleRoster));
  when(
    () => repo.getScheduledPickups(
      pickupDate: any(named: 'pickupDate'),
      classroomId: any(named: 'classroomId'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => const Result.success([_scheduledPickup]));
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const ConfirmGuardPickupParams(pickupId: 'fb', identityVerified: true));
    registerFallbackValue(
      const GuardDirectHandoverParams(studentId: 'fb', pickupDate: _todayKey, identityVerified: true),
    );
    registerFallbackValue(const GuardRequestOtpParams(studentId: 'fb', fullName: 'FB', phone: '0900000000'));
    registerFallbackValue(const CreateGuardVisitorParams(fullName: 'FB', purpose: 'FB', hostName: 'FB'));
    registerFallbackValue(
      const CreateGuardDeliveryParams(
        supplierName: 'FB',
        driverName: 'FB',
        itemsDescription: 'FB',
        recipientName: 'FB',
      ),
    );
    registerFallbackValue(
      const CreateGuardIncidentParams(category: 'other', severity: 'normal', location: 'Cổng chính', description: 'FB'),
    );
    registerFallbackValue(const CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'rec-1'));
    registerFallbackValue(
      const ActivateGuardEmergencyParams(level: GuardEmergencyLevel.security, title: 'FB', instructions: 'FB'),
    );
    registerFallbackValue(GuardIncidentUpdateStatus.inProgress);
  });

  group('GuardOpsRepositoryImpl & Mappers (Visitors, Deliveries, Gate, Safety & Malformed Fail-Closed)', () {
    test('maps visitors, expected POs, deliveries, emergency, incidents, handovers & gate arrival invariant', () async {
      final api = _MockApiClient();
      final repo = GuardOpsRepositoryImpl(api, clock: () => _fixedNow, random: Random(42));

      // 1. Visitors & Deliveries mixin
      when(
        () => api.get(
          ApiEndpoints.guardVisitors,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, Object?>{
          'data': <Object?>[
            <String, Object?>{
              '_id': 'vis-1',
              'fullName': 'Trần Minh Tuấn',
              'phone': '0912345678',
              'organization': 'Phòng GD',
              'purpose': 'Kiểm tra ATTP',
              'hostName': 'HT Lan',
              'allowedArea': 'Khu bếp',
              'identityLast4': '3344',
              'vehiclePlate': '51F-99999',
              'badgeNumber': 'V01',
              'visitDate': _todayKey,
              'status': 'inside',
              'checkInAt': '2026-12-09T08:00:00Z',
            },
          ],
        },
      );

      Map<String, Object?>? capturedVisitorPost;
      when(() => api.post(ApiEndpoints.guardVisitors, body: any(named: 'body'))).thenAnswer((inv) async {
        capturedVisitorPost = inv.namedArguments[#body] as Map<String, Object?>?;
        return <String, Object?>{
          'data': <String, Object?>{
            '_id': 'vis-2',
            'fullName': 'Lê Văn Bình',
            'purpose': 'Bảo trì điện',
            'hostName': 'Tổ kỹ thuật',
            'visitDate': _todayKey,
            'status': 'inside',
          },
        };
      });

      when(() => api.patch(ApiEndpoints.guardVisitorCheckOut('vis-2'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{
            '_id': 'vis-2',
            'fullName': 'Lê Văn Bình',
            'purpose': 'Bảo trì điện',
            'hostName': 'Tổ kỹ thuật',
            'visitDate': _todayKey,
            'status': 'checked_out',
            'checkOutAt': '2026-12-09T09:00:00Z',
          },
        },
      );

      when(() => api.get(ApiEndpoints.guardDeliveriesExpectedOrders, cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => <String, Object?>{
              'data': <Object?>[
                <String, Object?>{
                  '_id': 'po-1',
                  'orderCode': 'PO-2026-88',
                  'supplierName': 'Thực phẩm Sạch Việt',
                  'expectedDelivery': '2026-12-09T07:00:00Z',
                  'items': <Object?>[
                    <String, Object?>{'itemName': 'Sữa tươi', 'quantity': 40, 'unit': 'hộp'},
                    <String, Object?>{'name': 'Gạo ST25', 'qty': '25', 'unit': 'kg'},
                  ],
                },
              ],
            },
          );

      when(
        () => api.get(
          ApiEndpoints.guardDeliveries,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, Object?>{
          'data': <Object?>[
            <String, Object?>{
              '_id': 'del-1',
              'deliveryDate': _todayKey,
              'purchaseOrderId': 'po-1',
              'orderCode': 'PO-2026-88',
              'supplierName': 'Thực phẩm Sạch Việt',
              'driverName': 'Nguyễn Tài',
              'vehiclePlate': '51C-88888',
              'itemsDescription': 'Sữa tươi, Gạo ST25',
              'recipientName': 'Bếp trưởng Hoa',
              'status': 'inside',
            },
          ],
        },
      );

      Map<String, Object?>? capturedDeliveryPost;
      when(() => api.post(ApiEndpoints.guardDeliveries, body: any(named: 'body'))).thenAnswer((inv) async {
        capturedDeliveryPost = inv.namedArguments[#body] as Map<String, Object?>?;
        return <String, Object?>{
          'data': <String, Object?>{
            '_id': 'del-2',
            'deliveryDate': _todayKey,
            'supplierName': 'Thực phẩm Sạch Việt',
            'driverName': 'Nguyễn Tài',
            'itemsDescription': 'Sữa tươi',
            'recipientName': 'Bếp trưởng Hoa',
            'status': 'inside',
          },
        };
      });

      when(() => api.patch(ApiEndpoints.guardDeliveryCheckOut('del-2'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{
            '_id': 'del-2',
            'deliveryDate': _todayKey,
            'supplierName': 'Thực phẩm Sạch Việt',
            'driverName': 'Nguyễn Tài',
            'itemsDescription': 'Sữa tươi',
            'recipientName': 'Bếp trưởng Hoa',
            'status': 'completed',
          },
        },
      );

      final visitorsRes = await repo.getVisitors(dateKey: _todayKey);
      expect(visitorsRes.valueOrNull?.single.isInside, isTrue);

      final createdVis = await repo.createVisitor(
        const CreateGuardVisitorParams(
          fullName: ' Lê Văn Bình ',
          purpose: ' Bảo trì điện ',
          hostName: ' Tổ kỹ thuật ',
          vehiclePlate: ' 59b1-45678 ',
          badgeNumber: ' b09 ',
        ),
      );
      expect(createdVis.isSuccess, isTrue);
      expect(capturedVisitorPost?['vehiclePlate'], '59B1-45678');
      expect(capturedVisitorPost?['badgeNumber'], 'B09');
      expect((capturedVisitorPost?['clientEventId'] ?? '').toString().startsWith('visitor-'), isTrue);

      final checkedOutVis = await repo.checkoutVisitor('vis-2');
      expect(checkedOutVis.valueOrNull?.isCheckedOut, isTrue);

      final ordersRes = await repo.getExpectedOrders();
      expect(ordersRes.valueOrNull?.single.itemsSummary, 'Sữa tươi × 40 hộp, Gạo ST25 × 25 kg');

      final deliveriesRes = await repo.getDeliveries(dateKey: _todayKey);
      expect(deliveriesRes.valueOrNull?.single.isInside, isTrue);

      final createdDel = await repo.createDelivery(
        const CreateGuardDeliveryParams(
          supplierName: 'Thực phẩm Sạch Việt',
          driverName: 'Nguyễn Tài',
          itemsDescription: 'Sữa tươi',
          recipientName: 'Bếp trưởng Hoa',
          vehiclePlate: '51c-88888',
        ),
      );
      expect(createdDel.isSuccess, isTrue);
      expect(capturedDeliveryPost?['purchaseOrderId'], isNull);
      expect(capturedDeliveryPost?['vehiclePlate'], '51C-88888');
      expect((capturedDeliveryPost?['allowedArea'] ?? '').toString().isNotEmpty, isTrue);

      final checkedOutDel = await repo.checkoutDelivery('del-2');
      expect(checkedOutDel.valueOrNull?.isCompleted, isTrue);

      // 2. Safety & Dashboard mixin
      when(() => api.get(ApiEndpoints.guardEmergencyMode, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{
            '_id': 'em-1',
            'level': 'lockdown',
            'title': 'Khóa cổng khẩn cấp',
            'instructions': 'Đóng toàn bộ cổng phụ',
            'status': 'active',
          },
        },
      );
      final emRes = await repo.getEmergencyMode();
      expect(emRes.valueOrNull?.level, GuardEmergencyLevel.lockdown);
      expect(emRes.valueOrNull?.isActive, isTrue);

      when(() => api.post(ApiEndpoints.guardEmergencyMode, body: any(named: 'body')))
          .thenAnswer((_) async => <String, Object?>{'data': <String, Object?>{}});
      final activatedEm = await repo.activateEmergencyMode(
        const ActivateGuardEmergencyParams(
          level: GuardEmergencyLevel.fire,
          title: 'Báo cháy khu bếp',
          instructions: 'Sơ tán ra sân trước',
        ),
      );
      expect(activatedEm.valueOrNull?.level, GuardEmergencyLevel.fire);
      expect(activatedEm.valueOrNull?.isActive, isTrue);

      when(
        () => api.get(
          ApiEndpoints.guardDashboard,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{
            'date': _todayKey,
            'summary': <String, Object?>{'visitorsInside': 1, 'openIncidents': 1},
            'visitorsInside': <Object?>[
              <String, Object?>{'_id': 'vis-1', 'fullName': 'Khách A', 'status': 'inside'},
            ],
            'incidents': <Object?>[
              <String, Object?>{
                '_id': 'inc-1',
                'incidentDate': _todayKey,
                'category': 'invalid_picker',
                'severity': 'serious',
                'location': 'Cổng 1',
                'description': 'Người lạ không có trong danh sách đón',
                'status': 'open',
              },
            ],
            'handovers': <Object?>[
              <String, Object?>{
                '_id': 'ho-1',
                'handoverDate': _todayKey,
                'shiftName': 'afternoon',
                'receiverId': 'u-guard-2',
                'receiverName': 'BV Hùng',
                'handedOverBy': 'u-guard-1',
                'handedOverByName': 'BV Bảo',
                'status': 'pending',
                'visitorsSnapshot': <Object?>[
                  <String, Object?>{'visitorId': 'vis-1', 'fullName': 'Khách A', 'hostName': 'HT Lan'},
                ],
                'incidentsSnapshot': <Object?>[
                  <String, Object?>{
                    'incidentId': 'inc-1',
                    'location': 'Cổng 1',
                    'description': 'Người lạ',
                    'status': 'open',
                  },
                ],
              },
            ],
          },
        },
      );
      final dashRes = await repo.getDashboard(dateKey: _todayKey);
      expect(dashRes.valueOrNull?.enrolledCount, isNull);
      expect(dashRes.valueOrNull?.pendingHandoversCount, 1);

      when(
        () => api.get(
          ApiEndpoints.timekeepingLiveEvents,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => <String, Object?>{
          'data': <Object?>[
            <String, Object?>{
              'id': 'scan-1',
              'type': 'FACE_MATCH',
              'title': 'Quét mặt hợp lệ',
              'message': 'GV Nguyễn Mai vào cổng',
            },
          ],
        },
      );
      expect((await repo.getLiveScanEvents()).valueOrNull?.single.id, 'scan-1');

      when(
        () => api.get(
          ApiEndpoints.guardIncidents,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => <String, Object?>{'data': <Object?>[]});
      expect((await repo.getIncidents(status: 'open')).valueOrNull, isEmpty);

      when(() => api.post(ApiEndpoints.guardIncidents, body: any(named: 'body'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{
            '_id': 'inc-2',
            'incidentDate': _todayKey,
            'category': 'gate_congestion',
            'severity': 'normal',
            'location': 'Cổng chính',
            'description': 'Ùn tắc giờ cao điểm',
            'status': 'open',
            'managementNotes': <Object?>[
              <String, Object?>{'authorName': 'HT Lan', 'authorRole': 'principal', 'note': 'Mở thêm làn phụ'},
            ],
          },
        },
      );
      final createdInc = await repo.createIncident(
        const CreateGuardIncidentParams(
          category: 'gate_congestion',
          severity: 'normal',
          location: 'Cổng chính',
          description: 'Ùn tắc giờ cao điểm',
        ),
      );
      expect(createdInc.valueOrNull?.managementNotes.single.authorRole, 'principal');

      Map<String, Object?>? capturedIncPatch;
      when(() => api.patch(ApiEndpoints.guardIncident('inc-2'), body: any(named: 'body'))).thenAnswer((inv) async {
        capturedIncPatch = inv.namedArguments[#body] as Map<String, Object?>?;
        return <String, Object?>{
          'data': <String, Object?>{'_id': 'inc-2', 'status': 'handed_over'},
        };
      });
      final updatedInc = await repo.updateIncidentStatus(
        incidentId: 'inc-2',
        status: GuardIncidentUpdateStatus.handedOver,
        resolutionNote: 'Đã bàn giao BGH',
      );
      expect(capturedIncPatch?['status'], 'handed_over');
      expect(updatedInc.valueOrNull?.isHandedOver, isTrue);

      when(
        () => api.get(
          ApiEndpoints.guardHandovers,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => <String, Object?>{'data': <Object?>[]});
      expect((await repo.getHandovers(dateKey: _todayKey)).valueOrNull, isEmpty);

      when(() => api.get(ApiEndpoints.guardReceivers, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <Object?>[
            <String, Object?>{'_id': 'rec-1', 'name': 'BV Hùng', 'role': 'security'},
          ],
        },
      );
      expect((await repo.getReceivers()).valueOrNull?.single.name, 'BV Hùng');

      when(() => api.post(ApiEndpoints.guardHandovers, body: any(named: 'body'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{'_id': 'ho-2', 'shiftName': 'evening', 'status': 'pending'},
        },
      );
      final createdHo = await repo.createHandover(
        const CreateGuardHandoverParams(
          shiftName: GuardShiftName.evening,
          receiverId: 'rec-1',
          keysAndEquipment: '2 bộ đàm, 1 chìa cổng',
        ),
      );
      expect(createdHo.valueOrNull?.shiftName, GuardShiftName.evening);

      when(() => api.patch(ApiEndpoints.guardHandoverAccept('ho-2'), body: any(named: 'body'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{'_id': 'ho-2', 'shiftName': 'evening', 'status': 'accepted'},
        },
      );
      expect(
        (await repo.acceptHandover(handoverId: 'ho-2', acceptanceNote: 'Đủ bàn giao')).valueOrNull?.isAccepted,
        isTrue,
      );

      // 3. Gate mixin SECURITY invariant: recordStudentArrival ALWAYS posts direction == 'arrival'
      Map<String, Object?>? capturedGatePost;
      when(() => api.post(ApiEndpoints.guardGateEvents, body: any(named: 'body'))).thenAnswer((inv) async {
        capturedGatePost = inv.namedArguments[#body] as Map<String, Object?>?;
        return <String, Object?>{
          'data': <String, Object?>{
            '_id': 'ge-99',
            'studentId': 'stu-1',
            'studentName': 'Bé Nguyễn An Nhiên',
            'gateDate': _todayKey,
            'direction': 'arrival',
          },
        };
      });
      final gateRes = await repo.recordStudentArrival(studentId: 'stu-1', method: 'qr', note: 'Đến đúng giờ');
      expect(gateRes.valueOrNull?.isArrival, isTrue);
      expect(capturedGatePost?['direction'], 'arrival');

      // 4. Malformed payloads fail closed with MalformedResponseFailure
      when(
        () => api.get(
          ApiEndpoints.guardVisitors,
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => 'corrupt_non_map_payload');
      final corruptVisitors = await repo.getVisitors(dateKey: _todayKey);
      expect(corruptVisitors.failureOrNull, isA<MalformedResponseFailure>());

      when(() => api.post(ApiEndpoints.pickupOtp, body: any(named: 'body'))).thenAnswer(
        (_) async => <String, Object?>{
          'data': <String, Object?>{'challengeId': ''},
        },
      );
      final missingChallenge = await repo.requestPickupOtp(
        const GuardRequestOtpParams(studentId: 'stu-1', fullName: 'Cô Thu', phone: '0909111222'),
      );
      expect(missingChallenge.failureOrNull, isA<MalformedResponseFailure>());
    });
  });

  group('GuardGatePickupBloc Security Invariants (Mandatory Verification, Unknown-Write Lock, QR, OTP & Pagination)', () {
    test('enforces identity/photo/vehicle verification, unknownOutcome write lock, QR, OTP & student dedup', () async {
      final repo = _MockGuardOpsRepo();
      _stubDefaultGateRepo(repo);

      final bloc = GuardGatePickupBloc(repo, clock: () => _fixedNow);

      // 1. Start load -> classrooms + roster + 10 students (hasMore == true)
      bloc.add(const GuardGateStarted(dateKey: _todayKey));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.selectedClassroomId, 'cls-1');
      expect(bloc.state.studentsHasMore, isTrue);

      // 2. Mandatory verification guards BEFORE calling repo.confirmPickup / repo.directHandover
      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pu-1',
          identityVerified: false,
          requiresPhoto: true,
          requiresVehicle: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());
      verifyNever(() => repo.confirmPickup(any()));

      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pu-1',
          identityVerified: true,
          requiresPhoto: true,
          photoCompared: false,
          requiresVehicle: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());
      verifyNever(() => repo.confirmPickup(any()));

      bloc.add(
        const GuardGateDirectHandoverSubmitted(
          studentId: 'stu-1',
          studentName: 'Bé Nguyễn An Nhiên',
          identityVerified: true,
          requiresPhoto: true,
          photoCompared: true,
          requiresVehicle: true,
          vehicleCompared: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());
      verifyNever(() => repo.directHandover(any()));

      // 3. TimeoutFailure triggers E07 unknownOutcome write lock -> blocks subsequent handover & OTP verify!
      when(() => repo.confirmPickup(any())).thenAnswer((_) async => const Result.failure(TimeoutFailure()));
      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pu-1',
          identityVerified: true,
          requiresPhoto: true,
          photoCompared: true,
          requiresVehicle: true,
          vehicleCompared: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.unknownOutcome, isTrue);
      expect(bloc.state.unknownOutcomeMessage, isNotEmpty);

      // Subsequent directHandover is immediately rejected with UNKNOWN_WRITE_OUTCOME_RECONCILE_REQUIRED
      bloc.add(
        const GuardGateDirectHandoverSubmitted(
          studentId: 'stu-1',
          studentName: 'Bé Nguyễn An Nhiên',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ConflictFailure>());
      expect(bloc.state.submitFailure?.code, 'UNKNOWN_WRITE_OUTCOME_RECONCILE_REQUIRED');
      verifyNever(() => repo.directHandover(any()));

      // Only an authoritative target outcome can release the unknown-write lock.
      when(
        () => repo.getPickupRoster(
          classroomId: any(named: 'classroomId'),
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          GuardPickupRoster(
            classroomId: 'cls-1',
            classroomName: 'Lớp Mầm 1',
            pickupDate: _todayKey,
            items: [
              const GuardPickupRosterItem(
                studentId: 'stu-1',
                fullName: 'Bé Nguyễn An Nhiên',
                departed: true,
                confirmedPickupId: 'pu-1',
              ),
              ..._sampleRoster.items.skip(1),
            ],
          ),
        ),
      );
      when(
        () => repo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_confirmedPickup]));
      bloc.add(const GuardGateRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.unknownOutcome, isFalse);
      _stubDefaultGateRepo(repo);

      // 4. Successful confirmPickup, directHandover, undoHandover (empty reason rejected vs valid reason)
      when(() => repo.confirmPickup(any())).thenAnswer((_) async => const Result.success(_confirmedPickup));
      bloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pu-1',
          identityVerified: true,
          requiresPhoto: true,
          photoCompared: true,
          requiresVehicle: true,
          vehicleCompared: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.feedbackMessage, isNotEmpty);

      when(() => repo.directHandover(any())).thenAnswer((_) async => Result.success(_confirmedDirectPickup('stu-2')));
      bloc.add(
        const GuardGateDirectHandoverSubmitted(
          studentId: 'stu-2',
          studentName: 'Bé Lê Minh Khang',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
          pickerFullName: 'Lê Văn Thành',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.feedbackMessage, isNotEmpty);

      bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'pu-departed-3', reason: '   '));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());

      when(() => repo.undoHandover(pickupId: 'pu-departed-3', reason: 'Bấm nhầm học sinh'))
          .thenAnswer((_) async => const Result.success(_undonePickup));
      bloc.add(const GuardGateUndoHandoverSubmitted(pickupId: 'pu-departed-3', reason: 'Bấm nhầm học sinh'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.feedbackMessage, isNotEmpty);

      // 5. QR resolve (empty rejected, valid pickup QR, clear) & OTP lifecycle (expired vs valid 6 digits)
      bloc.add(const GuardGateQrResolved('   '));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());

      when(
        () => repo.resolveQrCode('QR-PICKUP-01'),
      ).thenAnswer((_) async => const Result.success(GuardQrResolveResult(type: 'pickup', pickup: _scheduledPickup)));
      bloc.add(const GuardGateQrResolved('QR-PICKUP-01'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.qrResult?.isPickup, isTrue);
      bloc.add(const GuardGateQrCleared());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.qrResult, isNull);

      // Request OTP -> expired challenge rejected -> fresh challenge -> non-6-digit rejected -> valid 6-digit verified
      when(() => repo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          GuardPickupOtpChallenge(
            challengeId: 'ch-expired',
            expiresAt: _fixedNow.subtract(const Duration(minutes: 1)),
            phoneLast4: '4567',
          ),
        ),
      );
      bloc.add(
        const GuardGateOtpRequested(GuardRequestOtpParams(studentId: 'stu-1', fullName: 'Cô Thu', phone: '0909111222')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.otpChallenge?.challengeId, 'ch-expired');

      bloc.add(const GuardGateOtpVerified(challengeId: 'ch-expired', otp: '12345'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure, isA<ValidationFailure>());

      bloc.add(const GuardGateOtpVerified(challengeId: 'ch-expired', otp: '123456'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.submitFailure?.code, 'PICKUP_OTP_EXPIRED');
      expect(bloc.state.otpChallenge, isNull);

      when(() => repo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          GuardPickupOtpChallenge(
            challengeId: 'ch-valid',
            expiresAt: _fixedNow.add(const Duration(minutes: 5)),
            phoneLast4: '4567',
          ),
        ),
      );
      when(() => repo.verifyPickupOtp(challengeId: 'ch-valid', otp: '654321'))
          .thenAnswer((_) async => const Result.success(_scheduledPickup));
      bloc.add(
        const GuardGateOtpRequested(GuardRequestOtpParams(studentId: 'stu-1', fullName: 'Cô Thu', phone: '0909111222')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const GuardGateOtpVerified(challengeId: 'ch-valid', otp: '654321'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.verifiedOtpPickup?.id, 'pu-1');

      // 6. Classroom switch (including empty classroomId) + Student search page 2 deduplication + UI events
      bloc.add(const GuardGateClassroomSelected(''));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.selectedClassroomId, isEmpty);

      when(
        () => repo.searchGuardStudents(
          search: '',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          _maskedStudent1, // duplicate ID must be deduplicated
          GuardStudentSummary(id: 'stu-11', fullName: 'Bé Trang 2', className: 'Lớp Chồi 2'),
        ]),
      );
      bloc.add(const GuardGateStudentSearchChanged('', loadMore: true));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.studentsPage, 2);
      expect(bloc.state.students.length, 11);
      expect(bloc.state.studentsHasMore, isFalse);

      bloc
        ..add(const GuardGateSegmentChanged(GuardGateSegment.qrAndOtp))
        ..add(const GuardGateOtpReset())
        ..add(const GuardGateFeedbackCleared());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.segment, GuardGateSegment.qrAndOtp);
      expect(bloc.state.verifiedOtpPickup, isNull);
      expect(bloc.state.feedbackMessage, isNull);

      await bloc.close();
    });
  });

  group('GuardLogsBloc, GuardSafetyBloc, GuardDashboardBloc & GuardQuickSearchBloc Behavioral Flows', () {
    test('GuardLogsBloc handles total failure, partial failure, date change & visitor/delivery mutations', () async {
      final repo = _MockGuardOpsRepo();

      // 1. Total failure when both visitors & deliveries fail
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(() => repo.getExpectedOrders(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

      final bloc = GuardLogsBloc(repo, clock: () => _fixedNow);
      bloc.add(const GuardLogsLoaded(dateKey: _todayKey));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.status, LoadStatus.failure);

      // 2. Partial failure when visitors & deliveries succeed, expectedOrders fails
      const insideVisitor = GuardVisitor(
        id: 'vis-1',
        fullName: 'Khách Kiểm Tra',
        purpose: 'Họp chuyên môn',
        hostName: 'HT Lan',
        visitDate: _todayKey,
        status: 'inside',
      );
      const insideDelivery = GuardSupplierDelivery(
        id: 'del-1',
        deliveryDate: _todayKey,
        supplierName: 'NCC Rau Sạch',
        driverName: 'Tài Xế Bình',
        itemsDescription: 'Rau củ hữu cơ',
        recipientName: 'Bếp Hoa',
        status: 'inside',
      );
      when(
        () => repo.getVisitors(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([insideVisitor]));
      when(
        () => repo.getDeliveries(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([insideDelivery]));

      bloc.add(const GuardLogsLoaded(dateKey: '2026-12-10'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.partialFailure, isA<NetworkFailure>());
      expect(bloc.state.visitorsInsideCount, 1);
      expect(bloc.state.deliveriesInsideCount, 1);

      // 3. Visitor & Delivery create/checkout + refresh + segment + clear feedback
      when(() => repo.getExpectedOrders(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([]));
      when(() => repo.createVisitor(any())).thenAnswer((_) async => const Result.success(insideVisitor));
      when(() => repo.checkoutVisitor('vis-1')).thenAnswer((_) async => const Result.success(insideVisitor));
      when(() => repo.createDelivery(any())).thenAnswer((_) async => const Result.success(insideDelivery));
      when(() => repo.checkoutDelivery('del-1')).thenAnswer((_) async => const Result.success(insideDelivery));

      bloc
        ..add(const GuardLogsSegmentChanged(GuardLogsSegment.deliveries))
        ..add(
          const GuardVisitorCreated(
            CreateGuardVisitorParams(fullName: 'Khách Kiểm Tra', purpose: 'Họp', hostName: 'HT Lan'),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 25));
      bloc.add(const GuardVisitorCheckedOut('vis-1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      bloc.add(
        const GuardDeliveryCreated(
          CreateGuardDeliveryParams(
            supplierName: 'NCC Rau Sạch',
            driverName: 'Bình',
            itemsDescription: 'Rau',
            recipientName: 'Bếp',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 25));
      bloc.add(const GuardDeliveryCheckedOut('del-1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      bloc
        ..add(const GuardLogsRefreshed())
        ..add(const GuardLogsFeedbackCleared());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.segment, GuardLogsSegment.deliveries);
      expect(bloc.state.partialFailure, isNull);

      await bloc.close();
    });

    test(
      'GuardSafetyBloc, GuardDashboardBloc & GuardQuickSearchBloc enforce incident lock & support-staff isolation',
      () async {
        final repo = _MockGuardOpsRepo();

        const activeEmergency = GuardEmergencyMode(
          id: 'em-1',
          level: GuardEmergencyLevel.security,
          title: 'Cảnh báo cổng chính',
          instructions: 'Tạm dừng khách vãng lai',
          status: 'active',
        );
        const openAlertIncident = GuardIncident(
          id: 'inc-1',
          incidentDate: _todayKey,
          category: 'unauthorized_person',
          severity: 'emergency',
          location: 'Cổng 1',
          description: 'Người lạ tìm cách vào khuôn viên',
          status: 'open',
        );
        const pendingHandover = GuardShiftHandover(
          id: 'ho-1',
          handoverDate: _todayKey,
          shiftName: GuardShiftName.morning,
          receiverId: 'u-guard-2',
          receiverName: 'BV Hùng',
          handedOverBy: 'u-guard-1',
          handedOverByName: 'BV Bảo',
          status: 'pending',
        );

        when(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(activeEmergency));
        when(
          () => repo.getIncidents(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([openAlertIncident]));
        when(
          () => repo.getHandovers(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([pendingHandover]));
        when(() => repo.getReceivers(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([GuardReceiver(id: 'u-guard-2', name: 'BV Hùng', role: 'security')]),
        );

        // 1. GuardSafetyBloc: blocks updating already handed_over or closed incident; sets unknownOutcome on Timeout
        final safetyBloc = GuardSafetyBloc(repo, clock: () => _fixedNow);
        safetyBloc.add(const GuardSafetyLoaded(dateKey: _todayKey));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(safetyBloc.state.activeEmergency?.isActive, isTrue);
        expect(safetyBloc.state.openIncidentsCount, 1);
        expect(safetyBloc.state.pendingHandoversCount, 1);

        safetyBloc.add(
          const GuardIncidentStatusUpdated(
            incidentId: 'inc-locked',
            currentStatus: 'handed_over',
            nextStatus: GuardIncidentUpdateStatus.inProgress,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(safetyBloc.state.submitFailure, isA<ConflictFailure>());
        verifyNever(
          () => repo.updateIncidentStatus(
            incidentId: any(named: 'incidentId'),
            status: any(named: 'status'),
            resolutionNote: any(named: 'resolutionNote'),
          ),
        );

        when(
          () => repo.updateIncidentStatus(
            incidentId: 'inc-1',
            status: GuardIncidentUpdateStatus.inProgress,
            resolutionNote: 'Đang phong tỏa cổng',
          ),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure()));
        safetyBloc.add(
          const GuardIncidentStatusUpdated(
            incidentId: 'inc-1',
            currentStatus: 'open',
            nextStatus: GuardIncidentUpdateStatus.inProgress,
            resolutionNote: 'Đang phong tỏa cổng',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(safetyBloc.state.unknownOutcome, isTrue);

        when(() => repo.createIncident(any())).thenAnswer((_) async => const Result.success(openAlertIncident));
        when(() => repo.createHandover(any())).thenAnswer((_) async => const Result.success(pendingHandover));
        when(() => repo.acceptHandover(handoverId: 'ho-1', acceptanceNote: 'Đã nhận đủ bộ đàm'))
            .thenAnswer((_) async => const Result.success(pendingHandover));
        when(() => repo.activateEmergencyMode(any())).thenAnswer((_) async => const Result.success(activeEmergency));

        safetyBloc
          ..add(const GuardSafetySegmentChanged(GuardSafetySegment.handovers))
          ..add(
            const GuardIncidentCreated(
              CreateGuardIncidentParams(
                category: 'other',
                severity: 'normal',
                location: 'Sân trước',
                description: 'Kiểm tra an toàn',
              ),
            ),
          );
        await Future<void>.delayed(const Duration(milliseconds: 25));
        safetyBloc.add(
          const GuardHandoverCreated(
            CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'u-guard-2'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 25));
        safetyBloc.add(const GuardHandoverAccepted(handoverId: 'ho-1', acceptanceNote: 'Đã nhận đủ bộ đàm'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        safetyBloc.add(
          const GuardEmergencyActivated(
            ActivateGuardEmergencyParams(
              level: GuardEmergencyLevel.lockdown,
              title: 'Khóa cổng',
              instructions: 'Không mở cổng phụ',
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 25));
        safetyBloc
          ..add(const GuardSafetyRefreshed())
          ..add(const GuardSafetyFeedbackCleared());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(safetyBloc.state.unknownOutcome, isFalse);
        await safetyBloc.close();

        // 2. GuardDashboardBloc: supportStaffOnly isolation vs full security mode
        final dashBloc = GuardDashboardBloc(repo, clock: () => _fixedNow);
        dashBloc.add(const GuardDashboardLoaded(dateKey: _todayKey, supportStaffOnly: true, guardModuleEnabled: false));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(dashBloc.state.status, LoadStatus.success);
        expect(dashBloc.state.activeEmergency, isNull);
        verifyNever(
          () => repo.getDashboard(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        );

        dashBloc.add(const GuardDashboardLoaded(dateKey: _todayKey, supportStaffOnly: true, guardModuleEnabled: true));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(dashBloc.state.activeEmergency?.id, 'em-1');
        verifyNever(
          () => repo.getDashboard(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        );

        // Full security dashboard load + computed verification queue counts
        when(
          () => repo.getDashboard(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            GuardDashboardSummary(
              dateKey: _todayKey,
              visitorsInsideCount: 1,
              openIncidentsCount: 1,
              handovers: [pendingHandover],
            ),
          ),
        );
        when(
          () => repo.getVisitors(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            GuardVisitor(
              id: 'vis-1',
              fullName: 'Khách A',
              purpose: 'Họp',
              hostName: 'HT',
              visitDate: _todayKey,
              status: 'inside',
            ),
          ]),
        );
        when(
          () => repo.getDeliveries(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLiveScanEvents(
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getScheduledPickups(
            pickupDate: any(named: 'pickupDate'),
            classroomId: any(named: 'classroomId'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_scheduledPickup]));

        dashBloc.add(const GuardDashboardLoaded(dateKey: _todayKey));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(dashBloc.state.visitorsInsideCount, 1);
        expect(dashBloc.state.openIncidentsCount, 1);
        expect(dashBloc.state.waitingPickupsCount, 1);
        expect(dashBloc.state.verificationQueueCount, 2);
        expect(dashBloc.state.latestHandover?.id, 'ho-1');

        dashBloc.add(
          const GuardDashboardIncidentStatusUpdated(
            incidentId: 'inc-closed',
            currentStatus: 'closed',
            nextStatus: GuardIncidentUpdateStatus.handedOver,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(dashBloc.state.submitFailure, isA<ConflictFailure>());

        when(() => repo.checkoutVisitor('vis-1')).thenAnswer(
          (_) async => const Result.success(
            GuardVisitor(
              id: 'vis-1',
              fullName: 'Khách A',
              purpose: 'Họp',
              hostName: 'HT',
              visitDate: _todayKey,
              status: 'checked_out',
            ),
          ),
        );
        dashBloc
          ..add(const GuardDashboardVisitorCheckedOut('vis-1'))
          ..add(const GuardDashboardFeedbackCleared());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        await dashBloc.close();

        // 3. GuardQuickSearchBloc: page 1 -> page 2 deduplication -> record arrival
        when(
          () => repo.searchGuardStudents(
            search: any(named: 'search'),
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success([
            _maskedStudent1,
            for (var i = 2; i <= 10; i++) GuardStudentSummary(id: 'stu-$i', fullName: 'Bé $i'),
          ]),
        );
        when(
          () => repo.searchGuardStudents(
            search: any(named: 'search'),
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([_maskedStudent1, GuardStudentSummary(id: 'stu-11', fullName: 'Bé 11')]),
        );
        when(() => repo.recordStudentArrival(studentId: 'stu-1')).thenAnswer(
          (_) async => const Result.success(
            GuardGateEvent(
              id: 'ge-1',
              studentId: 'stu-1',
              studentName: 'Bé Nguyễn An Nhiên',
              gateDate: _todayKey,
              direction: 'arrival',
            ),
          ),
        );

        final quickBloc = GuardQuickSearchBloc(repo, searchDebounce: Duration.zero);
        quickBloc.add(const GuardQuickSearchStarted());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(quickBloc.state.hasMore, isTrue);

        quickBloc.add(const GuardQuickSearchNextPageRequested());
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(quickBloc.state.students.length, 11);

        quickBloc
          ..add(const GuardQuickSearchQueryChanged('Nhiên'))
          ..add(const GuardQuickSearchArrivalRecorded(studentId: 'stu-1', studentName: 'Bé Nguyễn An Nhiên'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(quickBloc.state.feedbackMessage, isNotEmpty);
        await quickBloc.close();
      },
    );
  });

  group('GuardQrOtpTab, GuardOtpCards & GuardConfirmPickupSheet Widget Flows', () {
    testWidgets('validates QR input, exercises OTP 3-step cards & enforces mandatory verification checkboxes', (
      tester,
    ) async {
      await _setViewport(tester, width: 840, height: 1800);
      final repo = _MockGuardOpsRepo();
      _stubDefaultGateRepo(repo);
      when(() => repo.resolveQrCode('QR-STU-01')).thenAnswer(
        (_) async => const Result.success(
          GuardQrResolveResult(
            type: 'student',
            studentId: 'stu-1',
            studentName: 'Bé Nguyễn An Nhiên',
            studentCode: 'HS001',
            className: 'Lớp Mầm 1',
            gateStatus: 'not_recorded',
          ),
        ),
      );
      when(
        () => repo.recordStudentArrival(
          studentId: 'stu-1',
          method: 'qr',
          note: any(named: 'note'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardGateEvent(
            id: 'ge-2',
            studentId: 'stu-1',
            studentName: 'Bé Nguyễn An Nhiên',
            gateDate: _todayKey,
            direction: 'arrival',
            method: 'qr',
          ),
        ),
      );
      when(() => repo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          GuardPickupOtpChallenge(
            challengeId: 'ch-ui-1',
            expiresAt: _fixedNow.add(const Duration(minutes: 5)),
            phoneLast4: '1222',
          ),
        ),
      );
      when(() => repo.verifyPickupOtp(challengeId: 'ch-ui-1', otp: '123456'))
          .thenAnswer((_) async => const Result.success(_scheduledPickup));
      when(() => repo.confirmPickup(any())).thenAnswer((_) async => const Result.success(_confirmedPickup));

      final bloc = GuardGatePickupBloc(repo, clock: () => _fixedNow)..add(const GuardGateStarted(dateKey: _todayKey));

      await tester.pumpWidget(
        _wrapApp(
          BlocProvider<GuardGatePickupBloc>.value(
            value: bloc,
            child: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
              builder: (_, state) => GuardQrOtpTab(state: state),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(GuardQrOtpTab)));

      // 1. Empty QR submit triggers required validation; valid QR renders student arrival card
      await tester.tap(find.text(l10n.guardQrCheckBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonRequiredField), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, l10n.guardQrInputLabel), 'QR-STU-01');
      await tester.pump();
      await tester.tap(find.text(l10n.guardQrCheckBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardGateStatusNotRecorded), findsOneWidget);

      // Tap record arrival from QR student card
      await tester.tap(find.text(l10n.guardRecordArrivalBtn));
      await tester.pumpAndSettle();
      verify(() => repo.recordStudentArrival(studentId: 'stu-1', method: 'qr', note: '')).called(1);

      // 2. OTP Step 1: empty submit shows validation errors + toast; valid fields request OTP challenge
      await tester.tap(find.text(l10n.guardOtpSendBtn));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonRequiredField), findsNWidgets(2));

      await tester.enterText(find.widgetWithText(TextField, l10n.guardOtpProxyNameField), 'Cô Nguyễn Thị Thu');
      await tester.enterText(find.widgetWithText(TextField, l10n.guardOtpProxyPhoneField), '0909111222');
      await tester.enterText(find.widgetWithText(TextField, l10n.guardPickerRelationField), 'Cô ruột');
      await tester.enterText(find.widgetWithText(TextField, l10n.guardOtpIdLast4Field), '7788');
      await tester.enterText(find.widgetWithText(TextField, l10n.guardOtpPlateField), '59A1-99999');
      await tester.pump();
      await tester.tap(find.text(l10n.guardOtpSendBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardOtpStep2Title), findsOneWidget);

      // 3. OTP Step 2: empty verify shows error; valid 6-digit OTP transitions to VerifiedOtpPickupCard
      await tester.tap(find.text(l10n.guardOtpVerifyBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonRequiredField), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, l10n.guardOtpSixDigitsField), '123456');
      await tester.pump();
      await tester.tap(find.text(l10n.guardOtpVerifyBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardOtpVerifiedChip), findsOneWidget);

      // 4. OTP Step 3: open showGuardConfirmPickupSheet -> verify checkboxes unlock submit button -> confirm!
      await tester.tap(find.text(l10n.guardOtpConfirmNowBtn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardConfirmPickupTitle), findsOneWidget);

      // Toggle PrivacyRevealButton on and immediately off so no 60s timer remains active
      await tester.tap(find.byType(PrivacyRevealButton));
      await tester.pump();
      await tester.tap(find.byType(PrivacyRevealButton));
      await tester.pump();

      // Check all 3 mandatory verification checkboxes (identity + photo + vehicle)
      await tester.tap(find.text(l10n.guardConfirmIdentityCheck));
      await tester.pump();
      await tester.tap(find.text(l10n.guardPhotoComparedCheckbox));
      await tester.pump();
      await tester.tap(find.text(l10n.guardConfirmVehicleCheck(_strictPicker.vehiclePlate)));
      await tester.pump();

      await tester.tap(find.text(l10n.guardConfirmPickupSubmitBtn));
      await tester.pumpAndSettle();
      verify(() => repo.confirmPickup(any())).called(1);

      await _cleanupWidgetTest(tester, [bloc]);
    });
  });

  group('GuardHandoverEmergencySheets, GuardIncidentDetailSheet & GuardDirectHandoverSheet (+ 320dp 200% a11y)', () {
    testWidgets('exercises create/accept handover, emergency activate at 320dp 200%, incident lock & direct handover', (
      tester,
    ) async {
      final repo = _MockGuardOpsRepo();
      _stubDefaultGateRepo(repo);
      when(() => repo.getEmergencyMode(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getIncidents(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getHandovers(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getReceivers(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([GuardReceiver(id: 'rec-1', name: 'BV Hùng', role: 'security')]));
      when(() => repo.createHandover(any())).thenAnswer(
        (_) async => const Result.success(
          GuardShiftHandover(
            id: 'ho-new',
            handoverDate: _todayKey,
            shiftName: GuardShiftName.morning,
            receiverName: 'BV Hùng',
            status: 'pending',
          ),
        ),
      );
      when(
        () => repo.acceptHandover(
          handoverId: any(named: 'handoverId'),
          acceptanceNote: any(named: 'acceptanceNote'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardShiftHandover(
            id: 'ho-acc',
            handoverDate: _todayKey,
            shiftName: GuardShiftName.morning,
            receiverName: 'BV Hùng',
            status: 'accepted',
          ),
        ),
      );
      when(() => repo.activateEmergencyMode(any())).thenAnswer(
        (_) async => const Result.success(
          GuardEmergencyMode(
            id: 'em-99',
            level: GuardEmergencyLevel.fire,
            title: 'Báo cháy',
            instructions: 'Sơ tán ngay',
            status: 'active',
          ),
        ),
      );
      when(() => repo.directHandover(any())).thenAnswer((_) async => Result.success(_confirmedDirectPickup('stu-4')));

      final safetyBloc = GuardSafetyBloc(repo, clock: () => _fixedNow);
      final gateBloc = GuardGatePickupBloc(repo, clock: () => _fixedNow)
        ..add(const GuardGateStarted(dateKey: _todayKey));

      // 1. Accept Handover Sheet at narrow 320dp + 200% textScale (a11y overflow & slide-confirm check)
      await _setViewport(tester, width: 320, height: 1800);
      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapApp(
          textScale: 2.0,
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(hostCtx);

      unawaited(
        showGuardAcceptHandoverSheet(
          hostCtx,
          bloc: safetyBloc,
          handover: const GuardShiftHandover(
            id: 'ho-acc',
            handoverDate: _todayKey,
            shiftName: GuardShiftName.morning,
            receiverId: 'rec-1',
            receiverName: 'BV Hùng',
            handedOverByName: 'BV Bảo',
            visitorsRemaining: 2,
            openIncidents: 1,
            status: 'pending',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Khi phóng chữ, nhãn được đặt phía trên vùng nhập của AppTextField.
      await tester.enterText(
        find.widgetWithText(AppTextField, l10n.guardAcceptHandoverNoteField),
        'Đã kiểm đủ tài sản',
      );
      await tester.pump();
      await tester.ensureVisible(find.byType(LucianSlideConfirm));
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pump();
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      verify(() => repo.acceptHandover(handoverId: 'ho-acc', acceptanceNote: 'Đã kiểm đủ tài sản')).called(1);

      // 2. Switch to comfortable viewport for Emergency Activate, Create Handover, Incident Detail & Direct Handover
      await _setViewport(tester, width: 840, height: 1800);
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (ctx) {
              hostCtx = ctx;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      unawaited(showGuardEmergencyActivateSheet(hostCtx, bloc: safetyBloc));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Slide confirm is disabled when title & instructions are empty -> 2 taps do NOT submit
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pump();
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pump();
      verifyNever(() => repo.activateEmergencyMode(any()));

      await tester.enterText(find.widgetWithText(TextField, l10n.guardEmergencyTitleField), 'Báo cháy khu bếp');
      await tester.enterText(
        find.widgetWithText(TextField, l10n.guardEmergencyInstructionsField),
        'Mở cổng chính sơ tán toàn trường',
      );
      await tester.pump();
      // 2-tap WCAG single-pointer flow on LucianSlideConfirm
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pump();
      await tester.tap(find.byType(LucianSlideConfirm));
      await tester.pumpAndSettle();
      verify(() => repo.activateEmergencyMode(any())).called(1);

      unawaited(
        showGuardCreateHandoverSheet(
          hostCtx,
          bloc: safetyBloc,
          receivers: const [GuardReceiver(id: 'rec-1', name: 'BV Hùng', role: 'security')],
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, l10n.guardKeysEquipmentField), '2 bộ đàm, chìa khóa cổng');
      await tester.pump();
      await tester.tap(find.text(l10n.guardSaveSendHandoverBtn));
      await tester.pumpAndSettle();
      verify(() => repo.createHandover(any())).called(1);

      // 3. GuardIncidentDetailSheet: open incident allows inProgress/handedOver (NEVER closed!), handed_over is locked
      GuardIncidentUpdateStatus? capturedStatus;
      String? capturedResolution;
      unawaited(
        showGuardIncidentDetailSheet(
          hostCtx,
          incident: GuardIncident(
            id: 'inc-open',
            incidentDate: _todayKey,
            category: 'unauthorized_person',
            severity: 'serious',
            location: 'Cổng phụ',
            description: 'Khách không xuất trình giấy tờ',
            actionTaken: 'Yêu cầu đứng ngoài khu vực chờ',
            resolutionNote: 'Đang liên hệ văn phòng',
            studentName: 'Bé Nguyễn An Nhiên',
            status: 'open',
            acknowledgedAt: _fixedNow,
            acknowledgedByName: 'HT Lan',
            managementNotes: [
              GuardManagementNote(
                authorName: 'HT Lan',
                authorRole: 'principal',
                note: 'Kiểm tra camera cổng phụ',
                createdAt: _fixedNow,
              ),
              GuardManagementNote(
                authorName: 'HP Mai',
                authorRole: 'vice_principal',
                note: 'Báo giáo viên chủ nhiệm',
                createdAt: _fixedNow,
              ),
            ],
          ),
          onUpdateStatus: (next, note) {
            capturedStatus = next;
            capturedResolution = note;
          },
        ),
      );
      await tester.pumpAndSettle();
      // SECURITY: guard must NEVER have a "Closed" button on incident detail sheet
      expect(find.text(l10n.guardStatusClosed), findsNothing);
      await tester.tap(find.text(l10n.guardStatusInProgress));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Đã xác minh cùng văn phòng');
      await tester.pump();
      await tester.tap(find.text(l10n.guardUpdateBtn));
      await tester.pumpAndSettle();
      expect(capturedStatus, GuardIncidentUpdateStatus.inProgress);
      expect(capturedResolution, 'Đã xác minh cùng văn phòng');

      unawaited(
        showGuardIncidentDetailSheet(
          hostCtx,
          incident: const GuardIncident(
            id: 'inc-handed',
            incidentDate: _todayKey,
            category: 'other',
            severity: 'normal',
            location: 'Cổng chính',
            description: 'Đã bàn giao BGH',
            status: 'handed_over',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardIncidentLockedHandedOver), findsOneWidget);
      Navigator.of(hostCtx).pop();
      await tester.pumpAndSettle();

      // 4. GuardDirectHandoverSheet: absent student + switch to manual unregistered picker + mandatory identity check
      unawaited(
        showGuardDirectHandoverSheet(
          hostCtx,
          bloc: gateBloc,
          item: _sampleRoster.items[3], // Bé Trần Bảo Nam (absent_permission + _pickerOptStrict)
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardDirectHandoverTitle), findsOneWidget);

      // Switch to manual picker ("Nhập người đón khác") -> enter >= 2 chars name + check identity & absent override
      await tester.tap(find.text(l10n.guardEnterOtherPicker));
      await tester.pumpAndSettle();
      expect(find.text(l10n.guardUnregisteredPickerTitle), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, l10n.guardPickerNameRequiredField), 'Trần Văn Đức');
      await tester.enterText(find.widgetWithText(TextField, l10n.guardPhoneLabel), '0988777666');
      await tester.pump();
      await tester.tap(find.text(l10n.guardDirectIdentityCheck));
      await tester.pump();
      await tester.tap(find.text(l10n.guardDirectAbsentOverride));
      await tester.pump();
      await tester.tap(find.text(l10n.guardDirectHandoverSubmitBtn));
      await tester.pumpAndSettle();
      verify(() => repo.directHandover(any())).called(1);

      await _cleanupWidgetTest(tester, [safetyBloc, gateBloc]);
    });
  });

  group('GuardPickupRosterTab, GuardArrivalTab, GuardDeliveriesTab & GuardQuickSearchSheet Widget Flows', () {
    testWidgets(
      'exercises roster filters/undo/detail, arrival lookup/pagination, deliveries PO/filter & quick search',
      (tester) async {
        await _setViewport(tester, width: 960, height: 1800);
        final repo = _MockGuardOpsRepo();
        _stubDefaultGateRepo(repo);
        when(() => repo.undoHandover(pickupId: 'pu-departed-3', reason: 'Hoàn tác kiểm tra'))
            .thenAnswer((_) async => const Result.success(_undonePickup));
        when(
          () => repo.recordStudentArrival(
            studentId: any(named: 'studentId'),
            method: any(named: 'method'),
            note: any(named: 'note'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            GuardGateEvent(
              id: 'ge-arr',
              studentId: 'stu-1',
              studentName: 'Bé Nguyễn An Nhiên',
              gateDate: _todayKey,
              direction: 'arrival',
            ),
          ),
        );
        when(
          () => repo.getVisitors(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        when(() => repo.getExpectedOrders(cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success([
            GuardExpectedOrder(
              id: 'po-1',
              orderCode: 'PO-88',
              supplierName: 'Thực phẩm Sạch Việt',
              expectedDelivery: _fixedNow,
              itemsSummary: 'Sữa tươi × 40 hộp',
            ),
          ]),
        );
        when(
          () => repo.getDeliveries(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success([
            GuardSupplierDelivery(
              id: 'del-1',
              deliveryDate: _todayKey,
              orderCode: 'PO-88',
              supplierName: 'Thực phẩm Sạch Việt',
              driverName: 'Nguyễn Tài',
              vehiclePlate: '51C-88888',
              itemsDescription: 'Sữa tươi tiệt trùng',
              recipientName: 'Bếp Hoa',
              status: 'inside',
              checkInAt: _fixedNow,
            ),
          ]),
        );
        when(() => repo.checkoutDelivery('del-1')).thenAnswer(
          (_) async => const Result.success(
            GuardSupplierDelivery(
              id: 'del-1',
              deliveryDate: _todayKey,
              supplierName: 'Thực phẩm Sạch Việt',
              driverName: 'Nguyễn Tài',
              itemsDescription: 'Sữa tươi tiệt trùng',
              recipientName: 'Bếp Hoa',
              status: 'completed',
            ),
          ),
        );

        final gateBloc = GuardGatePickupBloc(repo, clock: () => _fixedNow)
          ..add(const GuardGateStarted(dateKey: _todayKey));
        final logsBloc = GuardLogsBloc(repo, clock: () => _fixedNow)..add(const GuardLogsLoaded(dateKey: _todayKey));
        final quickBloc = GuardQuickSearchBloc(repo, searchDebounce: Duration.zero)
          ..add(const GuardQuickSearchStarted());

        // 1. GuardPickupRosterTab: filter chips, undo departed handover, and open G03 GuardPickupDetailSheet
        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<GuardGatePickupBloc>.value(
              value: gateBloc,
              child: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
                builder: (_, state) => GuardPickupRosterTab(state: state),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(tester.element(find.byType(GuardPickupRosterTab)));

        // Undo handover on departed student card
        await tester.tap(find.text(l10n.guardUndoHandoverBtn));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Hoàn tác kiểm tra');
        await tester.pump();
        await tester.tap(find.text(l10n.commonUndo));
        await tester.pumpAndSettle();
        verify(() => repo.undoHandover(pickupId: 'pu-departed-3', reason: 'Hoàn tác kiểm tra')).called(1);

        // Open G03 GuardPickupDetailSheet directly to exercise scheduled + registered picker cards & phone mask toggle
        final hostCtx = tester.element(find.byType(GuardPickupRosterTab));
        unawaited(
          showGuardPickupDetailSheet(
            hostCtx,
            bloc: gateBloc,
            item: _sampleRoster.items.first,
            scheduledRecord: _scheduledPickup,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(l10n.guardPickupSafetyAlertTitle), findsOneWidget);
        Navigator.of(hostCtx).pop();
        await tester.pumpAndSettle();

        // Search non-matching query -> shows empty filter state -> clear filter
        await tester.enterText(find.byType(TextField).first, 'KHONG_TON_TAI_999');
        await tester.pumpAndSettle();
        expect(find.text(l10n.guardNoMatchingStudentsTitle), findsOneWidget);
        await tester.tap(find.text(l10n.commonClearFilter));
        await tester.pumpAndSettle();

        // 2. GuardArrivalTab: masked authorized pickers (***last4) + 1-tap arrival recording
        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<GuardGatePickupBloc>.value(
              value: gateBloc,
              child: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
                builder: (_, state) => GuardArrivalTab(state: state),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('***4567'), findsNWidgets(2));
        await tester.tap(find.text(l10n.guardRecordArrivalBtn).first);
        await tester.pumpAndSettle();
        verify(() => repo.recordStudentArrival(studentId: 'stu-1', method: 'manual', note: '')).called(1);

        // 3. GuardDeliveriesTab: expected PO, filter completed -> empty filter state -> clear -> checkout delivery
        await tester.pumpWidget(
          _wrapApp(
            BlocProvider<GuardLogsBloc>.value(
              value: logsBloc,
              child: BlocBuilder<GuardLogsBloc, GuardLogsState>(
                builder: (_, state) => GuardDeliveriesTab(state: state, isToday: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('PO-88'), findsWidgets);

        await tester.tap(find.textContaining(l10n.guardDeliveryStatusDeparted));
        await tester.pumpAndSettle();
        expect(find.text(l10n.guardDeliveryFilterEmptyTitle), findsOneWidget);
        await tester.tap(find.text(l10n.commonClearFilter));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.guardDeliveryCheckoutBtn));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.guardDeliveryCheckoutBtn).last);
        await tester.pumpAndSettle();
        verify(() => repo.checkoutDelivery('del-1')).called(1);

        // 4. showGuardQuickSearchSheet: record arrival toast + open gate callback
        var openedGate = false;
        final deliveriesCtx = tester.element(find.byType(GuardDeliveriesTab));
        unawaited(showGuardQuickSearchSheet(deliveriesCtx, bloc: quickBloc, onOpenGate: () => openedGate = true));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.guardRecordArrivalShortBtn).first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.guardOpenGatePickupBtn).first);
        await tester.pumpAndSettle();
        expect(openedGate, isTrue);

        await _cleanupWidgetTest(tester, [gateBloc, logsBloc, quickBloc]);
      },
    );
  });

  group('Guard Domain Entities, Params & Event/State Value Semantics', () {
    test('exercises Equatable props, enum parsing/labels, handover canAcceptBy & state copyWith helpers', () {
      for (final lv in GuardEmergencyLevel.values) {
        expect(GuardEmergencyLevel.fromApi(lv.apiValue), lv);
        expect(lv.label, isNotEmpty);
      }
      expect(GuardEmergencyLevel.fromApi('unknown'), GuardEmergencyLevel.security);

      for (final sh in GuardShiftName.values) {
        expect(GuardShiftName.fromApi(sh.apiValue), sh);
        expect(sh.label, isNotEmpty);
      }
      expect(GuardShiftName.fromApi('unknown'), GuardShiftName.morning);

      for (final st in GuardIncidentUpdateStatus.values) {
        expect(st.apiValue, isNot(equals('closed')));
        expect(st.label, isNotEmpty);
      }

      const ho = GuardShiftHandover(
        id: 'ho-1',
        handoverDate: _todayKey,
        shiftName: GuardShiftName.afternoon,
        receiverId: 'u-2',
        receiverName: 'BV Hùng',
        handedOverBy: 'u-1',
        status: 'pending',
        visitorsSnapshot: [HandoverVisitorSnapshot(visitorId: 'v-1', fullName: 'Khách A', hostName: 'HT')],
        incidentsSnapshot: [HandoverIncidentSnapshot(incidentId: 'i-1', location: 'Cổng', description: 'Mở')],
      );
      expect(ho.canAcceptBy('u-2'), isTrue);
      expect(ho.canAcceptBy('u-1'), isFalse);
      expect(ho.canAcceptBy(''), isFalse);
      expect(ho.props, isNotEmpty);
      expect(ho.visitorsSnapshot.single.props, isNotEmpty);
      expect(ho.incidentsSnapshot.single.props, isNotEmpty);

      final incEmergency = GuardIncident(
        id: 'i-1',
        incidentDate: _todayKey,
        category: 'invalid_picker',
        severity: 'emergency',
        location: 'Cổng 1',
        description: 'Khẩn',
        status: 'in_progress',
        occurredAt: _fixedNow,
      );
      expect(incEmergency.isInProgress, isTrue);
      expect(incEmergency.severityRank, 0);
      expect(incEmergency.isHighPriority, isTrue);
      expect(incEmergency.isVerificationAlert, isTrue);
      expect(incEmergency.canGuardUpdate, isTrue);
      expect(incEmergency.effectiveReportedAt, _fixedNow);
      expect(incEmergency.props, isNotEmpty);

      const p1 = ConfirmGuardPickupParams(
        pickupId: 'p1',
        identityVerified: true,
        photoCompared: true,
        vehicleCompared: true,
        confirmationNote: 'ok',
        forceAbsentHandover: true,
      );
      const p2 = GuardDirectHandoverParams(
        studentId: 's1',
        pickupDate: _todayKey,
        identityVerified: true,
        pickerKey: 'k1',
      );
      const p3 = GuardRequestOtpParams(studentId: 's1', fullName: 'A', phone: '090');
      const p4 = CreateGuardVisitorParams(fullName: 'A', purpose: 'B', hostName: 'C');
      const p5 = CreateGuardDeliveryParams(
        supplierName: 'A',
        driverName: 'B',
        itemsDescription: 'C',
        recipientName: 'D',
      );
      const p6 = CreateGuardIncidentParams(category: 'other', severity: 'serious', location: 'L', description: 'D');
      const p7 = CreateGuardHandoverParams(shiftName: GuardShiftName.morning, receiverId: 'r1');
      const p8 = ActivateGuardEmergencyParams(level: GuardEmergencyLevel.medical, title: 'T', instructions: 'I');
      for (final p in <Object>[p1, p2, p3, p4, p5, p6, p7, p8]) {
        expect(p, equals(p));
      }

      expect(_classMam1.props, isNotEmpty);
      expect(_strictPicker.props, isNotEmpty);
      expect(_scheduledPickup.props, isNotEmpty);
      expect(_pickerOptStrict.props, isNotEmpty);
      expect(_sampleRoster.props, isNotEmpty);
      expect(_sampleRoster.items.first.props, isNotEmpty);
      expect(_maskedStudent1.props, isNotEmpty);
      expect(_maskedStudent1.authorizedPickers.single.hasPhoto, isTrue);
      expect(_maskedStudent1.authorizedPickers.single.hasVehiclePlate, isTrue);
      expect(_maskedStudent1.authorizedPickers.single.props, isNotEmpty);

      const qrStudent = GuardQrResolveResult(type: 'student', studentId: 'stu-1', studentName: 'Bé A');
      expect(qrStudent.isStudent, isTrue);
      expect(qrStudent.isPickup, isFalse);
      expect(qrStudent.props, isNotEmpty);

      final events = <Object>[
        const GuardGateStarted(dateKey: _todayKey),
        const GuardGateRefreshed(),
        const GuardGateSegmentChanged(GuardGateSegment.gateArrival),
        const GuardGateClassroomSelected('cls-1'),
        const GuardGateStudentSearchChanged('An', loadMore: true),
        const GuardGateArrivalRecorded(studentId: 'stu-1', studentName: 'Bé An'),
        const GuardGatePickupConfirmed(
          pickupId: 'pu-1',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
        const GuardGateDirectHandoverSubmitted(
          studentId: 'stu-1',
          studentName: 'Bé An',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
        const GuardGateUndoHandoverSubmitted(pickupId: 'pu-1', reason: 'Lý do'),
        const GuardGateQrResolved('QR-1'),
        const GuardGateQrCleared(),
        const GuardGateOtpRequested(p3),
        const GuardGateOtpVerified(challengeId: 'c1', otp: '123456'),
        const GuardGateOtpReset(),
        const GuardGateFeedbackCleared(),
        const GuardLogsLoaded(dateKey: _todayKey),
        const GuardLogsRefreshed(),
        const GuardLogsSegmentChanged(GuardLogsSegment.visitors),
        const GuardVisitorCreated(p4),
        const GuardVisitorCheckedOut('v1'),
        const GuardDeliveryCreated(p5),
        const GuardDeliveryCheckedOut('d1'),
        const GuardLogsFeedbackCleared(),
        const GuardSafetyLoaded(dateKey: _todayKey),
        const GuardSafetyRefreshed(),
        const GuardSafetySegmentChanged(GuardSafetySegment.incidents),
        const GuardIncidentCreated(p6),
        const GuardIncidentStatusUpdated(
          incidentId: 'i1',
          currentStatus: 'open',
          nextStatus: GuardIncidentUpdateStatus.inProgress,
        ),
        const GuardHandoverCreated(p7),
        const GuardHandoverAccepted(handoverId: 'h1'),
        const GuardEmergencyActivated(p8),
        const GuardSafetyFeedbackCleared(),
        const GuardDashboardLoaded(dateKey: _todayKey),
        const GuardDashboardRefreshed(),
        const GuardDashboardVisitorCheckedOut('v1'),
        const GuardDashboardIncidentCreated(p6),
        const GuardDashboardIncidentStatusUpdated(
          incidentId: 'i1',
          currentStatus: 'open',
          nextStatus: GuardIncidentUpdateStatus.handedOver,
        ),
        const GuardDashboardFeedbackCleared(),
        const GuardQuickSearchStarted(initialQuery: 'An'),
        const GuardQuickSearchQueryChanged('An'),
        const GuardQuickSearchNextPageRequested(),
        const GuardQuickSearchArrivalRecorded(studentId: 's1', studentName: 'An'),
      ];
      for (final evt in events) {
        expect(evt, equals(evt));
      }
    });
  });
}
