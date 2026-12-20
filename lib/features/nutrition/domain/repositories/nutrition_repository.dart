import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/nutrition_entities.dart';

/// Hợp đồng đọc thực đơn tuần, cảnh báo dị ứng và xác nhận nhận suất ăn theo lớp.
abstract interface class NutritionRepository {
  Future<Result<List<WeeklyMenu>>> getMenus({String? classroomId, Cancellation? cancellation});

  Future<Result<ClassroomDietaryAlerts>> getClassroomDietaryAlerts(String classroomId, {Cancellation? cancellation});

  Future<Result<List<MealServingRecord>>> getMealServings({required String dateKey, Cancellation? cancellation});

  Future<Result<int?>> getPlannedClassServings({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  });

  Future<Result<MealServingRecord>> confirmMealReceived({
    required String classroomId,
    required String dateKey,
    required int count,
    String note = '',
  });

  /// Giáo viên chốt báo sĩ số suất ăn sáng cho Bếp (`POST /nutrition/servings/operations/:classroomId/report-morning`).
  Future<Result<String?>> confirmMorningMealReport({required String classroomId, required String dateKey});

  /// Danh sách phiếu báo cắt suất ăn của lớp (`GET /nutrition/meal-cancellations`).
  Future<Result<List<ClassMealCancellationNotice>>> getMealCancellations({
    required String classroomId,
    String? startDateKey,
    Cancellation? cancellation,
  });

  /// Giáo viên đăng ký phiếu báo cắt suất ăn lớp (`POST /nutrition/meal-cancellations`).
  Future<Result<String?>> createMealCancellation(CreateClassMealCancellationParams params);

  /// Giáo viên hủy phiếu báo cắt suất ăn lớp (`DELETE /nutrition/meal-cancellations/:id`).
  Future<Result<String?>> revokeMealCancellation(String cancellationId);
}
