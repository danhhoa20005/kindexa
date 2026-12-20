import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_device_mappings_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 3 của Tab 3 — Tổng quan sinh trắc học, thiết bị, sự kiện chưa ánh xạ & ánh xạ khuôn mặt.
class HrBiometricsTab extends StatelessWidget {
  const HrBiometricsTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
    final l10n = context.l10n;
    final overview = state.biometricOverview;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (overview != null) ...[
          HrKpiGrid(
            items: [
              HrKpiItem(
                label: l10n.hrOpsBioKpiDevices,
                value: '${overview.totalDevices}',
                icon: Icons.devices_other_rounded,
                tone: StatusTone.primary,
              ),
              HrKpiItem(
                label: l10n.hrOpsBioKpiFaces,
                value: '${overview.withBiometricFaceCount}/${overview.activeWithCodeCount}',
                icon: Icons.face_rounded,
                tone: StatusTone.success,
              ),
              HrKpiItem(
                label: l10n.hrOpsBioKpiSlots,
                value: '${overview.storedOnDevicesCount}/${overview.totalSlotCapacity}',
                icon: Icons.memory_rounded,
                tone: StatusTone.info,
              ),
              HrKpiItem(
                label: l10n.hrOpsBioKpiUnmatched,
                value: '${overview.unmatchedOnDevicesCount}',
                icon: Icons.link_off_rounded,
                tone: overview.unmatchedOnDevicesCount > 0 ? StatusTone.warning : StatusTone.success,
              ),
              if (overview.withStudentCardCount > 0 || overview.activeStudentCount > 0)
                HrKpiItem(
                  label: l10n.hrOpsBioStudentCardsStat,
                  value: '${overview.withStudentCardCount}/${overview.activeStudentCount}',
                  icon: Icons.credit_card_rounded,
                  tone: StatusTone.info,
                ),
            ],
          ),
        ],
        AppSectionHeader(title: l10n.hrOpsBioDevicesHeader, topPadding: AppSpacing.md),
        if (state.devices.isEmpty)
          AppEmptyState(
            title: l10n.hrOpsBioDevicesEmptyTitle,
            message: l10n.hrOpsBioDevicesEmptyMsg,
            icon: Icons.devices_other_rounded,
          )
        else
          for (final dev in state.devices) ...[
            _DeviceCard(device: dev, onOpenMappings: () => _openMappings(context, bloc, dev)),
            const SizedBox(height: AppSpacing.xs),
          ],
        AppSectionHeader(title: l10n.hrOpsBioUnmappedHeader, topPadding: AppSpacing.md),
        if (state.unmappedEvents.isEmpty)
          AppCard(child: Text(l10n.hrOpsBioUnmappedEmpty))
        else
          for (final ev in state.unmappedEvents) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(
                  l10n.hrOpsBioDeviceIdPrefix(ev.externalPersonId),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  l10n.hrOpsBioEventSubtitle(
                    ev.deviceCode,
                    ev.authenticationMethod,
                    Formatters.dateTime(ev.occurredAt),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(label: l10n.hrOpsBioUnmappedChip, tone: StatusTone.warning, dense: true),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  void _openMappings(BuildContext context, HrAttendanceBloc bloc, BiometricDevice device) {
    bloc.add(HrDeviceMappingsRequested(device.id));
    showHrDeviceMappingsSheet(
      context,
      bloc: bloc,
      device: device,
      candidates: state.biometricOverview?.quickLinkCandidates ?? const [],
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onOpenMappings});

  final BiometricDevice device;
  final VoidCallback onOpenMappings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.deviceStatus(device.status);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(device.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${device.deviceCode} · ${device.campus}${device.location.isNotEmpty ? ' · ${device.location}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hrOpsBioMemoryLine(
              device.currentStoredUsers,
              device.maxUserCapacity,
              device.currentStoredFaces,
              device.unmappedCount,
            ),
            style: theme.textTheme.bodySmall,
          ),
          if (device.lastSeenAt != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.hrOpsBioLastSeen(Formatters.dateTime(device.lastSeenAt)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: onOpenMappings,
            icon: const Icon(Icons.link_rounded, size: 16),
            label: Text(l10n.hrOpsBioManageMappingsBtn),
          ),
        ],
      ),
    );
  }
}
