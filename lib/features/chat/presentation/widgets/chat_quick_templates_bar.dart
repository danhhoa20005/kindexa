import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/lucian_sliding_pill_shelf.dart';
import '../../../../l10n/gen/app_localizations.dart';

enum _ChatTemplateTopic { care, health, pickup, general }

/// Kệ mẫu câu nhắn nhanh một chạm thiết kế riêng cho Mobile bằng **Lucian #039 (Sliding pill tabs)**:
/// viên nang chủ đề trượt lò xo + các thẻ mẫu trượt nối tiếp theo hướng vuốt/chạm (tách riêng bộ câu
/// cho Giáo viên và Phụ huynh).
class ChatQuickTemplatesBar extends StatefulWidget {
  const ChatQuickTemplatesBar({super.key, required this.isTeacher, required this.onSelectTemplate, this.onClose});

  final bool isTeacher;
  final ValueChanged<String> onSelectTemplate;
  final VoidCallback? onClose;

  @override
  State<ChatQuickTemplatesBar> createState() => _ChatQuickTemplatesBarState();
}

class _ChatQuickTemplatesBarState extends State<ChatQuickTemplatesBar> {
  _ChatTemplateTopic _topic = _ChatTemplateTopic.care;

  List<String> _itemsFor(AppLocalizations l10n, _ChatTemplateTopic topic) {
    if (widget.isTeacher) {
      return switch (topic) {
        _ChatTemplateTopic.care => [l10n.chatQuickTeacherCare1, l10n.chatQuickTeacherCare2],
        _ChatTemplateTopic.health => [l10n.chatQuickTeacherHealth1, l10n.chatQuickTeacherHealth2],
        _ChatTemplateTopic.pickup => [l10n.chatQuickTeacherPickup1, l10n.chatQuickTeacherPickup2],
        _ChatTemplateTopic.general => [l10n.chatQuickTeacherGeneral1, l10n.chatQuickTeacherGeneral2],
      };
    }
    return switch (topic) {
      _ChatTemplateTopic.care => [l10n.chatQuickParentCare1, l10n.chatQuickParentCare2],
      _ChatTemplateTopic.health => [l10n.chatQuickParentHealth1, l10n.chatQuickParentHealth2],
      _ChatTemplateTopic.pickup => [l10n.chatQuickParentPickup1, l10n.chatQuickParentPickup2],
      _ChatTemplateTopic.general => [l10n.chatQuickParentGeneral1, l10n.chatQuickParentGeneral2],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final act = context.activityColors;
    final samples = _itemsFor(l10n, _topic);

    final topics = <LucianPillShelfTopic>[
      LucianPillShelfTopic(
        topicKey: const ValueKey<String>('chat.composer.quickTopic.care'),
        label: l10n.chatQuickCatCare,
        icon: Icons.restaurant_outlined,
        accentColor: act.meal.foreground,
        accentContainerColor: act.meal.container,
      ),
      LucianPillShelfTopic(
        topicKey: const ValueKey<String>('chat.composer.quickTopic.health'),
        label: l10n.chatQuickCatHealth,
        icon: Icons.healing_outlined,
        accentColor: act.care.foreground,
        accentContainerColor: act.care.container,
      ),
      LucianPillShelfTopic(
        topicKey: const ValueKey<String>('chat.composer.quickTopic.pickup'),
        label: l10n.chatQuickCatPickup,
        icon: Icons.directions_walk_rounded,
        accentColor: act.sleep.foreground,
        accentContainerColor: act.sleep.container,
      ),
      LucianPillShelfTopic(
        topicKey: const ValueKey<String>('chat.composer.quickTopic.general'),
        label: l10n.chatQuickCatGeneral,
        icon: Icons.handshake_outlined,
        accentColor: act.learning.foreground,
        accentContainerColor: act.learning.container,
      ),
    ];

    return LucianSlidingPillShelf(
      key: const ValueKey<String>('chat.composer.quickTemplatesPanel'),
      headerTitle: l10n.chatQuickTemplatesTooltip,
      onClose: widget.onClose,
      closeTooltip: l10n.commonClose,
      topics: topics,
      selectedTopicIndex: _topic.index,
      onTopicSelected: (idx) => setState(() => _topic = _ChatTemplateTopic.values[idx]),
      rows: [
        for (var i = 0; i < samples.length; i++)
          LucianPillShelfRow(rowKey: ValueKey<String>('chat.composer.quickItem.$i'), title: samples[i]),
      ],
      onRowSelected: (idx) => widget.onSelectTemplate(samples[idx]),
    );
  }
}
