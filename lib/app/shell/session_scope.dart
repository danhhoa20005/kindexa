import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/bloc/load_status.dart';
import '../../core/diagnostics/redacted_error_reporter.dart';
import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../features/notifications/domain/usecases/push_payload_parser.dart';
import '../../features/notifications/presentation/bloc/push_notification_bloc.dart';
import '../../features/students/presentation/bloc/child_selector_bloc.dart';
import '../config/app_config.dart';
import '../di/injector.dart';
import 'unread_badges_bloc.dart';

export 'role_account_button.dart';

/// Nhận biết thay đổi quyền con trong cùng phiên, không coi khác thứ tự ID là đổi quyền.
bool didParentChildAuthorizationChange(AuthSession? previous, AuthSession? current) {
  if (previous?.user.role != UserRole.parent || current?.user.role != UserRole.parent) return false;
  final before = previous!.user;
  final after = current!.user;
  return before.linkedStudentIdsProvided != after.linkedStudentIdsProvided ||
      !setEquals(before.linkedStudentIds.toSet(), after.linkedStudentIds.toSet());
}

/// Đọc số thông báo chưa đọc từ `UnreadBadgesBloc` cấp phiên; trả [fallback] khi widget test không cung cấp BLoC.
int watchNotificationUnreadCount(BuildContext context, {int fallback = 0}) {
  try {
    return context.select<UnreadBadgesBloc, int>(
      (b) => b.state.notificationsLoaded ? b.state.notificationsUnread : fallback,
    );
  } on ProviderNotFoundException {
    return fallback;
  }
}

/// Đọc số tin nhắn chưa đọc từ `UnreadBadgesBloc` cấp phiên; trả `0` khi widget test không cung cấp BLoC.
int watchChatUnreadCount(BuildContext context) {
  try {
    return context.select<UnreadBadgesBloc, int>((b) => b.state.chatUnread);
  } on ProviderNotFoundException {
    return 0;
  }
}

/// Đồng bộ ngay số thông báo chưa đọc sau khi người dùng đánh dấu đã đọc.
void syncNotificationsUnread(BuildContext context, int count) {
  try {
    context.read<UnreadBadgesBloc>().add(UnreadNotificationsSynced(count));
  } on ProviderNotFoundException {
    // Widget dựng độc lập trong test không có SessionScope.
  }
}

/// Yêu cầu `UnreadBadgesBloc` tải lại số chưa đọc từ máy chủ (kèm hủy thông báo của hội thoại vừa đọc nếu có).
void refreshUnreadBadges(BuildContext context, {String? clearedConversationId}) {
  try {
    final bloc = context.read<UnreadBadgesBloc>();
    if (clearedConversationId != null && clearedConversationId.isNotEmpty) {
      bloc.add(UnreadChatSynced(bloc.state.chatUnread, clearedConversationId: clearedConversationId));
    }
    bloc.add(const UnreadBadgesRefreshed());
  } on ProviderNotFoundException {
    // Widget dựng độc lập trong test không có SessionScope.
  }
}

/// Cung cấp BLoC ngữ cảnh (`ChildSelectorBloc`, `ClassSelectorBloc`, `UnreadBadgesBloc`) ổn định phía trên `Navigator`.
///
/// SECURITY & LIFECYCLE:
/// - Giữ cấu trúc cây widget phía trên `Navigator` không đổi để không gây
///   `ProviderNotFoundException` trong frame chuyển cảnh khi đăng xuất.
/// - Mỗi khi đổi phiên (đăng xuất, hết phiên, đăng nhập tài khoản/tenant khác),
///   tạo mới hoàn toàn BLoC rỗng và đóng BLoC cũ sau frame hiện tại → không bao
///   giờ rò dữ liệu trẻ/lớp/số chưa đọc giữa hai tài khoản.
class SessionScope extends StatefulWidget {
  const SessionScope({super.key, required this.child, this.resumeListenable, this.pausedListenable});

  final Widget child;
  final Listenable? resumeListenable;
  final ValueListenable<bool>? pausedListenable;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  late ChildSelectorBloc _childBloc;
  late ClassSelectorBloc _classBloc;
  UnreadBadgesBloc? _unreadBloc;
  StreamSubscription<ChildSelectorState>? _childSub;
  String? _sessionKey;
  String? _modulesKey;
  AuthSession? _authorizationSession;
  int _childAuthorizationRevision = 0;

  @override
  void initState() {
    super.initState();
    _childBloc = sl<ChildSelectorBloc>();
    _classBloc = sl<ClassSelectorBloc>();
    _unreadBloc = sl.isRegistered<UnreadBadgesBloc>() ? sl<UnreadBadgesBloc>() : null;
    final session = _currentSession(context.read<AuthBloc>().state);
    _sessionKey = _keyFor(session);
    _modulesKey = _modulesKeyFor(session);
    _authorizationSession = session;
    _bindChildScopeListener(session);
    _startFor(session);
    widget.resumeListenable?.addListener(_onAppResumed);
    widget.pausedListenable?.addListener(_onPausedChanged);
  }

  @override
  void didUpdateWidget(covariant SessionScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resumeListenable != widget.resumeListenable) {
      oldWidget.resumeListenable?.removeListener(_onAppResumed);
      widget.resumeListenable?.addListener(_onAppResumed);
    }
    if (oldWidget.pausedListenable != widget.pausedListenable) {
      oldWidget.pausedListenable?.removeListener(_onPausedChanged);
      widget.pausedListenable?.addListener(_onPausedChanged);
    }
  }

  void _onPausedChanged() {
    if (!mounted) return;
    final paused = widget.pausedListenable?.value ?? false;
    _unreadBloc?.add(UnreadBadgesLifecycleChanged(paused: paused));
  }

  AuthSession? _currentSession(AuthState state) => state.status == AuthStatus.authenticated ? state.session : null;

  String? _keyFor(AuthSession? s) =>
      s == null ? null : '${s.tenant.id}:${s.user.id}:${s.user.role.name}:${s.user.position}';

  String? _modulesKeyFor(AuthSession? s) {
    if (s == null) return null;
    final sorted = [...s.tenant.enabledModules]..sort();
    return '${s.tenant.moduleGateConfigured}:${sorted.join(',')}';
  }

  void _bindChildScopeListener(AuthSession? session) {
    unawaited(_childSub?.cancel());
    _childSub = null;
    if (session == null || session.user.role != UserRole.parent) return;
    _childSub = _childBloc.stream.listen((childState) {
      if (!mounted) return;
      final currentSession = _currentSession(context.read<AuthBloc>().state);
      if (currentSession == null) return;
      final loaded = childState.status == LoadStatus.success || childState.status == LoadStatus.empty;
      if (!loaded || childState.authorizationRevision != _childAuthorizationRevision) return;
      final ids = childState.children.map((c) => c.id).where((id) => id.isNotEmpty).toSet();
      _syncUnreadSessionContext(currentSession, allowedStudentIds: ids, childScopeVerified: true);
    });
  }

  PushNotificationBloc? _maybePushBloc(BuildContext context) {
    try {
      return context.read<PushNotificationBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _syncUnreadSessionContext(
    AuthSession? session, {
    Set<String>? allowedStudentIds,
    required bool childScopeVerified,
  }) {
    if (session == null) return;
    final enabledSet = session.tenant.enabledModules.toSet();
    _unreadBloc?.add(
      UnreadSessionContextUpdated(
        role: session.user.role,
        position: session.user.position,
        allowedStudentIds: allowedStudentIds,
        enabledModules: enabledSet,
        moduleGateConfigured: session.tenant.moduleGateConfigured,
      ),
    );
    _maybePushBloc(context)?.add(
      PushNotificationSessionUpdated(
        PushSessionContext(
          tenantId: session.tenant.id,
          userId: session.user.id,
          role: session.user.role,
          position: session.user.position,
          enabledModules: enabledSet,
          moduleGateConfigured: session.tenant.moduleGateConfigured,
          allowedStudentIds: allowedStudentIds,
          childScopeVerified: childScopeVerified,
        ),
      ),
    );
  }

  void _refreshBadgesFor(AuthSession? session) {
    if (session == null) return;
    final isParent = session.user.role == UserRole.parent;
    final childLoaded =
        _childBloc.state.authorizationRevision == _childAuthorizationRevision &&
        (_childBloc.state.status == LoadStatus.success || _childBloc.state.status == LoadStatus.empty);
    final allowedIds = isParent && childLoaded
        ? _childBloc.state.children.map((c) => c.id).where((id) => id.isNotEmpty).toSet()
        : null;
    _syncUnreadSessionContext(session, allowedStudentIds: allowedIds, childScopeVerified: !isParent || childLoaded);
    final unread = _unreadBloc;
    if (unread == null) return;
    final paused = widget.pausedListenable?.value ?? false;
    unread.add(UnreadBadgesLifecycleChanged(paused: paused));
    if (paused) return;
    final notifEnabled = session.tenant.isModuleEnabled(TenantModules.notifications);
    final buildChatEnabled = !sl.isRegistered<AppConfig>() || sl<AppConfig>().enableChat;
    final chatEnabled =
        buildChatEnabled && session.user.role.canUseChat && session.tenant.isModuleEnabled(TenantModules.chat);
    unread.add(UnreadBadgesRefreshed(notificationsEnabled: notifEnabled, chatEnabled: chatEnabled));
  }

  void _onAppResumed() {
    if (!mounted) return;
    final session = _currentSession(context.read<AuthBloc>().state);
    if (session?.user.role == UserRole.parent) {
      _childBloc.add(const ChildSelectorRefreshed());
    }
    _refreshBadgesFor(session);
  }

  void _revalidateChildScope(AuthSession session) {
    _childAuthorizationRevision++;
    // Đóng allowlist trước khi event tải lại chạy để push không dùng scope cũ trong khoảng async.
    _syncUnreadSessionContext(session, allowedStudentIds: const {}, childScopeVerified: false);
    _childBloc.add(
      ChildSelectorAuthorizationChanged(
        allowedStudentIds: session.user.linkedStudentIdsProvided ? session.user.linkedStudentIds.toSet() : null,
      ),
    );
  }

  void _startFor(AuthSession? session) {
    if (session == null) return;
    if (session.user.role == UserRole.parent) {
      _revalidateChildScope(session);
    } else if (session.user.role.canReadAllClassrooms) {
      // SECURITY: chỉ teacher, principal, hr được gọi GET /classrooms (chef/accountant/guard dùng API riêng).
      _classBloc.add(const ClassSelectorStarted());
    }
    _refreshBadgesFor(session);
  }

  void _syncSession(AuthState state) {
    final session = _currentSession(state);
    final nextKey = _keyFor(session);
    final nextModulesKey = _modulesKeyFor(session);
    final childAuthorizationChanged = didParentChildAuthorizationChange(_authorizationSession, session);
    _authorizationSession = session;
    if (nextKey == _sessionKey) {
      if (childAuthorizationChanged && session != null) {
        _modulesKey = nextModulesKey;
        _revalidateChildScope(session);
        return;
      }
      if (nextModulesKey != _modulesKey) {
        _modulesKey = nextModulesKey;
        _refreshBadgesFor(session);
      }
      return;
    }
    // SECURITY (HN9-019): Xóa sạch bộ đệm sự cố chẩn đoán RAM ngay khi đăng xuất, hết phiên hoặc đổi tài khoản/trường.
    RedactedErrorReporter.instance.clear();
    final oldChild = _childBloc;
    final oldClass = _classBloc;
    final oldUnread = _unreadBloc;
    setState(() {
      _sessionKey = nextKey;
      _modulesKey = nextModulesKey;
      _childBloc = sl<ChildSelectorBloc>();
      _childAuthorizationRevision = _childBloc.state.authorizationRevision;
      _classBloc = sl<ClassSelectorBloc>();
      _unreadBloc = sl.isRegistered<UnreadBadgesBloc>() ? sl<UnreadBadgesBloc>() : null;
      _bindChildScopeListener(session);
      _startFor(session);
    });
    // NOTE: Đóng BLoC cũ sau khi cây widget đã ngắt lắng nghe ở frame này.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(oldChild.close());
      unawaited(oldClass.close());
      if (oldUnread != null) unawaited(oldUnread.close());
    });
  }

  @override
  void dispose() {
    widget.resumeListenable?.removeListener(_onAppResumed);
    widget.pausedListenable?.removeListener(_onPausedChanged);
    unawaited(_childSub?.cancel());
    unawaited(_childBloc.close());
    unawaited(_classBloc.close());
    if (_unreadBloc != null) unawaited(_unreadBloc!.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pushBloc = _maybePushBloc(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) =>
              _keyFor(_currentSession(a)) != _keyFor(_currentSession(b)) ||
              _modulesKeyFor(_currentSession(a)) != _modulesKeyFor(_currentSession(b)) ||
              didParentChildAuthorizationChange(_currentSession(a), _currentSession(b)),
          listener: (_, state) => _syncSession(state),
        ),
        if (pushBloc != null)
          BlocListener<PushNotificationBloc, PushNotificationState>(
            bloc: pushBloc,
            listenWhen: (a, b) => a.badgeRefreshTick != b.badgeRefreshTick,
            listener: (context, _) => _refreshBadgesFor(_currentSession(context.read<AuthBloc>().state)),
          ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ChildSelectorBloc>.value(value: _childBloc),
          BlocProvider<ClassSelectorBloc>.value(value: _classBloc),
          if (_unreadBloc != null) BlocProvider<UnreadBadgesBloc>.value(value: _unreadBloc!),
        ],
        child: widget.child,
      ),
    );
  }
}
