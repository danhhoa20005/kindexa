import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/create_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockCreatePickupBloc extends MockBloc<CreatePickupEvent, CreatePickupState> implements CreatePickupBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

void main() {
  testWidgets('P06: CreatePickupView hiển thị bảng rà soát thông tin đón trước khi gửi CreatePickupSubmitted', (
    tester,
  ) async {
    final pickupBloc = _MockCreatePickupBloc();
    final childBloc = _MockChildBloc();

    when(() => childBloc.state).thenReturn(
      const ChildSelectorState(
        status: LoadStatus.success,
        children: [StudentSummary(id: 's1', fullName: 'Bé Bình', classroomId: 'c1', className: 'Lớp Mầm 1')],
        selectedId: 's1',
      ),
    );
    when(() => pickupBloc.state).thenReturn(
      const CreatePickupState(
        studentId: 's1',
        loadStatus: LoadStatus.success,
        pickers: [AuthorizedPicker(id: 'p1', fullName: 'Ông Nội Hùng', relationship: 'Ông nội', phone: '0901234567')],
        selectedPickerId: 'p1',
        pickupDate: '2026-12-03',
        expectedPickupTime: '16:45',
        note: 'Đón ở cổng phụ',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<CreatePickupBloc>.value(value: pickupBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: const CreatePickupView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gửi đăng ký đón'));
    await tester.pumpAndSettle();

    expect(find.text('Kiểm tra lịch đón'), findsOneWidget);
    expect(find.text('Bé Bình'), findsWidgets);
    expect(find.text('Ông Nội Hùng · Ông nội'), findsOneWidget);
    expect(find.text('Đón ở cổng phụ'), findsOneWidget);
    verifyNever(() => pickupBloc.add(const CreatePickupSubmitted()));

    await tester.tap(find.text('Xác nhận gửi'));
    await tester.pumpAndSettle();
    verify(() => pickupBloc.add(const CreatePickupSubmitted())).called(1);
  });
}
