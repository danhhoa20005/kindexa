import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/care_entities.dart';

/// Mở bottom sheet nhập/sửa lưu ý riêng cho MỘT trẻ (trả chuỗi mới, rỗng = xóa,
/// `null` = hủy).
Future<String?> showStudentNoteSheet(BuildContext context, {required String studentName, required String initialNote}) {
  return showAppBottomSheet<String>(
    context,
    builder: (ctx) => _StudentNoteSheet(studentName: studentName, initialNote: initialNote),
  );
}

class _StudentNoteSheet extends StatefulWidget {
  const _StudentNoteSheet({required this.studentName, required this.initialNote});

  final String studentName;
  final String initialNote;

  @override
  State<_StudentNoteSheet> createState() => _StudentNoteSheetState();
}

class _StudentNoteSheetState extends State<_StudentNoteSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final tooLong = _controller.text.trim().length > kCareFieldMaxLength;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: semantic.warningContainer, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.sticky_note_2_outlined, size: 18, color: semantic.warning),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.dailyCareNoteFor(widget.studentName),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.lock_outline_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.dailyCareStudentNotesHelp,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.dailyCarePrivateNote,
              controller: _controller,
              minLines: 3,
              maxLines: 5,
              counterOnFocus: true,
              maxLength: kCareFieldMaxLength,
              textCapitalization: TextCapitalization.sentences,
              autofocus: true,
              errorText: tooLong ? l10n.dailyCareErrorTooLong : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (widget.initialNote.trim().isNotEmpty) ...[
                  Expanded(
                    child: AppButton(
                      label: l10n.dailyCareRemoveNote,
                      icon: Icons.delete_outline_rounded,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Navigator.of(context).pop(''),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: AppButton(
                    label: l10n.commonSave,
                    icon: Icons.check_rounded,
                    onPressed: tooLong ? null : () => Navigator.of(context).pop(_controller.text.trim()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
