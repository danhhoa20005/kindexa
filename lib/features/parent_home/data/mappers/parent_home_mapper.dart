import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/parent_home_entities.dart';

final RegExp _plainSchoolDateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final RegExp _plainClockRe = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$');

DateTime? _parseAttendanceClock(JsonMap item, String key, String todayKey) {
  final iso = item.dateTime(key);
  if (iso != null) return iso;
  final raw = item.str(key)?.trim();
  if (raw == null || raw.isEmpty) return null;
  final m = _plainClockRe.firstMatch(raw);
  final day = SchoolTime.parseDateKey(todayKey);
  if (m == null || day == null) return null;
  final h = int.tryParse(m.group(1) ?? '');
  final min = int.tryParse(m.group(2) ?? '');
  final sec = int.tryParse(m.group(3) ?? '0') ?? 0;
  if (h == null || min == null || h < 0 || h > 23 || min < 0 || min > 59) return null;
  return DateTime.utc(day.year, day.month, day.day, h, min, sec).subtract(const Duration(hours: 7));
}

String? _parseSchoolDateKey(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  if (_plainSchoolDateRe.hasMatch(trimmed)) {
    final parsed = SchoolTime.parseDateKey(trimmed);
    return parsed == null ? null : SchoolTime.dateKey(parsed);
  }
  final parsedIso = DateTime.tryParse(trimmed);
  if (parsedIso != null) return SchoolTime.dateKey(parsedIso);
  final fallback = SchoolTime.parseDateKey(trimmed);
  return fallback == null ? null : SchoolTime.dateKey(fallback);
}

String? _careDateKeyOf(JsonMap item) {
  final fromDateKey = _parseSchoolDateKey(item.str('dateKey'));
  if (fromDateKey != null) return fromDateKey;
  final fromReportDate = _parseSchoolDateKey(item.str('reportDate'));
  if (fromReportDate != null) return fromReportDate;
  final dt = item.dateTime('reportDate');
  return dt == null ? null : SchoolTime.dateKey(dt);
}

DateTime? _reportTimestampOf(JsonMap item) =>
    item.dateTime('sentAt') ?? item.dateTime('updatedAt') ?? item.dateTime('createdAt');

JsonMap? _pickLatestTodayRecord(
  List<JsonMap> items, {
  required String todayKey,
  bool Function(JsonMap item)? predicate,
}) {
  if (items.isEmpty || todayKey.trim().isEmpty) return null;
  JsonMap? best;
  DateTime? bestStamp;
  for (final item in items) {
    if (predicate != null && !predicate(item)) continue;
    if (_careDateKeyOf(item) != todayKey) continue;
    final stamp = _reportTimestampOf(item);
    final isNewer = best == null || (stamp != null && (bestStamp == null || !stamp.isBefore(bestStamp)));
    if (isNewer) {
      best = item;
      bestStamp = stamp ?? bestStamp;
    }
  }
  return best;
}

String _extractStudentPrivateNote(JsonMap report, String studentId) {
  if (studentId.trim().isEmpty) return '';
  for (final note in report.objList('studentNotes')) {
    if (note.id('studentId') == studentId) {
      return note.strOr('note').trim();
    }
  }
  return '';
}

int _pickupStatusRank(String status) => switch (status) {
  'confirmed' => 3,
  'scheduled' => 2,
  'cancelled' => 1,
  _ => 0,
};

/// Mapper read-model cho các section trang chủ phụ huynh.
///
/// NOTE: Tách biệt hoàn toàn khỏi mapper của các feature khác để đảm bảo độc lập
/// module và tránh xung đột khi phát triển song song.
abstract final class ParentHomeMapper {
  static int unreadCount(Object? body) {
    final map = requireMap(body);
    return map.intOr('unread').clamp(0, 9999);
  }

  static TodayAttendance? todayAttendance(List<JsonMap> items, String todayKey, {String? studentId}) {
    if (items.isEmpty || todayKey.trim().isEmpty) return null;
    final targetStudent = studentId?.trim();
    JsonMap? match;
    DateTime? bestStamp;
    for (final item in items) {
      if (targetStudent != null && targetStudent.isNotEmpty) {
        final itemStudentId = item.id('studentId');
        if (itemStudentId != null && itemStudentId.isNotEmpty && itemStudentId != targetStudent) continue;
      }
      if (_attendanceDateKeyOf(item) != todayKey) continue;
      final stamp =
          item.dateTime('updatedAt') ??
          item.dateTime('checkOutTime') ??
          item.dateTime('checkInTime') ??
          item.dateTime('createdAt');
      final isNewer = match == null || (stamp != null && (bestStamp == null || !stamp.isBefore(bestStamp)));
      if (isNewer) {
        match = item;
        bestStamp = stamp ?? bestStamp;
      }
    }
    if (match == null) return null;
    return TodayAttendance(
      status: match.str('status'),
      checkInTime: _parseAttendanceClock(match, 'checkInTime', todayKey),
      checkOutTime: _parseAttendanceClock(match, 'checkOutTime', todayKey),
      note: match.strOr('note').trim(),
      recordedByName: match.strOr('recordedByName').trim(),
      attendanceMethod: match.strOr('attendanceMethod', 'manual').trim().toLowerCase(),
      skipAfternoonSnack: match.boolOr('skipAfternoonSnack'),
    );
  }

  static String? _attendanceDateKeyOf(JsonMap item) {
    final fromExplicit =
        _parseSchoolDateKey(item.str('attendanceDateKey')) ??
        _parseSchoolDateKey(item.str('attendDate')) ??
        _parseSchoolDateKey(item.str('date')) ??
        _parseSchoolDateKey(item.str('attendanceDate'));
    if (fromExplicit != null) return fromExplicit;
    final parsedDate = item.dateTime('attendDate') ?? item.dateTime('date') ?? item.dateTime('attendanceDate');
    return parsedDate == null ? null : SchoolTime.dateKey(parsedDate);
  }

  static TodayPersonalCare? todayPersonalCare(List<JsonMap> items, {String? studentId, required String todayKey}) {
    final targetStudent = studentId?.trim();
    final report = _pickLatestTodayRecord(
      items,
      todayKey: todayKey,
      predicate: (item) {
        if (item.containsKey('studentNotes')) return false;
        final itemStudentId = item.id('studentId');
        final itemClassId = item.id('classroomId');
        if (itemClassId != null && itemClassId.isNotEmpty && (itemStudentId == null || itemStudentId.isEmpty)) {
          return false;
        }
        if (targetStudent == null || targetStudent.isEmpty) return true;
        return itemStudentId == null || itemStudentId.isEmpty || itemStudentId == targetStudent;
      },
    );
    if (report == null) return null;

    final personal = TodayPersonalCare(
      dateKey: todayKey,
      meals: report.strOr('meals').trim(),
      sleep: report.strOr('sleep').trim(),
      activities: report.strOr('activities').trim(),
      health: report.strOr('health').trim(),
      recordedByName: report.strOr('recordedByName').trim(),
      sentAt: report.dateTime('sentAt') ?? report.dateTime('updatedAt'),
    );
    return personal.hasContent ? personal : null;
  }

  static TodayClassCare? todayClassCare(
    List<JsonMap> items, {
    required String studentId,
    String? classroomId,
    required String todayKey,
  }) {
    final targetClass = classroomId?.trim();
    final report = _pickLatestTodayRecord(
      items,
      todayKey: todayKey,
      predicate: (item) {
        if (targetClass == null || targetClass.isEmpty) return true;
        return item.id('classroomId') == targetClass;
      },
    );
    if (report == null) return null;

    final classCare = TodayClassCare(
      dateKey: todayKey,
      className: (report.str('className') ?? report.obj('classroomId')?.str('name') ?? '').trim(),
      meals: report.strOr('meals').trim(),
      sleep: report.strOr('sleep').trim(),
      activities: report.strOr('activities').trim(),
      health: report.strOr('health').trim(),
      privateNote: _extractStudentPrivateNote(report, studentId),
      recordedByName: report.strOr('recordedByName').trim(),
      sentAt: report.dateTime('sentAt') ?? report.dateTime('updatedAt'),
    );
    return classCare.hasContent ? classCare : null;
  }

  static TodayPickupStatus? todayPickup(List<JsonMap> items, {required String studentId, required String todayKey}) {
    final targetStudent = studentId.trim();
    if (items.isEmpty || targetStudent.isEmpty || todayKey.trim().isEmpty) return null;

    JsonMap? best;
    var bestRank = 0;
    DateTime? bestStamp;
    for (final item in items) {
      if (item.id('studentId') != targetStudent) continue;
      final pickupDateKey = _parseSchoolDateKey(item.str('pickupDate'));
      if (pickupDateKey != todayKey) continue;
      final status = item.strOr('status').trim().toLowerCase();
      final rank = _pickupStatusRank(status);
      if (rank == 0) continue;
      final stamp = item.dateTime('confirmedAt') ?? item.dateTime('updatedAt') ?? item.dateTime('createdAt');
      final isBetter =
          best == null ||
          rank > bestRank ||
          (rank == bestRank && stamp != null && (bestStamp == null || !stamp.isBefore(bestStamp)));
      if (isBetter) {
        best = item;
        bestRank = rank;
        bestStamp = stamp ?? bestStamp;
      }
    }
    if (best == null) return null;

    final picker = best.obj('picker');
    return TodayPickupStatus(
      status: best.strOr('status').trim().toLowerCase(),
      confirmedAt: best.dateTime('confirmedAt'),
      pickerName: (picker?.str('fullName') ?? best.str('pickerName') ?? '').trim(),
      pickerRelationship: (picker?.str('relationship') ?? best.str('pickerRelationship') ?? '').trim(),
      confirmedByName: best.strOr('confirmedByName').trim(),
      expectedPickupTime: best.strOr('expectedPickupTime').trim(),
    );
  }

  static TodayCareSummary? todayCareReport(List<JsonMap> items, {required String studentId, required String todayKey}) {
    final report = _pickLatestTodayRecord(items, todayKey: todayKey);
    if (report == null) return null;

    final summary = TodayCareSummary(
      dateKey: todayKey,
      activities: report.strOr('activities').trim(),
      meals: report.strOr('meals').trim(),
      sleep: report.strOr('sleep').trim(),
      health: report.strOr('health').trim(),
      privateNote: _extractStudentPrivateNote(report, studentId),
      recordedByName: report.strOr('recordedByName').trim(),
      sentAt: report.dateTime('sentAt') ?? report.dateTime('updatedAt'),
    );
    return summary.hasContent ? summary : null;
  }

  static TodayMenuSummary? todayMenu(List<JsonMap> menus, {String? classroomId, required DateTime today}) {
    final todayKey = SchoolTime.dateKey(today);
    final targetClassId = classroomId?.trim();
    final hasClassFilter = targetClassId != null && targetClassId.isNotEmpty;

    final matching = menus.where((menu) {
      final rawStatus = menu.str('status')?.trim().toLowerCase() ?? '';
      if (rawStatus != 'published') return false;
      if (hasClassFilter && menu.id('classroomId') != targetClassId) return false;
      final start = menu.dateTime('startDate');
      final end = menu.dateTime('endDate');
      if (start == null || end == null) return false;
      final startKey = SchoolTime.dateKey(start);
      final endKey = SchoolTime.dateKey(end);
      return startKey.compareTo(todayKey) <= 0 && endKey.compareTo(todayKey) >= 0;
    }).toList();
    if (matching.isEmpty) return null;

    // NOTE: Ưu tiên thực đơn của đúng lớp bé đang chọn và ở trạng thái `published`.
    matching.sort((a, b) => _menuPriority(b, targetClassId).compareTo(_menuPriority(a, targetClassId)));

    final dayOfWeek = _weekdayName(today.weekday);
    if (dayOfWeek != null) {
      for (final menu in matching) {
        final summary = _extractDaySummary(menu, dayOfWeek: dayOfWeek, todayKey: todayKey);
        if (summary != null && summary.hasDishes) return summary;
      }
    }
    return TodayMenuSummary(className: matching.first.strOr('className'), isWeekPublished: true);
  }

  static TodayMenuSummary? _extractDaySummary(JsonMap menu, {required String dayOfWeek, required String todayKey}) {
    JsonMap? day;
    for (final d in menu.objList('days')) {
      if (d.str('dayOfWeek')?.toLowerCase() == dayOfWeek) {
        day = d;
        break;
      }
      final date = d.dateTime('date');
      if (date != null && SchoolTime.dateKey(date) == todayKey) {
        day = d;
        break;
      }
    }
    if (day == null) return null;
    final breakfast = _simpleMealDishes(day.obj('breakfast'));
    final lunch = _lunchDishes(day.obj('lunch'));
    final afternoon = _simpleMealDishes(day.obj('afternoonSnack'));
    final snack = afternoon.isNotEmpty ? afternoon : _simpleMealDishes(day.obj('morningSnack'));
    final dinner = _simpleMealDishes(day.obj('dinner'));
    return TodayMenuSummary(
      breakfast: breakfast,
      lunch: lunch,
      afternoonSnack: snack,
      dinner: dinner,
      totalCalories: day.intOr('totalCalories'),
      className: menu.strOr('className'),
      isWeekPublished: true,
    );
  }

  static TuitionDueSummary tuitionDue(List<JsonMap> items, {String? studentId}) {
    final targetStudent = studentId?.trim();
    var totalRemaining = 0;
    var unpaidCount = 0;
    var matchedInvoices = 0;
    DateTime? nearestDue;
    for (final item in items) {
      if (targetStudent != null && targetStudent.isNotEmpty) {
        final itemStudentId = item.id('studentId');
        if (itemStudentId != null && itemStudentId.isNotEmpty && itemStudentId != targetStudent) continue;
      }
      matchedInvoices += 1;
      final status = item.strOr('status', 'unpaid');
      if (status == 'paid' || status == 'cancelled') continue;
      final total = item.requireMoney('totalAmount');
      final paid = item.optionalMoney('paidAmount');
      final remaining = (total - paid).clamp(0, total > 0 ? total : 0);
      totalRemaining += remaining;
      unpaidCount += 1;
      final due = item.dateTime('dueDate');
      if (due != null && (nearestDue == null || due.isBefore(nearestDue))) {
        nearestDue = due;
      }
    }
    return TuitionDueSummary(
      totalRemaining: totalRemaining,
      unpaidCount: unpaidCount,
      totalInvoices: matchedInvoices,
      nearestDueDate: nearestDue,
    );
  }

  static List<HomeAnnouncementItem> announcements(List<JsonMap> items, {int limit = 2}) {
    return items
        .take(limit)
        .map(
          (json) => HomeAnnouncementItem(
            id: json.id('_id') ?? '',
            title: json.strOr('title').trim(),
            content: json.strOr('content').trim(),
            className: json.strOr('className').trim(),
            createdByName: json.strOr('createdByName').trim(),
            publishedAt: json.dateTime('publishedAt') ?? json.dateTime('createdAt'),
          ),
        )
        .toList(growable: false);
  }

  static int _menuPriority(JsonMap menu, String? classroomId) {
    var score = 0;
    if (classroomId != null && classroomId.isNotEmpty && menu.id('classroomId') == classroomId) score += 2;
    if (menu.str('status')?.toLowerCase() == 'published') score += 1;
    return score;
  }

  static String? _weekdayName(int weekday) => switch (weekday) {
    DateTime.monday => 'monday',
    DateTime.tuesday => 'tuesday',
    DateTime.wednesday => 'wednesday',
    DateTime.thursday => 'thursday',
    DateTime.friday => 'friday',
    DateTime.saturday => 'saturday',
    _ => null,
  };

  static String _simpleMealDishes(JsonMap? meal) {
    if (meal == null) return '';
    final dishes = <String>[];
    final primary = meal.strOr('dishName').trim();
    if (primary.isNotEmpty) dishes.add(primary);
    for (final item in meal.objList('items')) {
      final name = item.strOr('dishName').trim();
      if (name.isNotEmpty && !dishes.contains(name)) dishes.add(name);
    }
    return dishes.join(', ');
  }

  static String _lunchDishes(JsonMap? lunch) {
    if (lunch == null) return '';
    final dishes = <String>[];
    void addDish(String? name) {
      final cleaned = name?.trim() ?? '';
      if (cleaned.isNotEmpty && !dishes.contains(cleaned)) dishes.add(cleaned);
    }

    addDish(lunch.obj('mainDish')?.str('dishName'));
    addDish(lunch.obj('stirFryDish')?.str('dishName'));
    addDish(lunch.obj('soupDish')?.str('dishName'));
    addDish(lunch.obj('dessert')?.str('dishName'));
    for (final key in const ['mainDishes', 'stirFryDishes', 'soupDishes', 'desserts', 'items']) {
      for (final item in lunch.objList(key)) {
        addDish(item.str('dishName'));
      }
    }
    return dishes.join(', ');
  }
}
