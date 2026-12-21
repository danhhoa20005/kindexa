import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/care_note_severity.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/parent_home_entities.dart';
import '../bloc/parent_home_bloc.dart';

/// Mục "Hôm nay của bé" tách bạch hoàn toàn **Nhật ký riêng của bé** (`personalCare`, lưới `2x2`)
/// và **Thông tin chung của lớp** (`classCare`, thẻ phụ gắn nhãn rõ ràng) theo chuẩn `P-01` & `P-03`.
///
/// SECURITY / DATA INTEGRITY:
/// - Lưu ý riêng (`privateNote`) hiển thị ĐẦU TIÊN phía trên lưới 4 mục chăm sóc.
/// - 4 ô cá nhân (`Ăn uống`, `Giấc ngủ`, `Hoạt động`, `Sức khỏe`) CHỈ đọc từ `personalCare.data`;
///   nếu chưa ghi nhận riêng thì hiển thị `ptUpPersonalNotRecorded`, TUYỆT ĐỐI không lấy từ `classCare`.
/// - Lỗi tải hoặc làm mới thất bại (`failure != null` kể cả khi `hasContent == true`) được báo độc lập từng nguồn.
class ParentTodayRibbonSection extends StatelessWidget {
  const ParentTodayRibbonSection({
    super.key,
    required this.attendance,
    this.personalCare = const HomeSectionState(),
    this.classCare = const HomeSectionState(),
    this.care = const HomeSectionState(),
    required this.showAttendance,
    required this.showCare,
    required this.onSeeDetail,
    required this.onAttendanceTap,
    required this.onCareTap,
    required this.onRetryAttendance,
    this.onRetryPersonalCare,
    this.onRetryClassCare,
    this.onRetryCare,
    this.onHealthTap,
    this.showAttendanceBadge = true,
  });

  final HomeSectionState<TodayAttendance> attendance;
  final HomeSectionState<TodayPersonalCare> personalCare;
  final HomeSectionState<TodayClassCare> classCare;

  /// Trường tương thích ngược cho các widget test cô lập cũ chỉ truyền `care`.
  final HomeSectionState<TodayCareSummary> care;
  final bool showAttendance;
  final bool showCare;
  final VoidCallback onSeeDetail;
  final VoidCallback onAttendanceTap;
  final VoidCallback onCareTap;
  final VoidCallback onRetryAttendance;
  final VoidCallback? onRetryPersonalCare;
  final VoidCallback? onRetryClassCare;
  final VoidCallback? onRetryCare;
  final VoidCallback? onHealthTap;
  final bool showAttendanceBadge;

  @override
  Widget build(BuildContext context) {
    if (!showAttendance && !showCare) return const SizedBox.shrink();
    final l10n = context.l10n;
    final act = context.activityColors;
    final locale = Localizations.localeOf(context).languageCode;

    final useLegacyCare =
        personalCare.status == LoadStatus.initial &&
        classCare.status == LoadStatus.initial &&
        care.status != LoadStatus.initial;

    final effectivePersonal = useLegacyCare
        ? (care.status == LoadStatus.failure && care.data == null
              ? HomeSectionState<TodayPersonalCare>(status: LoadStatus.failure, failure: care.failure)
              : const HomeSectionState<TodayPersonalCare>(status: LoadStatus.empty))
        : personalCare;

    final effectiveClass = useLegacyCare ? _mapLegacyToClassCare(care) : classCare;

    final attBusy = attendance.status == LoadStatus.loading || attendance.status == LoadStatus.initial;
    final personalBusy = effectivePersonal.status == LoadStatus.loading;
    final classBusy = effectiveClass.status == LoadStatus.loading;
    final careBothInitial =
        !useLegacyCare && effectivePersonal.status == LoadStatus.initial && effectiveClass.status == LoadStatus.initial;
    final careBusy =
        careBothInitial ||
        (personalBusy && classBusy) ||
        (personalBusy &&
            effectiveClass.data == null &&
            effectiveClass.failure == null &&
            effectiveClass.status == LoadStatus.initial) ||
        (classBusy &&
            effectivePersonal.data == null &&
            effectivePersonal.failure == null &&
            effectivePersonal.status == LoadStatus.initial);

    final loading = (!showAttendance || attBusy) && (!showCare || careBusy);

    final attData = attendance.data;
    final attLoadFailed = attendance.status == LoadStatus.failure && attData == null;

    final personalData = effectivePersonal.data;
    final classData = effectiveClass.data;
    final personalLoadFailed = effectivePersonal.status == LoadStatus.failure && personalData == null;
    final classLoadFailed = effectiveClass.status == LoadStatus.failure && classData == null;

    // P01-A & P01-B: Chỉ đọc từ personalData; nếu chưa ghi nhận riêng thì hiện ptUpPersonalNotRecorded.
    String personalOrUnrecorded(String? value) {
      final trimmed = value?.trim() ?? '';
      return trimmed.isEmpty ? l10n.ptUpPersonalNotRecorded : trimmed;
    }

    final mealVal = personalOrUnrecorded(personalData?.meals);
    final sleepVal = personalOrUnrecorded(personalData?.sleep);
    final activityVal = personalOrUnrecorded(personalData?.activities);
    final healthVal = personalOrUnrecorded(personalData?.health);
    final hasPersonalMeals = personalData?.meals.trim().isNotEmpty ?? false;
    final hasPersonalSleep = personalData?.sleep.trim().isNotEmpty ?? false;
    final hasPersonalActivities = personalData?.activities.trim().isNotEmpty ?? false;
    final hasPersonalHealth = personalData?.health.trim().isNotEmpty ?? false;
    final hasAnyPersonalRecord = hasPersonalMeals || hasPersonalSleep || hasPersonalActivities || hasPersonalHealth;
    final hasSharedClassContent = !classLoadFailed && classData != null && classData.hasSharedContent;

    final viewportWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final useTwoColumnGrid = viewportWidth >= 340 && textScale < 1.35;

    final retryPersonal = onRetryPersonalCare ?? onRetryCare ?? () {};
    final retryClass = onRetryClassCare ?? onRetryCare ?? () {};

    final bothLegacyUnverified = useLegacyCare && personalLoadFailed && classLoadFailed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: l10n.parentHomeTodayTitle,
          actionLabel: l10n.parentHomeSeeDetail,
          onAction: onSeeDetail,
          topPadding: AppSpacing.sm + 2,
        ),
        LucianSectionSwitcher(
          child: loading
              ? const KeyedSubtree(
                  key: ValueKey('loading'),
                  child: AppSkeleton(lines: 3, showAvatar: true, itemCount: 1),
                )
              : KeyedSubtree(
                  key: const ValueKey('content'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showAttendance && showAttendanceBadge) ...[
                        if (attLoadFailed)
                          _UnverifiedErrorCard(
                            title: l10n.parentHomeUnverifiedBadge,
                            message: l10n.parentHomeUnverifiedAttendanceBody,
                            onRetry: onRetryAttendance,
                          )
                        else
                          _AttendanceStatusRow(data: attData, locale: locale, onTap: onAttendanceTap),
                        if (!attLoadFailed && attendance.failure != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          _StaleSourceRefreshBanner(onRetry: onRetryAttendance),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (showCare) ...[
                        if (classData != null && classData.privateNote.isNotEmpty) ...[
                          Builder(
                            builder: (context) {
                              final parsed = ParsedCareNote.parse(classData.privateNote);
                              final (tone, icon, title) = switch (parsed.severity) {
                                CareNoteSeverity.severe => (
                                  LucianAlertTone.danger,
                                  Icons.warning_amber_rounded,
                                  '${l10n.parentHomeCarePrivateNote} · ${l10n.dailyCareNoteSeveritySevere}',
                                ),
                                CareNoteSeverity.medium => (
                                  LucianAlertTone.warning,
                                  Icons.info_outline_rounded,
                                  '${l10n.parentHomeCarePrivateNote} · ${l10n.dailyCareNoteSeverityMedium}',
                                ),
                                CareNoteSeverity.mild => (
                                  LucianAlertTone.success,
                                  Icons.favorite_outline_rounded,
                                  l10n.parentHomeCarePrivateNote,
                                ),
                              };
                              return LucianInlineAlert(
                                key: ValueKey('hn-note-${viewportWidth.round()}-$locale'),
                                title: title,
                                message: parsed.displayBody.isEmpty ? classData.privateNote.trim() : parsed.displayBody,
                                tone: tone,
                                icon: icon,
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (bothLegacyUnverified)
                          _UnverifiedErrorCard(
                            title: l10n.parentHomeUnverifiedBadge,
                            message: l10n.parentHomeUnverifiedCareBody,
                            onRetry: retryPersonal,
                          )
                        else ...[
                          if (!personalLoadFailed && !hasAnyPersonalRecord && !classLoadFailed) ...[
                            if (effectiveClass.failure != null) ...[
                              _StaleSourceRefreshBanner(sourceTitle: l10n.ptUpClassCareLoadError, onRetry: retryClass),
                              const SizedBox(height: AppSpacing.xs),
                            ],
                            if (hasSharedClassContent) ...[
                              _SharedClassCareSubCard(classData: classData, locale: locale, onTap: onCareTap),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                          ],
                          if (personalLoadFailed)
                            _UnverifiedErrorCard(
                              title: l10n.ptUpPersonalCareLoadError,
                              message: effectivePersonal.failure != null
                                  ? failureMessage(l10n, effectivePersonal.failure!)
                                  : l10n.parentHomeUnverifiedCareBody,
                              onRetry: retryPersonal,
                            )
                          else ...[
                            if (effectivePersonal.failure != null) ...[
                              _StaleSourceRefreshBanner(
                                sourceTitle: l10n.ptUpPersonalCareLoadError,
                                onRetry: retryPersonal,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                            ],
                            if (!hasAnyPersonalRecord)
                              _CalmNoPersonalNoteCard(
                                title: l10n.ptUpPersonalNotRecorded,
                                subtitle: hasSharedClassContent
                                    ? l10n.ptCalmPersonalWithClassSub
                                    : l10n.ptCalmPersonalMorningSub,
                                tone: act.care,
                                onTap: onCareTap,
                              )
                            else
                              HnCardGrid(
                                key: const ValueKey('parent_personal_care_grid'),
                                columns: useTwoColumnGrid ? 2 : 1,
                                compactColumns: 1,
                                compactWidth: 260,
                                compactTextScale: 1.35,
                                spacing: AppSpacing.xs + 2,
                                runSpacing: AppSpacing.xs + 2,
                                children: [
                                  _PersonalCareSlotCard(
                                    title: l10n.parentHomeMealsShort,
                                    value: mealVal,
                                    isRecorded: hasPersonalMeals,
                                    imageAsset: AppAssets.careMeal,
                                    icon: Icons.restaurant_rounded,
                                    tone: act.meal,
                                    onTap: onCareTap,
                                  ),
                                  _PersonalCareSlotCard(
                                    title: l10n.parentHomeSleepShort,
                                    value: sleepVal,
                                    isRecorded: hasPersonalSleep,
                                    imageAsset: AppAssets.careSleep,
                                    icon: Icons.bedtime_rounded,
                                    tone: act.sleep,
                                    onTap: onCareTap,
                                  ),
                                  _PersonalCareSlotCard(
                                    title: l10n.parentHomeActivityShort,
                                    value: activityVal,
                                    isRecorded: hasPersonalActivities,
                                    imageAsset: AppAssets.careActivity,
                                    icon: Icons.palette_rounded,
                                    tone: act.learning,
                                    onTap: onCareTap,
                                  ),
                                  _PersonalCareSlotCard(
                                    title: l10n.parentHomeCareHealth,
                                    value: healthVal,
                                    isRecorded: hasPersonalHealth,
                                    imageAsset: AppAssets.careHealth,
                                    icon: Icons.health_and_safety_rounded,
                                    tone: act.care,
                                    onTap: onHealthTap ?? onCareTap,
                                  ),
                                ],
                              ),
                          ],
                          if (classLoadFailed) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _UnverifiedErrorCard(
                              title: l10n.ptUpClassCareLoadError,
                              message: effectiveClass.failure != null
                                  ? failureMessage(l10n, effectiveClass.failure!)
                                  : l10n.parentHomeUnverifiedCareBody,
                              onRetry: retryClass,
                            ),
                          ] else if (personalLoadFailed || hasAnyPersonalRecord) ...[
                            if (effectiveClass.failure != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _StaleSourceRefreshBanner(sourceTitle: l10n.ptUpClassCareLoadError, onRetry: retryClass),
                            ],
                            if (hasSharedClassContent) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _SharedClassCareSubCard(classData: classData, locale: locale, onTap: onCareTap),
                            ],
                          ],
                        ],
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  static HomeSectionState<TodayClassCare> _mapLegacyToClassCare(HomeSectionState<TodayCareSummary> legacy) {
    final d = legacy.data;
    return HomeSectionState<TodayClassCare>(
      status: legacy.status,
      failure: legacy.failure,
      updatedAt: legacy.updatedAt,
      data: d == null
          ? null
          : TodayClassCare(
              dateKey: d.dateKey,
              activities: d.activities,
              meals: d.meals,
              sleep: d.sleep,
              health: d.health,
              privateNote: d.privateNote,
              recordedByName: d.recordedByName,
              sentAt: d.sentAt,
            ),
    );
  }
}

class _PersonalCareSlotCard extends StatelessWidget {
  const _PersonalCareSlotCard({
    required this.title,
    required this.value,
    required this.isRecorded,
    required this.imageAsset,
    required this.icon,
    required this.tone,
    required this.onTap,
  });

  final String title;
  final String value;
  final bool isRecorded;
  final String imageAsset;
  final IconData icon;
  final ActivityTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      elevated3d: true,
      semanticLabel: '$title: $value',
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              HnIconPod(
                asset: imageAsset,
                tintContainer: scheme.primaryContainer,
                tintForeground: scheme.onPrimaryContainer,
                size: 32,
                iconSize: 20,
                borderRadius: 10,
                elevated: false,
                fallbackIcon: icon,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w800),
                  preferSingleLine: true,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: AppSizes.iconMetadata, color: scheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isRecorded ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: isRecorded ? FontWeight.w600 : FontWeight.w500,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalmNoPersonalNoteCard extends StatelessWidget {
  const _CalmNoPersonalNoteCard({required this.title, required this.subtitle, required this.tone, required this.onTap});

  final String title;
  final String subtitle;
  final ActivityTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      key: const ValueKey('parent_personal_care_calm_empty'),
      onTap: onTap,
      color: Color.lerp(scheme.surface, tone.container, 0.16),
      borderColor: Color.lerp(scheme.outlineVariant, tone.container, 0.34),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.check_circle_outline_rounded, size: 18, color: tone.foreground),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.32),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.chevron_right_rounded, size: AppSizes.iconMetadata, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SharedClassCareSubCard extends StatelessWidget {
  const _SharedClassCareSubCard({required this.classData, required this.locale, required this.onTap});

  final TodayClassCare classData;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final act = context.activityColors;
    final teacherRaw = classData.recordedByName.trim();
    final sentTime = classData.sentAt != null ? Formatters.time(classData.sentAt, locale) : '';

    String? sharedSubtitle;
    if (teacherRaw.isNotEmpty && sentTime.isNotEmpty) {
      sharedSubtitle = l10n.ptUpClassCareSharedBy(teacherRaw, sentTime);
    } else if (teacherRaw.isNotEmpty) {
      sharedSubtitle = l10n.dailyCareRecordedBy(teacherRaw);
    } else if (sentTime.isNotEmpty) {
      sharedSubtitle = l10n.dailyCareSentAt(sentTime);
    }

    final subtitleParts = <String>[
      if (classData.className.trim().isNotEmpty) classData.className.trim(),
      ?sharedSubtitle,
    ];

    final rows = [
      (l10n.parentHomeMealsShort, classData.meals, Icons.restaurant_rounded, act.meal),
      (l10n.parentHomeSleepShort, classData.sleep, Icons.bedtime_rounded, act.sleep),
      (l10n.parentHomeActivityShort, classData.activities, Icons.palette_rounded, act.learning),
      (l10n.parentHomeCareHealth, classData.health, Icons.health_and_safety_rounded, act.care),
    ].where((r) => r.$2.trim().isNotEmpty).toList(growable: false);

    return AppCard(
      key: const ValueKey('parent_class_care_card'),
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HnIconPod(
                asset: HoaNangKitAssets.moduleSchool,
                tintContainer: scheme.primaryContainer,
                tintForeground: scheme.onPrimaryContainer,
                size: 32,
                iconSize: 20,
                borderRadius: 10,
                elevated: false,
                fallbackIcon: Icons.groups_rounded,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppReadableText(
                      l10n.ptUpClassCareSharedTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      preferSingleLine: true,
                    ),
                    if (subtitleParts.isNotEmpty)
                      Text(
                        subtitleParts.join(' • '),
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Icon(Icons.chevron_right_rounded, size: AppSizes.iconMetadata, color: scheme.onSurfaceVariant),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xxs),
              Builder(
                builder: (context) {
                  final stackRow = MediaQuery.textScalerOf(context).scale(1) >= 1.45;
                  final labelChip = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(rows[i].$3, size: 15, color: scheme.primary),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        rows[i].$1,
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary),
                      ),
                    ],
                  );
                  final valText = Text(
                    rows[i].$2.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface, height: 1.32),
                  );
                  if (stackRow) {
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [labelChip, valText]);
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelChip,
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(child: valText),
                    ],
                  );
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _StaleSourceRefreshBanner extends StatelessWidget {
  const _StaleSourceRefreshBanner({this.sourceTitle, required this.onRetry});

  final String? sourceTitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LucianInlineAlert(
      title: sourceTitle ?? l10n.parentHomeUnverifiedBadge,
      message: l10n.ptUpSectionRefreshFailed,
      tone: LucianAlertTone.warning,
      action: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 16),
        label: Text(l10n.commonRetry),
      ),
    );
  }
}

/// Thẻ báo trạng thái chưa xác minh khi tải dữ liệu hôm nay thất bại (tránh hiện nhầm "Chưa ghi").
class _UnverifiedErrorCard extends StatelessWidget {
  const _UnverifiedErrorCard({required this.title, required this.message, required this.onRetry});

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded, color: theme.colorScheme.error, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                AppStatusChip(
                  label: title == l10n.parentHomeUnverifiedBadge
                      ? l10n.parentHomeLoadErrorBadge
                      : l10n.parentHomeUnverifiedBadge,
                  tone: StatusTone.danger,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.commonRetry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng trạng thái điểm danh khi khối dựng độc lập (không dấu kiểm xanh khi `data == null`).
class _AttendanceStatusRow extends StatelessWidget {
  const _AttendanceStatusRow({required this.data, required this.locale, required this.onTap});

  final TodayAttendance? data;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pres = StatusPresentation.attendance(context, data?.status);
    final text = data?.checkInTime != null
        ? '${pres.label} · ${Formatters.time(data!.checkInTime, locale)}'
        : pres.label;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            data == null ? Icons.schedule_outlined : pres.icon,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppReadableText(text, style: Theme.of(context).textTheme.titleSmall, minSingleLineScale: 0.88),
          ),
          Icon(Icons.chevron_right_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
