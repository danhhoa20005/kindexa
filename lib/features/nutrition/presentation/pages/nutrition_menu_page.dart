import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/nutrition_bloc.dart';
import '../widgets/class_day_meal_detail_sheet.dart';
import '../widgets/class_meal_cancellation_sheet.dart';
import '../widgets/dietary_alerts_card.dart';
import '../widgets/meal_serving_card.dart';
import '../widgets/menu_content_view.dart';
import '../widgets/parent_menu_body.dart';

/// Màn hình thực đơn cho phụ huynh (`/parent/menu`, P04).
class ParentMenuPage extends StatelessWidget {
  const ParentMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.read<ChildSelectorBloc>().state.selected;
    return BlocProvider(
      create: (_) {
        final bloc = sl<NutritionBloc>();
        if (selected != null) {
          bloc.add(NutritionRequested(classroomId: selected.classroomId, studentId: selected.id, isTeacher: false));
        }
        return bloc;
      },
      child: const NutritionMenuView(isTeacher: false),
    );
  }
}

/// Màn hình thực đơn, nhận suất ăn và cảnh báo dị ứng lớp cho giáo viên (`/teacher/menu`).
class TeacherMenuPage extends StatelessWidget {
  const TeacherMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cid = context.read<ClassSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<NutritionBloc>();
        if (cid != null && cid.isNotEmpty) {
          bloc.add(NutritionRequested(classroomId: cid, isTeacher: true));
        }
        return bloc;
      },
      child: const NutritionMenuView(isTeacher: true),
    );
  }
}

/// Nội dung màn hình thực đơn (tách riêng để widget test inject MockBloc).
class NutritionMenuView extends StatelessWidget {
  const NutritionMenuView({super.key, required this.isTeacher});

  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final textSize = MediaQuery.textScalerOf(context).scale(16);
    final separateClass = isTeacher && (MediaQuery.sizeOf(context).width < 395 || textSize > 19);
    return MultiBlocListener(
      listeners: [
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (ctx, s) =>
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.failure!)))),
        ),
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => a.submitStatus != b.submitStatus && b.submitStatus == SubmitStatus.success,
          listener: (ctx, _) => ScaffoldMessenger.of(ctx)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.nutritionServingConfirmSuccess))),
        ),
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => a.kitchenActionStatus != b.kitchenActionStatus,
          listener: (ctx, s) {
            if (s.kitchenActionStatus == SubmitStatus.success) {
              ScaffoldMessenger.of(ctx)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(s.kitchenActionMessage ?? l10n.ptUpMealReportMorningSuccess)));
            } else if (s.kitchenActionStatus == SubmitStatus.failure &&
                s.kitchenActionFailure != null &&
                !s.hasUnknownKitchenAction) {
              ScaffoldMessenger.of(ctx)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, s.kitchenActionFailure!))));
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: textSize > 22 ? textSize * 2.8 : kToolbarHeight,
          title: Text(l10n.nutritionTitle, maxLines: 3),
          actions: [
            if (isTeacher && !separateClass)
              const Padding(
                padding: EdgeInsets.only(right: AppSpacing.sm),
                child: ClassSwitcher(),
              ),
          ],
        ),
        body: SafeArea(
          child: isTeacher
              ? ClassScope(
                  onChanged: (cls) =>
                      context.read<NutritionBloc>().add(NutritionRequested(classroomId: cls.id, isTeacher: true)),
                  builder: (context, _) => _buildScopedContent(context, gutter),
                )
              : ChildScope(
                  onChanged: (child) => context.read<NutritionBloc>().add(
                    NutritionRequested(classroomId: child.classroomId, studentId: child.id, isTeacher: false),
                  ),
                  builder: (context, _) => _buildScopedContent(context, gutter),
                ),
        ),
      ),
    );
  }

  Widget _buildScopedContent(BuildContext context, double gutter) {
    final l10n = context.l10n;
    final separateClass =
        isTeacher && (MediaQuery.sizeOf(context).width < 395 || MediaQuery.textScalerOf(context).scale(16) > 19);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (separateClass)
          AppResponsiveFrame(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, 0),
              child: const Align(
                alignment: Alignment.centerLeft,
                child: IntrinsicWidth(child: ClassSwitcher(maxWidth: null)),
              ),
            ),
          ),
        if (!isTeacher)
          AppResponsiveFrame(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
              child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                buildWhen: (a, b) =>
                    a.selectedId != b.selectedId ||
                    a.selected?.classroomId != b.selected?.classroomId ||
                    a.children != b.children,
                builder: (ctx, s) => s.selected == null
                    ? const SizedBox.shrink()
                    : HnContextSelectorCard(
                        leading: AppAvatar(name: s.selected!.fullName, size: 38),
                        title: s.selected!.fullName,
                        subtitle: s.selected!.className.isNotEmpty ? s.selected!.className : null,
                        semanticLabel: s.hasMultiple ? l10n.studentsSwitchChild : s.selected!.fullName,
                        onTap: s.hasMultiple ? () => showChildPicker(ctx) : null,
                      ),
              ),
            ),
          ),
        Expanded(
          child: BlocBuilder<NutritionBloc, NutritionState>(
            builder: (context, state) {
              final hasExtras =
                  state.dietaryAlerts != null ||
                  state.dietaryAlertsFailure != null ||
                  state.servingStatus != LoadStatus.initial ||
                  state.mealServing != null;
              if (isTeacher && (state.status == LoadStatus.empty || state.status == LoadStatus.failure) && hasExtras) {
                return AppResponsiveFrame(child: _buildTeacherFallback(context, state));
              }
              return AsyncContent(
                status: state.status,
                failure: state.failure,
                lastUpdated: state.lastUpdated,
                emptyTitle: isTeacher ? l10n.nutritionEmptyTitle : l10n.rdNutrMenuUnpublishedTitle,
                emptyMessage: isTeacher ? l10n.nutritionEmptyMessage : l10n.rdNutrMenuUnpublishedSub,
                emptyIcon: Icons.restaurant_menu_outlined,
                onRetry: () => _retry(context, state),
                onRefresh: () => _refresh(context, state),
                builder: (_) => AppResponsiveFrame(
                  child: isTeacher
                      ? NutritionMenuContent(
                          state: state,
                          isTeacher: true,
                          onRetryAlerts: () => _retry(context, state),
                          onRetryServing: () => _retryServing(context, state),
                        )
                      : ParentMenuBody(state: state),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTeacherFallback(BuildContext context, NutritionState state) {
    final todayKey = SchoolTime.todayKey();
    return RefreshIndicator(
      onRefresh: () => _refresh(context, state),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [
          // SECURITY: Luôn ưu tiên hiển thị cảnh báo dị ứng TRƯỚC thẻ nhận suất ăn và lỗi thực đơn.
          if (state.dietaryAlerts != null || state.dietaryAlertsFailure != null) ...[
            DietaryAlertsCard(
              alerts: state.dietaryAlerts,
              failure: state.dietaryAlertsFailure,
              onRetry: () => _retry(context, state),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (state.hasUnknownKitchenAction) ...[
            AppUnknownWriteState(
              title: context.l10n.acctUnknownWriteTitle,
              message: context.l10n.acctUnknownWriteFallback,
              reconcileLabel: context.l10n.attendanceReloadStatus,
              onReconcile: () => context.read<NutritionBloc>()
                ..add(NutritionMealServingRefreshed(dateKey: state.selectedServingDateKey))
                ..add(const NutritionMealCancellationsLoaded()),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (state.servingStatus != LoadStatus.initial || state.mealServing != null) ...[
            MealServingCard(
              servingStatus: state.servingStatus,
              record: state.mealServing,
              plannedServings: state.plannedServings,
              mealCancellations: state.mealCancellations,
              kitchenActionBusy: state.kitchenActionStatus == SubmitStatus.submitting || state.hasUnknownKitchenAction,
              failure: state.servingFailure,
              todayKey: todayKey,
              selectedDateKey: state.selectedServingDateKey ?? todayKey,
              className: state.dietaryAlerts?.classroomName ?? '',
              onDateChanged: (dateKey) => context.read<NutritionBloc>().add(NutritionServingDateSelected(dateKey)),
              onOpenDayDetail: () => showClassDayMealDetailSheet(context),
              onReportMorning: () => context.read<NutritionBloc>().add(const NutritionMorningReportConfirmed()),
              onOpenMealCancellation: state.classroomId == null
                  ? null
                  : () async {
                      final bloc = context.read<NutritionBloc>();
                      final params = await showClassMealCancellationSheet(
                        context,
                        classroomId: state.classroomId!,
                        bloc: bloc,
                      );
                      if (params != null && context.mounted) {
                        bloc.add(NutritionMealCancellationCreated(params));
                      }
                    },
              onRevokeMealCancellation: (id) => context.read<NutritionBloc>().add(NutritionMealCancellationRevoked(id)),
              onRetry: () => _retryServing(context, state),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (state.status == LoadStatus.failure && state.failure != null)
            AppCard(
              child: AppErrorState(failure: state.failure!, onRetry: () => _retry(context, state), compact: true),
            )
          else
            AppEmptyState(
              title: context.l10n.nutritionEmptyTitle,
              message: context.l10n.nutritionEmptyMessage,
              icon: Icons.restaurant_menu_outlined,
            ),
        ],
      ),
    );
  }

  void _retry(BuildContext c, NutritionState state) => c.read<NutritionBloc>().add(
    NutritionRequested(classroomId: state.classroomId, studentId: state.studentId, isTeacher: isTeacher),
  );

  void _retryServing(BuildContext c, NutritionState state) =>
      c.read<NutritionBloc>().add(NutritionMealServingRefreshed(dateKey: state.selectedServingDateKey));

  Future<void> _refresh(BuildContext c, NutritionState state) async {
    final bloc = c.read<NutritionBloc>()
      ..add(NutritionRefreshed(classroomId: state.classroomId, studentId: state.studentId, isTeacher: isTeacher));
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }
}
