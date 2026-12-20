import '../errors/app_exception.dart';
import '../errors/failure.dart';
import 'api_response.dart';

/// Mục dị ứng đã được kiểm tra kiểu dữ liệu nghiêm ngặt tại biên mạng (`HN9-004`).
class ParsedAllergyEntry {
  const ParsedAllergyEntry({required this.allergen, this.severity = 'moderate', this.note = ''});

  final String allergen;
  final String severity;
  final String note;
}

/// Thông tin bệnh lý đã được kiểm tra kiểu dữ liệu nghiêm ngặt tại biên mạng (`HN9-004`).
class ParsedDiseaseEntry {
  const ParsedDiseaseEntry({this.name = '', this.description = '', this.medication = '', this.note = ''});

  final String name;
  final String description;
  final String medication;
  final String note;

  bool get isEmpty => name.isEmpty && description.isEmpty && medication.isEmpty && note.isEmpty;

  bool get isNotEmpty => !isEmpty;
}

/// Bộ phân tích hợp đồng an toàn trẻ em fail-closed cho dữ liệu dị ứng, bệnh lý và khẩu phần (`HN9-004`).
///
/// SAFETY INVARIANT:
/// - Không bao giờ đổi dữ liệu không phải `List`, phần tử sai kiểu, thiếu `studentId`,
///   tên dị ứng rỗng/sai kiểu, trường bệnh lý sai kiểu hoặc `severity` không hợp lệ thành danh sách rỗng/"an toàn".
/// - Mọi sai lệch cấu trúc trên trường an toàn sức khỏe trẻ em đều ném [AppException] với [MalformedResponseFailure].
abstract final class AllergySafetyParser {
  static const Set<String> validSeverities = {'mild', 'moderate', 'severe', 'anaphylaxis'};

  /// Kiểm tra mức độ nguy hiểm cao (`severe` hoặc `anaphylaxis` - sốc phản vệ) để tô cảnh báo đỏ ưu tiên cao nhất.
  static bool isHighDangerSeverity(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return normalized == 'severe' || normalized == 'anaphylaxis';
  }

  /// Bắt buộc bản ghi cảnh báo sức khỏe/khẩu phần của học sinh phải có `studentId` không rỗng.
  static String requireStudentId(
    JsonMap json, {
    List<String> keys = const ['studentId', '_id', 'id'],
    String context = 'allergy alert record',
  }) {
    for (final key in keys) {
      if (!json.containsKey(key) || json[key] == null) continue;
      final id = json.id(key)?.trim() ?? '';
      if (id.isNotEmpty) return id;
      throw AppException(MalformedResponseFailure(message: 'Invalid "$key" in $context'));
    }
    throw AppException(MalformedResponseFailure(message: 'Missing required studentId in $context'));
  }

  /// Kiểm tra và chuẩn hóa `severity` theo đúng enum `mild | moderate | severe | anaphylaxis` (rỗng/null -> `moderate`).
  static String parseStrictSeverity(Object? raw, {String context = 'allergy severity'}) {
    if (raw == null) return 'moderate';
    if (raw is! String) {
      throw AppException(MalformedResponseFailure(message: 'Expected String for $context'));
    }
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) return 'moderate';
    if (validSeverities.contains(normalized)) return normalized;
    throw AppException(MalformedResponseFailure(message: 'Unrecognized $context: "$raw"'));
  }

  /// Đọc nghiêm ngặt một chuỗi thuần từ [map] tại [key] (từ chối số, boolean, List, Map).
  static String? strictOptionalString(JsonMap map, String key, {String context = 'allergy entry'}) {
    final raw = map[key];
    if (raw == null) return null;
    if (raw is! String) {
      throw AppException(MalformedResponseFailure(message: 'Expected String for "$key" in $context'));
    }
    return raw.trim();
  }

  /// Phân tích danh sách dị ứng (`List<String | Map>`) thành danh sách [ParsedAllergyEntry] fail-closed.
  ///
  /// - `null` (hoặc vắng mặt): trả `const []` (trường hợp máy chủ xác nhận không có dữ liệu).
  /// - Không phải `List`, hoặc có bất kỳ phần tử nào sai kiểu, rỗng tên chất gây dị ứng, hoặc `severity` lạ:
  ///   ném [MalformedResponseFailure].
  static List<ParsedAllergyEntry> parseStrictAllergyEntries(Object? raw, {String fieldName = 'allergies'}) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw AppException(MalformedResponseFailure(message: 'Expected JSON array for "$fieldName"'));
    }
    final out = <ParsedAllergyEntry>[];
    for (final entry in raw) {
      if (entry is String) {
        final allergen = entry.trim();
        if (allergen.isEmpty) {
          throw AppException(MalformedResponseFailure(message: 'Blank allergen string in "$fieldName"'));
        }
        out.add(ParsedAllergyEntry(allergen: allergen));
        continue;
      }
      if (entry is Map) {
        final map = Map<String, Object?>.from(entry);
        final allergenRaw = strictOptionalString(map, 'allergen', context: fieldName);
        final nameFallback = strictOptionalString(map, 'name', context: fieldName);
        final allergen = (allergenRaw != null && allergenRaw.isNotEmpty) ? allergenRaw : (nameFallback ?? '');
        if (allergen.isEmpty) {
          throw AppException(MalformedResponseFailure(message: 'Missing or empty allergen name in "$fieldName"'));
        }
        final note = strictOptionalString(map, 'note', context: fieldName) ?? '';
        final severity = parseStrictSeverity(map['severity'], context: '$fieldName.severity');
        out.add(ParsedAllergyEntry(allergen: allergen, severity: severity, note: note));
        continue;
      }
      throw AppException(MalformedResponseFailure(message: 'Invalid allergy element type in "$fieldName"'));
    }
    return List.unmodifiable(out);
  }

  /// Phân tích danh sách nhãn chất gây dị ứng thuần chuỗi (ví dụ `blockedAllergens`, `allergensExcluded`, `allergens`).
  static List<String> parseStrictAllergenStrings(JsonMap json, String key, {bool allowObjectElements = false}) {
    if (!json.containsKey(key) || json[key] == null) return const [];
    final raw = json[key];
    if (raw is! List) {
      throw AppException(MalformedResponseFailure(message: 'Expected JSON array for "$key"'));
    }
    if (allowObjectElements) {
      return parseStrictAllergyEntries(raw, fieldName: key).map((item) => item.allergen).toList(growable: false);
    }
    final out = <String>[];
    for (final item in raw) {
      if (item is! String) {
        throw AppException(MalformedResponseFailure(message: 'Expected String element in "$key"'));
      }
      final trimmed = item.trim();
      if (trimmed.isEmpty) {
        throw AppException(MalformedResponseFailure(message: 'Blank allergen label in "$key"'));
      }
      out.add(trimmed);
    }
    return List.unmodifiable(out);
  }

  /// Phân tích trường `disease` có cấu trúc hoặc chuỗi thuần; ném [MalformedResponseFailure] nếu sai kiểu.
  static ParsedDiseaseEntry? parseStrictDiseaseEntry(Object? raw, {String fieldName = 'disease'}) {
    if (raw == null) return null;
    if (raw is String) {
      final text = raw.trim();
      return text.isEmpty ? null : ParsedDiseaseEntry(name: text);
    }
    if (raw is Map) {
      final map = Map<String, Object?>.from(entryToStringKeyedMap(raw));
      final info = ParsedDiseaseEntry(
        name: strictOptionalString(map, 'name', context: fieldName) ?? '',
        description: strictOptionalString(map, 'description', context: fieldName) ?? '',
        medication: strictOptionalString(map, 'medication', context: fieldName) ?? '',
        note: strictOptionalString(map, 'note', context: fieldName) ?? '',
      );
      return info.isEmpty ? null : info;
    }
    throw AppException(MalformedResponseFailure(message: 'Invalid type for "$fieldName"'));
  }

  static JsonMap entryToStringKeyedMap(Map<Object?, Object?> raw) =>
      raw.map((key, value) => MapEntry(key.toString(), value));

  /// Kiểm tra cờ lưu ý bệnh lý/sức khỏe của học sinh từ `disease` và `medicalNotes` mà không nuốt lỗi sai kiểu.
  static bool hasStrictMedicalNote(JsonMap json) {
    final medicalNotesRaw = json['medicalNotes'];
    if (medicalNotesRaw != null) {
      if (medicalNotesRaw is! String) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid type for "medicalNotes"'));
      }
      if (medicalNotesRaw.trim().isNotEmpty) return true;
    }
    final diseaseInfo = parseStrictDiseaseEntry(json['disease']);
    return diseaseInfo != null && diseaseInfo.isNotEmpty;
  }
}
