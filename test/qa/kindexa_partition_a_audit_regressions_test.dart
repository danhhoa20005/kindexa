import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';

class _MockSubmitFeedback extends Mock implements SubmitFeedback {}

const _draft = FeedbackDraft(
  studentId: 's1',
  category: FeedbackCategory.general,
  subject: 'Bữa trưa',
  message: 'Bé hôm nay ăn chưa hết suất trưa.',
);

void main() {
  setUpAll(() => registerFallbackValue(_draft));

  group('Partition A audit regressions', () {
    test('buildCareTimeline bỏ ngày sổ lớp rỗng chỉ có lưu ý của bé khác', () {
      final days = buildCareTimeline(
        studentId: 's1',
        classReports: const [
          ClassCareReport(
            id: 'r1',
            classroomId: 'c1',
            dateKey: '2026-12-17',
            content: CareContent(),
            studentNotes: [StudentCareNote(studentId: 's2', note: 'Lưu ý bé khác')],
          ),
          ClassCareReport(
            id: 'r2',
            classroomId: 'c1',
            dateKey: '2026-12-18',
            content: CareContent(meals: 'Ăn hết suất'),
          ),
        ],
        personalReports: const [],
      );
      expect(days.map((d) => d.dateKey), ['2026-12-18']);
    });

    test('FeedbackFormBloc không gửi lại khi lần trước chưa rõ kết quả (kể cả lỗi định dạng phản hồi)', () async {
      final submit = _MockSubmitFeedback();
      when(() => submit(any())).thenAnswer((_) async => const Result.failure(MalformedResponseFailure()));
      final bloc = FeedbackFormBloc(submit)..add(const FeedbackSubmitted(_draft));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, SubmitStatus.failure);
      expect(bloc.state.isUnknownWrite, isTrue);

      bloc.add(const FeedbackSubmitted(_draft));
      await Future<void>.delayed(Duration.zero);
      verify(() => submit(any())).called(1);
      await bloc.close();
    });
  });
}
