import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/app_haptics.dart';
import 'app_card.dart';

/// Nút avatar tròn `38×38` (vùng chạm chuẩn `48×48dp` WCAG) trên thanh đầu trang `HnManagementTopBar`:
/// hiển thị chữ cái đầu tên người dùng với bảng màu Duolingo/Kindexa đồng nhất trên tất cả 7 vai trò.
class HnTopBarAccountButton extends StatelessWidget {
  const HnTopBarAccountButton({
    super.key,
    required this.displayName,
    required this.tooltip,
    required this.onTap,
    this.photoUrl,
  });

  final String displayName;
  final String tooltip;
  final VoidCallback onTap;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final tactile = context.tactile;
    return Semantics(
      button: true,
      label: tooltip,
      child: HnSpringScale(
        pressedScale: 0.92,
        child: Tooltip(
          message: tooltip,
          child: InkResponse(
            onTap: () {
              AppHaptics.selection();
              onTap();
            },
            radius: 24,
            child: SizedBox(
              width: AppSizes.minTouch,
              height: AppSizes.minTouch,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tactile.outlineSubtle, width: 1.5),
                  ),
                  child: ClipOval(
                    child: AppAvatar(name: displayName, photoUrl: photoUrl, size: 36),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
