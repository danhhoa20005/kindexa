import 'package:equatable/equatable.dart';

import 'vietnamese_search.dart';

/// Mức độ ưu tiên của lưu ý riêng học sinh trong Sổ chăm sóc lớp,
/// tương thích hai chiều 100% với định dạng Web `DailyCare.jsx` (`[Mức độ: Nhẹ | Trung bình | Nghiêm trọng]`).
enum CareNoteSeverity { mild, medium, severe }

/// Kết quả phân tách tiền tố mức độ `[Mức độ: ...]` ra khỏi nội dung lưu ý riêng.
final class ParsedCareNote extends Equatable {
  const ParsedCareNote({required this.severity, required this.body, this.hasExplicitPrefix = false});

  static final RegExp _bracketHeaderRe = RegExp(r'^\[([^:\]]+)\s*:\s*([^\]]+)\]\s*');
  static const String _wireMediumPrefix = '[M\u1ee9c \u0111\u1ed9: Trung b\u00ecnh] ';
  static const String _wireSeverePrefix = '[M\u1ee9c \u0111\u1ed9: Nghi\u00eam tr\u1ecdng] ';

  final CareNoteSeverity severity;
  final String body;
  final bool hasExplicitPrefix;

  String get displayBody => body.trim();

  static int wirePrefixLength(CareNoteSeverity severity) => switch (severity) {
    CareNoteSeverity.mild => 0,
    CareNoteSeverity.medium => _wireMediumPrefix.length,
    CareNoteSeverity.severe => _wireSeverePrefix.length,
  };

  static ParsedCareNote parse(String rawNote) {
    final trimmed = rawNote.trim();
    if (trimmed.isEmpty) {
      return const ParsedCareNote(severity: CareNoteSeverity.mild, body: '');
    }
    final match = _bracketHeaderRe.firstMatch(trimmed);
    if (match == null) {
      return ParsedCareNote(severity: CareNoteSeverity.mild, body: trimmed);
    }
    final headerKey = VietnameseSearch.fold(match.group(1) ?? '');
    if (headerKey != 'muc do' && headerKey != 'severity') {
      return ParsedCareNote(severity: CareNoteSeverity.mild, body: trimmed);
    }
    final rawTag = VietnameseSearch.fold(match.group(2) ?? '');
    final severity = switch (rawTag) {
      'nghiem trong' || 'quan trong' || 'severe' || 'urgent' => CareNoteSeverity.severe,
      'trung binh' || 'can chu y' || 'medium' || 'watch' => CareNoteSeverity.medium,
      _ => CareNoteSeverity.mild,
    };
    final rest = trimmed.substring(match.end).trim();
    return ParsedCareNote(severity: severity, body: rest, hasExplicitPrefix: true);
  }

  /// Đóng gói lưu ý riêng để gửi lên backend:
  /// - Mức `mild` (mặc định): giữ nguyên chuỗi sạch không tiền tố (Web `DailyCare.jsx` tự hiểu là `Nhẹ`).
  /// - Mức `medium` / `severe`: gắn tiền tố chuẩn Web `[Mức độ: Trung bình]` / `[Mức độ: Nghiêm trọng]`.
  static String serialize({required CareNoteSeverity severity, required String body, int maxLength = 1000}) {
    final cleaned = parse(body).body;
    if (cleaned.isEmpty) return '';
    final prefix = switch (severity) {
      CareNoteSeverity.mild => '',
      CareNoteSeverity.medium => _wireMediumPrefix,
      CareNoteSeverity.severe => _wireSeverePrefix,
    };
    final combined = '$prefix$cleaned';
    if (combined.length <= maxLength) return combined;
    return combined.substring(0, maxLength).trimRight();
  }

  @override
  List<Object?> get props => [severity, body, hasExplicitPrefix];
}
