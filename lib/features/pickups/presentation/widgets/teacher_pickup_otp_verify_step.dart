import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_otp_input.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_otp_bloc.dart';

/// Bước 2 của luồng đón hộ OTP: hiển thị đếm ngược `expiresAt` theo thời gian thực,
/// tự đồng bộ lại sau background/resume và khóa nút xác minh khi hết hạn (HN-R07).
class TeacherPickupOtpVerifyStep extends StatefulWidget {
  const TeacherPickupOtpVerifyStep({
    super.key,
    required this.challenge,
    required this.otpController,
    required this.verifying,
    required this.isExpired,
    this.unknownOutcome = false,
    this.onReconcile,
    this.now,
  });

  final PickupOtpChallenge challenge;
  final TextEditingController otpController;
  final bool verifying;
  final bool isExpired;
  final bool unknownOutcome;
  final VoidCallback? onReconcile;
  final DateTime Function()? now;

  @override
  State<TeacherPickupOtpVerifyStep> createState() => _TeacherPickupOtpVerifyStepState();
}

class _TeacherPickupOtpVerifyStepState extends State<TeacherPickupOtpVerifyStep> {
  Timer? _ticker;
  AppLifecycleListener? _lifecycle;
  Duration? _remaining;

  DateTime _currentTime() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: _pauseCountdown, onHide: _pauseCountdown, onResume: _startCountdown);
    _startCountdown(initial: true);
  }

  void _pauseCountdown() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void didUpdateWidget(covariant TeacherPickupOtpVerifyStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.challengeId != widget.challenge.challengeId ||
        oldWidget.challenge.expiresAt != widget.challenge.expiresAt) {
      _startCountdown();
    }
  }

  void _startCountdown({bool initial = false}) {
    _ticker?.cancel();
    _ticker = null;
    _syncRemaining(notifyState: !initial);
    if (widget.challenge.expiresAt != null && (_remaining ?? Duration.zero) > Duration.zero) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _syncRemaining());
    }
  }

  void _syncRemaining({bool notifyState = true}) {
    final expiresAt = widget.challenge.expiresAt;
    if (expiresAt == null) {
      _remaining = null;
      return;
    }
    final diff = expiresAt.toLocal().difference(_currentTime());
    if (diff <= Duration.zero) {
      _ticker?.cancel();
      _ticker = null;
      if (notifyState && mounted) {
        setState(() => _remaining = Duration.zero);
      } else {
        _remaining = Duration.zero;
      }
      if (mounted) {
        context.read<TeacherPickupOtpBloc>().add(const TeacherPickupOtpCountdownExpired());
      }
      return;
    }
    if (notifyState && mounted) {
      setState(() => _remaining = diff);
    } else {
      _remaining = diff;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  static String _formatCountdown(Duration d) {
    final totalSeconds = d.inSeconds.clamp(0, 86400);
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final challenge = widget.challenge;
    final expiryText = challenge.expiresAt == null ? '' : Formatters.time(challenge.expiresAt);
    final expired = widget.isExpired || (_remaining != null && _remaining! <= Duration.zero);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.pickupsOtpSentHint(challenge.phoneLast4, expiryText)),
              if (_remaining != null && !expired) ...[
                const SizedBox(height: AppSpacing.xs),
                AppStatusChip(
                  label: l10n.pickupsOtpCountdown(_formatCountdown(_remaining!)),
                  tone: _remaining!.inSeconds <= 60 ? StatusTone.warning : StatusTone.info,
                  icon: Icons.timer_outlined,
                  dense: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppNoticeBanner(
          message: l10n.pickupsOtpHandoverSeparationNotice,
          tone: StatusTone.info,
          icon: Icons.info_outline,
        ),
        if (expired) ...[
          const SizedBox(height: AppSpacing.xs),
          AppNoticeBanner(message: l10n.pickupsOtpExpired, tone: StatusTone.danger, icon: Icons.timer_off_outlined),
        ],
        const SizedBox(height: AppSpacing.sm),
        LucianOtpInput(
          label: l10n.pickupsOtpCodeLabel,
          controller: widget.otpController,
          enabled: !widget.verifying && !expired && !widget.unknownOutcome,
          verifying: widget.verifying,
          hasError: expired,
        ),
        const SizedBox(height: AppSpacing.md),
        if (widget.unknownOutcome && widget.onReconcile != null)
          AppButton(label: l10n.attendanceReloadStatus, icon: Icons.refresh_rounded, onPressed: widget.onReconcile)
        else
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.otpController,
            builder: (context, otpValue, _) {
              final digitsOnly = otpValue.text.replaceAll(RegExp(r'\D'), '');
              final canVerify = !widget.verifying && !expired && !widget.unknownOutcome && digitsOnly.length == 6;
              return AppButton(
                label: l10n.pickupsOtpVerifyAction,
                icon: Icons.verified_outlined,
                loading: widget.verifying,
                onPressed: canVerify
                    ? () => context.read<TeacherPickupOtpBloc>().add(TeacherPickupOtpVerified(digitsOnly))
                    : null,
              );
            },
          ),
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: (widget.verifying || widget.unknownOutcome)
              ? null
              : () async {
                  if (!expired) {
                    final discard = await showAppConfirmDialog(
                      context,
                      title: l10n.commonDiscardTitle,
                      message: l10n.commonDiscardMessage,
                      confirmLabel: l10n.commonDiscard,
                      destructive: true,
                    );
                    if (!discard || !context.mounted) return;
                  }
                  widget.otpController.clear();
                  context.read<TeacherPickupOtpBloc>().add(const TeacherPickupOtpReset());
                },
          child: Text(l10n.commonBack),
        ),
      ],
    );
  }
}
