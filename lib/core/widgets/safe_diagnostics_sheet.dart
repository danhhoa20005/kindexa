import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../diagnostics/safe_diagnostics.dart';
import '../errors/failure.dart';
import '../localization/l10n.dart';
import '../theme/app_tokens.dart';
import 'app_dialogs.dart';

/// Mở bảng xem trước thông tin chẩn đoán đã lọc sạch PII/token trước khi người dùng chủ động sao chép (`OPS-11`).
Future<void> showSafeDiagnosticsSheet(
  BuildContext context, {
  Failure? failure,
  String? rawRoute,
  String? channelOverride,
}) {
  const rawChannel = String.fromEnvironment('APP_CHANNEL');
  const rawEnv = String.fromEnvironment('APP_ENV');
  final defaultChannel = switch (rawChannel.trim().toLowerCase()) {
    final c when c.isNotEmpty => c,
    _ when kReleaseMode => 'store',
    _ => switch (rawEnv.trim().toLowerCase()) {
      'prod' || 'production' => 'store',
      'staging' => 'internal',
      _ => 'dev',
    },
  };
  final modalRouteName = ModalRoute.of(context)?.settings.name;
  final fallbackModalRoute = (modalRouteName == null || modalRouteName == '/') ? null : modalRouteName;
  final summary = SafeDiagnosticSummary.fromContext(
    failure: failure,
    rawRoute: rawRoute ?? (failure != null ? modalRouteName : fallbackModalRoute),
    channel: channelOverride ?? defaultChannel,
  );
  return showAppBottomSheet<void>(context, builder: (_) => SafeDiagnosticsSheet(summary: summary));
}

class SafeDiagnosticsSheet extends StatelessWidget {
  const SafeDiagnosticsSheet({super.key, required this.summary});

  final SafeDiagnosticSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final report = summary.formatReport();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_outlined, color: scheme.primary, size: AppSizes.icon),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.diagnosticsSheetTitle, style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: l10n.commonClose,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.diagnosticsSheetSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            key: const ValueKey<String>('diagnostics.preview'),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: AppRadius.card,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: SelectableText(report, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface)),
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.buttonMinHeight),
            child: FilledButton.icon(
              key: const ValueKey<String>('diagnostics.copy'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.maybeOf(context);
                var copied = false;
                try {
                  await Clipboard.setData(ClipboardData(text: report));
                  copied = true;
                } on Object {
                  copied = false;
                }
                if (!context.mounted) return;
                Navigator.of(context).pop();
                if (copied) {
                  messenger
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l10n.diagnosticsCopiedToast)));
                }
              },
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.diagnosticsCopyAction),
            ),
          ),
        ],
      ),
    );
  }
}
