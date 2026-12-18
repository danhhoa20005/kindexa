import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_status_hero.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_today_ribbon.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, Brightness.light),
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('P01: ParentTodayRibbonSection hiện Chưa xác minh khi care lỗi, KHÔNG hiện 4 dòng Chưa ghi', (
    tester,
  ) async {
    var retriedCare = false;
    await tester.pumpWidget(
      _app(
        ParentTodayRibbonSection(
          attendance: const HomeSectionState<TodayAttendance>(status: LoadStatus.success),
          care: const HomeSectionState<TodayCareSummary>(status: LoadStatus.failure, failure: NetworkFailure()),
          showAttendance: false,
          showCare: true,
          onSeeDetail: () {},
          onAttendanceTap: () {},
          onCareTap: () {},
          onRetryAttendance: () {},
          onRetryCare: () => retriedCare = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa xác minh'), findsOneWidget);
    expect(find.text('Không tải được nhật ký. Vui lòng thử lại.'), findsOneWidget);
    expect(find.text('Chưa ghi'), findsNothing);

    await tester.tap(find.text('Thử lại'));
    expect(retriedCare, isTrue);
  });

  testWidgets('P01: ParentTodayStatusHero hiện nhãn Chưa xác minh kèm nút Thử lại khi điểm danh lỗi', (tester) async {
    var retriedAtt = false;
    await tester.pumpWidget(
      _app(
        ParentTodayStatusHero(
          attendance: const HomeSectionState<TodayAttendance>(status: LoadStatus.failure, failure: NetworkFailure()),
          onTap: () {},
          onRetry: () => retriedAtt = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa xác minh'), findsOneWidget);
    expect(find.text('Chưa xác minh trạng thái điểm danh'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retriedAtt, isTrue);
  });
}
