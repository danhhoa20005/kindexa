import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/pages/profile_request_form_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockProfileRepo extends Mock implements ProfileRequestRepository {}

const _childA = StudentSummary(id: 's1', fullName: 'Bé An', className: 'Mầm 1');
const _childB = StudentSummary(id: 's2', fullName: 'Bé Bình', className: 'Chồi 1');

const _detailA = StudentDetail(
  summary: _childA,
  address: 'Số 10 Nhà Bé An',
  bloodType: 'O+',
  allergies: ['Tôm — Sốc phản vệ'],
  allergyItems: [StudentAllergyItem(allergen: 'Tôm', severity: 'severe', note: 'Sốc phản vệ')],
  diseaseNote: 'Hen suyễn · Khó thở khi lạnh · Ventolin',
  diseaseInfo: StudentDiseaseInfo(name: 'Hen suyễn', description: 'Khó thở khi lạnh', medication: 'Ventolin'),
  emergencyContactName: 'Mẹ Bé An',
  emergencyContactPhone: '0901111111',
  authorizedPickers: [
    AuthorizedPicker(
      id: 'picker-a1',
      fullName: 'Chị Mẹ Bé An',
      phone: '0901111111',
      relationship: 'Mẹ',
      hasIdentityCard: true,
      photoUrl: 'https://cdn.example.com/a1.jpg',
      vehicleType: 'Xe máy',
      vehiclePlate: '29A1-12345',
    ),
  ],
);

void main() {
  late _MockStudentRepo studentRepo;
  late _MockProfileRepo profileRepo;

  setUp(() {
    studentRepo = _MockStudentRepo();
    profileRepo = _MockProfileRepo();
    when(() => studentRepo.getMyChildren(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([_childA, _childB]));
    when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success(_detailA));
  });

  Widget buildApp(ChildSelectorBloc childBloc, ProfileRequestFormBloc formBloc, {Widget? home}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<ChildSelectorBloc>(create: (_) => childBloc),
          BlocProvider<ProfileRequestFormBloc>(create: (_) => formBloc),
        ],
        child: home ?? const ProfileRequestFormView(),
      ),
    );
  }

  testWidgets('Phụ huynh đọc được các lựa chọn hồ sơ ở 320 px, chữ 200%', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
    final formBloc = ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );
    await tester.pumpWidget(buildApp(childBloc, formBloc));
    await tester.pumpAndSettle();
    final bloodType = find.text('O+');
    await tester.ensureVisible(bloodType);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(bloodType, findsOneWidget);
  });

  testWidgets('P1-11 SAFETY: chuyển sang Bé B khi prefill Bé B lỗi phải xóa sạch dữ liệu Bé A', (tester) async {
    when(() => studentRepo.getStudentDetail('s2', cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.failure(NetworkFailure()));

    final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
    final formBloc = ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );
    await tester.pumpWidget(buildApp(childBloc, formBloc));
    await tester.pumpAndSettle();

    expect(find.text('Số 10 Nhà Bé An'), findsOneWidget);
    expect(find.text('Tôm'), findsOneWidget);
    expect(find.text('Hen suyễn'), findsOneWidget);

    // Chuyển sang Bé B (tải hồ sơ gốc thất bại) -> mọi trường phải được xóa trắng ngay lập tức.
    childBloc.add(const ChildSelected('s2'));
    await tester.pumpAndSettle();

    expect(find.text('Số 10 Nhà Bé An'), findsNothing);
    expect(find.text('Tôm'), findsNothing);
    expect(find.text('Hen suyễn'), findsNothing);
    expect(find.text('Chị Mẹ Bé An'), findsNothing);
    expect(find.text('Mẹ Bé An'), findsNothing);
    expect(find.textContaining('Không tải được hồ sơ hiện tại'), findsOneWidget);
  });

  testWidgets('P1-01 SAFETY: sửa biển số người đón giữ nguyên _id/photoURL và không hạ severity dị ứng nặng', (
    tester,
  ) async {
    Map<String, Object?>? submittedChanges;
    when(
      () => profileRepo.createRequest(
        studentId: 's1',
        changes: any(named: 'changes'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) async {
      submittedChanges = inv.namedArguments[#changes] as Map<String, Object?>;
      return const Result.success(ProfileChangeRequest(id: 'r1', studentId: 's1', studentName: 'Bé An'));
    });

    final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
    final formBloc = ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );
    await tester.pumpWidget(buildApp(childBloc, formBloc));
    await tester.pumpAndSettle();

    // Cuộn tới trường biển số xe và chỉnh sửa.
    final listScrollable = find.byType(Scrollable).first;
    final plateField = find.widgetWithText(TextField, 'Biển số xe');
    await tester.scrollUntilVisible(plateField, 250, scrollable: listScrollable);
    await tester.enterText(plateField, '30g-88888');
    await tester.pump();

    final submitBtn = find.text('Gửi yêu cầu duyệt');
    await tester.scrollUntilVisible(submitBtn, 250, scrollable: listScrollable);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // STT 19.3: Mở bảng xem trước, chưa gọi API trước khi bấm xác nhận.
    expect(find.text('Xem lại thông tin đề nghị sửa'), findsOneWidget);
    expect(submittedChanges, isNull);

    await tester.tap(find.text('Xác nhận gửi yêu cầu'));
    await tester.pumpAndSettle();

    expect(submittedChanges, isNotNull);
    expect(submittedChanges!.keys, ['authorizedPickers']);
    expect(submittedChanges!['authorizedPickers'], [
      {
        '_id': 'picker-a1',
        'fullName': 'Chị Mẹ Bé An',
        'phone': '0901111111',
        'relationship': 'Mẹ',
        'photoURL': 'https://cdn.example.com/a1.jpg',
        'vehicleType': 'Xe máy',
        'vehiclePlate': '30G-88888',
        'isActive': true,
      },
    ]);
  });

  testWidgets('STT 19.2-19.3: hiển thị đủ trường PARENT_CHANGE_FIELDS, đối chiếu preview và giữ dữ liệu nếu gửi lỗi', (
    tester,
  ) async {
    when(
      () => profileRepo.createRequest(
        studentId: 's1',
        changes: any(named: 'changes'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));

    final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
    final formBloc = ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );
    await tester.pumpWidget(buildApp(childBloc, formBloc));
    await tester.pumpAndSettle();

    expect(find.text('Họ và tên bé'), findsOneWidget);
    expect(find.text('Ngày sinh'), findsOneWidget);
    expect(find.text('Giới tính'), findsOneWidget);
    expect(find.text('Quốc tịch'), findsOneWidget);
    expect(find.text('Dân tộc'), findsOneWidget);
    expect(find.text('Nơi sinh'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Họ và tên bé'), 'Bé Nguyễn An');
    await tester.enterText(find.widgetWithText(TextField, 'Nơi sinh'), 'Đà Nẵng');
    await tester.pump();

    final listScrollable = find.byType(Scrollable).first;
    final submitBtn = find.text('Gửi yêu cầu duyệt');
    await tester.scrollUntilVisible(submitBtn, 250, scrollable: listScrollable);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Xem lại thông tin đề nghị sửa'), findsOneWidget);
    expect(find.text('Bé An → Bé Nguyễn An'), findsOneWidget);
    expect(find.text('Chưa cập nhật → Đà Nẵng'), findsOneWidget);

    await tester.tap(find.text('Xác nhận gửi yêu cầu'));
    await tester.pumpAndSettle();

    // Khi gửi lỗi mạng, dữ liệu trên form phải được bảo toàn nguyên vẹn.
    expect(find.text('Bé Nguyễn An'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
  });

  testWidgets('P2-18 PopScope: hỏi xác nhận khi có thay đổi chưa lưu và cho thoát khi người dùng đồng ý', (
    tester,
  ) async {
    final childBloc = ChildSelectorBloc(GetMyChildren(studentRepo))..add(const ChildSelectorStarted());
    final formBloc = ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );
    await tester.pumpWidget(
      buildApp(
        childBloc,
        formBloc,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider<ChildSelectorBloc>.value(value: childBloc),
                        BlocProvider<ProfileRequestFormBloc>.value(value: formBloc),
                      ],
                      child: const ProfileRequestFormView(),
                    ),
                  ),
                ),
                child: const Text('Mở form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mở form'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileRequestFormView), findsOneWidget);

    // Sửa địa chỉ để form ở trạng thái dirty.
    await tester.enterText(find.widgetWithText(TextField, 'Địa chỉ'), 'Địa chỉ mới chưa lưu');
    await tester.pump();

    // Bấm nút back trên AppBar -> hiện dialog xác nhận bỏ thay đổi.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    expect(find.text('Các thay đổi bạn vừa nhập sẽ bị mất.'), findsOneWidget);

    // Bấm Hủy -> ở lại form.
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileRequestFormView), findsOneWidget);

    // Bấm back lần nữa và xác nhận Bỏ thay đổi -> thoát khỏi form.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileRequestFormView), findsNothing);
    expect(find.text('Mở form'), findsOneWidget);
  });
}
