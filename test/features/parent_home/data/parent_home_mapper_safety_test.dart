import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/parent_home/data/mappers/parent_home_mapper.dart';

void main() {
  group('ParentHomeMapper.todayAttendance — HN-024 Data Safety', () {
    test('KHÔNG bao giờ fallback sang items.first khi chỉ có bản ghi ngày hôm qua/ngày khác', () {
      final result = ParentHomeMapper.todayAttendance([
        {
          '_id': 'att-yesterday',
          'attendanceDateKey': '2026-12-03',
          'status': 'present',
          'checkInTime': '2026-12-03T00:45:00.000Z',
        },
        {'_id': 'att-older', 'date': '2026-12-02T01:00:00.000Z', 'status': 'absent'},
      ], '2026-12-04');

      expect(result, isNull);
    });

    test('khớp nghiêm ngặt theo attendanceDateKey hoặc date/attendanceDate theo múi giờ trường UTC+7', () {
      // 2026-12-03T18:00:00.000Z == 2026-12-04 01:00:00 UTC+7 (hôm nay)
      final fromUtcDate = ParentHomeMapper.todayAttendance([
        {'_id': 'att-prev', 'date': '2026-12-03T16:59:59.000Z', 'status': 'absent'},
        {'_id': 'att-today', 'date': '2026-12-03T18:00:00.000Z', 'status': 'present', 'note': 'Đã vào lớp'},
      ], '2026-12-04');

      expect(fromUtcDate, isNotNull);
      expect(fromUtcDate!.status, 'present');
      expect(fromUtcDate.note, 'Đã vào lớp');

      // Hỗ trợ trường attendanceDate khi không có attendanceDateKey và date
      final fromAttendanceDate = ParentHomeMapper.todayAttendance([
        {'_id': 'att-2', 'attendanceDate': '2026-12-04T01:15:00.000Z', 'status': 'late', 'recordedByName': 'Cô Hoa'},
      ], '2026-12-04');

      expect(fromAttendanceDate, isNotNull);
      expect(fromAttendanceDate!.status, 'late');
      expect(fromAttendanceDate.recordedByName, 'Cô Hoa');
    });

    test('trả null khi bản ghi không có thông tin ngày hoặc todayKey rỗng', () {
      expect(
        ParentHomeMapper.todayAttendance([
          {'_id': 'att-no-date', 'status': 'present'},
        ], '2026-12-04'),
        isNull,
      );
      expect(
        ParentHomeMapper.todayAttendance([
          {'_id': 'att-1', 'attendanceDateKey': '2026-12-04', 'status': 'present'},
        ], ''),
        isNull,
      );
    });

    test('FR-012: hỗ trợ checkInTime định dạng giờ ngắn HH:mm theo ngày trường UTC+7', () {
      final parsed = ParentHomeMapper.todayAttendance([
        {'_id': 'att-hhmm', 'attendanceDateKey': '2026-12-04', 'status': 'present', 'checkInTime': '07:35'},
      ], '2026-12-04');

      expect(parsed, isNotNull);
      expect(parsed!.checkInTime, isNotNull);
      expect(parsed.checkInTime!.toUtc(), DateTime.utc(2026, 12, 4, 0, 35));
    });
  });

  group('DATA-02: ParentHomeMapper.tuitionDue', () {
    test('ném MalformedResponseFailure khi totalAmount hoặc paidAmount sai kiểu', () {
      expect(
        () => ParentHomeMapper.tuitionDue([
          {'_id': 'inv-1', 'totalAmount': 'invalid', 'paidAmount': 0, 'status': 'unpaid'},
        ]),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => ParentHomeMapper.tuitionDue([
          {'_id': 'inv-2', 'totalAmount': 2000000, 'paidAmount': 'corrupt', 'status': 'partial'},
        ]),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });
  });
}
