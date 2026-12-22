import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_usecases.dart';

part 'announcement_form_event.dart';
part 'announcement_form_state.dart';

/// Gửi thông báo lớp mới tới toàn bộ phụ huynh trong lớp đang chọn (chỉ giáo viên).
class AnnouncementFormBloc extends Bloc<AnnouncementFormEvent, AnnouncementFormState> {
  AnnouncementFormBloc(this._createAnnouncement, {GetAnnouncements? getAnnouncements})
    : _getAnnouncements = getAnnouncements,
      super(const AnnouncementFormState()) {
    // SECURITY: droppable ngăn gửi trùng thông báo tới toàn bộ phụ huynh lớp.
    on<AnnouncementSubmitted>(_onSubmitted, transformer: droppable());
    on<AnnouncementFormUnknownCleared>(_onUnknownCleared, transformer: droppable());
  }

  final CreateAnnouncement _createAnnouncement;
  final GetAnnouncements? _getAnnouncements;
  ({String classroomId, String title, String content})? _lastSubmitted;

  Future<void> _onUnknownCleared(AnnouncementFormUnknownCleared event, Emitter<AnnouncementFormState> emit) async {
    final getAnnouncements = _getAnnouncements;
    final last = _lastSubmitted;
    if (getAnnouncements == null || last == null) {
      emit(state.copyWith(status: SubmitStatus.idle, clearFailure: true));
      return;
    }
    final prevFailure = state.failure;
    emit(state.copyWith(status: SubmitStatus.submitting));
    final res = await getAnnouncements(classroomId: last.classroomId);
    if (emit.isDone) return;
    res.fold((_) => emit(state.copyWith(status: SubmitStatus.failure, failure: prevFailure)), (items) {
      final targetTitle = last.title.trim();
      final targetContent = last.content.trim();
      final matched = items
          .where((a) => a.title.trim() == targetTitle && a.content.trim() == targetContent)
          .firstOrNull;
      _lastSubmitted = null;
      if (matched != null) {
        emit(state.copyWith(status: SubmitStatus.success, created: matched, clearFailure: true));
      } else {
        emit(state.copyWith(status: SubmitStatus.idle, clearFailure: true));
      }
    });
  }

  Future<void> _onSubmitted(AnnouncementSubmitted event, Emitter<AnnouncementFormState> emit) async {
    if (state.status == SubmitStatus.submitting || state.status == SubmitStatus.success) return;
    emit(state.copyWith(status: SubmitStatus.submitting, clearFailure: true));
    if (event.classroomId.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'CLASSROOM_REQUIRED'),
        ),
      );
      return;
    }
    if (!AnnouncementRules.isValidTitle(event.title)) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'TITLE_INVALID'),
        ),
      );
      return;
    }
    if (!AnnouncementRules.isValidContent(event.content)) {
      emit(
        state.copyWith(
          status: SubmitStatus.failure,
          failure: const ValidationFailure(code: 'CONTENT_INVALID'),
        ),
      );
      return;
    }

    _lastSubmitted = (classroomId: event.classroomId, title: event.title, content: event.content);
    final result = await _createAnnouncement(
      classroomId: event.classroomId,
      title: event.title,
      content: event.content,
    );
    if (emit.isDone) return;
    result.fold((failure) => emit(state.copyWith(status: SubmitStatus.failure, failure: failure)), (created) {
      _lastSubmitted = null;
      emit(state.copyWith(status: SubmitStatus.success, created: created, clearFailure: true));
    });
  }
}
