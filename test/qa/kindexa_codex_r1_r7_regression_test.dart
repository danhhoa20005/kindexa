// Bộ kiểm thử hồi quy chính thức kế thừa từ phiên rà soát Codex (15/12/2026):
// Bao phủ trọn vẹn 7 tình huống nghiệp vụ R1–R7 (học phí hàng loạt, khôi phục OTP đón hộ, danh bạ chat)
// cùng các biên mạng chậm/phản hồi cũ đến muộn, mốc hết hạn (<, ==, >) và danh bạ 51–101 liên hệ.
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/features/accounting_ops/data/datasources/accounting_tuition_datasource.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_inputs.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/tuition_ops_entities.dart';
import 'package:school_mobile/features/accounting_ops/domain/repositories/accounting_ops_repository.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_tuition_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/tuition_bulk_sheet.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_contacts_page.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_otp_mapper.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockAccountingOpsRepo extends Mock implements AccountingOpsRepository {}

const _dec2026 = AccountingMonth(year: 2026, month: 12);
const _classA = FinanceClassroom(id: 'cls-a', name: 'Lớp Mầm 1');
const _classB = FinanceClassroom(id: 'cls-b', name: 'Lớp Chồi 2');

const _openPeriod = AccountingPeriodInfo(month: '2026-12', status: 'open');

class _FakePickupRepo extends Mock implements PickupRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Future<void> _setViewport(WidgetTester tester, {double width = 420, double height = 1200}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _cleanupWidgetTest(WidgetTester tester, [List<BlocBase<Object?>> blocs = const []]) async {
  clearLucianPopupToasts();
  await tester.pumpWidget(const SizedBox.shrink());
  for (final b in blocs) {
    unawaited(b.close());
  }
  await tester.pump();
}

Widget _buildHarness(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: navigator!,
    ),
    home: Scaffold(body: child),
  );
}

void _stubDefaultTuitionRepo(_MockAccountingOpsRepo repo, {AccountingPeriodInfo period = _openPeriod}) {
  when(() => repo.getAccountingPeriod(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => Result.success(period));
  when(() => repo.getFinanceClassrooms(cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([_classA, _classB]));
  when(
    () => repo.getInvoices(
      periodKey: any(named: 'periodKey'),
      classroomId: any(named: 'classroomId'),
      status: any(named: 'status'),
      search: any(named: 'search'),
      page: any(named: 'page'),
      limit: any(named: 'limit'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => const Result.success(InvoicePageData(items: [], total: 0)));
  when(
    () => repo.getDebtReport(
      periodKey: any(named: 'periodKey'),
      classroomId: any(named: 'classroomId'),
      page: any(named: 'page'),
      limit: any(named: 'limit'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer(
    (_) async => const Result.success(DebtReportData(items: [], totalInvoices: 0, totalDebt: 0, overdueDebt: 0)),
  );
  when(() => repo.getFeeSchedules(any(), cancellation: any(named: 'cancellation')))
      .thenAnswer((_) async => const Result.success([]));
  when(
    () => repo.getRefundRequests(
      invoiceId: any(named: 'invoiceId'),
      cancellation: any(named: 'cancellation'),
    ),
  ).thenAnswer((_) async => const Result.success([]));
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(
      const BulkTuitionInput(
        period: '12-2026',
        tuitionBase: 3200000,
        mealFee: 1100000,
        busFee: 0,
        extraFee: 0,
        discount: 0,
        dueDateKey: '2026-12-25',
      ),
    );
  });

  group('BulkTuitionSheet two-step preview & creation safety', () {
    testWidgets('R1 - Giữ đúng phạm vi đã xem trước khi lập học phí & chặn tạo trái đầu vào đã duyệt', (tester) async {
      await _setViewport(tester, width: 420, height: 1300);

      final repo = _MockAccountingOpsRepo();
      _stubDefaultTuitionRepo(repo);
      when(() => repo.previewBulkTuition(any())).thenAnswer(
        (_) async => const Result.success(
          BulkTuitionPreview(
            period: '12-2026',
            perStudent: 4300000,
            studentCount: 24,
            existingCount: 2,
            totalAmount: 93780000,
            mealCreditPeriod: '11-2026',
            mealCreditStudents: 5,
            totalMealCreditDeduction: 820000,
            canCreate: true,
            byClass: [
              BulkPreviewClassStat(classroomId: 'cls-b', name: 'Lớp Chồi 2', studentCount: 24, existingCount: 2),
            ],
          ),
        ),
      );
      when(() => repo.createBulkTuition(any())).thenAnswer((_) async => const Result.success('Đã lập 22 hóa đơn'));

      final bloc = AccountantTuitionBloc(repo, initialMonth: _dec2026)..add(const AccountantTuitionStarted());

      await tester.pumpWidget(
        _buildHarness(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () =>
                  showBulkTuitionSheet(ctx, bloc: bloc, month: _dec2026, classrooms: const [_classA, _classB]),
              child: const Text('OpenBulkNormal'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenBulkNormal'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(SwitchListTile)));
      await tester.tap(find.text(l10n.acctScopeByClass));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lớp Chồi 2'));
      await tester.tap(find.text('Lớp Chồi 2'));
      await tester.pumpAndSettle();

      final previewFinder = find.text(l10n.acctStep1PreviewBtn);
      await tester.ensureVisible(previewFinder);
      await tester.tap(previewFinder);
      await tester.pumpAndSettle();

      expect(find.text(l10n.acctPreviewResultHeader), findsOneWidget);
      final preview = verify(() => repo.previewBulkTuition(captureAny())).captured.last as BulkTuitionInput;
      expect(preview.classroomId, 'cls-b');
      expect(preview.applyToAll, false);

      // Đổi sang Toàn trường mà chưa Xem trước lại -> nút Bước 2 phải ẩn và BLoC cũng từ chối nếu ép gửi khác đầu vào.
      await tester.ensureVisible(find.text(l10n.acctScopeWholeSchool));
      await tester.tap(find.text(l10n.acctScopeWholeSchool));
      await tester.pumpAndSettle();

      final createFinder = find.text(l10n.acctStep2ConfirmCreateBtn(22));
      expect(createFinder, findsNothing);

      bloc.add(
        const AccountantTuitionBulkCreated(
          BulkTuitionInput(
            applyToAll: true,
            period: '12-2026',
            tuitionBase: 3200000,
            mealFee: 1100000,
            busFee: 0,
            extraFee: 0,
            discount: 0,
            dueDateKey: '2026-12-25',
          ),
        ),
      );
      await tester.pump();
      verifyNever(() => repo.createBulkTuition(any()));
      await _cleanupWidgetTest(tester, [bloc]);
    });
  });

  test(
    'R2 - Xung đột 409 không xác định hoặc tắt khấu trừ tiền ăn không được tự động lập riêng từng hóa đơn',
    () async {
      final api = _MockApiClient();
      const input = BulkTuitionInput(
        period: '12-2026',
        classroomId: 'cls-b',
        tuitionBase: 2000000,
        mealFee: 600000,
        busFee: 0,
        extraFee: 0,
        discount: 0,
        dueDateKey: '2026-12-25',
        deductPriorMeal: false,
      );
      when(() => api.post('/finance/tuition/bulk', body: any(named: 'body')))
          .thenThrow(const AppException(ConflictFailure()));
      when(() => api.post('/finance/tuition/bulk/preview', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {
            'canCreate': false,
            'studentCredits': [
              {'studentId': 'syntheticA', 'hasExistingInvoice': false},
              {'studentId': 'syntheticB', 'hasExistingInvoice': false},
            ],
          },
        },
      );
      when(
        () => api.get(
          '/finance/invoices',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': <Object?>[],
          'pagination': {'page': 1, 'total': 0, 'totalPages': 1, 'limit': 300},
        },
      );
      final bodies = <Object?>[];
      when(() => api.post('/finance/tuition', body: any(named: 'body'))).thenAnswer((i) async {
        bodies.add(i.namedArguments[#body]);
        return {'success': true};
      });
      await expectLater(
        AccountingTuitionDatasource(api).createBulkTuition(input),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<ConflictFailure>())),
      );
      expect(bodies.length, 0, reason: 'Không tự gửi POST hóa đơn đơn lẻ');
    },
  );

  test('R3 - Tôn trọng kết quả xem trước không cho lập', () {
    final p = TuitionOpsMapper.bulkPreviewFromJson({
      'period': '12-2026',
      'studentCount': 10,
      'existingCount': 0,
      'totalAmount': 1000,
      'perStudent': 100,
      'canCreate': false,
    });
    expect(p.hasCreatableStudents, isFalse);
  });

  test('R4 - Không khôi phục yêu cầu đón hộ thiếu hạn và kiểm tra sát mốc trước hạn / đúng hạn / sau hạn', () {
    TeacherPickupOtpSessionMemory.clear();
    addTearDown(TeacherPickupOtpSessionMemory.clear);
    const student = PickupStudentSearchItem(id: 's1', fullName: 'Mẫu A');
    final missingExpiry = PickupOtpMapper.challenge({
      'data': {'challengeId': 'sample'},
    });
    TeacherPickupOtpSessionMemory.save(student, missingExpiry);
    expect(TeacherPickupOtpSessionMemory.readUnexpired('s1'), isNull);
    expect(TeacherPickupOtpSessionMemory.latestUnexpired(now: DateTime.now().add(const Duration(days: 1))), isNull);

    final deadline = DateTime.utc(2026, 12, 15, 10, 0, 0);
    TeacherPickupOtpSessionMemory.save(
      student,
      PickupOtpChallenge(challengeId: 'timed', expiresAt: deadline),
      now: deadline.subtract(const Duration(minutes: 5)),
    );
    expect(
      TeacherPickupOtpSessionMemory.readUnexpired('s1', now: deadline.subtract(const Duration(seconds: 1))),
      isNotNull,
    );
    expect(TeacherPickupOtpSessionMemory.readUnexpired('s1', now: deadline), isNull);
    expect(TeacherPickupOtpSessionMemory.latestUnexpired(now: deadline.add(const Duration(seconds: 1))), isNull);
  });

  testWidgets('R5 - Khôi phục bảng sau timeout cần giữ cảnh báo chờ đối soát & chặn gửi lặp OTP mù', (tester) async {
    TeacherPickupOtpSessionMemory.clear();
    addTearDown(TeacherPickupOtpSessionMemory.clear);
    final repo = _FakePickupRepo();
    when(() => repo.verifyPickupOtp(challengeId: 'sample', otp: '123456'))
        .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    TeacherPickupOtpBloc make() => TeacherPickupOtpBloc(
      searchStudents: SearchPickupStudents(repo),
      requestOtp: RequestPickupOtp(repo),
      verifyOtp: VerifyPickupOtp(repo),
    );
    final first = make();
    const student = PickupStudentSearchItem(id: 's1', fullName: 'Mẫu A');
    final challenge = PickupOtpChallenge(
      challengeId: 'sample',
      expiresAt: DateTime.now().add(const Duration(minutes: 8)),
    );
    await _setViewport(tester, width: 420, height: 1300);
    await tester.pumpWidget(_buildHarness(BlocProvider.value(value: first, child: const TeacherPickupOtpSheet())));
    await tester.pump();
    first.add(TeacherPickupOtpChallengeRestored(student: student, challenge: challenge));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    first.add(const TeacherPickupOtpVerified('123456'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(first.state.unknownOutcome, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(first.close());
    await tester.pump();

    final cache = TeacherPickupOtpSessionMemory.readUnexpired(student.id);
    expect(cache, isNotNull);
    final next = make();
    next.add(TeacherPickupOtpChallengeRestored(student: cache!.student, challenge: cache.challenge));
    await tester.pump();
    expect(next.state.isWaitingOtp, isTrue);
    expect(next.state.unknownOutcome, isTrue, reason: 'Trạng thái của yêu cầu trước khi đóng bảng phải được giữ lại');

    // Gửi lặp OTP khi đang chờ đối soát không được gọi lại API verifyPickupOtp.
    next.add(const TeacherPickupOtpVerified('123456'));
    await tester.pump();
    verify(() => repo.verifyPickupOtp(challengeId: 'sample', otp: '123456')).called(1);
    unawaited(next.close());
    await tester.pump();
  });

  testWidgets('R6 - Tìm giáo viên của con thứ hai không được ẩn cả kết quả lẫn nút bỏ lọc', (tester) async {
    final auth = _MockAuthBloc();
    when(() => auth.state).thenReturn(const AuthState());
    final api = _MockApiClient();
    const a = {'userId': 'u1', 'studentId': 's1', 'studentName': 'Bé A', 'fullName': 'Cô Mai'};
    const b = {'userId': 'u2', 'studentId': 's2', 'studentName': 'Bé B', 'fullName': 'Cô Lan'};
    when(
      () => api.get(
        '/chat/contacts',
        query: any(named: 'query'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((i) async {
      final query = i.namedArguments[#query] as Map;
      return {
        'data': query['search'] == 'Lan' ? [b] : [a, b],
      };
    });
    final repo = ChatRepositoryImpl(api);
    final bloc = ChatContactsBloc(GetChatContacts(repo), OpenConversation(repo), searchDebounce: Duration.zero)
      ..add(const ChatContactsStarted());
    await tester.pumpWidget(
      _buildHarness(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: BlocProvider.value(value: bloc, child: const ChatContactsView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(ChatContactsView)));
    await tester.tap(find.text('Bé A').first);
    await tester.pumpAndSettle();
    expect(bloc.state.studentFilter, 'Bé A');
    await tester.enterText(find.byType(TextField), 'Lan');
    await tester.pumpAndSettle();
    expect(bloc.state.contacts.single.studentName, 'Bé B');
    final canClear = find.text(l10n.rdChatFilterAllChildren).evaluate().isNotEmpty;
    final canSee = bloc.state.visible.any((c) => c.studentId == 's2');
    expect(canClear || canSee, isTrue, reason: 'Không còn lối bỏ lọc ngay tại kết quả tìm kiếm');

    // Chạm nút bỏ lọc ngay tại màn hình phải hiển thị lại Cô Lan của Bé B.
    await tester.tap(find.text(l10n.rdChatFilterAllChildren).first);
    await tester.pumpAndSettle();
    expect(bloc.state.visible.map((c) => c.studentId), ['s2']);
    await _cleanupWidgetTest(tester, [bloc]);
  });

  test('R7 - Danh bạ theo lớp tải đủ 51 và 101 liên hệ qua phân trang & gộp không trùng', () async {
    for (final totalCount in [51, 101]) {
      final api = _MockApiClient();
      final totalPages = (totalCount / 50).ceil();
      when(
        () => api.get(
          '/chat/contacts',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((i) async {
        final query = i.namedArguments[#query] as Map;
        final page = (query['page'] as int?) ?? 1;
        final start = (page - 1) * 50 + 1;
        final end = (page * 50) > totalCount ? totalCount : (page * 50);
        return {
          'data': [
            for (int j = start; j <= end; j++)
              {
                'studentId': 's$j',
                'userId': 'u$j',
                'studentName': 'Học sinh $j',
                'fullName': 'Phụ huynh $j',
                'className': j == totalCount ? 'Lớp Cuối' : 'Lớp Đầu',
              },
          ],
          'pagination': {'page': page, 'limit': 50, 'totalPages': totalPages, 'total': totalCount},
        };
      });
      final repo = ChatRepositoryImpl(api);
      final bloc = ChatContactsBloc(GetChatContacts(repo), OpenConversation(repo), searchDebounce: Duration.zero);
      final loaded = bloc.stream.firstWhere((s) => s.lastUpdated != null);
      bloc.add(const ChatContactsStarted());
      final state = await loaded;
      await bloc.close();
      expect(state.contacts.length, totalCount);
      expect(
        state.availableClasses,
        contains('Lớp Cuối'),
        reason: 'Bộ lọc lớp phải bao phủ cả trang cuối ($totalCount)',
      );
    }
  });

  test('R1b & R6b - Chặn kết quả xem trước cũ trả về muộn và phân biệt hai bé trùng tên theo studentId', () async {
    final repo = _MockAccountingOpsRepo();
    _stubDefaultTuitionRepo(repo);
    final firstCompleter = Completer<Result<BulkTuitionPreview>>();
    const inputA = BulkTuitionInput(
      classroomId: 'cls-a',
      period: '12-2026',
      tuitionBase: 3000000,
      mealFee: 1000000,
      busFee: 0,
      extraFee: 0,
      discount: 0,
      dueDateKey: '2026-12-25',
    );
    const inputB = BulkTuitionInput(
      classroomId: 'cls-b',
      period: '12-2026',
      tuitionBase: 3200000,
      mealFee: 1100000,
      busFee: 0,
      extraFee: 0,
      discount: 0,
      dueDateKey: '2026-12-25',
    );
    when(() => repo.previewBulkTuition(inputA)).thenAnswer((_) => firstCompleter.future);
    when(() => repo.previewBulkTuition(inputB)).thenAnswer(
      (_) async => const Result.success(
        BulkTuitionPreview(
          period: '12-2026',
          perStudent: 4300000,
          studentCount: 15,
          existingCount: 0,
          totalAmount: 64500000,
          mealCreditPeriod: '11-2026',
          mealCreditStudents: 0,
          totalMealCreditDeduction: 0,
          canCreate: true,
        ),
      ),
    );
    final tuitionBloc = AccountantTuitionBloc(repo, initialMonth: _dec2026)..add(const AccountantTuitionStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    tuitionBloc
      ..add(const AccountantTuitionBulkPreviewed(inputA))
      ..add(const AccountantTuitionBulkPreviewed(inputB));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    firstCompleter.complete(
      const Result.success(
        BulkTuitionPreview(
          period: '12-2026',
          perStudent: 4000000,
          studentCount: 99,
          existingCount: 0,
          totalAmount: 396000000,
          mealCreditPeriod: '11-2026',
          mealCreditStudents: 0,
          totalMealCreditDeduction: 0,
          canCreate: true,
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(tuitionBloc.state.bulkPreviewInput, inputB);
    expect(tuitionBloc.state.bulkPreview?.studentCount, 15);
    await tuitionBloc.close();

    // R6b: Phụ huynh có 2 bé trùng tên "Bé An" ở 2 lớp khác nhau được phân biệt rõ theo studentId.
    const contactsState = ChatContactsState(
      contacts: [
        ChatContact(userId: 't1', fullName: 'Cô Mai', studentId: 'stu-1', studentName: 'Bé An', className: 'Mầm 1'),
        ChatContact(userId: 't2', fullName: 'Cô Lan', studentId: 'stu-2', studentName: 'Bé An', className: 'Chồi 2'),
      ],
      studentFilter: 'Bé An',
      studentIdFilter: 'stu-2',
    );
    expect(contactsState.availableStudentOptions.map((o) => o.label).toSet().length, 2);
    expect(contactsState.visible.map((c) => c.userId), ['t2']);
  });
}
