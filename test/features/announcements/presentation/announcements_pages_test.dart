import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/widgets/app_feedback_states.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcement_form_page.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcements_page.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAnnouncementsBloc extends MockBloc<AnnouncementsEvent, AnnouncementsState> implements AnnouncementsBloc {}

class _MockFormBloc extends MockBloc<AnnouncementFormEvent, AnnouncementFormState> implements AnnouncementFormBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

const _classroom = Classroom(id: 'cls1', name: 'Lớp Mầm 1', studentCount: 20);

void main() {
  late _MockAnnouncementsBloc listBloc;
  late _MockFormBloc formBloc;
  late _MockClassSelectorBloc classBloc;

  setUp(() {
    listBloc = _MockAnnouncementsBloc();
    formBloc = _MockFormBloc();
    classBloc = _MockClassSelectorBloc();
    when(() => classBloc.state)
        .thenReturn(const ClassSelectorState(status: LoadStatus.success, classrooms: [_classroom], selectedId: 'cls1'));
    when(() => formBloc.state).thenReturn(const AnnouncementFormState());
  });

  Widget wrap(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AnnouncementsBloc>.value(value: listBloc),
        BlocProvider<AnnouncementFormBloc>.value(value: formBloc),
        BlocProvider<ClassSelectorBloc>.value(value: classBloc),
      ],
      child: child,
    ),
  );

  testWidgets('AnnouncementsView phụ huynh chỉ đọc (không hiện nút gửi thông báo)', (tester) async {
    when(() => listBloc.state).thenReturn(
      const AnnouncementsState(
        status: LoadStatus.success,
        items: [
          Announcement(
            id: 'a1',
            classroomId: 'cls1',
            className: 'Lớp Mầm 1',
            title: 'Thông báo họp phụ huynh',
            content: 'Sáng thứ Bảy lúc 8h00',
            createdByName: 'Cô Mai',
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrap(const AnnouncementsView(isTeacher: false)));
    await tester.pumpAndSettle();

    expect(find.text('Thông báo họp phụ huynh'), findsOneWidget);
    expect(find.text('Gửi thông báo'), findsNothing);
  });

  testWidgets('AnnouncementFormView yêu cầu hộp thoại xác nhận trước khi gửi tới phụ huynh lớp', (tester) async {
    await tester.pumpWidget(wrap(const AnnouncementFormView()));
    await tester.pumpAndSettle();

    expect(find.text('Phụ huynh · Lớp Mầm 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Lịch ngoại khóa');
    await tester.enterText(find.byType(TextField).at(1), 'Mang theo mũ và bình nước');
    await tester.tap(find.text('Gửi tới phụ huynh lớp'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận gửi thông báo?'), findsOneWidget);
    verifyNever(
      () => formBloc.add(
        const AnnouncementSubmitted(
          classroomId: 'cls1',
          title: 'Lịch ngoại khóa',
          content: 'Mang theo mũ và bình nước',
        ),
      ),
    );

    await tester.tap(find.text('Gửi'));
    await tester.pumpAndSettle();

    verify(
      () => formBloc.add(
        const AnnouncementSubmitted(
          classroomId: 'cls1',
          title: 'Lịch ngoại khóa',
          content: 'Mang theo mũ và bình nước',
        ),
      ),
    ).called(1);
  });

  testWidgets('C-02: AnnouncementFormView hiển thị AppUnknownWriteState khi TimeoutFailure/NetworkFailure', (
    tester,
  ) async {
    when(
      () => formBloc.state,
    ).thenReturn(const AnnouncementFormState(status: SubmitStatus.failure, failure: TimeoutFailure(isMutation: true)));

    await tester.pumpWidget(wrap(const AnnouncementFormView()));
    await tester.pumpAndSettle();

    expect(find.byType(AppUnknownWriteState), findsOneWidget);
    await tester.tap(find.text('Tải lại trạng thái'));
    await tester.pumpAndSettle();
    verify(() => formBloc.add(const AnnouncementFormUnknownCleared())).called(1);
  });
}
