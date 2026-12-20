// Lucian UX/UI Prompt #336 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#336

import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/gen/pure_l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';

/// Bottom sheet nổi bo góc trên 26dp theo Lucian #336:
/// tay cầm kéo/chạm có thể thu phóng nhanh giữa chế độ gọn và mở rộng (detent),
/// đổ bóng hướng lên mềm mại, thích ứng bàn phím & font scaling 200%, tôn trọng Reduced Motion.
Future<T?> showLucianBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool scrollControlled = true,
  bool expandable = true,
  bool useRootNavigator = true,
  bool showCloseButton = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scrollControlled,
    useRootNavigator: useRootNavigator,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: Theme.of(context).colorScheme.scrim,
    builder: (ctx) =>
        _LucianDetentSheetShell(expandable: expandable, showCloseButton: showCloseButton, child: builder(ctx)),
  );
}

class _LucianDetentSheetShell extends StatefulWidget {
  const _LucianDetentSheetShell({required this.expandable, required this.showCloseButton, required this.child});

  final bool expandable;
  final bool showCloseButton;
  final Widget child;

  @override
  State<_LucianDetentSheetShell> createState() => _LucianDetentSheetShellState();
}

class _LucianDetentSheetShellState extends State<_LucianDetentSheetShell> {
  bool _expanded = false;

  void _toggleDetent() {
    if (!widget.expandable) return;
    AppHaptics.selection();
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tactile = context.tactile;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final maxH = MediaQuery.sizeOf(context).height * (_expanded ? 0.94 : 0.84);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: AnimatedContainer(
          duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.emphasis,
          curve: const Cubic(0.3, 1.15, 0.45, 1.0),
          constraints: BoxConstraints(maxHeight: maxH),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border(top: BorderSide(color: tactile.outlineSubtle, width: 1.1)),
            boxShadow: [
              BoxShadow(color: tactile.cardShadow, blurRadius: 28, offset: const Offset(0, -8), spreadRadius: -2),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              top: false,
              bottom: viewInsets == 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Tay cầm Lucian #336: chỉ gắn Semantics(button: true) khi expandable == true.
                      if (!widget.expandable)
                        ExcludeSemantics(
                          child: SizedBox(
                            height: widget.showCloseButton ? AppSizes.minTouch : AppSpacing.lg,
                            child: Center(
                              child: Container(
                                width: 38,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: tactile.outlineInteractive.withValues(alpha: 0.55),
                                  borderRadius: AppRadius.chip,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Builder(
                          builder: (ctx) {
                            final l10n = Localizations.of<AppLocalizations>(ctx, AppLocalizations);
                            final handleLabel = _expanded
                                ? (l10n?.commonSheetCollapse ?? PureL10n.pCoreSheetCollapse())
                                : (l10n?.commonSheetExpand ?? PureL10n.pCoreSheetExpand());
                            return Semantics(
                              button: true,
                              toggled: _expanded,
                              label: handleLabel,
                              child: Tooltip(
                                message: handleLabel,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _toggleDetent,
                                  child: SizedBox(
                                    height: AppSizes.minTouch,
                                    child: Center(
                                      child: AnimatedContainer(
                                        duration: reducedMotion ? AppDurations.reducedMotion : AppDurations.fast,
                                        width: _expanded ? 46 : 38,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: tactile.outlineInteractive.withValues(alpha: 0.55),
                                          borderRadius: AppRadius.chip,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      if (widget.showCloseButton)
                        Positioned(
                          right: AppSpacing.xs,
                          child: Builder(
                            builder: (ctx) {
                              final l10n = Localizations.of<AppLocalizations>(ctx, AppLocalizations);
                              final closeLabel = l10n?.commonClose ?? 'Close';
                              return IconButton(
                                tooltip: closeLabel,
                                constraints: const BoxConstraints(
                                  minWidth: AppSizes.minTouch,
                                  minHeight: AppSizes.minTouch,
                                ),
                                onPressed: () => Navigator.of(ctx).maybePop(),
                                icon: Icon(Icons.close_rounded, color: theme.colorScheme.onSurfaceVariant),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                  Flexible(child: widget.child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
