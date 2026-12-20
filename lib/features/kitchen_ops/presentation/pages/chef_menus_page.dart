import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/chef_menus_bloc.dart';
import '../widgets/chef_dishes_tab.dart';
import '../widgets/chef_weekly_menus_tab.dart';

enum _MenusSegment { weeklyMenus, dishes }

/// Tab 2 (`/chef/menus`) — **Thực đơn tuần & Danh mục món ăn**.
class ChefMenusPage extends StatelessWidget {
  const ChefMenusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isKitchenHelper = _readIsKitchenHelper(context);
    return BlocProvider(
      create: (_) =>
          (isKitchenHelper ? sl<ChefMenusBloc>(param1: true) : sl<ChefMenusBloc>())..add(const ChefMenusStarted()),
      child: ChefMenusView(isKitchenHelper: isKitchenHelper),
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

class ChefMenusView extends StatefulWidget {
  const ChefMenusView({super.key, this.isKitchenHelper = false});

  final bool isKitchenHelper;

  @override
  State<ChefMenusView> createState() => _ChefMenusViewState();
}

class _ChefMenusViewState extends State<ChefMenusView> {
  _MenusSegment _segment = _MenusSegment.weeklyMenus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<ChefMenusBloc, ChefMenusState>(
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
            HnManagementTopBar(title: l10n.kitchMenusDishesTitle, showBrandLogo: false),
            if (!widget.isKitchenHelper)
              AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: HnSegmentedTabs<_MenusSegment>(
                    selected: _segment,
                    onChanged: (next) => setState(() => _segment = next),
                    options: [
                      HnSegmentOption(
                        value: _MenusSegment.weeklyMenus,
                        label: l10n.kitchTabWeeklyMenus,
                        icon: Icons.calendar_view_week_rounded,
                      ),
                      HnSegmentOption(
                        value: _MenusSegment.dishes,
                        label: l10n.kitchTabDishesCatalog,
                        icon: Icons.restaurant_menu_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: BlocBuilder<ChefMenusBloc, ChefMenusState>(
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  showLastUpdated: true,
                  onRetry: () => context.read<ChefMenusBloc>().add(const ChefMenusStarted()),
                  onRefresh: () async {
                    final bloc = context.read<ChefMenusBloc>()..add(const ChefMenusRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (_) => AppResponsiveFrame(
                    child: LucianSectionSwitcher(
                      sectionKey: ValueKey<_MenusSegment>(
                        widget.isKitchenHelper ? _MenusSegment.weeklyMenus : _segment,
                      ),
                      child: (widget.isKitchenHelper || _segment == _MenusSegment.weeklyMenus)
                          ? ChefWeeklyMenusTab(state: state, isKitchenHelper: widget.isKitchenHelper)
                          : ChefDishesTab(state: state, isKitchenHelper: widget.isKitchenHelper),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
