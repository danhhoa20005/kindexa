import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import '../widgets/chef_inventory_tab.dart';
import '../widgets/chef_ops_resources_tab.dart';
import '../widgets/chef_safety_tab.dart';

enum _InventorySafetySegment { safety, inventory, resources }

/// Tab 3 (`/chef/inventory`) — **Kho FEFO, ATTP 3 bước, Lưu mẫu 24h & Đề xuất/Thiết bị**.
class ChefInventorySafetyPage extends StatelessWidget {
  const ChefInventorySafetyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isKitchenHelper = _readIsKitchenHelper(context);
    return BlocProvider(
      create: (_) =>
          (isKitchenHelper ? sl<ChefSafetyInventoryBloc>(param1: true) : sl<ChefSafetyInventoryBloc>())
            ..add(const ChefSafetyInventoryLoaded()),
      child: ChefInventorySafetyView(isKitchenHelper: isKitchenHelper),
    );
  }

  static bool _readIsKitchenHelper(BuildContext context) {
    try {
      return context.select<AuthBloc, bool>((b) {
        final user = b.state.session?.user;
        return user?.role == UserRole.chef && user?.position == 'kitchen_helper';
      });
    } on ProviderNotFoundException {
      return false;
    }
  }
}

class ChefInventorySafetyView extends StatefulWidget {
  const ChefInventorySafetyView({super.key, this.isKitchenHelper = false, this.now});

  final bool isKitchenHelper;
  final DateTime? now;

  @override
  State<ChefInventorySafetyView> createState() => _ChefInventorySafetyViewState();
}

class _ChefInventorySafetyViewState extends State<ChefInventorySafetyView> {
  _InventorySafetySegment _segment = _InventorySafetySegment.safety;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            HnManagementTopBar(title: l10n.kitchInventorySafetyTitle, showBrandLogo: false),
            if (!widget.isKitchenHelper)
              AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: HnSegmentedTabs<_InventorySafetySegment>(
                    selected: _segment,
                    onChanged: (next) => setState(() => _segment = next),
                    options: [
                      HnSegmentOption(
                        value: _InventorySafetySegment.safety,
                        label: l10n.kitchTabSafetySamples,
                        icon: Icons.verified_user_outlined,
                      ),
                      HnSegmentOption(
                        value: _InventorySafetySegment.inventory,
                        label: l10n.kitchTabFefoStock,
                        icon: Icons.inventory_2_outlined,
                      ),
                      HnSegmentOption(
                        value: _InventorySafetySegment.resources,
                        label: l10n.kitchTabRequestsEquip,
                        icon: Icons.build_circle_outlined,
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: BlocBuilder<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
                builder: (context, state) => Column(
                  children: [
                    if (state.hasUnknownWrite)
                      AppResponsiveFrame(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                          child: LucianInlineAlert(
                            tone: LucianAlertTone.warning,
                            icon: Icons.help_outline_rounded,
                            title: l10n.errorTimeoutMutation,
                            message: state.submitFailure != null
                                ? failureMessage(l10n, state.submitFailure!)
                                : l10n.errorTimeoutMutation,
                            dismissible: false,
                            action: AppButton(
                              label: l10n.kitchRetry,
                              icon: Icons.refresh_rounded,
                              variant: AppButtonVariant.outlined,
                              expand: false,
                              onPressed: () =>
                                  context.read<ChefSafetyInventoryBloc>().add(const ChefSafetyInventoryRefreshed()),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: AsyncContent(
                        status: state.status,
                        failure: state.failure,
                        lastUpdated: state.lastUpdated,
                        showLastUpdated: true,
                        onRetry: () => context.read<ChefSafetyInventoryBloc>().add(
                          ChefSafetyInventoryLoaded(dateKey: state.dateKey),
                        ),
                        onRefresh: () async {
                          final bloc = context.read<ChefSafetyInventoryBloc>()
                            ..add(const ChefSafetyInventoryRefreshed());
                          await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                        },
                        builder: (_) {
                          final activeSegment = widget.isKitchenHelper ? _InventorySafetySegment.safety : _segment;
                          return AppResponsiveFrame(
                            child: LucianSectionSwitcher(
                              sectionKey: ValueKey<_InventorySafetySegment>(activeSegment),
                              child: switch (activeSegment) {
                                _InventorySafetySegment.safety => ChefSafetyTab(
                                  state: state,
                                  isKitchenHelper: widget.isKitchenHelper,
                                  now: widget.now,
                                ),
                                _InventorySafetySegment.inventory => ChefInventoryTab(
                                  state: state,
                                  isKitchenHelper: widget.isKitchenHelper,
                                ),
                                _InventorySafetySegment.resources => ChefOpsResourcesTab(
                                  state: state,
                                  isKitchenHelper: widget.isKitchenHelper,
                                ),
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
