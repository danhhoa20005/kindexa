import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_detail_bloc.dart';
import '../widgets/tuition_detail_sections.dart';

/// `/parent/tuition/:invoiceId` — chi tiết khoản phí, lịch sử thanh toán (chạm xem biên lai) và điều chỉnh.
class TuitionDetailPage extends StatelessWidget {
  const TuitionDetailPage({super.key, required this.invoiceId, this.initialInvoice});

  final String invoiceId;
  final TuitionInvoice? initialInvoice;

  static ChildSelectorState? _readChildSelectorState(BuildContext context) {
    try {
      return context.read<ChildSelectorBloc>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final childState = _readChildSelectorState(context);
    final candidateInitial = initialInvoice;
    final verifiedChildIds =
        (childState != null && (childState.status == LoadStatus.success || childState.status == LoadStatus.refreshing))
        ? childState.children.map((c) => c.id).where((id) => id.trim().isNotEmpty).toList(growable: false)
        : const <String>[];
    final hasValidChildLink =
        childState == null ||
        (verifiedChildIds.isNotEmpty &&
            candidateInitial != null &&
            verifiedChildIds.contains(candidateInitial.studentId));
    final verifiedInitial =
        (candidateInitial != null &&
            candidateInitial.id == invoiceId &&
            candidateInitial.studentId.trim().isNotEmpty &&
            hasValidChildLink)
        ? candidateInitial
        : null;
    final studentId = verifiedInitial?.studentId ?? childState?.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<TuitionDetailBloc>();
        if (verifiedInitial != null || (studentId != null && studentId.isNotEmpty) || verifiedChildIds.isNotEmpty) {
          bloc.add(
            TuitionDetailStarted(
              invoiceId: invoiceId,
              initialInvoice: verifiedInitial,
              studentId: studentId,
              candidateStudentIds: verifiedChildIds,
              revalidateInitial: childState != null,
            ),
          );
        }
        return bloc;
      },
      child: _TuitionDetailView(
        invoiceId: invoiceId,
        hasChildSelector: childState != null,
        hasVerifiedInitial: verifiedInitial != null,
      ),
    );
  }
}

class _TuitionDetailView extends StatelessWidget {
  const _TuitionDetailView({required this.invoiceId, required this.hasChildSelector, required this.hasVerifiedInitial});

  final String invoiceId;
  final bool hasChildSelector;
  final bool hasVerifiedInitial;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TuitionDetailBloc>()..add(const TuitionDetailRefreshed());
    await awaitBlocIdle(bloc, (s) => s.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = BlocConsumer<TuitionDetailBloc, TuitionDetailState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
      listener: (context, state) =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
      builder: (context, state) => AsyncContent(
        status: state.status,
        failure: state.failure,
        lastUpdated: state.lastUpdated,
        onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        onRefresh: () => _refresh(context),
        builder: (_) => AppResponsiveFrame(child: _InvoiceDetailBody(state: state)),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tuitionDetailTitle)),
      body: !hasChildSelector && hasVerifiedInitial
          ? content
          : ChildScope(
              onChanged: (child) {
                final bloc = context.read<TuitionDetailBloc>();
                if (bloc.state.studentId == child.id && bloc.state.invoice != null) return;
                final childSelector = TuitionDetailPage._readChildSelectorState(context);
                final allowedIds =
                    childSelector?.children.map((c) => c.id).toList(growable: false) ?? <String>[child.id];
                bloc.add(
                  TuitionDetailStarted(invoiceId: invoiceId, studentId: child.id, candidateStudentIds: allowedIds),
                );
              },
              builder: (_, _) => content,
            ),
    );
  }
}

class _InvoiceDetailBody extends StatelessWidget {
  const _InvoiceDetailBody({required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final invoice = state.invoice!;
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      children: [
        HnStaggerReveal(index: 0, child: TuitionBreakdownCard(invoice: invoice)),
        if (state.lastUpdated != null) ...[
          const SizedBox(height: AppSpacing.xs),
          LastUpdatedLabel(time: state.lastUpdated),
        ],
        AppSectionHeader(title: l10n.tuitionPaymentsTitle),
        HnStaggerReveal(index: 1, child: TuitionPaymentsSection(state: state)),
        AppSectionHeader(title: l10n.tuitionAdjustmentsTitle),
        HnStaggerReveal(index: 2, child: TuitionAdjustmentsSection(state: state)),
      ],
    );
  }
}
