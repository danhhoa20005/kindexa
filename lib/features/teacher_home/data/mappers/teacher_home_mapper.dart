import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/allergy_safety_parser.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/teacher_home_entities.dart';

/// Mapper DTO cho các khối dashboard giáo viên — đối chiếu trực tiếp
/// `reportController`, `pickupController`, `attendanceController`,
/// `classCommunicationController`, `nutritionController`, `notificationController`.
abstract final class TeacherHomeMapper {
  static final RegExp _plainDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static const List<String> _careFields = ['activities', 'meals', 'sleep', 'health'];

  /// Top-level `unread` từ `GET /notifications?limit=1`.
  static int unreadCount(Object? body) => requireMap(body).intOr('unread');

  /// `GET /reports/class/:classroomId` → `data`.
  ///
  /// SAFETY (`GV-04`): Chỉ công nhận `hasExactHeadcount = true` khi máy chủ trả `totalStudents >= 0`
  /// rõ ràng và không mâu thuẫn với số bản ghi đã điểm danh (`recorded <= totalStudents`).
  static ClassOverview classOverview(JsonMap data) {
    final rawTotal = data.integer('totalStudents');
    final present = data.intOr('present');
    final late = data.intOr('late');
    final absent = data.intOr('absent');
    final absentPermission = data.integer('absentPermission') ?? data.intOr('absent_permission');
    final recorded = present + late + absent + absentPermission;
    final hasValidExactTotal = rawTotal != null && rawTotal >= 0 && recorded <= rawTotal;
    return ClassOverview(
      className: data.strOr('className'),
      totalStudents: hasValidExactTotal ? rawTotal : recorded,
      present: present,
      late: late,
      absent: absent,
      absentPermission: absentPermission,
      hasExactHeadcount: hasValidExactTotal,
    );
  }

  /// `GET /attendance/class/:classroomId?date=:date` (+ tổng sĩ số từ `/students` nếu có) khi `reports=OFF` hoặc lỗi.
  ///
  /// SAFETY (`GV-04`): `fallbackStudentCount` từ bộ nhớ lớp chỉ là gợi ý tham khảo khi `/students`
  /// không khả dụng — tuyệt đối không bật `hasExactHeadcount = true` nếu thiếu `exactStudentTotal`
  /// hợp lệ từ `/students` hoặc khi `recorded > exactStudentTotal`.
  static ClassOverview attendanceClassOverview(
    List<JsonMap> records, {
    String className = '',
    int? exactStudentTotal,
    int? fallbackStudentCount,
  }) {
    var present = 0;
    var late = 0;
    var absent = 0;
    var absentPermission = 0;
    final seenStudents = <String>{};
    for (final json in records) {
      final sid = json.id('studentId') ?? '';
      if (sid.isNotEmpty && !seenStudents.add(sid)) continue;
      final status = json.strOr('status').trim().toLowerCase();
      switch (status) {
        case 'present':
          present++;
        case 'late':
          late++;
        case 'absent' || 'absent_no_permission':
          absent++;
        case 'absent_permission':
          absentPermission++;
      }
    }
    final recorded = present + late + absent + absentPermission;
    if (exactStudentTotal != null && exactStudentTotal >= 0 && recorded <= exactStudentTotal) {
      return ClassOverview(
        className: className,
        totalStudents: exactStudentTotal,
        present: present,
        late: late,
        absent: absent,
        absentPermission: absentPermission,
        hasExactHeadcount: true,
      );
    }
    final unverifiedTotal = (fallbackStudentCount != null && fallbackStudentCount > recorded)
        ? fallbackStudentCount
        : recorded;
    return ClassOverview(
      className: className,
      totalStudents: unverifiedTotal,
      present: present,
      late: late,
      absent: absent,
      absentPermission: absentPermission,
      hasExactHeadcount: false,
    );
  }

  /// `GET /class-communication/care-reports?classroomId=:id` lọc đúng `classroomId` + `SchoolTime.dateKey == dateKey`.
  static TodayCareOverview todayCareOverview(
    List<JsonMap> items, {
    required String classroomId,
    required String dateKey,
  }) {
    JsonMap? matched;
    DateTime? matchedAt;
    for (final json in items) {
      final itemClassId = json.id('classroomId') ?? '';
      if (itemClassId != classroomId || _careDateKey(json) != dateKey) continue;
      final stamp = json.dateTime('sentAt') ?? json.dateTime('updatedAt');
      if (matched == null || (stamp != null && (matchedAt == null || stamp.isAfter(matchedAt)))) {
        matched = json;
        matchedAt = stamp;
      }
    }
    if (matched == null) return const TodayCareOverview(hasSentClassReport: false);
    final filled = _careFields.where((k) => matched!.strOr(k).trim().isNotEmpty).length;
    final notesCount = matched
        .objList('studentNotes')
        .where((n) => (n.id('studentId') ?? '').isNotEmpty && n.strOr('note').trim().isNotEmpty)
        .length;
    final author = matched.str('recordedByName') ?? matched.obj('recordedBy')?.str('fullName') ?? '';
    return TodayCareOverview(
      hasSentClassReport: true,
      filledCommonCount: filled,
      studentNotesCount: notesCount,
      recordedByName: author.trim(),
      sentAt: matchedAt,
    );
  }

  /// `GET /pickups/class-roster/:classroomId` — ưu tiên phân hoạch rời nhau trực tiếp trên `data['roster']`
  /// để 1 bé đã về + 24 bé chưa điểm danh KHÔNG BAO GIỜ tạo `isAllHandedOver == true`.
  static PickupOverview pickupOverview(JsonMap data) {
    final rawRoster = data['roster'];
    if (rawRoster is List<Object?>) {
      return _pickupFromRoster(rawRoster.whereType<JsonMap>().toList(growable: false));
    }
    final summary = data.obj('summary') ?? data;
    return PickupOverview(
      totalStudents: summary.intOr('totalStudents'),
      presentCount: summary.intOr('presentCount'),
      departedCount: summary.intOr('departedCount'),
      waitingCount: summary.intOr('waitingCount'),
      unmarkedCount: summary.intOr('unmarkedCount'),
      absentCount: summary.intOr('absentCount'),
    );
  }

  static PickupOverview _pickupFromRoster(List<JsonMap> roster) {
    var presentCount = 0;
    var departedCount = 0;
    var waitingCount = 0;
    var unmarkedCount = 0;
    var absentCount = 0;
    for (final item in roster) {
      final departed = item.boolOr('departed') || item.obj('confirmedPickup')?.strOr('status') == 'confirmed';
      final att = item.strOr('attendanceStatus', 'unmarked').trim().toLowerCase();
      final isPresent = item.boolOr('isPresentToday') || att == 'present' || att == 'late';
      final isAbsent = att == 'absent' || att == 'absent_permission' || att == 'absent_no_permission';
      if (departed) {
        departedCount++;
        if (isPresent) presentCount++;
      } else if (isPresent) {
        presentCount++;
        waitingCount++;
      } else if (isAbsent) {
        absentCount++;
      } else {
        unmarkedCount++;
      }
    }
    return PickupOverview(
      totalStudents: roster.length,
      presentCount: presentCount,
      departedCount: departedCount,
      waitingCount: waitingCount,
      unmarkedCount: unmarkedCount,
      absentCount: absentCount,
    );
  }

  static String _careDateKey(JsonMap json) {
    final fromKey = _parseSchoolDateKey(json.str('dateKey'));
    return fromKey.isNotEmpty ? fromKey : _parseSchoolDateKey(json.str('reportDate'));
  }

  static String _parseSchoolDateKey(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return '';
    if (_plainDatePattern.hasMatch(trimmed)) {
      final parsed = SchoolTime.parseDateKey(trimmed);
      return parsed == null ? '' : SchoolTime.dateKey(parsed);
    }
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return SchoolTime.dateKey(iso);
    final fallback = SchoolTime.parseDateKey(trimmed);
    return fallback == null ? '' : SchoolTime.dateKey(fallback);
  }

  /// `GET /attendance/leave-requests?status=pending` — lọc đúng lớp đang chọn.
  static List<PendingLeaveItem> pendingLeaves(List<JsonMap> items, {required String classroomId}) {
    return items
        .map(
          (json) => PendingLeaveItem(
            id: json.id('_id') ?? '',
            studentName: json.strOr('studentName'),
            classroomId: json.id('classroomId') ?? '',
            startDate: json.strOr('startDate'),
            endDate: json.strOr('endDate'),
            reason: json.strOr('reason'),
          ),
        )
        .where((item) => item.classroomId == classroomId)
        .toList(growable: false);
  }

  /// `GET /nutrition/classrooms/:id/dietary-alerts` — `count`, `classroomName`,
  /// `blockedAllergens` và `data` đều nằm ở top-level (`HN9-004` fail-closed).
  static DietaryAlertsOverview dietaryAlerts(JsonMap body) {
    final alerts = requireStrictDataList(body).map(_studentDietaryAlert).toList(growable: false);
    final blockedAllergens = AllergySafetyParser.parseStrictAllergenStrings(body, 'blockedAllergens');
    final rawCount = body.integer('count') ?? 0;
    final minEffective = alerts.isNotEmpty ? alerts.length : (blockedAllergens.isNotEmpty ? 1 : 0);
    return DietaryAlertsOverview(
      classroomName: body.strOr('classroomName'),
      count: rawCount >= minEffective ? rawCount : minEffective,
      blockedAllergens: blockedAllergens,
      alerts: alerts,
    );
  }

  static StudentDietaryAlert _studentDietaryAlert(JsonMap json) {
    if (json.containsKey('disease') || json.containsKey('medicalNotes')) {
      AllergySafetyParser.hasStrictMedicalNote(json);
    }
    final entries = AllergySafetyParser.parseStrictAllergyEntries(
      json['allergies'],
      fieldName: 'teacher dietary alert allergies',
    );
    return StudentDietaryAlert(
      studentId: AllergySafetyParser.requireStudentId(json, context: 'teacher dietary alert'),
      studentName:
          AllergySafetyParser.strictOptionalString(json, 'studentName', context: 'teacher dietary alert') ?? '',
      allergens: List<String>.unmodifiable([
        for (final entry in entries) entry.note.isEmpty ? entry.allergen : '${entry.allergen} — ${entry.note}',
      ]),
      medicalNote:
          AllergySafetyParser.strictOptionalString(json, 'medicalNote', context: 'teacher dietary alert') ?? '',
      maxSeverity: _highestSeverity(entries),
    );
  }

  /// `GET /reports/dashboard` → `data.operationalAlerts`.
  static List<OperationalAlert> operationalAlerts(JsonMap data) {
    return data
        .objList('operationalAlerts')
        .map(
          (json) => OperationalAlert(
            key: json.strOr('key'),
            title: json.strOr('title'),
            message: json.strOr('message'),
            severity: json.strOr('severity', 'info'),
            type: json.strOr('type'),
            link: json.strOr('link'),
          ),
        )
        .where((a) => a.title.isNotEmpty || a.message.isNotEmpty)
        .toList(growable: false);
  }

  static String _highestSeverity(List<ParsedAllergyEntry> entries) {
    if (entries.isEmpty) return 'moderate';
    var bestRank = 0;
    var best = 'mild';
    for (final entry in entries) {
      final rank = switch (entry.severity) {
        'anaphylaxis' => 4,
        'severe' => 3,
        'moderate' => 2,
        _ => 1,
      };
      if (rank > bestRank) {
        bestRank = rank;
        best = entry.severity;
      }
    }
    return best;
  }
}
