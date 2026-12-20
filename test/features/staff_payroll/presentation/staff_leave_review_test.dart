import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/staff_leave_form_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockLeaveFormBloc extends MockBloc<StaffLeaveFormEvent, StaffLeaveFormState> implements StaffLeaveFormBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      StaffLeaveFormSubmitted(
        leaveType: StaffLeaveType.annual,
        startDate: DateTime(2026, 12, 3),
        endDate: DateTime(2026, 12, 3),
        reason: 'fallback',
      ),
    );
  });

  testWidgets('S07: StaffLeaveFormView hiển thị bảng rà soát đơn nghỉ phép trước khi gửi', (tester) async {
    final bloc = _MockLeaveFormBloc();
    when(() => bloc.state).thenReturn(
      const StaffLeaveFormState(
        employeeStatus: LoadStatus.success,
        employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Mai'),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StaffLeaveFormBloc>.value(value: bloc, child: const StaffLeaveFormView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Nghỉ có việc gia đình tại quê');
    await tester.tap(find.text('Gửi đơn nghỉ phép'));
    await tester.pumpAndSettle();

    expect(find.text('Kiểm tra đơn nghỉ phép'), findsOneWidget);
    expect(find.text('1 ngày'), findsOneWidget);
    expect(find.text('Nghỉ có việc gia đình tại quê'), findsWidgets);
    verifyNever(() => bloc.add(any<StaffLeaveFormSubmitted>()));

    await tester.tap(find.text('Xác nhận gửi'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(any<StaffLeaveFormSubmitted>())).called(1);
  });
}
