import 'package:flutter/material.dart';

/// Cặp màu nền – chữ/icon cho 6 nhóm hoạt động mầm non **Duolingo × Kindexa v7.0**.
///
/// NOTE: Màu hoạt động không đồng nhất với trạng thái nghiệp vụ; mọi cảnh báo an toàn
/// (dị ứng, bàn giao, mất quyền) BẮT BUỘC dùng `SemanticColors` từ `app_colors.dart`.
@immutable
class ActivityTone {
  const ActivityTone({required this.container, required this.foreground});

  final Color container;
  final Color foreground;

  static ActivityTone lerp(ActivityTone a, ActivityTone b, double t) => ActivityTone(
    container: Color.lerp(a.container, b.container, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
  );
}

/// ThemeExtension chứa 6 cặp màu hoạt động mầm non đạt chuẩn WCAG 2.2 AA trên Light/Dark
/// (đối soát 1:1 với `design-system/tokens.json` v7.0.0).
@immutable
class ActivityColors extends ThemeExtension<ActivityColors> {
  const ActivityColors({
    required this.meal,
    required this.sleep,
    required this.care,
    required this.learning,
    required this.attendance,
    required this.emotion,
  });

  static const light = ActivityColors(
    meal: ActivityTone(container: Color(0xFFFFE6CF), foreground: Color(0xFF8C451C)),
    sleep: ActivityTone(container: Color(0xFFEFE7FF), foreground: Color(0xFF614498)),
    care: ActivityTone(container: Color(0xFFDCF6D8), foreground: Color(0xFF0F4D25)),
    learning: ActivityTone(container: Color(0xFFDEEFFF), foreground: Color(0xFF204F80)),
    attendance: ActivityTone(container: Color(0xFFFFF0BE), foreground: Color(0xFF73480A)),
    emotion: ActivityTone(container: Color(0xFFFFE2EC), foreground: Color(0xFF963256)),
  );

  static const dark = ActivityColors(
    meal: ActivityTone(container: Color(0xFF3F2612), foreground: Color(0xFFFFB86B)),
    sleep: ActivityTone(container: Color(0xFF2F1D45), foreground: Color(0xFFE0B8FF)),
    care: ActivityTone(container: Color(0xFF163C34), foreground: Color(0xFF96E7B9)),
    learning: ActivityTone(container: Color(0xFF122F42), foreground: Color(0xFF7CE0FF)),
    attendance: ActivityTone(container: Color(0xFF3B2D0E), foreground: Color(0xFFFFD94A)),
    emotion: ActivityTone(container: Color(0xFF421928), foreground: Color(0xFFFFA3BE)),
  );

  final ActivityTone meal;
  final ActivityTone sleep;
  final ActivityTone care;
  final ActivityTone learning;
  final ActivityTone attendance;
  final ActivityTone emotion;

  @override
  ActivityColors copyWith({
    ActivityTone? meal,
    ActivityTone? sleep,
    ActivityTone? care,
    ActivityTone? learning,
    ActivityTone? attendance,
    ActivityTone? emotion,
  }) {
    return ActivityColors(
      meal: meal ?? this.meal,
      sleep: sleep ?? this.sleep,
      care: care ?? this.care,
      learning: learning ?? this.learning,
      attendance: attendance ?? this.attendance,
      emotion: emotion ?? this.emotion,
    );
  }

  @override
  ActivityColors lerp(ThemeExtension<ActivityColors>? other, double t) {
    if (other is! ActivityColors) return this;
    return ActivityColors(
      meal: ActivityTone.lerp(meal, other.meal, t),
      sleep: ActivityTone.lerp(sleep, other.sleep, t),
      care: ActivityTone.lerp(care, other.care, t),
      learning: ActivityTone.lerp(learning, other.learning, t),
      attendance: ActivityTone.lerp(attendance, other.attendance, t),
      emotion: ActivityTone.lerp(emotion, other.emotion, t),
    );
  }
}

extension ActivityColorsX on BuildContext {
  ActivityColors get activityColors => Theme.of(this).extension<ActivityColors>() ?? ActivityColors.light;
}
