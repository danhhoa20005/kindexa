import 'package:intl/intl.dart';

import '../localization/app_locale.dart';

export 'vnd_input_formatter.dart';

/// Định dạng ngày giờ theo múi giờ trường (mặc định Asia/Ho_Chi_Minh, UTC+7).
///
/// NOTE: Việt Nam không có giờ mùa hè nên dùng offset cố định +7 là chính xác.
/// Không lấy ngày nghiệp vụ bằng `toIso8601String().substring(0, 10)` trên giờ
/// UTC vì sẽ lệch ngày trước 7h sáng.
abstract final class SchoolTime {
  static const Duration offset = Duration(hours: 7);

  /// Thời điểm hiện tại quy về giờ trường (DateTime "naive" mang giá trị giờ VN).
  static DateTime now([DateTime? clock]) => toSchool(clock ?? DateTime.now());

  static DateTime toSchool(DateTime instant) {
    final utc = instant.toUtc().add(offset);
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute, utc.second);
  }

  /// Quy đổi ngày/giờ tường đồng hồ theo múi giờ trường (UTC+7) sang thời điểm UTC chuẩn,
  /// độc lập hoàn toàn với múi giờ hệ điều hành của thiết bị.
  static DateTime fromSchoolWallClock(int year, int month, int day, [int hour = 0, int minute = 0, int second = 0]) {
    return DateTime.utc(year, month, day, hour, minute, second).subtract(offset);
  }

  /// Ngày nghiệp vụ `yyyy-MM-dd` theo giờ trường.
  static String dateKey(DateTime date) {
    final d = date.isUtc ? toSchool(date) : date;
    return _key.format(DateTime(d.year, d.month, d.day));
  }

  static String todayKey([DateTime? clock]) => dateKey(now(clock));

  /// Parse `yyyy-MM-dd` (kiểm tra lịch nghiêm ngặt) hoặc ISO timestamp (quy về giờ trường) thành ngày thuần.
  static DateTime? parseDateKey(String? key) {
    if (key == null) return null;
    final trimmed = key.trim();
    if (trimmed.isEmpty) return null;
    final match = _dateKeyRe.firstMatch(trimmed);
    if (match != null) {
      final y = int.parse(match.group(1)!);
      final m = int.parse(match.group(2)!);
      final d = int.parse(match.group(3)!);
      final dt = DateTime(y, m, d);
      if (dt.year != y || dt.month != m || dt.day != d) return null;
      return dt;
    }
    if (trimmed.contains('T') || trimmed.contains('t')) {
      final parsed = DateTime.tryParse(trimmed);
      if (parsed == null) return null;
      final s = toSchool(parsed);
      return DateTime(s.year, s.month, s.day);
    }
    return null;
  }

  static final RegExp _dateKeyRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final DateFormat _key = DateFormat('yyyy-MM-dd');
}

/// Hiển thị ngày/giờ/tiền cho người dùng (cache [DateFormat]/[NumberFormat] theo locale để tránh cấp phát lặp).
abstract final class Formatters {
  static final Map<String, DateFormat> _dateFmt = <String, DateFormat>{};
  static final Map<String, DateFormat> _timeFmt = <String, DateFormat>{};
  static final Map<String, DateFormat> _dateTimeFmt = <String, DateFormat>{};
  static final Map<String, DateFormat> _weekdayFmt = <String, DateFormat>{};
  static final Map<String, NumberFormat> _moneyFmt = <String, NumberFormat>{};
  static final RegExp _parensRe = RegExp(r'\(.*?\)');
  static final RegExp _spacesRe = RegExp(r'\s+');

  static DateFormat _cachedDate(String locale) => _dateFmt.putIfAbsent(locale, () => DateFormat('dd/MM/yyyy', locale));
  static DateFormat _cachedTime(String locale) => _timeFmt.putIfAbsent(locale, () => DateFormat('HH:mm', locale));
  static DateFormat _cachedDateTime(String locale) =>
      _dateTimeFmt.putIfAbsent(locale, () => DateFormat('HH:mm dd/MM/yyyy', locale));
  static DateFormat _cachedWeekday(String locale) =>
      _weekdayFmt.putIfAbsent(locale, () => DateFormat('EEEE, dd/MM', locale));
  static NumberFormat _cachedMoney(String locale) {
    final key = locale.startsWith('vi') ? 'vi_VN' : 'en_US';
    return _moneyFmt.putIfAbsent(key, () => NumberFormat.currency(locale: key, symbol: '₫', decimalDigits: 0));
  }

  static String date(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return _cachedDate(loc).format(d);
  }

  static String time(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return _cachedTime(loc).format(d);
  }

  static String dateTime(DateTime? value, [String? locale]) {
    if (value == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return _cachedDateTime(loc).format(d);
  }

  static String weekdayDate(DateTime value, [String? locale]) {
    final loc = locale ?? AppLocale.languageCode;
    final d = value.isUtc ? SchoolTime.toSchool(value) : value;
    return _cachedWeekday(loc).format(d);
  }

  /// Hiển thị chuỗi ngày `yyyy-MM-dd` (hoặc ISO) sang `dd/MM/yyyy` thống nhất.
  static String dateKeyDisplay(String? key, [String? locale]) {
    if (key == null || key.trim().isEmpty) return '—';
    final parsed = SchoolTime.parseDateKey(key.trim());
    if (parsed == null) return key;
    final loc = locale ?? AppLocale.languageCode;
    return _cachedDate(loc).format(parsed);
  }

  /// Định dạng kỳ `YYYY-MM` thành `MM/YYYY` (trả nguyên bản nếu không khớp).
  static String period(String? periodKey) {
    if (periodKey == null || periodKey.trim().isEmpty) return '—';
    final parts = periodKey.trim().split('-');
    if (parts.length == 2 && parts[0].length == 4 && parts[1].length == 2) {
      return '${parts[1]}/${parts[0]}';
    }
    return periodKey;
  }

  /// Tiền VND số nguyên, ví dụ `4.300.000 ₫`.
  static String money(int? amount, [String? locale]) {
    if (amount == null) return '—';
    final loc = locale ?? AppLocale.languageCode;
    return _cachedMoney(loc).format(amount);
  }

  /// Ký tự viết tắt cho avatar (không dùng ảnh thật trong mock).
  static String initials(String name) {
    final parts = name
        .replaceAll(_parensRe, '')
        .trim()
        .split(_spacesRe)
        .where((p) => p.isNotEmpty && p.toLowerCase() != 'bé' && p.toLowerCase() != 'cô')
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters(1).toUpperCase();
    return (parts[parts.length - 2].characters(1) + parts.last.characters(1)).toUpperCase();
  }
}

extension on String {
  String characters(int count) => runes.take(count).map(String.fromCharCode).join();
}
