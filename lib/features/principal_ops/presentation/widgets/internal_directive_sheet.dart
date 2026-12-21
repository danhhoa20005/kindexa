import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../bloc/principal_dashboard_bloc.dart';
import '../bloc/principal_directives_history_bloc.dart';
import 'internal_directive_compose_form.dart';
import 'internal_directive_history_view.dart';

/// Lưu nháp chỉ đạo/thông báo nội bộ trong RAM theo phiên (`S-25`) để không mất nội dung
/// khi rớt mạng hoặc đóng mở lại bảng soạn thảo; tự xóa sạch khi gửi thành công hoặc đăng xuất.
final class PrincipalDirectiveDraftMemory {
  PrincipalDirectiveDraftMemory._();

  static String title = '';
  static String message = '';
  static String location = '';
  static String category = 'directive';
  static String priority = 'high';
  static Set<String>? selectedRoles;
  static DateTime? meetingDate;
  static TimeOfDay? meetingTime;
  static String? requestId;

  static void clear() {
    title = '';
    message = '';
    location = '';
    category = 'directive';
    priority = 'high';
    selectedRoles = null;
    meetingDate = null;
    meetingTime = null;
    requestId = null;
  }
}

/// Mở bottom sheet gửi Thông báo nội bộ / Chỉ đạo & xem lịch sử đã gửi kèm biên nhận đọc (`PR15`).
Future<void> showInternalDirectiveSheet(
  BuildContext context, {
  required PrincipalDashboardBloc bloc,
  PrincipalDirectivesHistoryBloc? historyBloc,
  String? pinnedRequestId,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _InternalDirectiveSheet(bloc: bloc, historyBloc: historyBloc, pinnedRequestId: pinnedRequestId),
  );
}

enum _DirectiveTab { compose, history }

class _InternalDirectiveSheet extends StatefulWidget {
  const _InternalDirectiveSheet({required this.bloc, this.historyBloc, this.pinnedRequestId});

  final PrincipalDashboardBloc bloc;
  final PrincipalDirectivesHistoryBloc? historyBloc;
  final String? pinnedRequestId;

  @override
  State<_InternalDirectiveSheet> createState() => _InternalDirectiveSheetState();
}

class _InternalDirectiveSheetState extends State<_InternalDirectiveSheet> {
  late final TextEditingController _titleCtrl = TextEditingController(text: PrincipalDirectiveDraftMemory.title);
  late final TextEditingController _messageCtrl = TextEditingController(text: PrincipalDirectiveDraftMemory.message);
  late final TextEditingController _locationCtrl = TextEditingController(text: PrincipalDirectiveDraftMemory.location);
  late final String _requestId =
      widget.pinnedRequestId ?? (PrincipalDirectiveDraftMemory.requestId ??= generateIdempotencyKey());

  _DirectiveTab _tab = _DirectiveTab.compose;
  PrincipalDirectivesHistoryBloc? _ownedHistoryBloc;
  late String _category = PrincipalDirectiveDraftMemory.category;
  late String _priority = PrincipalDirectiveDraftMemory.priority;
  late final Set<String> _selectedRoles = Set<String>.from(
    PrincipalDirectiveDraftMemory.selectedRoles ?? const {'teacher', 'chef', 'accountant', 'hr', 'guard'},
  );
  late DateTime? _meetingDate = PrincipalDirectiveDraftMemory.meetingDate;
  late TimeOfDay? _meetingTime = PrincipalDirectiveDraftMemory.meetingTime;
  String? _errorText;
  bool _awaitingSubmit = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(_syncDraft);
    _messageCtrl.addListener(_syncDraft);
    _locationCtrl.addListener(_syncDraft);
  }

  void _syncDraft() {
    PrincipalDirectiveDraftMemory.title = _titleCtrl.text;
    PrincipalDirectiveDraftMemory.message = _messageCtrl.text;
    PrincipalDirectiveDraftMemory.location = _locationCtrl.text;
    PrincipalDirectiveDraftMemory.category = _category;
    PrincipalDirectiveDraftMemory.priority = _priority;
    PrincipalDirectiveDraftMemory.selectedRoles = Set<String>.from(_selectedRoles);
    PrincipalDirectiveDraftMemory.meetingDate = _meetingDate;
    PrincipalDirectiveDraftMemory.meetingTime = _meetingTime;
    PrincipalDirectiveDraftMemory.requestId = _requestId;
  }

  static List<(String, String)> _categories(AppLocalizations l10n) => [
    ('directive', l10n.prinDirCatDirective),
    ('general', l10n.prinDirCatGeneral),
    ('meeting', l10n.prinDirCatMeeting),
  ];

  static List<(String, String)> _priorities(AppLocalizations l10n) => [
    ('normal', l10n.prinPriorityNormal),
    ('high', l10n.prinPriorityImportant),
    ('urgent', l10n.prinPriorityUrgent),
  ];

  static List<(String, String)> _roles(AppLocalizations l10n) => [
    ('teacher', l10n.prinFilterTeachers),
    ('chef', l10n.prinRoleKitchen),
    ('accountant', l10n.prinRoleAccountant),
    ('hr', l10n.prinTabHr),
    ('guard', l10n.prinRoleGuard),
  ];

  PrincipalDirectivesHistoryBloc _ensureHistoryBloc() {
    if (widget.historyBloc != null) return widget.historyBloc!;
    return _ownedHistoryBloc ??= sl<PrincipalDirectivesHistoryBloc>();
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_syncDraft);
    _messageCtrl.removeListener(_syncDraft);
    _locationCtrl.removeListener(_syncDraft);
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _locationCtrl.dispose();
    _ownedHistoryBloc?.close();
    super.dispose();
  }

  DateTime? get _resolvedMeetingAt {
    final d = _meetingDate;
    final t = _meetingTime;
    if (d == null || t == null) return null;
    return SchoolTime.fromSchoolWallClock(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _pickMeetingDate() async {
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await pickAppDate(
      context,
      initial: _meetingDate ?? today,
      first: today,
      last: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked != null && mounted) {
      setState(() {
        _meetingDate = picked;
        _errorText = null;
      });
      _syncDraft();
    }
  }

  Future<void> _pickMeetingTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _meetingTime ?? TimeOfDay.fromDateTime(SchoolTime.now()),
    );
    if (picked != null && mounted) {
      setState(() {
        _meetingTime = picked;
        _errorText = null;
      });
      _syncDraft();
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final title = _titleCtrl.text.trim();
    final message = _messageCtrl.text.trim();
    if (title.isEmpty || message.isEmpty) {
      setState(() => _errorText = l10n.prinDirErrMissingTitleMsg);
      return;
    }
    if (_selectedRoles.isEmpty) {
      setState(() => _errorText = l10n.prinDirErrNoRoles);
      return;
    }
    DateTime? eventAt;
    if (_category == 'meeting') {
      eventAt = _resolvedMeetingAt;
      if (eventAt == null) {
        setState(() => _errorText = l10n.prinDirErrMissingMeetingTime);
        return;
      }
      if (!eventAt.isAfter(DateTime.now().toUtc())) {
        setState(() => _errorText = l10n.prinDirErrMeetingPast);
        return;
      }
    }

    final categories = _categories(l10n);
    final priorities = _priorities(l10n);
    final roles = _roles(l10n);
    final roleLabels = [
      for (final (role, label) in roles)
        if (_selectedRoles.contains(role)) label,
    ];
    final catLabel = categories.firstWhere((e) => e.$1 == _category).$2;
    final prioLabel = priorities.firstWhere((e) => e.$1 == _priority).$2;
    final meetingLine = eventAt != null ? l10n.prinDirConfirmMeetingLine(Formatters.dateTime(eventAt)) : '';

    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.prinDirConfirmTitle,
      message: l10n.prinDirConfirmMessage(catLabel, prioLabel, roleLabels.length, roleLabels.join(', '), meetingLine),
      confirmLabel: l10n.prinConfirmSendBtn,
      destructive: _priority == 'urgent',
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _awaitingSubmit = true;
      _errorText = null;
    });
    _syncDraft();
    widget.bloc.add(
      InternalDirectiveSent(
        category: _category,
        priority: _priority,
        title: title,
        message: message,
        roles: _selectedRoles.toList(growable: false),
        location: _locationCtrl.text.trim(),
        eventAt: eventAt,
        requestId: _requestId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocConsumer<PrincipalDashboardBloc, PrincipalDashboardState>(
      bloc: widget.bloc,
      listenWhen: (a, b) => _awaitingSubmit && (a.actionTick != b.actionTick || a.submitStatus != b.submitStatus),
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSubmit = false;
          PrincipalDirectiveDraftMemory.clear();
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _awaitingSubmit = false;
            _errorText = state.submitFailure != null ? failureMessage(l10n, state.submitFailure!) : l10n.errorNetwork;
          });
        }
      },
      builder: (context, dashState) {
        final submitting = _awaitingSubmit && dashState.submitStatus == SubmitStatus.submitting;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.prinDirSheetTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: submitting ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                HnSegmentedTabs<_DirectiveTab>(
                  selected: _tab,
                  onChanged: (next) {
                    if (submitting) return;
                    setState(() => _tab = next);
                    if (next == _DirectiveTab.history) {
                      _ensureHistoryBloc().add(const SentDirectivesLoaded());
                    }
                  },
                  options: [
                    HnSegmentOption(value: _DirectiveTab.compose, label: l10n.prinDirTabCompose),
                    HnSegmentOption(value: _DirectiveTab.history, label: l10n.prinDirTabSent),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_tab == _DirectiveTab.history)
                  BlocProvider<PrincipalDirectivesHistoryBloc>.value(
                    value: _ensureHistoryBloc(),
                    child: const InternalDirectiveHistoryView(),
                  )
                else
                  InternalDirectiveComposeForm(
                    categories: _categories(l10n),
                    priorities: _priorities(l10n),
                    roles: _roles(l10n),
                    category: _category,
                    priority: _priority,
                    selectedRoles: _selectedRoles,
                    meetingDate: _meetingDate,
                    meetingTime: _meetingTime,
                    titleController: _titleCtrl,
                    messageController: _messageCtrl,
                    locationController: _locationCtrl,
                    errorText: _errorText,
                    submitting: submitting,
                    onCategoryChanged: (key) {
                      setState(() {
                        _category = key;
                        _errorText = null;
                      });
                      _syncDraft();
                    },
                    onPriorityChanged: (key) {
                      setState(() => _priority = key);
                      _syncDraft();
                    },
                    onRoleToggled: (role, checked) {
                      setState(() {
                        if (checked) {
                          _selectedRoles.add(role);
                        } else {
                          _selectedRoles.remove(role);
                        }
                      });
                      _syncDraft();
                    },
                    onPickMeetingDate: _pickMeetingDate,
                    onPickMeetingTime: _pickMeetingTime,
                    onSubmit: _submit,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
