import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../bloc/push_notification_bloc.dart';

/// Thẻ gợi ý bật thông báo đẩy ngoài màn hình đặt ở đầu màn Tin nhắn và Thông báo.
///
/// UX & TESTABILITY:
/// - Tự động ẩn an toàn (`SizedBox.shrink`) khi chạy trong widget test độc lập không cung cấp
///   [PushNotificationBloc], khi đã cấp quyền hoặc khi người dùng chọn "Để sau".
/// - Hỗ trợ đầy đủ co giãn chữ `200%` và màn hình hẹp `320dp` không tràn ngang.
class PushPermissionBanner extends StatelessWidget {
  const PushPermissionBanner({super.key});

  PushNotificationBloc? _maybeBloc(BuildContext context) {
    try {
      return context.read<PushNotificationBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeBloc(context);
    if (bloc == null) return const SizedBox.shrink();

    return BlocConsumer<PushNotificationBloc, PushNotificationState>(
      bloc: bloc,
      listenWhen: (a, b) => a.grantedTick != b.grantedTick,
      listener: (ctx, _) {
        showLucianPopupToast(ctx, message: ctx.l10n.pushGrantedToast, tone: LucianToastTone.success);
      },
      builder: (context, state) {
        if (!state.shouldShowPrePermissionBanner) return const SizedBox.shrink();
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final needsSettings = state.permission.needsSystemSettings;
        final title = needsSettings ? l10n.pushBannerDeniedTitle : l10n.pushBannerTitle;
        final body = needsSettings ? l10n.pushBannerDeniedBody : l10n.pushBannerBody;
        final primaryLabel = needsSettings ? l10n.pushOpenSettingsAction : l10n.pushBannerAllowAction;
        final icon = needsSettings ? Icons.notifications_off_outlined : Icons.notifications_active_outlined;
        final containerColor = needsSettings
            ? context.semantic.warningContainer
            : scheme.primaryContainer.withValues(alpha: 0.42);
        final accentColor = needsSettings ? context.semantic.warning : scheme.primary;

        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xxs, AppSpacing.md, 2),
          child: AppCard(
            color: containerColor,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 19, color: accentColor),
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppReadableText(
                            title,
                            preferSingleLine: false,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 1),
                          AppReadableText(
                            body,
                            preferSingleLine: false,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: state.requesting ? null : () => bloc.add(const PushNotificationPromptDismissed()),
                      child: Text(l10n.pushBannerLaterAction),
                    ),
                    AppButton(
                      label: primaryLabel,
                      icon: needsSettings ? Icons.settings_outlined : Icons.check_rounded,
                      expand: false,
                      loading: state.requesting,
                      onPressed: state.requesting
                          ? null
                          : () => bloc.add(
                              needsSettings
                                  ? const PushNotificationOpenSettingsRequested()
                                  : const PushNotificationPermissionRequested(),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
