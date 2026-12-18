import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Bottom sheet nhập/sửa ghi chú cho một học sinh trong buổi điểm danh.
Future<String?> showAttendanceNoteSheet(
  BuildContext context, {
  required String studentName,
  required String initialNote,
}) {
  return showAppBottomSheet<String>(
    context,
    builder: (ctx) => _NoteSheet(studentName: studentName, initialNote: initialNote),
  );
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.studentName, required this.initialNote});

  final String studentName;
  final String initialNote;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.attendanceNoteSheetTitle(widget.studentName), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: l10n.commonNote, controller: _controller, maxLines: 3, maxLength: 500, autofocus: true),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (widget.initialNote.trim().isNotEmpty) ...[
                  Expanded(
                    child: AppButton(
                      label: l10n.attendanceClearNote,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Navigator.of(context).pop(''),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: AppButton(
                    label: l10n.commonSave,
                    onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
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
