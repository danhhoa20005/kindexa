import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/utils/vietnamese_search.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'chat_contacts_event.dart';
part 'chat_contacts_state.dart';

/// Danh bạ nhắn tin + tìm kiếm phía server (debounced) + mở/tạo hội thoại.
class ChatContactsBloc extends Bloc<ChatContactsEvent, ChatContactsState> {
  ChatContactsBloc(
    this._getContacts,
    this._openConversation, {
    Duration searchDebounce = const Duration(milliseconds: 280),
  }) : _searchDebounce = searchDebounce,
       super(const ChatContactsState()) {
    on<ChatContactsLoadEvent>(_onLoadEvent, transformer: restartable());
    on<ChatContactsClassFilterChanged>(_onClassFilterChanged);
    on<ChatContactsStudentFilterChanged>(_onStudentFilterChanged);
    // NOTE: droppable chặn bấm liên tiếp tạo nhiều request mở hội thoại.
    on<ChatContactOpened>(_open, transformer: droppable());
  }

  final GetChatContacts _getContacts;
  final OpenConversation _openConversation;
  final Duration _searchDebounce;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onLoadEvent(ChatContactsLoadEvent event, Emitter<ChatContactsState> emit) async {
    _cancellation?.cancel();
    _generation++;
    switch (event) {
      case ChatContactsStarted(:final initialQuery):
        final seed = initialQuery.trim().isNotEmpty ? initialQuery.trim() : state.query;
        if (seed != state.query) {
          emit(state.copyWith(query: seed));
        }
        await _fetch(query: seed, emit: emit);
      case ChatContactsSearchChanged(:final query):
        emit(state.copyWith(query: query));
        if (_searchDebounce > Duration.zero) {
          await Future<void>.delayed(_searchDebounce);
          if (emit.isDone) return;
        }
        await _fetch(query: query, emit: emit);
    }
  }

  void _onClassFilterChanged(ChatContactsClassFilterChanged event, Emitter<ChatContactsState> emit) {
    emit(state.copyWith(classFilter: event.classFilter, clearClassFilter: event.classFilter == null));
  }

  void _onStudentFilterChanged(ChatContactsStudentFilterChanged event, Emitter<ChatContactsState> emit) {
    final clear = event.studentFilter == null && event.studentId == null;
    emit(
      state.copyWith(studentFilter: event.studentFilter, studentIdFilter: event.studentId, clearStudentFilter: clear),
    );
  }

  static List<ChatContact> _mergeCatalog(List<ChatContact> base, List<ChatContact> incoming) {
    final seen = <String>{for (final c in base) c.key};
    final merged = <ChatContact>[...base];
    for (final c in incoming) {
      if (seen.add(c.key)) merged.add(c);
    }
    return List<ChatContact>.unmodifiable(merged);
  }

  Future<void> _fetch({required String query, required Emitter<ChatContactsState> emit}) async {
    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final hasData = state.contacts.isNotEmpty;
    emit(state.copyWith(status: hasData ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true));
    final trimmed = query.trim();
    final result = await _getContacts(search: trimmed.isEmpty ? null : trimmed, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: hasData ? LoadStatus.success : LoadStatus.failure, failure: failure));
      },
      (contacts) => emit(
        state.copyWith(
          status: (contacts.isEmpty && trimmed.isEmpty && !state.hasActiveFilter && state.catalogContacts.isEmpty)
              ? LoadStatus.empty
              : LoadStatus.success,
          contacts: contacts,
          catalogContacts: trimmed.isEmpty ? contacts : _mergeCatalog(state.catalogContacts, contacts),
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _open(ChatContactOpened event, Emitter<ChatContactsState> emit) async {
    if (state.openStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(openStatus: SubmitStatus.submitting, openingKey: event.contact.key, clearOpenFailure: true));
    final result = await _openConversation(event.contact);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(openStatus: SubmitStatus.failure, openFailure: failure)),
      (id) => emit(state.copyWith(openStatus: SubmitStatus.success, openedConversationId: id)),
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
