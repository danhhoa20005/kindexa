import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/hn_tactile_button.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_otp_mapper.dart';
import 'package:school_mobile/features/pickups/data/repositories/pickup_repository_impl.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockOtpBloc extends MockBloc<TeacherPickupOtpEvent, TeacherPickupOtpState> implements TeacherPickupOtpBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const RequestPickupOtpParams(studentId: 's1', fullName: 'A', phone: '0901234567'));
  });

  group('PickupOtpMapper & PickupRepositoryImpl (Khoa 011f72c)', () {
    test(
      'searchStudents gọi GET /pickups/students-search với query search (không phải q) và parse masked pickers',
      () async {
        final client = _MockApiClient();
        when(
          () => client.get(
            '/pickups/students-search',
            query: {'search': 'An', 'page': 1},
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'success': true,
            'data': [
              {
                '_id': 's1',
                'fullName': 'Bé Minh An',
                'studentCode': 'HS01',
                'classroomId': 'c1',
                'className': 'Mầm 1',
                'emergencyContact': {'name': 'Mẹ Lan', 'relationship': 'Mẹ', 'phoneLast4': '5678'},
                'authorizedPickers': [
                  {
                    '_id': 'pk1',
                    'fullName': 'Ông Nội',
                    'relationship': 'Ông nội',
                    'phoneLast4': '9999',
                    'identityCardLast4': '1234',
                  },
                ],
              },
            ],
            'pagination': {'page': 1, 'limit': 10, 'total': 1, 'totalPages': 1},
          },
        );

        final repo = PickupRepositoryImpl(client);
        final res = await repo.searchStudents(search: 'An');
        final page = res.valueOrNull!;
        expect(page.items.length, 1);
        expect(page.items.first.emergencyPhoneLast4, '5678');
        expect(page.items.first.authorizedPickers.first.identityCardLast4, '1234');
      },
    );

    test('requestPickupOtp & verifyPickupOtp gọi đúng POST /pickups/pickup-otp và /:id/verify', () async {
      final client = _MockApiClient();
      when(() => client.post('/pickups/pickup-otp', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'success': true,
          'message': 'Đã gửi OTP',
          'data': {'challengeId': 'ch1', 'expiresAt': '2026-11-30T10:10:00Z', 'phoneLast4': '4321'},
        },
      );
      when(() => client.post('/pickups/pickup-otp/ch1/verify', body: {'otp': '654321'})).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            '_id': 'pr1',
            'studentId': 's1',
            'pickupDate': '2026-11-30',
            'status': 'scheduled',
            'authorizationMethod': 'otp',
            'picker': {'fullName': 'Chú Hùng', 'phone': '0909994321', 'relationship': 'Người thân'},
          },
        },
      );

      final repo = PickupRepositoryImpl(client);
      final challenge = (await repo.requestPickupOtp(
        const RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Hùng', phone: '0909994321'),
      )).valueOrNull!;
      expect(challenge.challengeId, 'ch1');
      expect(challenge.phoneLast4, '4321');

      final record = (await repo.verifyPickupOtp(challengeId: 'ch1', otp: '654321')).valueOrNull!;
      expect(record.status, 'scheduled');
      expect(record.authorizationMethod, 'otp');
    });

    test('PickupOtpMapper.requestOtpBody bỏ qua field rỗng tùy chọn', () {
      final body = PickupOtpMapper.requestOtpBody(
        const RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Hùng', phone: '0909994321'),
      );
      expect(body.containsKey('identityCardLast4'), isFalse);
      expect(body['studentId'], 's1');
    });
  });

  group('UseCase validation & TeacherPickupOtpBloc', () {
    test('chặn SĐT sai, CCCD cuối sai và OTP không đủ 6 chữ số trước khi gọi API', () async {
      final repo = _MockPickupRepo();
      final reqUc = RequestPickupOtp(repo);
      final verUc = VerifyPickupOtp(repo);

      expect(
        (await reqUc(const RequestPickupOtpParams(studentId: 's1', fullName: 'Hùng', phone: '12'))).failureOrNull,
        const ValidationFailure(code: 'PICKUP_OTP_PHONE_INVALID'),
      );
      expect(
        (await reqUc(
          const RequestPickupOtpParams(
            studentId: 's1',
            fullName: 'Hùng',
            phone: '0909994321',
            identityCardLast4: '12a',
          ),
        )).failureOrNull,
        const ValidationFailure(code: 'PICKUP_OTP_ID_LAST4_INVALID'),
      );
      expect(
        (await verUc(challengeId: 'ch1', otp: '123')).failureOrNull,
        const ValidationFailure(code: 'PICKUP_OTP_CODE_INVALID'),
      );
      verifyNever(() => repo.requestPickupOtp(any()));
      verifyNever(
        () => repo.verifyPickupOtp(
          challengeId: any(named: 'challengeId'),
          otp: any(named: 'otp'),
        ),
      );
    });

    blocTest<TeacherPickupOtpBloc, TeacherPickupOtpState>(
      'luồng 2 bước gửi OTP → xác minh OTP trả về PickupRecord scheduled',
      build: () {
        final repo = _MockPickupRepo();
        when(() => repo.requestPickupOtp(any()))
            .thenAnswer((_) async => const Result.success(PickupOtpChallenge(challengeId: 'ch1', phoneLast4: '4321')));
        when(() => repo.verifyPickupOtp(challengeId: 'ch1', otp: '123456')).thenAnswer(
          (_) async => const Result.success(
            PickupRecord(
              id: 'pr1',
              studentId: 's1',
              pickupDate: '2026-11-30',
              picker: PickerInfo(fullName: 'Chú Hùng'),
              status: 'scheduled',
              authorizationMethod: 'otp',
            ),
          ),
        );
        return TeacherPickupOtpBloc(
          searchStudents: SearchPickupStudents(repo),
          requestOtp: RequestPickupOtp(repo),
          verifyOtp: VerifyPickupOtp(repo),
          debounceDuration: Duration.zero,
        );
      },
      act: (bloc) async {
        bloc.add(const TeacherPickupOtpStudentSelected(PickupStudentSearchItem(id: 's1', fullName: 'Bé An')));
        bloc.add(
          const TeacherPickupOtpRequested(
            RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Hùng', phone: '0909994321'),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TeacherPickupOtpVerified('123456'));
      },
      verify: (bloc) {
        expect(bloc.state.verifiedRecord?.id, 'pr1');
        expect(bloc.state.verifiedRecord?.authorizationMethod, 'otp');
      },
    );

    testWidgets('TeacherPickupOtpSheet hiển thị bước nhập 6 số OTP khi đã có challenge', (tester) async {
      final bloc = _MockOtpBloc();
      when(() => bloc.state).thenReturn(
        const TeacherPickupOtpState(
          selectedStudent: PickupStudentSearchItem(id: 's1', fullName: 'Bé An'),
          requestStatus: SubmitStatus.success,
          challenge: PickupOtpChallenge(challengeId: 'ch1', phoneLast4: '4321'),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<TeacherPickupOtpBloc>.value(value: bloc, child: const TeacherPickupOtpSheet()),
          ),
        ),
      );
      expect(find.textContaining('4321'), findsOneWidget);
      expect(find.text('Xác minh OTP'), findsOneWidget);
      expect(find.textContaining('chỉ tạo lịch đón hộ'), findsOneWidget);
    });

    blocTest<TeacherPickupOtpBloc, TeacherPickupOtpState>(
      'T-R07-01: phân trang tìm kiếm học sinh và giữ trạng thái lỗi tìm kiếm',
      build: () {
        final repo = _MockPickupRepo();
        when(
          () => repo.searchStudents(
            search: 'An',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupStudentSearchPage(
              items: [PickupStudentSearchItem(id: 's1', fullName: 'Bé An 1')],
              page: 1,
              total: 2,
              totalPages: 2,
            ),
          ),
        );
        when(
          () => repo.searchStudents(
            search: 'An',
            page: 2,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupStudentSearchPage(
              items: [
                PickupStudentSearchItem(id: 's1', fullName: 'Bé An 1'),
                PickupStudentSearchItem(id: 's2', fullName: 'Bé An 2'),
              ],
              page: 2,
              total: 2,
              totalPages: 2,
            ),
          ),
        );
        return TeacherPickupOtpBloc(
          searchStudents: SearchPickupStudents(repo),
          requestOtp: RequestPickupOtp(repo),
          verifyOtp: VerifyPickupOtp(repo),
          debounceDuration: Duration.zero,
        );
      },
      act: (bloc) async {
        bloc.add(const TeacherPickupOtpSearchChanged('An'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TeacherPickupOtpSearchNextPage());
      },
      wait: const Duration(milliseconds: 20),
      verify: (bloc) {
        expect(bloc.state.searchResults.map((e) => e.id), ['s1', 's2']);
        expect(bloc.state.hasMoreSearchResults, isFalse);
      },
    );

    blocTest<TeacherPickupOtpBloc, TeacherPickupOtpState>(
      'T-R07-02: timeout khi verify OTP chuyển unknownOutcome=true và khóa đổi học sinh khi đang bận',
      build: () {
        final repo = _MockPickupRepo();
        when(() => repo.verifyPickupOtp(challengeId: 'ch1', otp: '123456'))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
        return TeacherPickupOtpBloc(
          searchStudents: SearchPickupStudents(repo),
          requestOtp: RequestPickupOtp(repo),
          verifyOtp: VerifyPickupOtp(repo),
          debounceDuration: Duration.zero,
        );
      },
      seed: () => const TeacherPickupOtpState(
        selectedStudent: PickupStudentSearchItem(id: 's1', fullName: 'Bé An'),
        challenge: PickupOtpChallenge(challengeId: 'ch1', phoneLast4: '4321'),
      ),
      act: (bloc) => bloc.add(const TeacherPickupOtpVerified('123456')),
      verify: (bloc) {
        expect(bloc.state.unknownOutcome, isTrue);
        expect(bloc.state.verifiedRecord, isNull);
      },
    );

    blocTest<TeacherPickupOtpBloc, TeacherPickupOtpState>(
      'T-R07-03: challenge đã hết hạn bị chặn ngay ở client, không gọi verifyPickupOtp',
      build: () {
        final repo = _MockPickupRepo();
        return TeacherPickupOtpBloc(
          searchStudents: SearchPickupStudents(repo),
          requestOtp: RequestPickupOtp(repo),
          verifyOtp: VerifyPickupOtp(repo),
          now: () => DateTime(2026, 12, 1, 12, 0, 5),
        );
      },
      seed: () => TeacherPickupOtpState(
        selectedStudent: const PickupStudentSearchItem(id: 's1', fullName: 'Bé An'),
        challenge: PickupOtpChallenge(
          challengeId: 'ch1',
          phoneLast4: '4321',
          expiresAt: DateTime(2026, 12, 1, 12, 0, 0),
        ),
      ),
      act: (bloc) => bloc.add(const TeacherPickupOtpVerified('123456')),
      verify: (bloc) {
        expect(bloc.state.isExpired, isTrue);
        expect(bloc.state.actionFailure, const ValidationFailure(code: 'PICKUP_OTP_EXPIRED'));
      },
    );

    testWidgets('T-R07-01/03: hiển thị lỗi tìm kiếm có nút Thử lại và đếm ngược OTP tự khóa nút khi hết hạn', (
      tester,
    ) async {
      final repo = _MockPickupRepo();
      when(
        () => repo.searchStudents(
          search: any(named: 'search'),
          page: any(named: 'page'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      var fakeNow = DateTime(2026, 12, 1, 12, 0, 0);
      final realBloc = TeacherPickupOtpBloc(
        searchStudents: SearchPickupStudents(repo),
        requestOtp: RequestPickupOtp(repo),
        verifyOtp: VerifyPickupOtp(repo),
        now: () => fakeNow,
        debounceDuration: Duration.zero,
      );

      realBloc.add(const TeacherPickupOtpSearchChanged('An'));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<TeacherPickupOtpBloc>(
              create: (_) => realBloc,
              child: TeacherPickupOtpSheet(now: () => fakeNow),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Thử lại'), findsOneWidget);

      // Chuyển sang bước verify qua sự kiện BLoC thật với challenge còn 2 giây.
      when(() => repo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          PickupOtpChallenge(
            challengeId: 'ch1',
            phoneLast4: '4321',
            expiresAt: fakeNow.add(const Duration(seconds: 2)),
          ),
        ),
      );
      realBloc
        ..add(const TeacherPickupOtpStudentSelected(PickupStudentSearchItem(id: 's1', fullName: 'Bé An')))
        ..add(
          const TeacherPickupOtpRequested(
            RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Hùng', phone: '0909994321'),
          ),
        );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('00:02'), findsOneWidget);

      fakeNow = fakeNow.add(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.textContaining('OTP đã hết hạn'), findsOneWidget);
      final verifyBtn = tester.widget<HnTactileButton>(
        find.ancestor(of: find.text('Xác minh OTP'), matching: find.byType(HnTactileButton)),
      );
      expect(verifyBtn.onPressed, isNull);
    });

    test('TeacherPickupOtpBloc debounce 300ms gộp nhiều lần gõ nhanh thành 1 request', () async {
      final repo = _MockPickupRepo();
      when(
        () => repo.searchStudents(
          search: any(named: 'search'),
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(PickupStudentSearchPage(items: [], page: 1, total: 0, totalPages: 1)),
      );

      final bloc = TeacherPickupOtpBloc(
        searchStudents: SearchPickupStudents(repo),
        requestOtp: RequestPickupOtp(repo),
        verifyOtp: VerifyPickupOtp(repo),
        debounceDuration: const Duration(milliseconds: 80),
      );
      bloc
        ..add(const TeacherPickupOtpSearchChanged('A'))
        ..add(const TeacherPickupOtpSearchChanged('An'))
        ..add(const TeacherPickupOtpSearchChanged('Anh'));
      await Future<void>.delayed(const Duration(milliseconds: 140));

      verify(
        () => repo.searchStudents(
          search: 'Anh',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
      verifyNever(
        () => repo.searchStudents(
          search: 'A',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      );
      await bloc.close();
    });

    testWidgets('TeacherPickupOtpVerifyStep tạm dừng ticker khi paused và đồng bộ lại khi resumed', (tester) async {
      final repo = _MockPickupRepo();
      var fakeNow = DateTime(2026, 12, 1, 12, 0, 0);
      final bloc = TeacherPickupOtpBloc(
        searchStudents: SearchPickupStudents(repo),
        requestOtp: RequestPickupOtp(repo),
        verifyOtp: VerifyPickupOtp(repo),
        now: () => fakeNow,
        debounceDuration: Duration.zero,
      );
      when(() => repo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          PickupOtpChallenge(
            challengeId: 'ch-bg',
            phoneLast4: '4321',
            expiresAt: fakeNow.add(const Duration(seconds: 10)),
          ),
        ),
      );
      bloc
        ..add(const TeacherPickupOtpStudentSelected(PickupStudentSearchItem(id: 's1', fullName: 'Bé An')))
        ..add(
          const TeacherPickupOtpRequested(
            RequestPickupOtpParams(studentId: 's1', fullName: 'Chú Hùng', phone: '0909994321'),
          ),
        );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<TeacherPickupOtpBloc>(
              create: (_) => bloc,
              child: TeacherPickupOtpSheet(now: () => fakeNow),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('00:10'), findsOneWidget);

      // Paused theo đúng vòng đời Flutter → ticker dừng; resumed sau khi hết hạn cập nhật ngay.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      fakeNow = fakeNow.add(const Duration(seconds: 12));
      await tester.pump(const Duration(seconds: 2));
      expect(bloc.state.isExpired, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(bloc.state.isExpired, isTrue);
    });
  });
}
