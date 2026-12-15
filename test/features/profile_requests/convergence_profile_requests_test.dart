import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_request_form_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockProfileRepo extends Mock implements ProfileRequestRepository {}

const _child = StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1');
const _detail = StudentDetail(summary: _child, address: 'Số 10 Kindexa');

void main() {
  testWidgets(
    'B-02: ProfileRequestFormView hiển thị AppUnknownWriteState khi TimeoutFailure, giữ nguyên nháp và cho đối soát lại',
    (tester) async {
      final studentRepo = _MockStudentRepo();
      final profileRepo = _MockProfileRepo();

      when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([_child]));
      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(_detail));
      when(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));

      final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
      final formBloc = ProfileRequestFormBloc(
        getStudentDetail: GetStudentDetail(studentRepo),
        createRequest: CreateProfileChangeRequest(profileRepo),
        getProfileRequests: GetProfileChangeRequests(profileRepo),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ChildSelectorBloc>(create: (_) => childBloc),
              BlocProvider<ProfileRequestFormBloc>(create: (_) => formBloc),
            ],
            child: const ProfileRequestFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Địa chỉ'), 'Số 99 Đường Mới');
      await tester.pump();

      final listScrollable = find.byType(Scrollable).first;
      final submitBtn = find.text('Gửi yêu cầu duyệt');
      await tester.scrollUntilVisible(submitBtn, 250, scrollable: listScrollable);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xác nhận gửi yêu cầu'));
      await tester.pumpAndSettle();

      await tester.drag(listScrollable, const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsOneWidget);
      expect(find.text('Số 99 Đường Mới'), findsOneWidget);

      await tester.tap(find.text('Tải lại trạng thái'));
      await tester.pumpAndSettle();
      expect(find.byType(AppUnknownWriteState), findsNothing);
    },
  );

  test(
    'B-09: ProfileRequestsBloc xóa sạch trạng thái khi nhận ProfileRequestsCleared và chặn stale response',
    () async {
      final profileRepo = _MockProfileRepo();
      final slow = Completer<Result<List<ProfileChangeRequest>>>();
      when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => slow.future);

      final bloc = ProfileRequestsBloc(GetProfileChangeRequests(profileRepo));
      bloc.add(const ProfileRequestsLoaded('s1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ProfileRequestsCleared());
      await Future<void>.delayed(Duration.zero);

      slow.complete(const Result.success([ProfileChangeRequest(id: 'r1', studentId: 's1', studentName: 'Bé An')]));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.studentId, isNull);
      expect(bloc.state.requests, isEmpty);
      await bloc.close();
    },
  );
}
