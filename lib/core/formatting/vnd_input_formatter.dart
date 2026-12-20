import 'package:flutter/services.dart';

/// Bộ định dạng tiền VND tách hàng nghìn bằng dấu chấm (`1.500.000`) ngay khi gõ,
/// đồng bộ 1:1 với `frontend/src/utils/currencyInput.js` trên Web Kindexa (`e1a48864`).
class VndThousandsInputFormatter extends TextInputFormatter {
  const VndThousandsInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  static final RegExp _nonDigits = RegExp(r'[^0-9]');
  static final RegExp _validFormattedInput = RegExp(r'^[\d.,\s]*$');

  /// Trích xuất số nguyên dương/0 từ chuỗi tiền hợp lệ (`"1.500.000"` -> `1500000`);
  /// trả `null` nếu chứa dấu âm hoặc ký tự chữ bất thường để tầng form bắt lỗi an toàn.
  static int? parseDigits(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || !_validFormattedInput.hasMatch(trimmed)) return null;
    final digits = trimmed.replaceAll(_nonDigits, '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  /// Định dạng số nguyên sang chuỗi tách hàng nghìn dấu chấm (`1500000` -> `"1.500.000"`).
  static String formatDigits(int value) {
    if (value < 0) return '-${formatDigits(-value)}';
    final raw = value.toString();
    return _insertDots(raw);
  }

  static String _insertDots(String digits) {
    if (digits.length <= 3) return digits;
    final buf = StringBuffer();
    final firstGroup = digits.length % 3;
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (i - firstGroup) % 3 == 0) {
        buf.write('.');
      }
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue(selection: TextSelection.collapsed(offset: 0));
    }
    // SAFETY: Không tự ý lột dấu âm (`-100000` -> `+100.000`) hay chữ dán nhầm (`invalid_money` -> `""`),
    // giữ nguyên để bộ kiểm lỗi biểu mẫu tài chính cảnh báo tường minh cho Kế toán.
    if (!_validFormattedInput.hasMatch(newValue.text)) {
      return newValue;
    }
    var digits = newValue.text.replaceAll(_nonDigits, '');
    if (digits.isEmpty) {
      return const TextEditingValue(selection: TextSelection.collapsed(offset: 0));
    }
    if (digits.length > 1) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
      if (digits.isEmpty) digits = '0';
    }
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }
    final formatted = _insertDots(digits);

    final cursorEnd = newValue.selection.extentOffset.clamp(0, newValue.text.length);
    final digitsBeforeCursor = newValue.text.substring(0, cursorEnd).replaceAll(_nonDigits, '').length;
    var targetOffset = formatted.length;
    if (digitsBeforeCursor <= 0) {
      targetOffset = 0;
    } else {
      var seenDigits = 0;
      for (var i = 0; i < formatted.length; i++) {
        if (formatted.codeUnitAt(i) >= 48 && formatted.codeUnitAt(i) <= 57) {
          seenDigits++;
          if (seenDigits == digitsBeforeCursor) {
            targetOffset = i + 1;
            break;
          }
        }
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: targetOffset),
    );
  }
}
