import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../theme/app_tokens.dart';
import 'lucian_bottom_sheet.dart';
import 'lucian_confirm_dialog.dart';
import 'lucian_unsaved_bar.dart';

export 'lucian_account_popup.dart' show LucianAccountMenuItem, showLucianAccountMenu;
export 'lucian_bottom_sheet.dart' show showLucianBottomSheet;
export 'lucian_confirm_dialog.dart' show LucianConfirmDialog, LucianReasonDialog, showLucianDialog;
export 'lucian_popup_toast.dart' show LucianToastTone, clearLucianPopupToasts, showLucianPopupToast;
export 'lucian_unsaved_bar.dart' show LucianUnsavedBar;

/// Hộp thoại xác nhận chuẩn Lucian #436 (đồng bộ Sunlit Meadow v4.0). Trả true khi người dùng xác nhận.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showLucianDialog<bool>(
    context: context,
    builder: (_) => LucianConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      destructive: destructive,
      icon: icon,
    ),
  );
  return result ?? false;
}

/// Hộp thoại thông tin 1 nút chuẩn Lucian #436 (dùng cho Quên mật khẩu, hướng dẫn tài khoản...).
Future<void> showAppInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? actionLabel,
  IconData icon = Icons.info_outline_rounded,
}) async {
  await showLucianDialog<bool>(
    context: context,
    builder: (_) => LucianConfirmDialog(
      title: title,
      message: message,
      confirmLabel: actionLabel ?? context.l10n.commonClose,
      showCancel: false,
      icon: icon,
    ),
  );
}

/// Hộp thoại nhập lý do (bắt buộc) chuẩn Lucian #436, dùng cho hoàn tác bàn giao, hủy lịch...
Future<String?> showAppReasonDialog(
  BuildContext context, {
  required String title,
  required String label,
  String? message,
  String? confirmLabel,
  String? initialValue,
  bool required = true,
  int maxLength = 500,
}) {
  return showLucianDialog<String>(
    context: context,
    builder: (_) => LucianReasonDialog(
      title: title,
      label: label,
      message: message,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
      required: required,
      maxLength: maxLength,
    ),
  );
}

/// Bottom sheet chuẩn Lucian #336 (bo góc 26dp, tay cầm chạm đổi nấc gọn/mở rộng, an toàn bàn phím & 200% font).
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool scrollControlled = true,
  bool showCloseButton = false,
}) {
  return showLucianBottomSheet<T>(
    context,
    builder: builder,
    scrollControlled: scrollControlled,
    showCloseButton: showCloseButton,
  );
}

/// Bảo vệ biểu mẫu khi người dùng quay lại lúc có thay đổi chưa lưu;
/// tùy chọn hiển thị thanh nổi Lucian #250 ([showUnsavedBar]) kèm nút Lưu nhanh.
class FormGuardScope extends StatelessWidget {
  const FormGuardScope({
    super.key,
    required this.isDirty,
    required this.child,
    this.title,
    this.message,
    this.showUnsavedBar = false,
    this.onSave,
    this.saving = false,
  });

  final bool isDirty;
  final Widget child;
  final String? title;
  final String? message;
  final bool showUnsavedBar;
  final VoidCallback? onSave;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guarded = PopScope(
      canPop: !isDirty && !saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || saving || !isDirty) return;
        final discard = await showAppConfirmDialog(
          context,
          title: title ?? l10n.commonDiscardTitle,
          message: message ?? l10n.commonDiscardMessage,
          confirmLabel: l10n.commonDiscard,
          destructive: true,
        );
        if (discard && context.mounted) {
          final nav = Navigator.of(context);
          if (nav.canPop()) nav.pop();
        }
      },
      child: child,
    );

    if (!showUnsavedBar) return guarded;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    if (bottomInset > 0) return guarded;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        guarded,
        Positioned(
          left: 0,
          right: 0,
          bottom: (bottomInset > 0 ? bottomInset : safeBottom) + AppSpacing.sm,
          child: Material(
            type: MaterialType.transparency,
            child: LucianUnsavedBar(
              visible: isDirty,
              label: title ?? l10n.commonDiscardTitle,
              saveLabel: onSave != null ? l10n.commonSave : null,
              onSave: onSave,
              saving: saving,
            ),
          ),
        ),
      ],
    );
  }
}
