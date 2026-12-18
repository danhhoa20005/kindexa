import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('StudentMapper', () {
    test('đọc đầy đủ summary & detail với cả dạng string và object populate', () {
      final detail = StudentMapper.detail({
        '_id': 's1',
        'studentCode': '09',
        'fullName': 'Bé Trần Gia Hân',
        'birthDate': '2023-03-15T00:00:00.000Z',
        'gender': 'female',
        'currentClassroomId': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
        'currentClassName': 'Lớp Mầm 1',
        'status': 'enrolled',
        'address': 'Cầu Giấy, Hà Nội',
        'bloodType': 'O+',
        'allergies': [
          'Đậu phộng',
          {'allergen': 'Tôm', 'severity': 'severe', 'note': 'Nổi mẩn'},
          {'allergen': 'Sữa bò', 'severity': 'mild', 'note': ''},
        ],
        'disease': {
          'name': 'Hen nhẹ',
          'description': 'Khó thở khi vận động mạnh',
          'medication': 'Ventolin',
          'note': 'Tránh gió lạnh',
        },
        'emergencyContact': {'name': 'Ông Nội', 'phone': '0909111222'},
        'growthRecords': [
          {'_id': 'g2', 'month': '2026-11', 'heightCm': 98.5, 'weightKg': 15.2, 'note': 'Tốt'},
          {'_id': 'g1', 'measuredAt': '2026-10-05T00:00:00.000Z', 'heightCm': 97, 'weightKg': 14.8},
        ],
        'vaccinations': [
          {
            '_id': 'v1',
            'vaccineName': 'Cúm mùa',
            'doseNumber': 2,
            'vaccinatedDate': '2026-09-01T00:00:00.000Z',
            'status': 'completed',
          },
          {'_id': 'v2', 'name': 'Sởi', 'note': 'Đã tiêm', 'status': 'completed'},
        ],
        'authorizedPickers': [
          {
            '_id': 'p1',
            'fullName': 'Mẹ',
            'phone': '0909888777',
            'relationship': 'Mẹ',
            'hasIdentityCard': true,
            'photoURL': 'https://cdn.example.com/me.jpg',
            'vehicleType': 'Xe máy',
            'vehiclePlate': '29A1-12345',
            'isActive': true,
          },
          {'_id': 'p2', 'fullName': 'Đã gỡ', 'isActive': false},
        ],
      });

      expect(detail.summary.id, 's1');
      expect(detail.summary.classroomId, 'c1');
      expect(detail.allergies, ['Đậu phộng', 'Tôm — Nổi mẩn', 'Sữa bò']);
      expect(detail.allergyItems, const [
        StudentAllergyItem(allergen: 'Đậu phộng', severity: 'moderate', note: ''),
        StudentAllergyItem(allergen: 'Tôm', severity: 'severe', note: 'Nổi mẩn'),
        StudentAllergyItem(allergen: 'Sữa bò', severity: 'mild', note: ''),
      ]);
      expect(
        detail.diseaseInfo,
        const StudentDiseaseInfo(
          name: 'Hen nhẹ',
          description: 'Khó thở khi vận động mạnh',
          medication: 'Ventolin',
          note: 'Tránh gió lạnh',
        ),
      );
      expect(detail.diseaseNote, 'Hen nhẹ · Khó thở khi vận động mạnh · Ventolin · Tránh gió lạnh');
      expect(detail.conditions, ['Hen nhẹ', 'Khó thở khi vận động mạnh', 'Ventolin', 'Tránh gió lạnh']);
      expect(detail.hasHealthAlert, isTrue);
      expect(detail.emergencyContactName, 'Ông Nội');
      expect(detail.growthRecords.map((g) => g.id), ['g1', 'g2']);
      expect(detail.growthRecords.last.heightCm, 98.5);
      // P2-24: Không ghép chuỗi `(mũi 2)` cứng trong mapper; lưu tách doseNumber để UI dịch theo locale.
      expect(detail.vaccinations.first.name, 'Cúm mùa');
      expect(detail.vaccinations.first.doseNumber, 2);
      expect(detail.vaccinations.last.name, 'Sởi');
      expect(detail.vaccinations.last.doseNumber, isNull);
      expect(detail.authorizedPickers, hasLength(1));
      final picker = detail.authorizedPickers.single;
      expect(picker.id, 'p1');
      expect(picker.hasIdentityCard, isTrue);
      expect(picker.photoUrl, 'https://cdn.example.com/me.jpg');
      expect(picker.vehicleType, 'Xe máy');
      expect(picker.vehiclePlate, '29A1-12345');
    });

    test('hỗ trợ disease dạng string/list cũ và chuẩn hóa giới tính', () {
      final fromString = StudentMapper.detail({
        '_id': 's3',
        'fullName': 'Bé C',
        'gender': 'Nam',
        'disease': 'Viêm mũi dị ứng',
      });
      expect(fromString.summary.gender, 'male');
      expect(fromString.diseaseInfo, const StudentDiseaseInfo(name: 'Viêm mũi dị ứng'));
      expect(fromString.conditions, ['Viêm mũi dị ứng']);

      final fromList = StudentMapper.detail({
        '_id': 's4',
        'fullName': 'Bé D',
        'gender': 'Khác',
        'disease': ['Hen nhẹ', 'Cận thị'],
      });
      expect(fromList.summary.gender, 'other');
      expect(fromList.diseaseInfo, const StudentDiseaseInfo(name: 'Hen nhẹ, Cận thị'));
      expect(fromList.conditions, ['Hen nhẹ', 'Cận thị']);
    });

    test('xử lý dữ liệu thiếu / null an toàn', () {
      final detail = StudentMapper.detail({'_id': 's2', 'fullName': 'Bé B'});
      expect(detail.allergies, isEmpty);
      expect(detail.allergyItems, isEmpty);
      expect(detail.diseaseInfo, isNull);
      expect(detail.conditions, isEmpty);
      expect(detail.hasHealthAlert, isFalse);
      expect(detail.growthRecords, isEmpty);
      expect(detail.authorizedPickers, isEmpty);
    });

    test('DATA-03: từ chối _id rỗng và lọc số đo tăng trưởng <= 0 / NaN, chấp nhận chuỗi số hợp lệ', () {
      expect(
        () => StudentMapper.summary({'_id': '   ', 'fullName': 'Bé Lỗi'}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      final detail = StudentMapper.detail({
        '_id': 's5',
        'fullName': 'Bé E',
        'growthRecords': [
          {'_id': 'g-str', 'month': '2026-11', 'heightCm': '99.5', 'weightKg': '15.4'},
          {'_id': 'g-bad', 'month': '2026-10', 'heightCm': -5, 'weightKg': 0},
          {'_id': 'g-nan', 'month': '2026-09', 'heightCm': double.nan, 'weightKg': double.infinity},
        ],
      });
      expect(detail.growthRecords, hasLength(3));
      expect(detail.growthRecords.last.heightCm, 99.5);
      expect(detail.growthRecords.last.weightKg, 15.4);
      final bad = detail.growthRecords.firstWhere((g) => g.id == 'g-bad');
      expect(bad.heightCm, isNull);
      expect(bad.weightKg, isNull);
      final nanRec = detail.growthRecords.firstWhere((g) => g.id == 'g-nan');
      expect(nanRec.heightCm, isNull);
      expect(nanRec.weightKg, isNull);
    });

    test('resolveAvatarUrl & summary đọc chuẩn HTTPS, đường dẫn tương đối, data-URI và chặn HTTP trên HTTPS', () {
      const tinyPngDataUri =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
      final httpsOrigin = Uri.parse('https://chaosin3d.io.vn');
      final httpOrigin = Uri.parse('http://192.168.1.5:5000');

      expect(
        StudentMapper.summary({
          '_id': 's-https',
          'fullName': 'Bé A',
          'avatar': 'https://cdn.example.com/kids/a.jpg',
        }, baseOrigin: httpsOrigin).avatarUrl,
        'https://cdn.example.com/kids/a.jpg',
      );
      expect(
        StudentMapper.summary({
          '_id': 's-rel',
          'fullName': 'Bé B',
          'avatar': '/uploads/students/b.jpg',
        }, baseOrigin: httpsOrigin).avatarUrl,
        'https://chaosin3d.io.vn/uploads/students/b.jpg',
      );
      expect(
        StudentMapper.summary({
          '_id': 's-data',
          'fullName': 'Bé C',
          'avatar': tinyPngDataUri,
        }, baseOrigin: httpsOrigin).avatarUrl,
        tinyPngDataUri,
      );
      // SECURITY: Chặn cleartext http:// khi ứng dụng chạy HTTPS; chỉ cho phép khi dev local dùng http://.
      expect(StudentMapper.resolveAvatarUrl('http://insecure.example.com/a.jpg', baseOrigin: httpsOrigin), isEmpty);
      expect(
        StudentMapper.resolveAvatarUrl('http://192.168.1.5:5000/uploads/a.jpg', baseOrigin: httpOrigin),
        'http://192.168.1.5:5000/uploads/a.jpg',
      );
      expect(StudentMapper.resolveAvatarUrl('javascript:alert(1)', baseOrigin: httpsOrigin), isEmpty);
    });
  });

  group('StudentRepositoryImpl', () {
    late _MockApiClient client;
    late StudentRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = StudentRepositoryImpl(client);
    });

    test('getMyChildren & getClassStudents & getStudentDetail', () async {
      when(
        () => client.get(
          ApiEndpoints.students,
          query: {'limit': 50, 'status': 'all'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé A', 'status': 'temporarily_absent'},
            {'_id': 's2', 'fullName': 'Bé B', 'status': 'graduated'},
          ],
        },
      );
      final kids = await repo.getMyChildren();
      expect(kids.valueOrNull, hasLength(1));
      expect(kids.valueOrNull?.single.id, 's1');

      when(
        () => client.get(
          ApiEndpoints.students,
          query: {'classroomId': 'c1', 'search': 'an', 'page': 1, 'limit': 50},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 's1', 'fullName': 'Bé An'},
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 2, 'totalPages': 2},
        },
      );
      final page = await repo.getClassStudents(classroomId: 'c1', search: 'an');
      expect(page.valueOrNull?.hasMore, isTrue);
      expect(page.valueOrNull?.total, 2);

      when(() => client.get(ApiEndpoints.student('s-other'), cancellation: any(named: 'cancellation')))
          .thenThrow(const AppException(NotFoundFailure()));
      final err = await repo.getStudentDetail('s-other');
      expect(err.failureOrNull, isA<NotFoundFailure>());
    });
  });
}
