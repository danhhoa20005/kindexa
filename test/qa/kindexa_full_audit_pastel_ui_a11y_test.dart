// Bộ kiểm thử hồi quy cho đợt rà soát giao diện Pastel, tương phản WCAG, vòng đời Toast/UnsavedBar,
// bố cục 320dp @ 200% phóng chữ & trợ năng vùng chạm >= 48dp.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
import 'package:school_mobile/core/theme/app_tokens.dart';
import 'package:school_mobile/core/widgets/app_button.dart';
import 'package:school_mobile/core/widgets/app_dialogs.dart';
import 'package:school_mobile/core/widgets/app_text_field.dart';
import 'package:school_mobile/core/widgets/lucian_announcement_pill.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_banner.dart';
import 'package:school_mobile/core/widgets/lucian_rolling_metric.dart';
import 'package:school_mobile/features/accounting_ops/domain/entities/accounting_period.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accountant_overview_cards.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_shared_widgets.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/widgets/class_switcher.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockPersonalProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

Widget _wrapPastel(Widget child, {Brightness brightness = Brightness.light, double textScale = 1.0}) {
  return MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, brightness),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, nav) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: nav!,
    ),
    home: child,
  );
}

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final bright = l1 > l2 ? l1 : l2;
  final dark = l1 > l2 ? l2 : l1;
  return (bright + 0.05) / (dark + 0.05);
}

void main() {
  setUpAll(() {
    registerFallbackValue(Cancellation());
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Test'));
  });

  tearDown(clearLucianPopupToasts);

  testWidgets(
    'UI-1.2 & UI-1.3: LucianPopupToast nằm dưới thanh tiêu đề 56dp và FormGuardScope neo đáy không che ô nhập đầu tiên',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final ctrl = TextEditingController(text: 'Nguyễn Văn A');
      addTearDown(ctrl.dispose);

      late BuildContext hostCtx;
      await tester.pumpWidget(
        _wrapPastel(
          FormGuardScope(
            isDirty: true,
            showUnsavedBar: true,
            onSave: () {},
            child: Scaffold(
              appBar: AppBar(title: const Text('Sửa hồ sơ')),
              body: Builder(
                builder: (ctx) {
                  hostCtx = ctx;
                  return ListView(
                    padding: AppSpacing.page,
                    children: [AppTextField(label: 'Họ và tên', controller: ctrl)],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // FormGuardScope có Material ancestor (không ném No Material widget found) và nằm dưới ô nhập đầu tiên.
      expect(tester.takeException(), isNull);
      final firstFieldRect = tester.getRect(find.byType(AppTextField));
      final unsavedRect = tester.getRect(find.byType(LucianUnsavedBar));
      expect(unsavedRect.top, greaterThan(firstFieldRect.bottom));

      // Toast nổi không đè lên dải 56dp của AppBar.
      showLucianPopupToast(hostCtx, message: 'Đã cập nhật thành công');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      final toastTop = tester.getTopLeft(find.text('Đã cập nhật thành công')).dy;
      expect(toastTop, greaterThanOrEqualTo(AppSizes.headerMinHeight));
    },
  );

  testWidgets(
    'UI-2.1, 2.3, 2.5, 2.6 & 2.7: MoneyRow, AccountantClassCollectionCard, AppExtendedFab, ClassSwitcher & RollingMetric không tràn ở 320dp @ 200%',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final classBloc = _MockClassSelectorBloc();
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          classrooms: [
            Classroom(id: 'c1', name: 'Mẫu giáo Lớn Hoa Hướng Dương A1'),
            Classroom(id: 'c2', name: 'Mẫu giáo Bé B2'),
          ],
          selectedId: 'c1',
        ),
      );

      await tester.pumpWidget(
        _wrapPastel(
          textScale: 2.0,
          BlocProvider<ClassSelectorBloc>.value(
            value: classBloc,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Sổ chăm sóc'),
                actions: [
                  const ClassSwitcher(),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.history)),
                ],
              ),
              floatingActionButton: AppExtendedFab(
                label: 'Gửi yêu cầu bổ sung công nhân sự',
                icon: const Icon(Icons.edit_calendar_outlined),
                onPressed: () {},
              ),
              body: ListView(
                padding: AppSpacing.page,
                children: const [
                  MoneyRow(label: 'Tổng dự kiến phải thu toàn trường', value: '1.250.000.000 ₫', emphasize: true),
                  SizedBox(height: 8),
                  AccountantClassCollectionCard(
                    byClass: [
                      ClassFinanceStat(
                        classroomId: 'c1',
                        className: 'Mẫu giáo Lớn Hoa Hướng Dương',
                        totalStudents: 32,
                        paidCount: 28,
                        totalAmount: 174000000,
                        paidAmount: 128500000,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  LucianRollingMetric(value: '248'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final fab = tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
      expect(fab.isExtended, isFalse);

      // Kiểm tra cỡ chữ "Chữ To" 1.18x không cắt dọc chữ số cuộn LucianRollingMetric.
      await tester.pumpWidget(
        _wrapPastel(
          textScale: 1.18,
          const Scaffold(
            body: Center(child: LucianRollingMetric(value: '125')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI-3.1 & UI-4.1: LucianRollingBanner đạt tương phản WCAG AAA >= 7:1 trên nền Pastel và LucianAnnouncementPill đạt vùng chạm >= 48dp',
    (tester) async {
      final contrast = _contrastRatio(SemanticColors.light.success, SemanticColors.light.successContainer);
      expect(contrast, greaterThanOrEqualTo(7.0));

      var tapped = 0;
      await tester.pumpWidget(
        _wrapPastel(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const LucianRollingBanner(
                    messages: [
                      LucianBannerMessage(
                        tag: 'MỚI',
                        title: 'Thực đơn tuần 50 đã công bố',
                        subtitle: 'Nhà trường đã cập nhật khẩu phần dinh dưỡng cho bé.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LucianAnnouncementPill(
                    title: 'Thông báo họp phụ huynh cuối kỳ',
                    actionLabel: 'Xem ngay',
                    onTap: () => tapped++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Thông báo họp phụ huynh'));
      await tester.pump();
      expect(tapped, 1);

      // Thu gọn pill -> nút sao vẫn đảm bảo vùng chạm >= 48x48dp.
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
      final minimizedSize = tester.getSize(find.byType(InkWell).last);
      expect(minimizedSize.width, greaterThanOrEqualTo(AppSizes.minTouch));
      expect(minimizedSize.height, greaterThanOrEqualTo(AppSizes.minTouch));
    },
  );

  test('M11 (PersonalProfileBloc): Giữ nguyên khóa unknown-write khi đối soát GET thất bại offline và chỉ mở khi GET thành công', () async {
    final repo = _MockPersonalProfileRepo();
    const sampleProfile = PersonalProfile(userId: 'u1', username: 'gv_thuha', role: 'teacher', fullName: 'Cô Thu Hà');
    when(() => repo.updateMyProfile(any()))
        .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

    final bloc = PersonalProfileBloc(getProfile: GetPersonalProfile(repo), updateProfile: UpdatePersonalProfile(repo));
    addTearDown(bloc.close);

    bloc.add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Cô Thu Hà Mới')));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.submitFailure, isA<TimeoutFailure>());

    // Cố xóa cờ hoặc gửi lặp khi chưa đối soát đều bị chặn.
    bloc
      ..add(const PersonalProfileSubmitCleared())
      ..add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Gửi lặp')));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    verify(() => repo.updateMyProfile(any())).called(1);
    expect(bloc.state.submitFailure, isA<TimeoutFailure>());

    // Đối soát thất bại khi vẫn mất mạng -> giữ nguyên khóa TimeoutFailure!
    when(() => repo.getMyProfile(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.failure(NetworkFailure()));
    bloc.add(const PersonalProfileRefreshed());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.submitFailure, isA<TimeoutFailure>());

    // Khi mạng có lại, GET thành công -> mở khóa an toàn.
    when(() => repo.getMyProfile(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success(sampleProfile));
    bloc.add(const PersonalProfileRefreshed());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.submitFailure, isNull);
    expect(bloc.state.submitStatus, SubmitStatus.idle);
  });
}
