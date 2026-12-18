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
  FeedbackFormBloc(this._submit) : super(const FeedbackFormState()) {
    on<FeedbackSubmitted>(_onSubmitted, transformer: droppable());
    on<FeedbackFormUnknownCleared>((_, emit) => emit(const FeedbackFormState()));
  }

  final SubmitFeedback _submit;

  Future<void> _onSubmitted(FeedbackSubmitted event, Emitter<FeedbackFormState> emit) async {
    // SAFETY: Không gửi lại khi lần trước chưa rõ kết quả để tránh tạo góp ý trùng.
    if (state.isSubmitting || state.status == SubmitStatus.success || state.isUnknownWrite) return;
    emit(const FeedbackFormState(status: SubmitStatus.submitting));
    final result = await _submit(event.draft);
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(FeedbackFormState(status: SubmitStatus.failure, failure: failure)),
      (_) => emit(const FeedbackFormState(status: SubmitStatus.success)),
    );
  }
}
