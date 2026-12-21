import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/config/app_build_info.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../bloc/chat_thread_bloc.dart';

/// Hộp thoại an toàn nội dung UGC, báo cáo vi phạm tới Ban Giám hiệu (`POST /chat/reports`)
/// và chặn/bỏ chặn hội thoại 1:1 (`POST/DELETE /chat/blocks*`) (`HN9-013`).
Future<void> showChatSafetyDialog(
  BuildContext context, {
  ChatThreadBloc? bloc,
  String? targetMessageId,
  String? counterpartUserId,
  bool isBlocked = false,
  AppConfig? configOverride,
  ExternalLinkLauncher linkLauncher = const ExternalLinkLauncher(),
}) {
  final config = configOverride ?? (sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null);
  return showDialog<void>(
    context: context,
    builder: (dialogCtx) => _ChatSafetyDialogContent(
      parentContext: context,
      bloc: bloc,
      targetMessageId: targetMessageId?.trim(),
      counterpartUserId: counterpartUserId?.trim(),
      isBlocked: isBlocked,
      config: config,
      linkLauncher: linkLauncher,
    ),
  );
}

class _ChatSafetyDialogContent extends StatefulWidget {
  const _ChatSafetyDialogContent({
    required this.parentContext,
    required this.bloc,
    required this.targetMessageId,
    required this.counterpartUserId,
    required this.isBlocked,
    required this.config,
    required this.linkLauncher,
  });

  final BuildContext parentContext;
  final ChatThreadBloc? bloc;
  final String? targetMessageId;
  final String? counterpartUserId;
  final bool isBlocked;
  final AppConfig? config;
  final ExternalLinkLauncher linkLauncher;

  @override
  State<_ChatSafetyDialogContent> createState() => _ChatSafetyDialogContentState();
}

class _ChatSafetyDialogContentState extends State<_ChatSafetyDialogContent> {
  String _selectedReason = 'inappropriate_content';

  String _buildRedactedReportTemplate() {
    final channelWire = widget.config?.channel.name ?? 'store';
    final raw = [
      'Kindexa Safety Escalation Report',
      'version: ${AppBuildInfo.fullVersion} (${AppBuildInfo.shortGitSha})',
      'channel: $channelWire',
      'route: /chat/conversations/:id',
      'timestamp_utc: ${DateTime.now().toUtc().toIso8601String()}',
      'note: Official school escalation request (0 PII / 0 message text).',
    ].join('\n');
    return RedactedLogger.redact(raw);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final supportUrl = widget.config?.supportUrl?.trim();
    final hasSupportUrl = supportUrl != null && supportUrl.isNotEmpty;
    final moderationSupported = widget.bloc?.state.moderationSupported ?? true;
    final canReportMessage =
        moderationSupported && widget.bloc != null && (widget.targetMessageId?.isNotEmpty ?? false);
    final canToggleBlock =
        moderationSupported && widget.bloc != null && (widget.counterpartUserId?.isNotEmpty ?? false);

    final reasons = <(String, String)>[
      ('inappropriate_content', l10n.chatReportReasonInappropriate),
      ('harassment', l10n.chatReportReasonHarassment),
      ('child_safety_concern', l10n.chatReportReasonChildSafety),
      ('privacy_violation', l10n.chatReportReasonPrivacy),
      ('spam', l10n.chatReportReasonSpam),
    ];

    return AlertDialog(
      scrollable: true,
      icon: Icon(Icons.shield_outlined, color: scheme.primary),
      title: Text(l10n.chatSafetyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chatSafetyBody, style: theme.textTheme.bodyMedium),
          if (canReportMessage) ...[
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              key: const ValueKey<String>('chat.safety.reasonDropdown'),
              initialValue: _selectedReason,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.chatReportReasonLabel, isDense: true),
              items: [
                for (final (code, label) in reasons)
                  DropdownMenuItem<String>(
                    value: code,
                    child: Text(label, maxLines: 2, softWrap: true, style: theme.textTheme.bodyMedium),
                  ),
              ],
              onChanged: (next) {
                if (next != null) setState(() => _selectedReason = next);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            FilledButton.icon(
              key: const ValueKey<String>('chat.safety.submitReport'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
              onPressed: () {
                widget.bloc!.add(ChatMessageReported(widget.targetMessageId!, reason: _selectedReason));
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.flag_rounded),
              label: Text(l10n.chatReportSubmitBtn),
            ),
          ],
          if (canToggleBlock) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              key: const ValueKey<String>('chat.safety.toggleBlock'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.minTouch),
                foregroundColor: widget.isBlocked ? scheme.primary : scheme.error,
              ),
              onPressed: () {
                widget.bloc!.add(
                  ChatUserBlockToggled(
                    blockedUserId: widget.counterpartUserId!,
                    blocked: !widget.isBlocked,
                    reason: _selectedReason,
                  ),
                );
                Navigator.of(context).pop();
              },
              icon: Icon(widget.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded),
              label: Text(widget.isBlocked ? l10n.chatUnblockUserBtn : l10n.chatBlockUserBtn),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const ValueKey<String>('chat.safety.copyTemplate'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _buildRedactedReportTemplate()));
              if (!context.mounted) return;
              Navigator.of(context).pop();
              final parentCtx = widget.parentContext;
              if (!parentCtx.mounted) return;
              ScaffoldMessenger.maybeOf(parentCtx)
                ?..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.chatSafetyReportTemplateCopied)));
            },
            icon: const Icon(Icons.assignment_outlined),
            label: Text(l10n.chatSafetyCopyReportTemplate),
          ),
          if (hasSupportUrl) ...[
            const SizedBox(height: AppSpacing.sm),
            FilledButton.tonalIcon(
              key: const ValueKey<String>('chat.safety.openSupport'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
              onPressed: () async {
                final opened = await widget.linkLauncher.open(supportUrl);
                if (!context.mounted) return;
                if (opened) {
                  Navigator.of(context).pop();
                } else if (widget.parentContext.mounted) {
                  ScaffoldMessenger.maybeOf(widget.parentContext)
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l10n.settingsExternalLinkOpenFailed)));
                }
              },
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.chatSafetyOpenSupportLink),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    supportUrl,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                LucianCopyButton(text: supportUrl),
              ],
            ),
          ],
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonClose))],
    );
  }
}
