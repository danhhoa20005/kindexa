import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

export 'kitchen_reconciliation_entities.dart';

/// Lớp học rút gọn lấy từ `GET /nutrition/classrooms` (bếp không gọi `GET /classrooms`).
class KitchenClassroomSummary extends Equatable {
  const KitchenClassroomSummary({
    required this.id,
    required this.name,
    this.ageGroup = '',
    this.schoolYear = '',
    this.status = 'active',
  });

  final String id;
  final String name;
  final String ageGroup;
  final String schoolYear;
  final String status;

  @override
  List<Object?> get props => [id, name, ageGroup, schoolYear, status];
}

/// Chi tiết kế hoạch suất ăn một lớp trong ngày (`GET /nutrition/servings/daily`).
class ClassroomServingPlan extends Equatable {
  const ClassroomServingPlan({
    required this.classroomId,
    required this.className,
    this.totalEnrolledStudents = 0,
    this.actualPresentStudents = 0,
    this.lateStudents = 0,
    this.absentCount = 0,
    this.unmarkedCount = 0,
    this.recommendedServings = 0,
    this.standardServingsCount = 0,
    this.allergyTraysCount = 0,
    this.excludedServingsCount = 0,
    this.attendanceComplete = true,
    this.presentStudentIds = const [],
  });

  final String classroomId;
  final String className;
  final int totalEnrolledStudents;
  final int actualPresentStudents;
  final int lateStudents;
  final int absentCount;
  final int unmarkedCount;
  final int recommendedServings;
  final int standardServingsCount;
  final int allergyTraysCount;
  final int excludedServingsCount;
  final bool attendanceComplete;
  final List<String> presentStudentIds;

  /// Đếm chính xác số học sinh có mặt hôm nay thuộc diện dị ứng/chế độ ăn riêng.
  int presentSpecialDietCount(ClassroomAllergySummary summary) {
    if (presentStudentIds.isEmpty || summary.alerts.isEmpty) return 0;
    final presentSet = presentStudentIds.toSet();
    return summary.alerts.where((alert) => presentSet.contains(alert.studentId)).length;
  }

  /// Danh sách học sinh dị ứng/bệnh lý thực sự có mặt hôm nay.
  List<KitchenDietaryAlert> presentSpecialDietAlerts(ClassroomAllergySummary summary) {
    if (presentStudentIds.isEmpty || summary.alerts.isEmpty) return const [];
    final presentSet = presentStudentIds.toSet();
    return summary.alerts.where((alert) => presentSet.contains(alert.studentId)).toList(growable: false);
  }

  @override
  List<Object?> get props => [
    classroomId,
    className,
    totalEnrolledStudents,
    actualPresentStudents,
    lateStudents,
    absentCount,
    unmarkedCount,
    recommendedServings,
    standardServingsCount,
    allergyTraysCount,
    excludedServingsCount,
    attendanceComplete,
    presentStudentIds,
  ];
}

/// Kế hoạch suất ăn toàn trường trong một ngày làm việc.
class DailyServingPlan extends Equatable {
  const DailyServingPlan({
    required this.dateKey,
    this.totalEnrolledStudents = 0,
    this.totalStudentsPresent = 0,
    this.totalAbsentStudents = 0,
    this.totalUnmarkedStudents = 0,
    this.totalRecommendedServings = 0,
    this.totalAllergyTraysCount = 0,
    this.totalExcludedServingsCount = 0,
    this.classBreakdown = const [],
  });

  final String dateKey;
  final int totalEnrolledStudents;
  final int totalStudentsPresent;
  final int totalAbsentStudents;
  final int totalUnmarkedStudents;
  final int totalRecommendedServings;
  final int totalAllergyTraysCount;
  final int totalExcludedServingsCount;
  final List<ClassroomServingPlan> classBreakdown;

  List<ClassroomServingPlan> get missingAttendanceClasses =>
      classBreakdown.where((c) => !c.attendanceComplete || c.unmarkedCount > 0).toList(growable: false);

  /// Tổng suất của các lớp đã hoàn tất điểm danh (`attendanceComplete == true`).
  int get confirmedServings => classBreakdown
      .where((c) => c.attendanceComplete && c.unmarkedCount == 0)
      .fold(0, (s, c) => s + c.recommendedServings);

  /// Tổng suất dự kiến của các lớp còn học sinh chưa điểm danh.
  int get projectedServings => classBreakdown
      .where((c) => !c.attendanceComplete || c.unmarkedCount > 0)
      .fold(0, (s, c) => s + c.recommendedServings);

  int get confirmedClassCount => classBreakdown.where((c) => c.attendanceComplete && c.unmarkedCount == 0).length;
  int get projectedClassCount => missingAttendanceClasses.length;

  @override
  List<Object?> get props => [
    dateKey,
    totalEnrolledStudents,
    totalStudentsPresent,
    totalAbsentStudents,
    totalUnmarkedStudents,
    totalRecommendedServings,
    totalAllergyTraysCount,
    totalExcludedServingsCount,
    classBreakdown,
  ];
}

/// Mục lịch sử ghi nhận nấu / giao / nhận suất ăn của lớp.
class MealServingHistoryItem extends Equatable {
  const MealServingHistoryItem({required this.action, required this.count, this.note = '', this.at});

  final String action;
  final int count;
  final String note;
  final DateTime? at;

  String get actionLabel => switch (action) {
    'cooked' => PureL10n.pKitchActionCooked(),
    'delivered' => PureL10n.pKitchActionDelivered(),
    'received' => PureL10n.pKitchActionReceived(),
    _ => action,
  };

  @override
  List<Object?> get props => [action, count, note, at];
}

/// Bản ghi vận hành suất ăn theo lớp (`GET /nutrition/servings/operations`).
class MealServingOperation extends Equatable {
  const MealServingOperation({
    required this.id,
    required this.dateKey,
    required this.classroomId,
    required this.plannedAtCook,
    required this.cookedCount,
    this.deliveredCount,
    this.receivedCount,
    this.deliveredAt,
    this.receivedAt,
    this.history = const [],
  });

  final String id;
  final String dateKey;
  final String classroomId;
  final int plannedAtCook;
  final int cookedCount;
  final int? deliveredCount;
  final int? receivedCount;
  final DateTime? deliveredAt;
  final DateTime? receivedAt;
  final List<MealServingHistoryItem> history;

  bool get isDelivered => deliveredAt != null || deliveredCount != null;
  bool get isReceived => receivedAt != null || receivedCount != null;

  @override
  List<Object?> get props => [
    id,
    dateKey,
    classroomId,
    plannedAtCook,
    cookedCount,
    deliveredCount,
    receivedCount,
    deliveredAt,
    receivedAt,
    history,
  ];
}

/// Một dị ứng thực phẩm của học sinh trong lớp.
class KitchenAllergyItem extends Equatable {
  const KitchenAllergyItem({required this.allergen, this.severity = 'moderate', this.note = ''});

  final String allergen;
  final String severity;
  final String note;

  /// Bản địa hóa mức độ nghiêm trọng dị ứng (không để lọt mã raw ra UI).
  static String labelForSeverity(String raw) => switch (raw.toLowerCase().trim()) {
    'mild' || 'low' => PureL10n.pKitchSeverityMild(),
    'moderate' || 'medium' => PureL10n.pKitchSeverityModerate(),
    'severe' || 'high' => PureL10n.pKitchSeveritySevere(),
    'anaphylaxis' => PureL10n.pKitchSeverityAnaphylaxis(),
    '' => PureL10n.pKitchSeverityModerate(),
    _ => raw,
  };

  bool get isHighDanger {
    final normalized = severity.toLowerCase().trim();
    return normalized == 'severe' || normalized == 'high' || normalized == 'anaphylaxis';
  }

  String get severityLabel => labelForSeverity(severity);

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Cảnh báo dinh dưỡng/dị ứng của một học sinh (chỉ gồm thông tin tối thiểu cho bếp).
class KitchenDietaryAlert extends Equatable {
  const KitchenDietaryAlert({
    required this.studentId,
    required this.studentName,
    this.allergies = const [],
    this.medicalReviewRequired = false,
    this.medicalNote = '',
  });

  final String studentId;
  final String studentName;
  final List<KitchenAllergyItem> allergies;
  final bool medicalReviewRequired;
  final String medicalNote;

  @override
  List<Object?> get props => [studentId, studentName, allergies, medicalReviewRequired, medicalNote];
}

/// Danh sách cảnh báo dị ứng theo lớp (`GET /nutrition/classrooms/:id/dietary-alerts`).
class ClassroomAllergySummary extends Equatable {
  const ClassroomAllergySummary({
    required this.classroomId,
    required this.classroomName,
    this.count = 0,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomId;
  final String classroomName;
  final int count;
  final List<String> blockedAllergens;
  final List<KitchenDietaryAlert> alerts;

  @override
  List<Object?> get props => [classroomId, classroomName, count, blockedAllergens, alerts];
}
