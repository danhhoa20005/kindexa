import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../pickups_routes.dart';
import '../bloc/parent_pickup_bloc.dart';
import '../widgets/parent_pickup_sections.dart';
import '../widgets/pickup_record_card.dart';
import '../widgets/quick_add_authorized_picker_sheet.dart';

/// Tab Đón trẻ (`/parent/pickup`) của phụ huynh.
///
/// SECURITY: TUYỆT ĐỐI không hiển thị/tạo QR hay OTP đón trẻ; không optimistic
/// update khi hủy lịch.
class ParentPickupPage extends StatelessWidget {
  const ParentPickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ParentPickupBloc>(), child: const ParentPickupView());
  }
}

/// Nội dung màn Đón trẻ (tách riêng để kiểm thử bằng MockBloc).
class ParentPickupView extends StatefulWidget {
  const ParentPickupView({super.key});

  @override
  State<ParentPickupView> createState() => _ParentPickupViewState();
}

class _ParentPickupViewState extends State<ParentPickupView> {
  static const _profileRequestNewPath = '/parent/profile-requests/new?section=pickers';
  final Map<String, String> _cancelReasonDrafts = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selected = context.read<ChildSelectorBloc>().state.selectedId;
      if (selected != null) context.read<ParentPickupBloc>().add(ParentPickupStudentChanged(studentId: selected));
    });
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentPickupBloc>();
    bloc.add(const ParentPickupRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openCreatePickup() async {
    final createdDate = await context.push<String>(PickupsPaths.parentNew);
    if (createdDate == null || !mounted) return;
    final now = SchoolTime.now();
    final today = SchoolTime.dateKey(now);
    final tomorrow = SchoolTime.dateKey(DateTime(now.year, now.month, now.day + 1));
    final targetDate = (createdDate == today || createdDate == tomorrow) ? null : createdDate;
    context.read<ParentPickupBloc>().add(ParentPickupDateChanged(targetDate));
  }

  Future<void> _cancelPickup(String pickupId) async {
    final l10n = context.l10n;
    final reason = await showAppReasonDialog(
      context,
      title: l10n.pickupsCancelTitle,
      message: l10n.pickupsCancelMessage,
      label: l10n.pickupsCancelReasonLabel,
      confirmLabel: l10n.pickupsCancelAction,
      initialValue: _cancelReasonDrafts[pickupId],
    );
    if (reason != null && mounted) {
      _cancelReasonDrafts[pickupId] = reason;
      context.read<ParentPickupBloc>().add(ParentPickupCancelRequested(pickupId: pickupId, reason: reason));
    }
  }

  Future<void> _openQuickAddPicker() async {
    final bloc = context.read<ParentPickupBloc>();
    if (bloc.state.isCancelLocked) return;
    final draft = await showQuickAddAuthorizedPickerSheet(context, bloc: bloc);
    if (draft != null && mounted) {
      bloc.add(ParentPickupAuthorizedPickerAdded(draft));
    }
  }

  Future<void> _pickScheduleDate(String? current) async {
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = SchoolTime.parseDateKey(current) ?? today;
    final picked = await pickAppDate(
      context,
      initial: initial,
      first: DateTime(today.year - 1),
      last: today.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) {
      context.read<ParentPickupBloc>().add(ParentPickupDateChanged(SchoolTime.dateKey(picked)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId,
          listener: (_, state) {
            if (state.selectedId != null) {
              context.read<ParentPickupBloc>().add(ParentPickupStudentChanged(studentId: state.selectedId!));
            }
          },
        ),
        BlocListener<ParentPickupBloc, ParentPickupState>(
          listenWhen: (a, b) => a.cancelStatus != b.cancelStatus,
          listener: (ctx, state) {
            if (state.cancelStatus == SubmitStatus.success) {
              _cancelReasonDrafts.clear();
              showLucianPopupToast(ctx, message: state.cancelMessage ?? ctx.l10n.pickupsCancelSuccess);
            } else if (state.cancelStatus == SubmitStatus.failure &&
                state.cancelFailure != null &&
                !ParentPickupState.isUnknownWriteFailure(state.cancelFailure)) {
              showLucianPopupToast(
                ctx,
                message: pickupFailureMessage(ctx.l10n, state.cancelFailure!),
                tone: LucianToastTone.error,
              );
            }
          },
        ),
        BlocListener<ParentPickupBloc, ParentPickupState>(
          listenWhen: (a, b) => a.pickerSaveStatus != b.pickerSaveStatus,
          listener: (ctx, state) {
            if (state.pickerSaveStatus == SubmitStatus.success) {
              showLucianPopupToast(ctx, message: state.pickerSaveMessage ?? ctx.l10n.ptUpPickerSavedSuccess);
            } else if (state.pickerSaveStatus == SubmitStatus.failure &&
                state.pickerSaveFailure != null &&
                !ParentPickupState.isUnknownWriteFailure(state.pickerSaveFailure)) {
              showLucianPopupToast(
                ctx,
                message: pickupFailureMessage(ctx.l10n, state.pickerSaveFailure!),
                tone: LucianToastTone.error,
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: AppKitImage(asset: HoaNangKitAssets.moduleSchool, size: 24)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(child: AppReadableText(l10n.pickupsParentTitle, singleLineOnly: true)),
            ],
          ),
          actions: [
            BlocSelector<ChildSelectorBloc, ChildSelectorState, bool>(
              selector: (s) => s.selected != null,
              builder: (ctx, hasChild) {
                if (!hasChild) return const SizedBox.shrink();
                return IconButton(
                  tooltip: l10n.pickupsPickDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  onPressed: () {
                    final s = ctx.read<ParentPickupBloc>().state;
                    if (!s.isCancelLocked) _pickScheduleDate(s.selectedDate);
                  },
                );
              },
            ),
          ],
        ),
        floatingActionButton: BlocSelector<ChildSelectorBloc, ChildSelectorState, bool>(
          selector: (s) => s.selected != null,
          builder: (ctx, hasChild) {
            // Danh sách đã có nút đăng ký, không che tên người đón bằng một nút trùng.
            final hasList = ctx.select<ParentPickupBloc, bool>((bloc) => bloc.state.status.hasContent);
            if (!hasChild || hasList) return const SizedBox.shrink();
            final label = l10n.pickupsRegisterAction;
            return FloatingActionButton.extended(
              onPressed: _openCreatePickup,
              isExtended: MediaQuery.sizeOf(ctx).width >= 360 && MediaQuery.textScalerOf(ctx).scale(1) < 1.5,
              tooltip: label,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(label),
            );
          },
        ),
        body: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
          builder: (context, childState) {
            final child = childState.selected;
            final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
            final String phaseKey;
            final Widget phaseChild;
            if (childState.status == LoadStatus.loading && child == null) {
              phaseKey = 'loading';
              phaseChild = AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                  child: const AppSkeleton(),
                ),
              );
            } else if (childState.status == LoadStatus.failure && child == null && childState.failure != null) {
              phaseKey = 'error';
              phaseChild = AppResponsiveFrame(
                child: AppErrorState(
                  failure: childState.failure!,
                  onRetry: () => context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed()),
                ),
              );
            } else if (child == null) {
              phaseKey = 'empty';
              phaseChild = AppResponsiveFrame(
                child: AppEmptyState(title: l10n.pickupsNoChildSelected, icon: Icons.directions_walk_outlined),
              );
            } else {
              phaseKey = 'child:${child.id}';
              phaseChild = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppResponsiveFrame(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                      child: const ChildSwitcher(),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: BlocBuilder<ParentPickupBloc, ParentPickupState>(
                      builder: (context, state) => AsyncContent(
                        status: state.status,
                        failure: state.failure,
                        onRetry: () => context.read<ParentPickupBloc>().add(const ParentPickupRefreshed()),
                        onRefresh: _refresh,
                        lastUpdated: state.lastUpdated,
                        builder: (ctx) => AppResponsiveFrame(
                          child: ParentPickupSections(
                            state: state,
                            onRequestChangePickers: () => ctx.push(_profileRequestNewPath),
                            onQuickAddPicker: _openQuickAddPicker,
                            onSchedulePickup: _openCreatePickup,
                            onDateChanged: (date) => ctx.read<ParentPickupBloc>().add(ParentPickupDateChanged(date)),
                            onPickDate: () => _pickScheduleDate(state.selectedDate),
                            onCancelPickup: _cancelPickup,
                            onRetry: () => ctx.read<ParentPickupBloc>().add(const ParentPickupRefreshed()),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return LucianSectionSwitcher(sectionKey: ValueKey<String>(phaseKey), child: phaseChild);
          },
        ),
      ),
    );
  }
}
