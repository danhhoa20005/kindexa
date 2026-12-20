/// Tiện ích chuẩn hóa tiếng Việt không dấu (hỗ trợ cả NFC và tổ hợp NFD Unicode)
/// và kiểm tra định dạng số điện thoại thuần Dart dùng chung cho Domain / BLoC / UI.
abstract final class VietnameseSearch {
  static final RegExp _combiningMarks = RegExp(r'[\u0300-\u036f]');
  static final RegExp _multiSpaces = RegExp(r'\s+');
  static final RegExp _phoneAllowed = RegExp(r'^[0-9+().\s-]{8,20}$');
  static final RegExp _nonDigits = RegExp(r'\D');

  /// Bảng ánh xạ mã Unicode chữ thường tiếng Việt sang ký tự Latin cơ sở (không dùng chuỗi literal có dấu).
  static const Map<int, int> _codeUnitMap = {
    // à á ả ã ạ ă ằ ắ ẳ ẵ ặ â ầ ấ ẩ ẫ ậ -> a (0x61)
    0x00e0: 0x61,
    0x00e1: 0x61,
    0x1ea3: 0x61,
    0x00e3: 0x61,
    0x1ea1: 0x61,
    0x0103: 0x61,
    0x1eb1: 0x61,
    0x1eaf: 0x61,
    0x1eb3: 0x61,
    0x1eb5: 0x61,
    0x1eb7: 0x61,
    0x00e2: 0x61,
    0x1ea7: 0x61,
    0x1ea5: 0x61,
    0x1ea9: 0x61,
    0x1eab: 0x61,
    0x1ead: 0x61,
    // è é ẻ ẽ ẹ ê ề ế ể ễ ệ -> e (0x65)
    0x00e8: 0x65,
    0x00e9: 0x65,
    0x1ebb: 0x65,
    0x1ebd: 0x65,
    0x1eb9: 0x65,
    0x00ea: 0x65,
    0x1ec1: 0x65,
    0x1ebf: 0x65,
    0x1ec3: 0x65,
    0x1ec5: 0x65,
    0x1ec7: 0x65,
    // ì í ỉ ĩ ị -> i (0x69)
    0x00ec: 0x69,
    0x00ed: 0x69,
    0x1ec9: 0x69,
    0x0129: 0x69,
    0x1ecb: 0x69,
    // ò ó ỏ õ ọ ô ồ ố ổ ỗ ộ ơ ờ ớ ở ỡ ợ -> o (0x6f)
    0x00f2: 0x6f,
    0x00f3: 0x6f,
    0x1ecf: 0x6f,
    0x00f5: 0x6f,
    0x1ecd: 0x6f,
    0x00f4: 0x6f,
    0x1ed3: 0x6f,
    0x1ed1: 0x6f,
    0x1ed5: 0x6f,
    0x1ed7: 0x6f,
    0x1ed9: 0x6f,
    0x01a1: 0x6f,
    0x1edd: 0x6f,
    0x1edb: 0x6f,
    0x1edf: 0x6f,
    0x1ee1: 0x6f,
    0x1ee3: 0x6f,
    // ù ú ủ ũ ụ ư ừ ứ ử ữ ự -> u (0x75)
    0x00f9: 0x75,
    0x00fa: 0x75,
    0x1ee7: 0x75,
    0x0169: 0x75,
    0x1ee5: 0x75,
    0x01b0: 0x75,
    0x1eeb: 0x75,
    0x1ee9: 0x75,
    0x1eed: 0x75,
    0x1eef: 0x75,
    0x1ef1: 0x75,
    // ỳ ý ỷ ỹ ỵ -> y (0x79)
    0x1ef3: 0x79,
    0x00fd: 0x79,
    0x1ef7: 0x79,
    0x1ef9: 0x79,
    0x1ef5: 0x79,
    // đ -> d (0x64)
    0x0111: 0x64,
  };

  /// Đưa chuỗi về chữ thường không dấu, gộp khoảng trắng thừa để so khớp tìm kiếm.
  static String fold(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return '';
    final stripped = lower.replaceAll(_combiningMarks, '');
    final buffer = StringBuffer();
    for (final rune in stripped.runes) {
      buffer.writeCharCode(_codeUnitMap[rune] ?? rune);
    }
    return buffer.toString().replaceAll(_multiSpaces, ' ');
  }

  /// Kiểm tra [haystack] có chứa [needle] theo chuẩn không phân biệt hoa thường & dấu tiếng Việt.
  static bool contains(String haystack, String needle) {
    final foldedNeedle = fold(needle);
    if (foldedNeedle.isEmpty) return true;
    return fold(haystack).contains(foldedNeedle);
  }

  /// Kiểm tra số điện thoại hợp lệ: chỉ gồm ký tự số/dấu hợp lệ, chứa thực tế 8–15 chữ số
  /// (loại bỏ chuỗi rỗng số kiểu `"--------"`, `"()()()()"` và lỗi lặp số 0 sau mã vùng `+840...`).
  static bool isValidPhone(String raw) {
    final trimmed = raw.trim();
    if (!_phoneAllowed.hasMatch(trimmed)) return false;
    final compact = trimmed.replaceAll(RegExp(r'[\s().-]'), '');
    if (compact.startsWith('+840')) return false;
    final digits = trimmed.replaceAll(_nonDigits, '');
    return digits.length >= 8 && digits.length <= 15;
  }
}
