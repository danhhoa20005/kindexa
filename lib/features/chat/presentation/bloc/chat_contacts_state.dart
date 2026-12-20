part of 'chat_contacts_bloc.dart';

/// Lựa chọn lọc theo học sinh cho phụ huynh nhiều con, phân biệt bằng `studentId` khi trùng họ tên (`R6`).
final class ChatStudentFilterOption extends Equatable {
  const ChatStudentFilterOption({required this.studentName, required this.label, this.studentId});

  final String studentName;
  final String label;
  final String? studentId;

  @override
  List<Object?> get props => [studentName, label, studentId];
}

final class ChatContactsState extends Equatable {
  const ChatContactsState({
    this.status = LoadStatus.initial,
    this.contacts = const [],
    this.catalogContacts = const [],
    this.query = '',
    this.classFilter,
    this.studentFilter,
    this.studentIdFilter,
    this.failure,
    this.lastUpdated,
    this.openStatus = SubmitStatus.idle,
    this.openingKey,
    this.openedConversationId,
    this.openFailure,
  });

  final LoadStatus status;
  final List<ChatContact> contacts;

  /// Danh mục liên hệ đã biết trong phiên màn hình để giữ dải chip lọc không bị biến mất khi gõ tìm kiếm (`R6`).
  final List<ChatContact> catalogContacts;
  final String query;
  final String? classFilter;
  final String? studentFilter;
  final String? studentIdFilter;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus openStatus;

  /// Liên hệ đang được mở (hiển thị tiến trình trên đúng dòng).
  final String? openingKey;
  final String? openedConversationId;
  final Failure? openFailure;

  List<ChatContact> get _filterSource => catalogContacts.isNotEmpty ? catalogContacts : contacts;

  bool get hasClassFilter => classFilter != null && classFilter!.trim().isNotEmpty;
  bool get hasStudentFilter =>
      (studentFilter != null && studentFilter!.trim().isNotEmpty) ||
      (studentIdFilter != null && studentIdFilter!.trim().isNotEmpty);
  bool get hasActiveFilter => hasClassFilter || hasStudentFilter;

  /// Danh sách tên lớp có trong danh bạ (giữ ổn định cả khi tìm kiếm).
  List<String> get availableClasses {
    final classes = <String>{};
    for (final c in _filterSource) {
      final cls = c.className.trim();
      if (cls.isNotEmpty) classes.add(cls);
    }
    if (hasClassFilter) classes.add(classFilter!.trim());
    final sorted = classes.toList()..sort();
    return sorted;
  }

  /// Danh sách tên học sinh có trong danh bạ hiện tại.
  List<String> get availableStudentNames {
    final names = <String>{};
    for (final c in _filterSource) {
      final name = c.studentName.trim();
      if (name.isNotEmpty) names.add(name);
    }
    if (studentFilter != null && studentFilter!.trim().isNotEmpty) {
      names.add(studentFilter!.trim());
    }
    final sorted = names.toList()..sort();
    return sorted;
  }

  /// Danh sách chip lọc học sinh phân biệt theo `studentId` khi phụ huynh có hai bé trùng tên (`R6`).
  List<ChatStudentFilterOption> get availableStudentOptions {
    final byIdentity = <String, ({String name, String? id, String className})>{};
    for (final c in _filterSource) {
      final name = c.studentName.trim();
      if (name.isEmpty) continue;
      final id = c.studentId.trim();
      final key = id.isNotEmpty ? 'id:$id' : 'name:$name';
      byIdentity.putIfAbsent(key, () => (name: name, id: id.isEmpty ? null : id, className: c.className.trim()));
    }
    if (studentFilter != null && studentFilter!.trim().isNotEmpty) {
      final activeId = studentIdFilter?.trim() ?? '';
      final activeKey = activeId.isNotEmpty ? 'id:$activeId' : 'name:${studentFilter!.trim()}';
      final alreadyCovered = activeId.isNotEmpty
          ? byIdentity.containsKey(activeKey)
          : byIdentity.values.any((v) => v.name == studentFilter!.trim());
      if (!alreadyCovered) {
        byIdentity[activeKey] = (name: studentFilter!.trim(), id: activeId.isEmpty ? null : activeId, className: '');
      }
    }
    final nameCounts = <String, int>{};
    for (final item in byIdentity.values) {
      nameCounts[item.name] = (nameCounts[item.name] ?? 0) + 1;
    }
    final options = <ChatStudentFilterOption>[
      for (final item in byIdentity.values)
        ChatStudentFilterOption(
          studentName: item.name,
          studentId: item.id,
          label: (nameCounts[item.name] ?? 0) > 1
              ? (item.className.isNotEmpty ? '${item.name} (${item.className})' : '${item.name} (${item.id ?? ''})')
              : item.name,
        ),
    ]..sort((a, b) => a.label.compareTo(b.label));
    return options;
  }

  bool isStudentOptionSelected(ChatStudentFilterOption option) {
    if (!hasStudentFilter) return false;
    if (studentIdFilter != null && studentIdFilter!.isNotEmpty && option.studentId != null) {
      return studentIdFilter == option.studentId;
    }
    return studentFilter == option.studentName;
  }

  List<ChatContact> get visible {
    final q = query.trim().toLowerCase();
    return contacts
        .where((c) {
          if (classFilter != null && classFilter!.isNotEmpty && c.className.trim() != classFilter) {
            return false;
          }
          if (studentIdFilter != null && studentIdFilter!.isNotEmpty) {
            if (c.studentId.trim() != studentIdFilter) return false;
          } else if (studentFilter != null && studentFilter!.isNotEmpty && c.studentName.trim() != studentFilter) {
            return false;
          }
          if (q.isEmpty) return true;
          return VietnameseSearch.contains(c.fullName, q) ||
              VietnameseSearch.contains(c.studentName, q) ||
              VietnameseSearch.contains(c.className, q);
        })
        .toList(growable: false);
  }

  ChatContactsState copyWith({
    LoadStatus? status,
    List<ChatContact>? contacts,
    List<ChatContact>? catalogContacts,
    String? query,
    String? classFilter,
    bool clearClassFilter = false,
    String? studentFilter,
    String? studentIdFilter,
    bool clearStudentFilter = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? openStatus,
    String? openingKey,
    String? openedConversationId,
    Failure? openFailure,
    bool clearOpenFailure = false,
  }) {
    return ChatContactsState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      catalogContacts: catalogContacts ?? this.catalogContacts,
      query: query ?? this.query,
      classFilter: clearClassFilter ? null : (classFilter ?? this.classFilter),
      studentFilter: clearStudentFilter ? null : (studentFilter ?? this.studentFilter),
      studentIdFilter: clearStudentFilter ? null : (studentIdFilter ?? this.studentIdFilter),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      openStatus: openStatus ?? this.openStatus,
      openingKey: openingKey ?? this.openingKey,
      openedConversationId: openedConversationId ?? this.openedConversationId,
      openFailure: clearOpenFailure ? null : (openFailure ?? this.openFailure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    contacts,
    catalogContacts,
    query,
    classFilter,
    studentFilter,
    studentIdFilter,
    failure,
    lastUpdated,
    openStatus,
    openingKey,
    openedConversationId,
    openFailure,
  ];
}
