import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/auth/presentation/pages/unsupported_role_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

/// Adapter giả tối thiểu cho integration_test không cần mạng (khi không truyền
/// `--dart-define=LIVE_API_URL`). Phủ trọn luồng UI: đăng nhập → chuyển tab →
/// đổi con → đăng xuất → đăng nhập giáo viên.
class _JourneyAdapter implements HttpClientAdapter {
  String _role = 'parent';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final p = options.path;
    if (p.endsWith('/auth/login')) {
      final body = options.data as Map<String, Object?>?;
      final requested = body?['username']?.toString().trim() ?? 'parent';
      _role = const {'parent', 'teacher', 'principal', 'accountant', 'chef', 'hr', 'guard', 'admin'}.contains(requested)
          ? requested
          : 'parent';
      return _ok({
        'success': true,
        'token': 'e2e-token-$_role',
        'tenant': {'_id': 't1', 'code': 'KINDEXA-A', 'name': 'Kindexa A', 'status': 'active'},
        'user': {
          '_id': 'u-$_role',
          'username': _role,
          'role': _role,
          'profile': {'fullName': 'User $_role (E2E)'},
        },
      });
    }
    if (p.endsWith('/auth/logout')) return _ok({'success': true});
    if (p.endsWith('/students')) {
      // Dữ liệu hai con của phụ huynh phải được lọc theo lớp khi giáo viên xem danh sách.
      final classroomId = options.queryParameters['classroomId'];
      final students = [
        {'_id': 's1', 'fullName': 'Bé Gia Hân', 'classroomId': 'c1', 'className': 'Lớp Mầm 1', 'status': 'enrolled'},
        {'_id': 's2', 'fullName': 'Bé Minh Khôi', 'classroomId': 'c2', 'className': 'Lớp Chồi 1', 'status': 'enrolled'},
      ].where((student) => classroomId == null || student['classroomId'] == classroomId).toList();
      return _ok({
        'data': students,
        'pagination': {'page': 1, 'limit': 50, 'total': students.length, 'totalPages': 1},
      });
    }
    if (p.contains('/students/')) {
      return _ok({
        'data': {
          '_id': 's1',
          'fullName': 'Bé Gia Hân',
          'classroomId': 'c1',
          'className': 'Lớp Mầm 1',
          'authorizedPickers': [
            {'_id': 'pk1', 'fullName': 'Chị Ngọc', 'phone': '0909888777', 'relationship': 'Mẹ', 'isActive': true},
          ],
        },
      });
    }
    if (p.endsWith('/classrooms')) {
      return _ok({
        'data': [
          {
            '_id': 'c1',
            'name': 'Lớp Mầm 1',
            'statistics': {'currentStudents': 1},
          },
        ],
      });
    }
    if (p.contains('/reports/class/')) {
      return _ok({
        'data': {
          'className': 'Lớp Mầm 1',
          'totalStudents': 1,
          'present': 1,
          'absent': 0,
          'late': 0,
          'absentPermission': 0,
        },
      });
    }
    if (p.contains('/reports/dashboard')) {
      return _ok({
        'data': {'operationalAlerts': <Object?>[]},
      });
    }
    if (p.contains('/pickups/class-roster/')) {
      return _ok({
        'data': {
          'classroom': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
          'pickupDate': options.queryParameters['pickupDate']?.toString() ?? '2026-12-09',
          'summary': {'totalStudents': 1, 'presentCount': 1, 'departedCount': 0, 'waitingCount': 1},
          'roster': <Object?>[],
        },
      });
    }
    if (p.contains('/dietary-alerts')) {
      return _ok({'classroomName': 'Lớp Mầm 1', 'count': 0, 'blockedAllergens': <Object?>[], 'data': <Object?>[]});
    }
    if (p.contains('/notifications')) {
      return _ok({
        'success': true,
        'data': <Object?>[],
        'unread': 0,
        'pagination': {'page': 1, 'limit': 20, 'total': 0, 'totalPages': 1},
      });
    }
    if (p.contains('/chat/conversations')) {
      return _ok({
        'data': <Object?>[],
        'pagination': {'page': 1, 'limit': 20, 'total': 0, 'totalPages': 1},
      });
    }
    if (p.contains('/daily-reports')) {
      return _ok({
        'data': [
          {
            '_id': 'dr1',
            'studentId': 's1',
            'dateKey': '2026-12-18',
            'meals': 'Ăn hết suất trưa',
            'sleep': 'Ngủ ngon 120 phút',
          },
        ],
      });
    }
    if (p.contains('/tuition')) {
      return _ok({
        'data': [
          {
            '_id': 'inv1',
            'studentId': 's1',
            'month': '12-2026',
            'totalAmount': 2500000,
            'paidAmount': 2500000,
            'remainingAmount': 0,
            'status': 'paid',
          },
        ],
      });
    }
    if (p.contains('/attendance')) {
      return _ok({
        'data': [
          {
            '_id': 'att1',
            'studentId': 's1',
            'classroomId': 'c1',
            'attendDate': '2026-12-18T00:00:00Z',
            'status': 'present',
          },
        ],
      });
    }
    return _ok({'success': true, 'data': <Object?>[]});
  }

  ResponseBody _ok(Map<String, Object?> map) => ResponseBody.fromString(
    _encodeJson(map),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  static String _encodeJson(Object? v) {
    if (v == null) return 'null';
    if (v is bool || v is num) return v.toString();
    if (v is String) return '"${v.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"';
    if (v is List<Object?>) return '[${v.map(_encodeJson).join(',')}]';
    if (v is Map<String, Object?>) {
      return '{${v.entries.map((e) => '${_encodeJson(e.key)}:${_encodeJson(e.value)}').join(',')}}';
    }
    return '""';
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _signOut(WidgetTester tester) async {
  final logout = find.text('Đăng xuất');
  await tester.scrollUntilVisible(logout, 200);
  // Trên iOS cần chờ khung hình sau khi cuộn để nút thoát nằm trên thanh tab.
  await tester.pumpAndSettle();
  await tester.tap(logout.hitTestable());
  await tester.pumpAndSettle();
  await tester.tap(logout.last.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E2E: đăng nhập Phụ huynh → chuyển tab → đăng xuất → đăng nhập Giáo viên', (tester) async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
    const liveUrl = String.fromEnvironment('LIVE_API_URL');
    const qaPassword = String.fromEnvironment('LIVE_QA_PASSWORD', defaultValue: '123456');
    const liveSchoolCode = String.fromEnvironment('LIVE_SCHOOL_CODE', defaultValue: 'KINDEXA-QA-A');
    final initialPrefs = <String, Object>{
      'storage.schemaVersion': 2,
      'app.onboardingSeen': true,
      if (liveUrl.isNotEmpty) 'auth.lastSchoolCode': liveSchoolCode,
    };
    SharedPreferences.setMockInitialValues(initialPrefs);
    final nativePrefs = await SharedPreferences.getInstance();
    await nativePrefs.clear();
    await nativePrefs.setInt('storage.schemaVersion', 2);
    await nativePrefs.setBool('app.onboardingSeen', true);
    if (liveUrl.isNotEmpty) {
      await nativePrefs.setString('auth.lastSchoolCode', liveSchoolCode);
    }
    await sl.reset();

    await configureDependencies(
      AppConfig.parse(env: 'dev', baseUrl: liveUrl.isEmpty ? 'http://127.0.0.1:5055/api/v1' : liveUrl),
      tokenStorage: InMemoryTokenStorage(),
      networkInfo: _AlwaysOnline(),
    );
    if (liveUrl.isEmpty) {
      sl<Dio>().httpClientAdapter = _JourneyAdapter();
    }

    await tester.pumpWidget(const SchoolApp());
    await tester.pumpAndSettle();

    // 1. Màn đăng nhập (phụ huynh).
    expect(find.text('Tên đăng nhập'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'parent');
    await tester.enterText(find.byType(TextField).at(1), qaPassword);
    await tester.tap(find.text('Đăng nhập').first);
    await tester.pumpAndSettle();

    // 2. Vào Parent Shell — thấy tên bé và đủ 5 luồng chính (Trang chủ, Sổ bé, Đón trẻ, Menu/Học phí).
    expect(find.textContaining('Gia Hân'), findsWidgets);
    await tester.tap(find.text('Sổ bé'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đón trẻ'));
    await tester.pumpAndSettle();
    if (liveUrl.isEmpty) expect(find.textContaining('Chị Ngọc'), findsWidgets);
    await tester.tap(find.text('Menu').last);
    await tester.pumpAndSettle();
    if (find.text('Học phí').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Học phí').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Học phí').first);
      await tester.pumpAndSettle();
      final backBtn = find.byType(BackButton);
      if (backBtn.evaluate().isNotEmpty) {
        await tester.tap(backBtn.first);
        await tester.pumpAndSettle();
      }
    }

    // 3. Đăng xuất từ Menu.
    await _signOut(tester);

    // 4. Đăng nhập Giáo viên & kiểm chứng 5 vai trò vận hành còn lại.
    expect(find.text('Tên đăng nhập'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'teacher');
    await tester.enterText(find.byType(TextField).at(1), qaPassword);
    await tester.tap(find.text('Đăng nhập').first);
    await tester.pumpAndSettle();

    // 5. Vào Teacher Shell — thấy tên lớp, danh sách lớp & màn Điểm danh.
    expect(find.text('Lớp Mầm 1'), findsWidgets);
    await tester.tap(find.text('Lớp học'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gia Hân'), findsWidgets);
    if (liveUrl.isEmpty) expect(find.textContaining('Minh Khôi'), findsNothing);
    if (find.text('Điểm danh').evaluate().isNotEmpty) {
      await tester.tap(find.text('Điểm danh').first);
      await tester.pumpAndSettle();
      final backBtn = find.byType(BackButton);
      if (backBtn.evaluate().isNotEmpty) {
        await tester.tap(backBtn.first);
        await tester.pumpAndSettle();
      }
    }

    for (final (staffRole, expectedTab) in const <(String, String)>[
      ('principal', 'Phê duyệt'),
      ('accountant', 'Học phí'),
      ('chef', 'Thực đơn'),
      ('hr', 'Phân công'),
      ('guard', 'Trực cổng'),
    ]) {
      await tester.tap(find.text('Menu').last);
      await tester.pumpAndSettle();
      await _signOut(tester);

      await tester.enterText(find.byType(TextField).at(0), staffRole);
      await tester.enterText(find.byType(TextField).at(1), qaPassword);
      await tester.tap(find.text('Đăng nhập').first);
      await tester.pumpAndSettle();
      expect(find.text(expectedTab), findsWidgets);
    }

    // 6. Kiểm chứng vai trò quản trị Web (`admin_web` / `admin`) bị chặn tại UnsupportedRolePage.
    await tester.tap(find.text('Menu').last);
    await tester.pumpAndSettle();
    await _signOut(tester);

    await tester.enterText(find.byType(TextField).at(0), liveUrl.isEmpty ? 'admin' : 'admin_web');
    await tester.enterText(find.byType(TextField).at(1), qaPassword);
    await tester.tap(find.text('Đăng nhập').first);
    await tester.pumpAndSettle();
    expect(find.byType(UnsupportedRolePage), findsOneWidget);
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Tên đăng nhập'), findsOneWidget);
  });
}
