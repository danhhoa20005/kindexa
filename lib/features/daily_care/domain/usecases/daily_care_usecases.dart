import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/care_entities.dart';
import '../repositories/daily_care_repository.dart';

class GetClassCareReports {
  const GetClassCareReports(this._repository);

  final DailyCareRepository _repository;

  Future<Result<List<ClassCareReport>>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getClassCareReports(classroomId, cancellation: cancellation);
}

class GetStudentDailyReports {
  const GetStudentDailyReports(this._repository);

  final DailyCareRepository _repository;

  Future<Result<List<StudentDailyReport>>> call(String studentId, {Cancellation? cancellation}) =>
      _repository.getStudentDailyReports(studentId, cancellation: cancellation);
}

/// Gửi sổ lớp. Kiểm tra cục bộ trước để không gửi request chắc chắn bị 422.
class SaveClassCareReport {
  const SaveClassCareReport(this._repository, {String Function()? today}) : _today = today;

  final DailyCareRepository _repository;
  final String Function()? _today;

  Future<Result<String?>> call(CareReportDraft draft) async {
    if (!draft.hasContent) return const Result.failure(ValidationFailure(code: 'CARE_EMPTY'));
    if (draft.exceedsLimit) return const Result.failure(ValidationFailure(code: 'CARE_TOO_LONG'));
    final today = _today?.call();
    if (today != null && draft.dateKey.compareTo(today) > 0) {
      return const Result.failure(ValidationFailure(code: 'CARE_FUTURE_DATE'));
    }
    return _repository.saveClassCareReport(draft);
  }
}

class SaveStudentDailyReport {
  const SaveStudentDailyReport(this._repository);

  final DailyCareRepository _repository;

  Future<Result<String?>> call({required String studentId, required String dateKey, required CareContent content}) {
    if (content.isEmpty) return Future.value(const Result.failure(ValidationFailure(code: 'CARE_EMPTY')));
    if (content.exceedsLimit) return Future.value(const Result.failure(ValidationFailure(code: 'CARE_TOO_LONG')));
    return _repository.saveStudentDailyReport(studentId: studentId, dateKey: dateKey, content: content.trimmed);
  }
}

/// Gộp sổ lớp + nhật ký riêng thành timeline theo ngày (mới nhất trước).
///
/// SECURITY: lưu ý riêng chỉ lấy đúng của [studentId] (xem [ClassCareReport.noteFor]).
List<CareDay> buildCareTimeline({
  required String studentId,
  required List<ClassCareReport> classReports,
  required List<StudentDailyReport> personalReports,
}) {
  final keys = <String>{...classReports.map((r) => r.dateKey), ...personalReports.map((r) => r.dateKey)}
    ..removeWhere((k) => k.isEmpty);
  final days = [
    for (final key in keys)
      () {
        final cls = _firstWhereOrNull(classReports, (r) => r.dateKey == key);
        return CareDay(
          dateKey: key,
          classReport: cls,
          privateNote: cls?.noteFor(studentId),
          personal: _firstWhereOrNull(personalReports, (r) => r.dateKey == key),
        );
      }(),
  ]..sort((a, b) => b.dateKey.compareTo(a.dateKey));
  // Bỏ ngày rỗng: sổ lớp không có nội dung chung, không có lưu ý riêng cho bé và không có nhật ký riêng.
  days.removeWhere(
    (d) => d.personal == null && d.privateNote == null && (d.classReport == null || d.classReport!.content.isEmpty),
  );
  return days;
}

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}
