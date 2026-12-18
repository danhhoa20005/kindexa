part of 'chat_contacts_bloc.dart';

sealed class ChatContactsEvent extends Equatable {
  const ChatContactsEvent();

  @override
  List<Object?> get props => [];
}

sealed class ChatContactsLoadEvent extends ChatContactsEvent {
  const ChatContactsLoadEvent();
}

final class ChatContactsStarted extends ChatContactsLoadEvent {
  const ChatContactsStarted({this.initialQuery = ''});

  final String initialQuery;

  @override
  List<Object?> get props => [initialQuery];
}

final class ChatContactsSearchChanged extends ChatContactsLoadEvent {
  const ChatContactsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ChatContactOpened extends ChatContactsEvent {
  const ChatContactOpened(this.contact);

  final ChatContact contact;

  @override
  List<Object?> get props => [contact];
}

/// Lọc danh bạ theo lớp (`className`) dành cho Giáo viên (`null` = tất cả các lớp).
final class ChatContactsClassFilterChanged extends ChatContactsEvent {
  const ChatContactsClassFilterChanged(this.classFilter);

  final String? classFilter;

  @override
  List<Object?> get props => [classFilter];
}

/// Lọc danh bạ theo bé (`studentName` và tùy chọn `studentId` khi hai bé trùng tên — `R6`) dành cho Phụ huynh nhiều con (`null` = tất cả các bé).
final class ChatContactsStudentFilterChanged extends ChatContactsEvent {
  const ChatContactsStudentFilterChanged(this.studentFilter, {this.studentId});

  final String? studentFilter;
  final String? studentId;

  @override
  List<Object?> get props => [studentFilter, if (studentId != null) studentId];
}
