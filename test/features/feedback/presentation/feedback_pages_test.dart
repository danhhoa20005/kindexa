import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_list_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/pages/feedback_form_page.dart';
import 'package:school_mobile/features/feedback/presentation/pages/feedback_list_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockFeedbackListBloc extends MockBloc<FeedbackListEvent, FeedbackListState> implements FeedbackListBloc {}

class _MockFeedbackFormBloc extends MockBloc<FeedbackFormEvent, FeedbackFormState> implements FeedbackFormBloc {}

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');

Widget _wrap(Widget child, {required ChildSelectorBloc childBloc}) {
  return BlocProvider<ChildSelectorBloc>.value(
    value: childBloc,
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: child,
    ),
  );
}

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockFeedbackListBloc listBloc;
  late _MockFeedbackFormBloc formBloc;

  setUpAll(() {
    registerFallbackValue(const FeedbackListStarted('stu-1'));
    registerFallbackValue(
      const FeedbackSubmitted(
        FeedbackDraft(studentId: 'stu-1', category: FeedbackCategory.general, subject: 'abc', message: '0123456789'),
      ),
    );
  });

  setUp(() async {
    await sl.reset();
    childBloc = _MockChildSelectorBloc();
    listBloc = _MockFeedbackListBloc();
    formBloc = _MockFeedbackFormBloc();
    when(() => childBloc.state)
        .thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    sl
      ..registerFactory<FeedbackListBloc>(() => listBloc)
      ..registerFactory<FeedbackFormBloc>(() => formBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('FeedbackListPage hiển thị góp ý cùng phản hồi từ nhà trường', (tester) async {
    when(() => listBloc.state).thenReturn(
      FeedbackListState(
        status: LoadStatus.success,
        studentId: 'stu-1',
        items: [
          ParentFeedback(
            id: 'fb-1',
            studentId: 'stu-1',
            subject: 'Đề xuất sữa hạt',
            message: 'Mong nhà trường bổ sung sữa hạt buổi xế.',
            category: FeedbackCategory.service,
            status: 'responded',
            response: 'Cảm ơn phụ huynh, trường đã tiếp nhận.',
            responderName: 'Cô Hiệu Trưởng',
            createdAt: DateTime.utc(2026, 11, 30, 3),
            respondedAt: DateTime.utc(2026, 11, 30, 5),
          ),
        ],
        lastUpdated: DateTime.utc(2026, 11, 30, 5),
      ),
    );

    await tester.pumpWidget(_wrap(const FeedbackListPage(), childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Đề xuất sữa hạt'), findsOneWidget);
    expect(find.text('Cảm ơn phụ huynh, trường đã tiếp nhận.'), findsOneWidget);
    expect(find.text('Gửi góp ý mới'), findsOneWidget);
  });

  testWidgets('FeedbackListPage hiển thị lỗi và gọi lại khi bấm Thử lại', (tester) async {
    when(() => listBloc.state)
        .thenReturn(const FeedbackListState(status: LoadStatus.failure, studentId: 'stu-1', failure: NetworkFailure()));

    await tester.pumpWidget(_wrap(const FeedbackListPage(), childBloc: childBloc));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thử lại'));
    verify(() => listBloc.add(const FeedbackListRefreshed())).called(1);
  });

  testWidgets('Bộ đếm chỉ hiện khi nhập hoặc sắp hết giới hạn', (tester) async {
    when(() => formBloc.state).thenReturn(const FeedbackFormState());
    await tester.pumpWidget(_wrap(const FeedbackFormPage(), childBloc: childBloc));
    await tester.pumpAndSettle();
    expect(find.text('0/160'), findsNothing);
    expect(find.text('0/3000'), findsNothing);
    final subject = find.byType(TextField).first;
    await tester.enterText(subject, 'Lớp');
    await tester.pumpAndSettle();
    expect(find.text('3/160'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Đề nghị');
    await tester.pumpAndSettle();
    expect(find.text('3/160'), findsNothing);
    await tester.enterText(subject, 'a' * 150);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('150/160'), findsOneWidget);
  });

  testWidgets('FeedbackFormPage kiểm tra lỗi nhập liệu và gửi góp ý hợp lệ', (tester) async {
    when(() => formBloc.state).thenReturn(const FeedbackFormState());

    await tester.pumpWidget(_wrap(const FeedbackFormPage(), childBloc: childBloc));
    await tester.pumpAndSettle();

    final submitButton = find.widgetWithText(HnTactileButton, 'Gửi góp ý');

    // Bấm gửi khi chưa nhập → hiện lỗi validate, không gọi bloc.
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('Tiêu đề cần từ 3 đến 160 ký tự'), findsOneWidget);
    expect(find.text('Nội dung cần từ 10 đến 3000 ký tự'), findsOneWidget);
    verifyNever(() => formBloc.add(any()));

    // Nhập hợp lệ → gửi FeedbackSubmitted.
    await tester.enterText(find.byType(TextField).at(0), 'Góp ý thực đơn');
    await tester.enterText(find.byType(TextField).at(1), 'Mong nhà trường bổ sung thêm trái cây tươi.');
    await tester.tap(submitButton);
    await tester.pump();

    verify(() => formBloc.add(any(that: isA<FeedbackSubmitted>()))).called(1);
  });

  testWidgets('C-02: FeedbackFormPage hiển thị AppUnknownWriteState khi NetworkFailure/TimeoutFailure', (tester) async {
    when(() => formBloc.state)
        .thenReturn(const FeedbackFormState(status: SubmitStatus.failure, failure: NetworkFailure()));

    await tester.pumpWidget(_wrap(const FeedbackFormPage(), childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    await tester.pumpAndSettle();
    verify(() => formBloc.add(const FeedbackFormUnknownCleared())).called(1);
  });
}
