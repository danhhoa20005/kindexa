import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/parent_feedback.dart';
import '../../domain/usecases/feedback_usecases.dart';

part 'feedback_form_event.dart';
part 'feedback_form_state.dart';

/// Gửi góp ý mới. `droppable()` chống bấm đúp gửi trùng.
class FeedbackFormBloc extends Bloc<FeedbackFormEvent, FeedbackFormState> {
  FeedbackFormBloc(this._submit, {GetFeedback? getFeedback})
    : _getFeedback = getFeedback,
      super(const FeedbackFormState()) {
    on<FeedbackSubmitted>(_onSubmitted, transformer: droppable());
    on<FeedbackFormUnknownCleared>(_onUnknownCleared, transformer: droppable());
  }

  final SubmitFeedback _submit;
  final GetFeedback? _getFeedback;
  FeedbackDraft? _lastDraft;

  Future<void> _onSubmitted(FeedbackSubmitted event, Emitter<FeedbackFormState> emit) async {
    // SAFETY: Không gửi lại khi lần trước chưa rõ kết quả để tránh tạo góp ý trùng.
    if (state.isSubmitting || state.status == SubmitStatus.success || state.isUnknownWrite) return;
    _lastDraft = event.draft;
    emit(const FeedbackFormState(status: SubmitStatus.submitting));
    final result = await _submit(event.draft);
    if (emit.isDone) return;
    result.fold((failure) => emit(FeedbackFormState(status: SubmitStatus.failure, failure: failure)), (_) {
      _lastDraft = null;
      emit(const FeedbackFormState(status: SubmitStatus.success));
    });
  }

  Future<void> _onUnknownCleared(FeedbackFormUnknownCleared event, Emitter<FeedbackFormState> emit) async {
    final getFeedback = _getFeedback;
    final draft = _lastDraft;
    if (getFeedback == null || draft == null) {
      emit(const FeedbackFormState());
      return;
    }
    final prevFailure = state.failure;
    emit(const FeedbackFormState(status: SubmitStatus.submitting));
    final res = await getFeedback(studentId: draft.studentId);
    if (emit.isDone) return;
    res.fold((_) => emit(FeedbackFormState(status: SubmitStatus.failure, failure: prevFailure)), (items) {
      final targetSubject = draft.subject.trim();
      final targetMessage = draft.message.trim();
      final exists = items.any(
        (item) =>
            item.category == draft.category &&
            item.subject.trim() == targetSubject &&
            item.message.trim() == targetMessage,
      );
      _lastDraft = null;
      if (exists) {
        emit(const FeedbackFormState(status: SubmitStatus.success));
      } else {
        emit(const FeedbackFormState());
      }
    });
  }
}
