part of 'teacher_care_bloc.dart';

final class TeacherCareState extends Equatable {
  const TeacherCareState({
    this.classroomId,
    this.dateKey,
    this.status = LoadStatus.initial,
    this.reports = const [],
    this.students = const [],
    this.studentsFailure,
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
    this.draft,
    this.baseline,
    this.stashedDrafts = const {},
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.submitMessage,
    this.failure,
    this.lastUpdated,
  });

  final String? classroomId;
  final String? dateKey;
  final LoadStatus status;

  /// Sổ lớp đã gửi (≤60, mới nhất trước) — dùng điền form & xem lịch sử.
  final List<ClassCareReport> reports;
  final List<StudentSummary> students;
  final Failure? studentsFailure;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;

  /// Bản đang soạn cho [classroomId] + [dateKey].
  final CareReportDraft? draft;

  /// Bản đã lưu trên server (hoặc rỗng nếu chưa có) để so sánh thay đổi.
  final CareReportDraft? baseline;

  /// Nháp chưa lưu của lớp/ngày khác (khóa `classroomId|dateKey`).
  final Map<String, CareReportDraft> stashedDrafts;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? submitMessage;
  final Failure? failure;
  final DateTime? lastUpdated;

  bool get isDirty => draft != null && baseline != null && !draft!.sameContentAs(baseline!);

  bool get hasUnknownWrite =>
      submitStatus == SubmitStatus.failure &&
      (submitFailure is TimeoutFailure || submitFailure is NetworkFailure || submitFailure is MalformedResponseFailure);

  /// Tra cứu nhanh cảnh báo dị ứng theo `studentId`.
  Map<String, StudentDietaryAlert> get dietaryAlertsByStudent => {
    for (final alert in dietaryAlerts?.alerts ?? const <StudentDietaryAlert>[]) alert.studentId: alert,
  };

  ClassCareReport? get existingReport => reportFor(dateKey);

  ClassCareReport? reportFor(String? key) {
    for (final r in reports) {
      if (r.dateKey == key) return r;
    }
    return null;
  }

  /// Nháp cất kèm nháp hiện tại (nếu đang có thay đổi chưa lưu).
  Map<String, CareReportDraft> stashWithCurrent() {
    final map = Map<String, CareReportDraft>.of(stashedDrafts);
    final d = draft;
    if (d != null) {
      if (isDirty) {
        map[draftKey(d)] = d;
      } else {
        map.remove(draftKey(d));
      }
    }
    return Map.unmodifiable(map);
  }

  /// Dựng baseline từ sổ server và chọn nháp: nháp cất > nháp hiện tại (nếu
  /// [keepDirty]) > bản server.
  TeacherCareState withDraftFor(String key, {required bool keepDirty}) {
    final report = reportFor(key);
    final base = CareReportDraft(
      classroomId: classroomId!,
      dateKey: key,
      content: report?.content ?? const CareContent(),
      notes: Map.unmodifiable({for (final n in report?.studentNotes ?? const <StudentCareNote>[]) n.studentId: n.note}),
    );
    final stashed = stashedDrafts['$classroomId|$key'];
    final current = (keepDirty && isDirty && draft?.dateKey == key) ? draft : null;
    final stash = Map<String, CareReportDraft>.of(stashedDrafts)..remove('$classroomId|$key');
    return copyWith(
      baseline: () => base,
      draft: () => current ?? stashed ?? base,
      stashedDrafts: Map.unmodifiable(stash),
    );
  }

  TeacherCareState copyWith({
    String? dateKey,
    LoadStatus? status,
    List<ClassCareReport>? reports,
    List<StudentSummary>? students,
    Failure? Function()? studentsFailure,
    ClassroomDietaryAlerts? Function()? dietaryAlerts,
    Failure? Function()? dietaryAlertsFailure,
    CareReportDraft? Function()? draft,
    CareReportDraft? Function()? baseline,
    Map<String, CareReportDraft>? stashedDrafts,
    SubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    String? Function()? submitMessage,
    Failure? Function()? failure,
    DateTime? lastUpdated,
  }) {
    return TeacherCareState(
      classroomId: classroomId,
      dateKey: dateKey ?? this.dateKey,
      status: status ?? this.status,
      reports: reports ?? this.reports,
      students: students ?? this.students,
      studentsFailure: studentsFailure == null ? this.studentsFailure : studentsFailure(),
      dietaryAlerts: dietaryAlerts == null ? this.dietaryAlerts : dietaryAlerts(),
      dietaryAlertsFailure: dietaryAlertsFailure == null ? this.dietaryAlertsFailure : dietaryAlertsFailure(),
      draft: draft == null ? this.draft : draft(),
      baseline: baseline == null ? this.baseline : baseline(),
      stashedDrafts: stashedDrafts ?? this.stashedDrafts,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
      submitMessage: submitMessage == null ? this.submitMessage : submitMessage(),
      failure: failure == null ? this.failure : failure(),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    dateKey,
    status,
    reports,
    students,
    studentsFailure,
    dietaryAlerts,
    dietaryAlertsFailure,
    draft,
    baseline,
    stashedDrafts,
    submitStatus,
    submitFailure,
    submitMessage,
    failure,
    lastUpdated,
  ];
}
