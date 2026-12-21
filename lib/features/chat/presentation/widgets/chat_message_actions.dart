import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../bloc/chat_thread_bloc.dart';
import 'chat_safety_dialog.dart';

/// Hành động nhấn giữ trên tin nhắn: sao chép cho cả hai phía, sửa/xóa cho tin của mình,
/// và báo cáo vi phạm / hướng dẫn an toàn cho tin nhắn nhận được (`HN9-013`).
Future<void> showChatMessageActions(
  BuildContext context, {
  required ThreadItem item,
  required ChatThreadBloc bloc,
  required bool canEditOrDelete,
  bool isIncoming = false,
  ValueChanged<ThreadItem>? onStartInlineEdit,
  AppConfig? configOverride,
  ExternalLinkLauncher linkLauncher = const ExternalLinkLauncher(),
}) async {
  if (item.message.deleted) return;
  final l10n = context.l10n;
  final action = await showAppBottomSheet<String>(
    context,
    builder: (sheetCtx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            minTileHeight: AppSizes.minTouch + 4,
            leading: const Icon(Icons.copy_rounded),
            title: Text(l10n.chatCopyAction),
            onTap: () => Navigator.of(sheetCtx).pop('copy'),
          ),
          if (isIncoming)
            ListTile(
              key: const ValueKey<String>('chat.action.reportSafety'),
              minTileHeight: AppSizes.minTouch + 4,
              leading: Icon(Icons.flag_outlined, color: Theme.of(sheetCtx).colorScheme.error),
              title: Text(l10n.chatReportSafetyAction),
              onTap: () => Navigator.of(sheetCtx).pop('report_safety'),
            ),
          if (canEditOrDelete) ...[
            ListTile(
              minTileHeight: AppSizes.minTouch + 4,
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.chatEditAction),
              onTap: () => Navigator.of(sheetCtx).pop('edit'),
            ),
            ListTile(
              minTileHeight: AppSizes.minTouch + 4,
              leading: Icon(Icons.delete_outline, color: Theme.of(sheetCtx).colorScheme.error),
              title: Text(l10n.chatDeleteAction, style: TextStyle(color: Theme.of(sheetCtx).colorScheme.error)),
              onTap: () => Navigator.of(sheetCtx).pop('delete'),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  if (action == 'copy') {
    await Clipboard.setData(ClipboardData(text: item.message.body));
    if (!context.mounted) return;
    showLucianPopupToast(context, message: l10n.chatCopiedToast, tone: LucianToastTone.info);
  } else if (action == 'report_safety') {
    final otherUserId = bloc.state.conversation?.otherUserId ?? (isIncoming ? item.message.senderId : '');
    await showChatSafetyDialog(
      context,
      bloc: bloc,
      targetMessageId: item.message.id,
      counterpartUserId: otherUserId,
      isBlocked: bloc.state.isConversationBlocked,
      configOverride: configOverride,
      linkLauncher: linkLauncher,
    );
  } else if (action == 'edit' && canEditOrDelete) {
    if (onStartInlineEdit != null) {
      onStartInlineEdit(item);
      return;
    }
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => _EditMessageDialog(initialText: item.message.body),
    );
    if (edited != null && edited != item.message.body && context.mounted) {
      bloc.add(ChatMessageEdited(item.message.id, edited));
    }
  } else if (action == 'delete' && canEditOrDelete) {
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.chatDeleteConfirmTitle,
      message: l10n.chatDeleteConfirmMessage,
      confirmLabel: l10n.chatDeleteAction,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      bloc.add(ChatMessageDeleted(item.message.id));
    }
  }
}

class _EditMessageDialog extends StatefulWidget {
  const _EditMessageDialog({required this.initialText});

  final String initialText;

  @override
  State<_EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<_EditMessageDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final valid = ChatRules.isValidBody(_controller.text);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.chatEditTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: ChatRules.maxBody,
        minLines: 1,
        maxLines: 5,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.chatEditLabel),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          onPressed: valid ? () => Navigator.of(context).pop(_controller.text.trim()) : null,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
