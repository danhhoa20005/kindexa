import 'package:flutter/material.dart';

/// Lưu nháp chỉ đạo/thông báo nội bộ trong RAM theo phiên (`S-25`) để không mất nội dung
/// khi rớt mạng hoặc đóng mở lại bảng soạn thảo; cô lập chặt theo `(tenantId, userId)` + thế hệ phiên
/// và tự xóa sạch khi gửi thành công, hết hạn phiên 401 hoặc đăng xuất.
final class PrincipalDirectiveDraftMemory {
  PrincipalDirectiveDraftMemory._();

  static int _generation = 0;
  static (String, String)? _ownerScope;

  static int get generation => _generation;
  static (String, String)? get ownerScope => _ownerScope;

  static String title = '';
  static String message = '';
  static String location = '';
  static String category = 'directive';
  static String priority = 'high';
  static Set<String>? selectedRoles;
  static DateTime? meetingDate;
  static TimeOfDay? meetingTime;
  static String? requestId;

  /// Đảm bảo bản nháp chỉ thuộc về đúng `(tenantId, userId)` đang đăng nhập;
  /// nếu đổi trường hoặc đổi tài khoản thì xóa sạch nháp cũ ngay lập tức.
  static int bindToSession([(String, String)? activeScope]) {
    if (_ownerScope != null && activeScope != _ownerScope) {
      clear();
    }
    _ownerScope = activeScope;
    return _generation;
  }

  static void clear() {
    _generation++;
    _ownerScope = null;
    title = '';
    message = '';
    location = '';
    category = 'directive';
    priority = 'high';
    selectedRoles = null;
    meetingDate = null;
    meetingTime = null;
    requestId = null;
  }
}
