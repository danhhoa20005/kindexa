import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('vi')];

  /// No description provided for @acctNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get acctNotifications;

  /// No description provided for @acctFinanceNotificationsSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo tài chính'**
  String get acctFinanceNotificationsSemantic;

  /// No description provided for @acctPendingTxTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch cần xử lý'**
  String get acctPendingTxTitle;

  /// No description provided for @acctPendingTxSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn phí, mua sắm, vận hành, lương đã duyệt chờ giải ngân & bút toán cần rà'**
  String get acctPendingTxSubtitle;

  /// No description provided for @acctAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo tài chính'**
  String get acctAlertsTitle;

  /// No description provided for @acctAlertsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Rà soát nợ quá hạn, chứng từ thiếu, chênh lệch đối soát và phiếu lương cần kiểm tra'**
  String get acctAlertsSubtitle;

  /// No description provided for @acctQuickReportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo nhanh'**
  String get acctQuickReportTitle;

  /// No description provided for @acctQuickReportSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'So sánh thu chi 3 tháng gần nhất và xem kho báo cáo định kỳ đã lưu'**
  String get acctQuickReportSubtitle;

  /// No description provided for @acctStudentTuitionLookupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu học phí trẻ'**
  String get acctStudentTuitionLookupTitle;

  /// No description provided for @acctStudentTuitionLookupSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở danh sách hóa đơn kỳ này để xem hồ sơ học phí nhiều kỳ của từng bé'**
  String get acctStudentTuitionLookupSubtitle;

  /// No description provided for @acctFinanceSystemNotifsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo tài chính & hệ thống'**
  String get acctFinanceSystemNotifsTitle;

  /// No description provided for @acctFinanceSystemNotifsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem thông báo duyệt hoàn phí, duyệt chi và nhắc việc'**
  String get acctFinanceSystemNotifsSubtitle;

  /// No description provided for @acctBoardTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get acctBoardTasksTitle;

  /// No description provided for @acctBoardTasksSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Kế toán'**
  String get acctBoardTasksSubtitle;

  /// No description provided for @acctHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'KẾ TOÁN HỌC PHÍ'**
  String get acctHomeEyebrow;

  /// No description provided for @acctHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan tài chính'**
  String get acctHomeTitle;

  /// No description provided for @acctHomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi thu học phí, công nợ, mua sắm & quỹ lương theo từng kỳ.'**
  String get acctHomeSubtitle;

  /// No description provided for @acctHeroCollectedEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'TỔNG THỰC THU KỲ NÀY'**
  String get acctHeroCollectedEyebrow;

  /// No description provided for @acctNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được'**
  String get acctNotLoaded;

  /// No description provided for @acctHeroInvoiceSummary.
  ///
  /// In vi, this message translates to:
  /// **'{paid}/{total} hóa đơn thu đủ · {partial} thu một phần'**
  String acctHeroInvoiceSummary(Object paid, Object total, Object partial);

  /// No description provided for @acctHeroFinanceReportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được báo cáo học phí kỳ {period}'**
  String acctHeroFinanceReportFailed(Object period);

  /// No description provided for @acctHeroDefaultSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cân đối thu học phí, công nợ và quỹ chi tiêu tháng'**
  String get acctHeroDefaultSubtitle;

  /// No description provided for @acctPeriodBadge.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period}'**
  String acctPeriodBadge(Object period);

  /// No description provided for @acctKpiTotalBilled.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải thu'**
  String get acctKpiTotalBilled;

  /// No description provided for @acctKpiTuitionCollected.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu học phí'**
  String get acctKpiTuitionCollected;

  /// No description provided for @acctKpiRemainingDebt.
  ///
  /// In vi, this message translates to:
  /// **'Công nợ còn lại'**
  String get acctKpiRemainingDebt;

  /// No description provided for @acctKpiTotalOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi & Lương'**
  String get acctKpiTotalOutflow;

  /// No description provided for @acctSectionControlQuick.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành & Kiểm soát nhanh'**
  String get acctSectionControlQuick;

  /// No description provided for @acctSectionQuickActions.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ kế toán nhanh'**
  String get acctSectionQuickActions;

  /// No description provided for @acctQuickTileTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get acctQuickTileTuition;

  /// No description provided for @acctQuickTileExpensesPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Chi & Lương'**
  String get acctQuickTileExpensesPayroll;

  /// No description provided for @acctQuickTileCashbook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ quỹ'**
  String get acctQuickTileCashbook;

  /// No description provided for @acctQuickTileTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get acctQuickTileTimekeeping;

  /// No description provided for @acctQuickTileWorkSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get acctQuickTileWorkSchedule;

  /// No description provided for @acctSectionClassCollection.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ thu học phí theo lớp'**
  String get acctSectionClassCollection;

  /// No description provided for @acctSectionCommitments.
  ///
  /// In vi, this message translates to:
  /// **'Cam kết mua sắm & Chi trả kỳ'**
  String get acctSectionCommitments;

  /// No description provided for @acctSectionQuickLinks.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt nhanh'**
  String get acctSectionQuickLinks;

  /// No description provided for @acctRemindOverdueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc học phí quá hạn'**
  String get acctRemindOverdueTitle;

  /// No description provided for @acctRemindDebtTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc đóng học phí'**
  String get acctRemindDebtTitle;

  /// No description provided for @acctRemindOverdueMsg.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo nhắc phụ huynh các hóa đơn đã quá hạn trong kỳ {period}?'**
  String acctRemindOverdueMsg(Object period);

  /// No description provided for @acctRemindAllDebtMsg.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo nhắc phụ huynh tất cả hóa đơn còn nợ trong kỳ {period}?'**
  String acctRemindAllDebtMsg(Object period);

  /// No description provided for @acctSendNotification.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo'**
  String get acctSendNotification;

  /// No description provided for @acctDeleteFeeScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa biểu phí mẫu?'**
  String get acctDeleteFeeScheduleTitle;

  /// No description provided for @acctDeleteFeeScheduleMsg.
  ///
  /// In vi, this message translates to:
  /// **'Xóa biểu phí {scope} kỳ {period}. Hóa đơn đã lập sẽ không bị ảnh hưởng.'**
  String acctDeleteFeeScheduleMsg(Object scope, Object period);

  /// No description provided for @acctDeleteFeeScheduleConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xóa biểu phí'**
  String get acctDeleteFeeScheduleConfirm;

  /// No description provided for @acctTuitionPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí & Thu tiền'**
  String get acctTuitionPageTitle;

  /// No description provided for @acctInvoicesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn'**
  String get acctInvoicesLabel;

  /// No description provided for @acctUnpaidDebtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ'**
  String get acctUnpaidDebtLabel;

  /// No description provided for @acctRefundLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn phí'**
  String get acctRefundLabel;

  /// No description provided for @acctDebtsAndFeesTab.
  ///
  /// In vi, this message translates to:
  /// **'Công nợ · Phí'**
  String get acctDebtsAndFeesTab;

  /// No description provided for @acctPayRefundAction.
  ///
  /// In vi, this message translates to:
  /// **'Chi trả hoàn phí'**
  String get acctPayRefundAction;

  /// No description provided for @acctSubmitForPrincipalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển chờ Hiệu trưởng duyệt?'**
  String get acctSubmitForPrincipalTitle;

  /// No description provided for @acctSubmitForPrincipalMsg.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã đối soát đầy đủ phiếu lương của {employee} kỳ {month}/{year}?'**
  String acctSubmitForPrincipalMsg(Object employee, Object month, Object year);

  /// No description provided for @acctSubmitForApproval.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển duyệt'**
  String get acctSubmitForApproval;

  /// No description provided for @acctPayrollProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ xử lý phiếu lương'**
  String get acctPayrollProgressTitle;

  /// No description provided for @acctPayslipsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu'**
  String acctPayslipsCount(Object count);

  /// No description provided for @acctMeterPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get acctMeterPaid;

  /// No description provided for @acctMeterAwaitingPay.
  ///
  /// In vi, this message translates to:
  /// **'Chờ chi'**
  String get acctMeterAwaitingPay;

  /// No description provided for @acctMeterAwaitingPrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Chờ HT'**
  String get acctMeterAwaitingPrincipal;

  /// No description provided for @acctMeterDraft.
  ///
  /// In vi, this message translates to:
  /// **'Nháp'**
  String get acctMeterDraft;

  /// No description provided for @acctExpenseBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ chi mua sắm & vận hành'**
  String get acctExpenseBreakdownTitle;

  /// No description provided for @acctProcurementLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get acctProcurementLabel;

  /// No description provided for @acctOperatingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Vận hành'**
  String get acctOperatingLabel;

  /// No description provided for @acctExpensesPayrollPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí & Bảng lương'**
  String get acctExpensesPayrollPageTitle;

  /// No description provided for @acctPayslipsStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get acctPayslipsStatLabel;

  /// No description provided for @acctPurchaseOrdersStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn mua'**
  String get acctPurchaseOrdersStatLabel;

  /// No description provided for @acctExpenseRequestsStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất chi'**
  String get acctExpenseRequestsStatLabel;

  /// No description provided for @acctPayrollLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương'**
  String get acctPayrollLabel;

  /// No description provided for @acctPurchaseExpensesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi mua sắm'**
  String get acctPurchaseExpensesLabel;

  /// No description provided for @acctOperatingExpensesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi vận hành'**
  String get acctOperatingExpensesLabel;

  /// No description provided for @acctPoDeliveredWaitingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn mua sắm đã giao chờ chi'**
  String get acctPoDeliveredWaitingTitle;

  /// No description provided for @acctRecordPurchaseExpense.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận chi mua sắm'**
  String get acctRecordPurchaseExpense;

  /// No description provided for @acctOperatingRequestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất chi vận hành'**
  String get acctOperatingRequestTitle;

  /// No description provided for @acctDisburseApprovedAction.
  ///
  /// In vi, this message translates to:
  /// **'Chi khoản đã duyệt'**
  String get acctDisburseApprovedAction;

  /// No description provided for @acctCashbookPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ quỹ & Đối soát'**
  String get acctCashbookPageTitle;

  /// No description provided for @acctEntriesStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bút toán'**
  String get acctEntriesStatLabel;

  /// No description provided for @acctReconciliationStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát'**
  String get acctReconciliationStatLabel;

  /// No description provided for @acctAuditLogStatLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký'**
  String get acctAuditLogStatLabel;

  /// No description provided for @acctPendingTxButton.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch chờ xử lý'**
  String get acctPendingTxButton;

  /// No description provided for @acctCashbookReconTab.
  ///
  /// In vi, this message translates to:
  /// **'Sổ quỹ · Đối soát'**
  String get acctCashbookReconTab;

  /// No description provided for @acctPayrollAuditTab.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký lương'**
  String get acctPayrollAuditTab;

  /// No description provided for @acctPartialLoadBanner.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được một phần dữ liệu: {sources}. Các chỉ số thiếu không hiển thị 0 đ.'**
  String acctPartialLoadBanner(Object sources);

  /// No description provided for @acctRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get acctRetry;

  /// No description provided for @acctActionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần xử lý'**
  String get acctActionRequired;

  /// No description provided for @acctPeriodPriority.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên kỳ này'**
  String get acctPeriodPriority;

  /// No description provided for @acctStatusStable.
  ///
  /// In vi, this message translates to:
  /// **'Ổn định'**
  String get acctStatusStable;

  /// No description provided for @acctOverdueNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn: Chưa tải được'**
  String get acctOverdueNotLoaded;

  /// No description provided for @acctOverdueValue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn: {amount}'**
  String acctOverdueValue(Object amount);

  /// No description provided for @acctProcurementNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm: Chưa tải được'**
  String get acctProcurementNotLoaded;

  /// No description provided for @acctProcurementSummaryChip.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm: {reqCount} đề xuất · {orderCount} đơn ({amount})'**
  String acctProcurementSummaryChip(Object reqCount, Object orderCount, Object amount);

  /// No description provided for @acctFindTuition.
  ///
  /// In vi, this message translates to:
  /// **'Tìm học phí'**
  String get acctFindTuition;

  /// No description provided for @acctOverduePriorityHint.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên rà soát công nợ quá hạn và gửi nhắc đóng học phí trước khi chốt kỳ.'**
  String get acctOverduePriorityHint;

  /// No description provided for @acctCashflowNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu cơ cấu Thu · Nợ · Chi cho kỳ này.'**
  String get acctCashflowNotLoaded;

  /// No description provided for @acctCashflowMixTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu Thu · Nợ · Chi'**
  String get acctCashflowMixTitle;

  /// No description provided for @acctPartialData.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu'**
  String get acctPartialData;

  /// No description provided for @acctCollectedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu'**
  String get acctCollectedShort;

  /// No description provided for @acctDebtShort.
  ///
  /// In vi, this message translates to:
  /// **'Công nợ'**
  String get acctDebtShort;

  /// No description provided for @acctExpensesShort.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get acctExpensesShort;

  /// No description provided for @acctCollectionByClassChart.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí theo lớp'**
  String get acctCollectionByClassChart;

  /// No description provided for @acctPeriodCashflowChart.
  ///
  /// In vi, this message translates to:
  /// **'Dòng tiền thu chi kỳ này'**
  String get acctPeriodCashflowChart;

  /// No description provided for @acctClassPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lớp '**
  String get acctClassPrefix;

  /// No description provided for @acctStudentsPaidDelta.
  ///
  /// In vi, this message translates to:
  /// **'{paid}/{total} bé'**
  String acctStudentsPaidDelta(Object paid, Object total);

  /// No description provided for @acctBarTuitionShort.
  ///
  /// In vi, this message translates to:
  /// **'Thu HP'**
  String get acctBarTuitionShort;

  /// No description provided for @acctBarTuitionFull.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí'**
  String get acctBarTuitionFull;

  /// No description provided for @acctBarOperatingShort.
  ///
  /// In vi, this message translates to:
  /// **'V.Hành'**
  String get acctBarOperatingShort;

  /// No description provided for @acctBarPayrollShort.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get acctBarPayrollShort;

  /// No description provided for @acctBarPayrollFull.
  ///
  /// In vi, this message translates to:
  /// **'Chi lương'**
  String get acctBarPayrollFull;

  /// No description provided for @acctClassRateSummary.
  ///
  /// In vi, this message translates to:
  /// **'{percent}% · {paid}/{total} bé'**
  String acctClassRateSummary(Object percent, Object paid, Object total);

  /// No description provided for @acctCollectedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu: {amount}'**
  String acctCollectedAmount(Object amount);

  /// No description provided for @acctRemainingAmount.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ: {amount}'**
  String acctRemainingAmount(Object amount);

  /// No description provided for @acctPendingPurchaseReq.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất mua chờ duyệt'**
  String get acctPendingPurchaseReq;

  /// No description provided for @acctPendingPurchaseReqCount.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất mua chờ duyệt ({count})'**
  String acctPendingPurchaseReqCount(Object count);

  /// No description provided for @acctCommittedPo.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đặt mua cam kết'**
  String get acctCommittedPo;

  /// No description provided for @acctCommittedPoCount.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đặt mua cam kết ({count})'**
  String acctCommittedPoCount(Object count);

  /// No description provided for @acctPurchaseSpentPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi mua sắm kỳ này'**
  String get acctPurchaseSpentPeriod;

  /// No description provided for @acctOperatingSpentPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi vận hành kỳ này'**
  String get acctOperatingSpentPeriod;

  /// No description provided for @acctTotalPayrollFund.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quỹ lương'**
  String get acctTotalPayrollFund;

  /// No description provided for @acctTotalPayrollFundCount.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quỹ lương ({count} NV)'**
  String acctTotalPayrollFundCount(Object count);

  /// No description provided for @acctOpenTuitionTab.
  ///
  /// In vi, this message translates to:
  /// **'Mở Học phí & Công nợ'**
  String get acctOpenTuitionTab;

  /// No description provided for @acctOpenExpensesTab.
  ///
  /// In vi, this message translates to:
  /// **'Mở Chi phí & Bảng lương'**
  String get acctOpenExpensesTab;

  /// No description provided for @acctOpenCashbookTab.
  ///
  /// In vi, this message translates to:
  /// **'Mở Sổ quỹ & Đối soát'**
  String get acctOpenCashbookTab;

  /// No description provided for @acctAlertsCountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{period} · {count} mục cần rà soát'**
  String acctAlertsCountSubtitle(Object period, Object count);

  /// No description provided for @acctAlertsNotesCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} lưu ý'**
  String acctAlertsNotesCount(Object count);

  /// No description provided for @acctAlertsInfoBanner.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp các mục cần đối chiếu và bổ sung chứng từ theo số liệu hệ thống hiện tại.'**
  String get acctAlertsInfoBanner;

  /// No description provided for @acctAlertsPartialFail.
  ///
  /// In vi, this message translates to:
  /// **'Một số nguồn cảnh báo chưa tải được: {sources}.'**
  String acctAlertsPartialFail(Object sources);

  /// No description provided for @acctAlertsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không ghi nhận cảnh báo tài chính'**
  String get acctAlertsEmptyTitle;

  /// No description provided for @acctAlertsEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các nguồn đã tải trong kỳ này chưa phát sinh công nợ quá hạn hay chênh lệch đối soát.'**
  String get acctAlertsEmptyMsg;

  /// No description provided for @acctNoteBadge.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý'**
  String get acctNoteBadge;

  /// No description provided for @acctFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get acctFilterAll;

  /// No description provided for @acctOpenRefundsAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở mục Hoàn học phí'**
  String get acctOpenRefundsAction;

  /// No description provided for @acctOpenPurchaseAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở Chi mua sắm'**
  String get acctOpenPurchaseAction;

  /// No description provided for @acctOpenOperatingAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở Chi vận hành'**
  String get acctOpenOperatingAction;

  /// No description provided for @acctOpenPayrollAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở Bảng lương'**
  String get acctOpenPayrollAction;

  /// No description provided for @acctPendingTxCountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{period} · {count} khoản chờ giải ngân / rà soát'**
  String acctPendingTxCountSubtitle(Object period, Object count);

  /// No description provided for @acctPendingTxInfoBanner.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tổng hợp các khoản đã được Ban Giám hiệu duyệt chờ chi và bút toán cần rà chứng từ. Không tự động đối chiếu ngân hàng.'**
  String get acctPendingTxInfoBanner;

  /// No description provided for @acctPartialSourcesFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được một phần dữ liệu: {sources}.'**
  String acctPartialSourcesFail(Object sources);

  /// No description provided for @acctPendingTxEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch chờ xử lý'**
  String get acctPendingTxEmptyTitle;

  /// No description provided for @acctPendingTxEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Mọi khoản đã duyệt đều đã giải ngân và không có bút toán cần rà chứng từ trong bộ lọc này.'**
  String get acctPendingTxEmptyMsg;

  /// No description provided for @acctNeedsReviewShort.
  ///
  /// In vi, this message translates to:
  /// **'Cần rà'**
  String get acctNeedsReviewShort;

  /// No description provided for @acctTapToViewVoucher.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem chi tiết chứng từ'**
  String get acctTapToViewVoucher;

  /// No description provided for @acctQuickReportSubtitleMonth.
  ///
  /// In vi, this message translates to:
  /// **'So sánh 3 tháng gần nhất đến {month}'**
  String acctQuickReportSubtitleMonth(Object month);

  /// No description provided for @acctQuickReportInfoBanner.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo nhanh hỗ trợ theo dõi số liệu trên di động. Xuất Excel và đối chiếu sổ chi tiết được thực hiện trên bản Web.'**
  String get acctQuickReportInfoBanner;

  /// No description provided for @acctCompareLast3Months.
  ///
  /// In vi, this message translates to:
  /// **'So sánh 3 tháng gần nhất'**
  String get acctCompareLast3Months;

  /// No description provided for @acctSavedReportsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo định kỳ đã lưu ({count})'**
  String acctSavedReportsHeader(Object count);

  /// No description provided for @acctSavedReportsLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được kho báo cáo đã lưu: {error}'**
  String acctSavedReportsLoadFail(Object error);

  /// No description provided for @acctSavedReportsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có báo cáo định kỳ đã lưu'**
  String get acctSavedReportsEmptyTitle;

  /// No description provided for @acctSavedReportsEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các báo cáo tổng hợp được lưu từ hệ thống sẽ xuất hiện tại đây.'**
  String get acctSavedReportsEmptyMsg;

  /// No description provided for @acctReportDetailLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được chi tiết báo cáo: {error}'**
  String acctReportDetailLoadFail(Object error);

  /// No description provided for @acctNetPositive.
  ///
  /// In vi, this message translates to:
  /// **'Ròng dương'**
  String get acctNetPositive;

  /// No description provided for @acctNetNegative.
  ///
  /// In vi, this message translates to:
  /// **'Ròng âm'**
  String get acctNetNegative;

  /// No description provided for @acctMonthDataLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải dữ liệu tháng này'**
  String get acctMonthDataLoadFailed;

  /// No description provided for @acctNetDifference.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch ròng'**
  String get acctNetDifference;

  /// No description provided for @acctOverdueTuitionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học phí quá hạn'**
  String get acctOverdueTuitionLabel;

  /// No description provided for @acctStatusPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đã công bố'**
  String get acctStatusPublished;

  /// No description provided for @acctStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get acctStatusDraft;

  /// No description provided for @acctYes.
  ///
  /// In vi, this message translates to:
  /// **'Có'**
  String get acctYes;

  /// No description provided for @acctNo.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get acctNo;

  /// No description provided for @acctCountItems.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục'**
  String acctCountItems(Object count);

  /// No description provided for @acctCountFields.
  ///
  /// In vi, this message translates to:
  /// **'{count} trường'**
  String acctCountFields(Object count);

  /// No description provided for @acctReportDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết báo cáo {type} ({period})'**
  String acctReportDetailTitle(Object type, Object period);

  /// No description provided for @acctCreatedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người lập'**
  String get acctCreatedBy;

  /// No description provided for @acctSavedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm lưu'**
  String get acctSavedAt;

  /// No description provided for @acctNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get acctNoteLabel;

  /// No description provided for @acctPreviousMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get acctPreviousMonth;

  /// No description provided for @acctNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get acctNextMonth;

  /// No description provided for @acctPeriodClosedChip.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ kế toán đã khóa'**
  String get acctPeriodClosedChip;

  /// No description provided for @acctPeriodOpenChip.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ kế toán đang mở'**
  String get acctPeriodOpenChip;

  /// No description provided for @acctPeriodClosedBannerMsg.
  ///
  /// In vi, this message translates to:
  /// **'{month} đã được Ban Giám hiệu chốt sổ. Các thao tác lập hóa đơn, ghi thu/chi, điều chỉnh và đối soát thuộc kỳ này tạm khóa.'**
  String acctPeriodClosedBannerMsg(Object month);

  /// No description provided for @acctConflictTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã thay đổi trên hệ thống'**
  String get acctConflictTitle;

  /// No description provided for @acctConflictFallback.
  ///
  /// In vi, this message translates to:
  /// **'Chứng từ hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất trước khi thao tác tiếp.'**
  String get acctConflictFallback;

  /// No description provided for @acctReloadStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại trạng thái'**
  String get acctReloadStatus;

  /// No description provided for @acctUnknownWriteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả thao tác ghi'**
  String get acctUnknownWriteTitle;

  /// No description provided for @acctUnknownWriteWithDetail.
  ///
  /// In vi, this message translates to:
  /// **'{detail} Vui lòng tải lại trạng thái để kiểm tra trước khi gửi lại nhằm tránh ghi trùng.'**
  String acctUnknownWriteWithDetail(Object detail);

  /// No description provided for @acctUnknownWriteFallback.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã ghi nhận yêu cầu — hãy tải lại trạng thái trước khi thử lại.'**
  String get acctUnknownWriteFallback;

  /// No description provided for @acctStudentFallback.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get acctStudentFallback;

  /// No description provided for @acctStudentTuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học phí bé'**
  String get acctStudentTuitionTitle;

  /// No description provided for @acctTuitionScopeChip.
  ///
  /// In vi, this message translates to:
  /// **'Phạm vi học phí'**
  String get acctTuitionScopeChip;

  /// No description provided for @acctNoTuitionInvoicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn học phí'**
  String get acctNoTuitionInvoicesTitle;

  /// No description provided for @acctStudentNoInvoicesMsg.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh này chưa phát sinh hóa đơn nào trong hệ thống.'**
  String get acctStudentNoInvoicesMsg;

  /// No description provided for @acctMultiPeriodSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp đa kỳ ({count} hóa đơn)'**
  String acctMultiPeriodSummary(Object count);

  /// No description provided for @acctOverdueCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} quá hạn'**
  String acctOverdueCountChip(Object count);

  /// No description provided for @acctHasBalanceChip.
  ///
  /// In vi, this message translates to:
  /// **'Còn công nợ'**
  String get acctHasBalanceChip;

  /// No description provided for @acctFullyPaidChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đủ'**
  String get acctFullyPaidChip;

  /// No description provided for @acctTotalBilledMulti.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải thu nhiều kỳ'**
  String get acctTotalBilledMulti;

  /// No description provided for @acctTotalCollected.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đã thu'**
  String get acctTotalCollected;

  /// No description provided for @acctTotalRemainingDebt.
  ///
  /// In vi, this message translates to:
  /// **'Tổng công nợ còn lại'**
  String get acctTotalRemainingDebt;

  /// No description provided for @acctInvoiceHistoryByPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử hóa đơn theo kỳ'**
  String get acctInvoiceHistoryByPeriod;

  /// No description provided for @acctDueDatePrefix.
  ///
  /// In vi, this message translates to:
  /// **' · Hạn {date}'**
  String acctDueDatePrefix(Object date);

  /// No description provided for @acctOverdueChip.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get acctOverdueChip;

  /// No description provided for @acctPaidSlashRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu / Còn nợ'**
  String get acctPaidSlashRemaining;

  /// No description provided for @acctTapToOpenInvoiceDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để mở chi tiết hóa đơn'**
  String get acctTapToOpenInvoiceDetail;

  /// No description provided for @acctPoDeliveredChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao · Chờ chi'**
  String get acctPoDeliveredChip;

  /// No description provided for @acctNeedsVoucherReviewChip.
  ///
  /// In vi, this message translates to:
  /// **'Cần rà chứng từ'**
  String get acctNeedsVoucherReviewChip;

  /// No description provided for @acctRecordedInCashbookChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi sổ quỹ'**
  String get acctRecordedInCashbookChip;

  /// No description provided for @acctVoucherWarningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo chứng từ / đối soát'**
  String get acctVoucherWarningTitle;

  /// No description provided for @acctAmountInflow.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền thu'**
  String get acctAmountInflow;

  /// No description provided for @acctAmountTransaction.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền giao dịch'**
  String get acctAmountTransaction;

  /// No description provided for @acctRevealShow.
  ///
  /// In vi, this message translates to:
  /// **'Hiện'**
  String get acctRevealShow;

  /// No description provided for @acctRevealHide.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get acctRevealHide;

  /// No description provided for @acctCounterpartyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đối tượng'**
  String get acctCounterpartyLabel;

  /// No description provided for @acctReferenceCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã tham chiếu'**
  String get acctReferenceCodeLabel;

  /// No description provided for @acctPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ'**
  String get acctPeriodLabel;

  /// No description provided for @acctTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get acctTimeLabel;

  /// No description provided for @acctMethodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phương thức'**
  String get acctMethodLabel;

  /// No description provided for @acctDocumentNumberLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số chứng từ'**
  String get acctDocumentNumberLabel;

  /// No description provided for @acctNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận'**
  String get acctNotRecorded;

  /// No description provided for @acctTransactionRefLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch (Ref)'**
  String get acctTransactionRefLabel;

  /// No description provided for @acctDescriptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Diễn giải'**
  String get acctDescriptionLabel;

  /// No description provided for @acctApprovedByLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người phê duyệt'**
  String get acctApprovedByLabel;

  /// No description provided for @acctActionWithClosedPeriod.
  ///
  /// In vi, this message translates to:
  /// **'{action} (Kỳ đã khóa)'**
  String acctActionWithClosedPeriod(Object action);

  /// No description provided for @acctFeeBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khoản thu'**
  String get acctFeeBreakdownTitle;

  /// No description provided for @acctTuitionBaseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học phí chính'**
  String get acctTuitionBaseLabel;

  /// No description provided for @acctMealFeeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ăn'**
  String get acctMealFeeLabel;

  /// No description provided for @acctBusFeeFullLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiền xe đưa đón'**
  String get acctBusFeeFullLabel;

  /// No description provided for @acctOtherFeeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu khác'**
  String get acctOtherFeeLabel;

  /// No description provided for @acctDiscountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Miễn giảm'**
  String get acctDiscountLabel;

  /// No description provided for @acctRemainingToCollect.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải thu'**
  String get acctRemainingToCollect;

  /// No description provided for @acctDueDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng'**
  String get acctDueDateLabel;

  /// No description provided for @acctReasonWithText.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String acctReasonWithText(Object reason);

  /// No description provided for @acctInvoiceTotalTransition.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hóa đơn: {before} → {after}'**
  String acctInvoiceTotalTransition(Object before, Object after);

  /// No description provided for @acctClassPeriodSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{className} · Kỳ {period}'**
  String acctClassPeriodSubtitle(Object className, Object period);

  /// No description provided for @acctCollectTuitionClosed.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí (Kỳ đã khóa)'**
  String get acctCollectTuitionClosed;

  /// No description provided for @acctCollectTuition.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí'**
  String get acctCollectTuition;

  /// No description provided for @acctAdjustFeeClosed.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh khoản phí (Kỳ đã khóa)'**
  String get acctAdjustFeeClosed;

  /// No description provided for @acctAdjustFee.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh khoản phí'**
  String get acctAdjustFee;

  /// No description provided for @acctAdjustmentLogCount.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký điều chỉnh ({count})'**
  String acctAdjustmentLogCount(Object count);

  /// No description provided for @acctAdjustmentLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được lịch sử điều chỉnh: {error}'**
  String acctAdjustmentLoadFail(Object error);

  /// No description provided for @acctNoAdjustmentsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phát sinh điều chỉnh miễn giảm, phụ thu hay hoàn phí.'**
  String get acctNoAdjustmentsYet;

  /// No description provided for @acctPaymentsAndReceiptsCount.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử thanh toán & Biên lai ({count})'**
  String acctPaymentsAndReceiptsCount(Object count);

  /// No description provided for @acctPaymentsLoadFail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được lịch sử thanh toán: {error}'**
  String acctPaymentsLoadFail(Object error);

  /// No description provided for @acctNoPaymentsYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lần thu tiền nào cho hóa đơn này.'**
  String get acctNoPaymentsYet;

  /// No description provided for @acctReceiptFallbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu thu'**
  String get acctReceiptFallbackTitle;

  /// No description provided for @acctTxnRefShort.
  ///
  /// In vi, this message translates to:
  /// **' · GD {ref}'**
  String acctTxnRefShort(Object ref);

  /// No description provided for @acctViewReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Xem biên lai'**
  String get acctViewReceipt;

  /// No description provided for @acctPurchaseDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết chi mua sắm'**
  String get acctPurchaseDetailTitle;

  /// No description provided for @acctRecordedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi sổ'**
  String get acctRecordedBadge;

  /// No description provided for @acctExpenseAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền chi'**
  String get acctExpenseAmountLabel;

  /// No description provided for @acctPurchaseOrderCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã đơn mua'**
  String get acctPurchaseOrderCodeLabel;

  /// No description provided for @acctSupplierLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cung cấp'**
  String get acctSupplierLabel;

  /// No description provided for @acctCategoryTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phân loại'**
  String get acctCategoryTypeLabel;

  /// No description provided for @acctTxnIdLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch'**
  String get acctTxnIdLabel;

  /// No description provided for @acctNoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get acctNoneLabel;

  /// No description provided for @acctRecordedByLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi sổ'**
  String get acctRecordedByLabel;

  /// No description provided for @acctPaidDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi'**
  String get acctPaidDateLabel;

  /// No description provided for @acctOperatingDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết chi vận hành'**
  String get acctOperatingDetailTitle;

  /// No description provided for @acctDisbursedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã giải ngân'**
  String get acctDisbursedBadge;

  /// No description provided for @acctPayeeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị thụ hưởng'**
  String get acctPayeeLabel;

  /// No description provided for @acctCategoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get acctCategoryLabel;

  /// No description provided for @acctExpenseContentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chi'**
  String get acctExpenseContentLabel;

  /// No description provided for @acctApprovalBasisLabel.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ phê duyệt'**
  String get acctApprovalBasisLabel;

  /// No description provided for @acctPaidTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian chi'**
  String get acctPaidTimeLabel;

  /// No description provided for @acctPayrollPeriodSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Lương {month}/{year}'**
  String acctPayrollPeriodSuffix(Object month, Object year);

  /// No description provided for @acctShowSalary.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lương'**
  String get acctShowSalary;

  /// No description provided for @acctHideSalary.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn lương'**
  String get acctHideSalary;

  /// No description provided for @acctDeductionShortfallTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu hụt khấu trừ'**
  String get acctDeductionShortfallTitle;

  /// No description provided for @acctDeductionShortfallDetail.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương còn thiếu hụt khấu trừ {amount}. Cần kiểm tra trước khi chuyển duyệt.'**
  String acctDeductionShortfallDetail(Object amount);

  /// No description provided for @acctAdjustAndInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh & BHXH'**
  String get acctAdjustAndInsurance;

  /// No description provided for @acctSendToPrincipalReview.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển chờ HT duyệt'**
  String get acctSendToPrincipalReview;

  /// No description provided for @acctPeriodClosedShort.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ đã khóa'**
  String get acctPeriodClosedShort;

  /// No description provided for @acctConfirmPaySalary.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chi lương'**
  String get acctConfirmPaySalary;

  /// No description provided for @acctWorkAndIncomeHeader.
  ///
  /// In vi, this message translates to:
  /// **'Công & Thu nhập'**
  String get acctWorkAndIncomeHeader;

  /// No description provided for @acctWorkDaysLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get acctWorkDaysLabel;

  /// No description provided for @acctWorkDaysDetail.
  ///
  /// In vi, this message translates to:
  /// **'{actual}/{standard} (Nghỉ phép: {paidLeave}, Không lương: {unpaidLeave})'**
  String acctWorkDaysDetail(Object actual, Object standard, Object paidLeave, Object unpaidLeave);

  /// No description provided for @acctBaseSalaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get acctBaseSalaryLabel;

  /// No description provided for @acctPositionAllowanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp chức vụ'**
  String get acctPositionAllowanceLabel;

  /// No description provided for @acctLunchAllowanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa'**
  String get acctLunchAllowanceLabel;

  /// No description provided for @acctOtherAllowanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp khác'**
  String get acctOtherAllowanceLabel;

  /// No description provided for @acctOvertimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca ({minutes} phút)'**
  String acctOvertimeLabel(Object minutes);

  /// No description provided for @acctGrossSalaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lương gộp (Gross)'**
  String get acctGrossSalaryLabel;

  /// No description provided for @acctDeductionsAndInsuranceHeader.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ & Bảo hiểm'**
  String get acctDeductionsAndInsuranceHeader;

  /// No description provided for @acctSocialInsuranceDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ BHXH'**
  String get acctSocialInsuranceDeduction;

  /// No description provided for @acctSalaryAdvanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ứng'**
  String get acctSalaryAdvanceLabel;

  /// No description provided for @acctOtherDeductionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ khác'**
  String get acctOtherDeductionLabel;

  /// No description provided for @acctInsuranceBasisLabel.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ BHXH'**
  String get acctInsuranceBasisLabel;

  /// No description provided for @acctConfirmedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get acctConfirmedLabel;

  /// No description provided for @acctUnconfirmedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận'**
  String get acctUnconfirmedLabel;

  /// No description provided for @acctNetSalaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh (Net)'**
  String get acctNetSalaryLabel;

  /// No description provided for @acctPaidAtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chi trả lúc'**
  String get acctPaidAtLabel;

  /// No description provided for @acctStatusUnpaidFilter.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thu'**
  String get acctStatusUnpaidFilter;

  /// No description provided for @acctStatusPartialFilter.
  ///
  /// In vi, this message translates to:
  /// **'Thu 1 phần'**
  String get acctStatusPartialFilter;

  /// No description provided for @acctStatusPaidFilter.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu đủ'**
  String get acctStatusPaidFilter;

  /// No description provided for @acctInvoiceListCount.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách hóa đơn ({count})'**
  String acctInvoiceListCount(Object count);

  /// No description provided for @acctBulkCreateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lập hàng loạt'**
  String get acctBulkCreateBtn;

  /// No description provided for @acctInvoiceSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên học sinh hoặc lớp...'**
  String get acctInvoiceSearchHint;

  /// No description provided for @acctAllClassesFilter.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lớp'**
  String get acctAllClassesFilter;

  /// No description provided for @acctNoMatchingInvoicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy hóa đơn phù hợp'**
  String get acctNoMatchingInvoicesTitle;

  /// No description provided for @acctNoMatchingInvoicesMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử điều chỉnh từ khóa, lớp hoặc trạng thái lọc hiện tại.'**
  String get acctNoMatchingInvoicesMsg;

  /// No description provided for @acctClearFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get acctClearFilters;

  /// No description provided for @acctNoInvoicesInPeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn trong kỳ này'**
  String get acctNoInvoicesInPeriodTitle;

  /// No description provided for @acctNoInvoicesInPeriodMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Lập hàng loạt để tạo hóa đơn học phí cho kỳ đang chọn.'**
  String get acctNoInvoicesInPeriodMsg;

  /// No description provided for @acctShowingInvoicesPage.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiển thị {shown}/{total} hóa đơn (Trang {page}/{totalPages})'**
  String acctShowingInvoicesPage(Object shown, Object total, Object page, Object totalPages);

  /// No description provided for @acctLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get acctLoadMore;

  /// No description provided for @acctDueAndTapHint.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng: {date} · Chạm để thu tiền / biên lai'**
  String acctDueAndTapHint(Object date);

  /// No description provided for @acctDebtSummaryPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp công nợ kỳ {period}'**
  String acctDebtSummaryPeriod(Object period);

  /// No description provided for @acctInvoicesCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn'**
  String acctInvoicesCountChip(Object count);

  /// No description provided for @acctOfWhichOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Trong đó quá hạn'**
  String get acctOfWhichOverdue;

  /// No description provided for @acctRemindAllDebts.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc tất cả nợ'**
  String get acctRemindAllDebts;

  /// No description provided for @acctRemindOverdueOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhắc quá hạn'**
  String get acctRemindOverdueOnly;

  /// No description provided for @acctDebtListCount.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách công nợ ({count})'**
  String acctDebtListCount(Object count);

  /// No description provided for @acctNoDebtPeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không còn công nợ trong kỳ này'**
  String get acctNoDebtPeriodTitle;

  /// No description provided for @acctNoDebtPeriodMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả hóa đơn hợp lệ đã được thanh toán đủ.'**
  String get acctNoDebtPeriodMsg;

  /// No description provided for @acctDebtRowSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{className} · Hạn {dueDate} · Nợ {amount}'**
  String acctDebtRowSubtitle(Object className, Object dueDate, Object amount);

  /// No description provided for @acctFeeSchedulesCount.
  ///
  /// In vi, this message translates to:
  /// **'Biểu phí mẫu ({count})'**
  String acctFeeSchedulesCount(Object count);

  /// No description provided for @acctAddFeeScheduleAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Thêm mức thu'**
  String get acctAddFeeScheduleAction;

  /// No description provided for @acctNoFeeSchedulePeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có biểu phí cho kỳ {period}'**
  String acctNoFeeSchedulePeriodTitle(Object period);

  /// No description provided for @acctNoFeeSchedulePeriodMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập mức thu mẫu theo lớp để lập hóa đơn nhanh và chính xác.'**
  String get acctNoFeeSchedulePeriodMsg;

  /// No description provided for @acctCreateFeeScheduleBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo biểu phí mẫu'**
  String get acctCreateFeeScheduleBtn;

  /// No description provided for @acctFeeScheduleRulesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc áp dụng biểu phí & miễn giảm'**
  String get acctFeeScheduleRulesTitle;

  /// No description provided for @acctFeeScheduleRulesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn kế toán lập hóa đơn hàng loạt'**
  String get acctFeeScheduleRulesSubtitle;

  /// No description provided for @acctFeeScheduleRulesBody.
  ///
  /// In vi, this message translates to:
  /// **'Biểu phí theo từng lớp được ưu tiên hơn mức chung toàn trường. Khi kỳ kế toán đã chốt sổ, biểu phí không thể sửa hoặc xóa để bảo toàn đối chiếu.'**
  String get acctFeeScheduleRulesBody;

  /// No description provided for @acctDefaultDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng mặc định: {date}'**
  String acctDefaultDueDate(Object date);

  /// No description provided for @acctBusFeeShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiền xe'**
  String get acctBusFeeShortLabel;

  /// No description provided for @acctExtraFeeShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khoản khác'**
  String get acctExtraFeeShortLabel;

  /// No description provided for @acctDeductionDiscountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ'**
  String get acctDeductionDiscountLabel;

  /// No description provided for @acctEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get acctEdit;

  /// No description provided for @acctDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get acctDelete;

  /// No description provided for @acctRefundRequestsCount.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hoàn học phí ({count})'**
  String acctRefundRequestsCount(Object count);

  /// No description provided for @acctCreateRequestBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đề nghị'**
  String get acctCreateRequestBtn;

  /// No description provided for @acctRefundEligibleHint.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có thể lập yêu cầu hoàn học phí cho hóa đơn đã phát sinh thu tiền trong kỳ đang xem.'**
  String get acctRefundEligibleHint;

  /// No description provided for @acctNoRefundRequestsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu hoàn học phí'**
  String get acctNoRefundRequestsTitle;

  /// No description provided for @acctNoRefundRequestsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các yêu cầu chờ duyệt hoặc đã được Ban Giám hiệu phê duyệt sẽ hiển thị tại đây.'**
  String get acctNoRefundRequestsMsg;

  /// No description provided for @acctInvoiceNumberHash.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn #{id}'**
  String acctInvoiceNumberHash(Object id);

  /// No description provided for @acctPeriodPrefixDot.
  ///
  /// In vi, this message translates to:
  /// **' · Kỳ {period}'**
  String acctPeriodPrefixDot(Object period);

  /// No description provided for @acctRefundAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hoàn'**
  String get acctRefundAmountLabel;

  /// No description provided for @acctRequestedByPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Người đề nghị: {name}'**
  String acctRequestedByPrefix(Object name);

  /// No description provided for @acctApprovedBySuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Duyệt bởi: {name}'**
  String acctApprovedBySuffix(Object name);

  /// No description provided for @acctReviewNoteWithText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú duyệt: {note}'**
  String acctReviewNoteWithText(Object note);

  /// No description provided for @acctErrAmountsNonNegative.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản tiền phải là số nguyên không âm'**
  String get acctErrAmountsNonNegative;

  /// No description provided for @acctErrSelectClassroom.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn lớp áp dụng'**
  String get acctErrSelectClassroom;

  /// No description provided for @acctErrDueDateFormat.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng phải có dạng YYYY-MM-DD'**
  String get acctErrDueDateFormat;

  /// No description provided for @acctBulkCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lập hóa đơn hàng loạt · Kỳ {period}'**
  String acctBulkCreateTitle(Object period);

  /// No description provided for @acctScopeWholeSchool.
  ///
  /// In vi, this message translates to:
  /// **'Toàn trường'**
  String get acctScopeWholeSchool;

  /// No description provided for @acctScopeByClass.
  ///
  /// In vi, this message translates to:
  /// **'Theo lớp'**
  String get acctScopeByClass;

  /// No description provided for @acctTuitionBaseVndField.
  ///
  /// In vi, this message translates to:
  /// **'Học phí chính (VNĐ)'**
  String get acctTuitionBaseVndField;

  /// No description provided for @acctMealFeeVndField.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ăn (VNĐ)'**
  String get acctMealFeeVndField;

  /// No description provided for @acctBusFeeVndField.
  ///
  /// In vi, this message translates to:
  /// **'Tiền xe (VNĐ)'**
  String get acctBusFeeVndField;

  /// No description provided for @acctOtherExtraVndField.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu khác (VNĐ)'**
  String get acctOtherExtraVndField;

  /// No description provided for @acctDiscountVndField.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ (VNĐ)'**
  String get acctDiscountVndField;

  /// No description provided for @acctDueDateFieldFormat.
  ///
  /// In vi, this message translates to:
  /// **'Hạn thanh toán (YYYY-MM-DD)'**
  String get acctDueDateFieldFormat;

  /// No description provided for @acctDeductPriorMealSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Tự khấu trừ tiền ăn nghỉ có phép tháng trước'**
  String get acctDeductPriorMealSwitch;

  /// No description provided for @acctGeneralNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú chung'**
  String get acctGeneralNoteField;

  /// No description provided for @acctPreviewResultHeader.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xem trước'**
  String get acctPreviewResultHeader;

  /// No description provided for @acctStudentCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số học sinh'**
  String get acctStudentCountLabel;

  /// No description provided for @acctStudentsCountUnit.
  ///
  /// In vi, this message translates to:
  /// **'{count} bé'**
  String acctStudentsCountUnit(Object count);

  /// No description provided for @acctAlreadyInvoicedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã có hóa đơn kỳ này'**
  String get acctAlreadyInvoicedLabel;

  /// No description provided for @acctStandardPerStudentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức chuẩn / bé'**
  String get acctStandardPerStudentLabel;

  /// No description provided for @acctMealCreditDeductionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ tiền ăn ({count} bé)'**
  String acctMealCreditDeductionLabel(Object count);

  /// No description provided for @acctEstimatedTotalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng dự thu'**
  String get acctEstimatedTotalLabel;

  /// No description provided for @acctStep1PreviewBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1: Xem trước hóa đơn'**
  String get acctStep1PreviewBtn;

  /// No description provided for @acctStep2ConfirmCreateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2: Xác nhận lập {count} hóa đơn'**
  String acctStep2ConfirmCreateBtn(Object count);

  /// No description provided for @acctCannotCreateDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Không thể lập (đã trùng hóa đơn)'**
  String get acctCannotCreateDuplicate;

  /// No description provided for @acctErrFeesNonNegative.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản phí phải là số nguyên không âm'**
  String get acctErrFeesNonNegative;

  /// No description provided for @acctErrDueDateFormatFull.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng phải có định dạng YYYY-MM-DD'**
  String get acctErrDueDateFormatFull;

  /// No description provided for @acctAddFeeSchedulePeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm biểu phí kỳ {period}'**
  String acctAddFeeSchedulePeriodTitle(Object period);

  /// No description provided for @acctUpdateFeeScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật biểu phí mẫu'**
  String get acctUpdateFeeScheduleTitle;

  /// No description provided for @acctScopeSchoolDefault.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định toàn trường'**
  String get acctScopeSchoolDefault;

  /// No description provided for @acctExtraFeeVndField.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu (VNĐ)'**
  String get acctExtraFeeVndField;

  /// No description provided for @acctDueDateShortFormatField.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng (YYYY-MM-DD)'**
  String get acctDueDateShortFormatField;

  /// No description provided for @acctSaveFeeScheduleBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu biểu phí'**
  String get acctSaveFeeScheduleBtn;

  /// No description provided for @acctRecordPaymentClosed.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận thanh toán (Kỳ đã khóa)'**
  String get acctRecordPaymentClosed;

  /// No description provided for @acctRecordPayment.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận thanh toán'**
  String get acctRecordPayment;

  /// No description provided for @acctAdjustDiscountSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh miễn giảm / phụ thu'**
  String get acctAdjustDiscountSurcharge;

  /// No description provided for @acctViewPaymentsAndReceipts.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch sử thu & biên lai'**
  String get acctViewPaymentsAndReceipts;

  /// No description provided for @acctErrPaymentRange.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền thu phải từ 1 đến {max}'**
  String acctErrPaymentRange(Object max);

  /// No description provided for @acctErrNonCashRefRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản / ví điện tử bắt buộc nhập mã giao dịch đối soát'**
  String get acctErrNonCashRefRequired;

  /// No description provided for @acctStudentRemainingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{student} · Còn nợ {amount}'**
  String acctStudentRemainingSubtitle(Object student, Object amount);

  /// No description provided for @acctIdempotentPaymentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thu an toàn có khóa chống trùng'**
  String get acctIdempotentPaymentTitle;

  /// No description provided for @acctIdempotentRetryMsg.
  ///
  /// In vi, this message translates to:
  /// **'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này.'**
  String get acctIdempotentRetryMsg;

  /// No description provided for @acctAmountPaidVndField.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền thu (VNĐ)'**
  String get acctAmountPaidVndField;

  /// No description provided for @acctBankQrRefRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch ngân hàng / QR *'**
  String get acctBankQrRefRequiredField;

  /// No description provided for @acctNoteOptionalField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tùy chọn)'**
  String get acctNoteOptionalField;

  /// No description provided for @acctSlideUnlockPaymentHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền hợp lệ để mở khóa thanh trượt xác nhận.'**
  String get acctSlideUnlockPaymentHint;

  /// No description provided for @acctSlideUnlockPaymentRefHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền hợp lệ và mã giao dịch để mở khóa thanh trượt xác nhận.'**
  String get acctSlideUnlockPaymentRefHint;

  /// No description provided for @acctSlideConfirmPayment.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận ghi thu'**
  String get acctSlideConfirmPayment;

  /// No description provided for @acctSlideSubmittingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi ghi nhận thu'**
  String get acctSlideSubmittingPayment;

  /// No description provided for @acctPaymentFailedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không thể ghi nhận thanh toán học phí'**
  String get acctPaymentFailedFallback;

  /// No description provided for @acctErrAdjustPositive.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền điều chỉnh lớn hơn 0'**
  String get acctErrAdjustPositive;

  /// No description provided for @acctErrDiscountExceedsRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ không được vượt số tiền còn phải thu'**
  String get acctErrDiscountExceedsRemaining;

  /// No description provided for @acctErrAdjustReasonMinLen.
  ///
  /// In vi, this message translates to:
  /// **'Lý do điều chỉnh phải từ 5 ký tự trở lên'**
  String get acctErrAdjustReasonMinLen;

  /// No description provided for @acctAdjustInvoiceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh hóa đơn'**
  String get acctAdjustInvoiceTitle;

  /// No description provided for @acctSurchargeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu'**
  String get acctSurchargeLabel;

  /// No description provided for @acctAmountVndField.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền (VNĐ)'**
  String get acctAmountVndField;

  /// No description provided for @acctAdjustReasonField.
  ///
  /// In vi, this message translates to:
  /// **'Lý do điều chỉnh (tối thiểu 5 ký tự)'**
  String get acctAdjustReasonField;

  /// No description provided for @acctSaveAdjustmentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu điều chỉnh'**
  String get acctSaveAdjustmentBtn;

  /// No description provided for @acctPaymentsAndReceiptsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử thu & Biên lai'**
  String get acctPaymentsAndReceiptsTitle;

  /// No description provided for @acctStudentClassPeriodSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{student} · {className} · Kỳ {period}'**
  String acctStudentClassPeriodSubtitle(Object student, Object className, Object period);

  /// No description provided for @acctNoPaymentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch thanh toán'**
  String get acctNoPaymentsTitle;

  /// No description provided for @acctInvoiceNoPaymentsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn này chưa phát sinh lần thu tiền nào.'**
  String get acctInvoiceNoPaymentsMsg;

  /// No description provided for @acctTxnCodeLine.
  ///
  /// In vi, this message translates to:
  /// **'Mã GD: {ref}'**
  String acctTxnCodeLine(Object ref);

  /// No description provided for @acctTapToViewReceiptDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem chi tiết biên lai'**
  String get acctTapToViewReceiptDetail;

  /// No description provided for @acctReceiptHeaderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Biên lai thu tiền'**
  String get acctReceiptHeaderTitle;

  /// No description provided for @acctReceiptNumberLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số phiếu'**
  String get acctReceiptNumberLabel;

  /// No description provided for @acctPaymentTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức'**
  String get acctPaymentTypeLabel;

  /// No description provided for @acctThisPaymentAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền lần thu này'**
  String get acctThisPaymentAmount;

  /// No description provided for @acctCumulativePaidTotal.
  ///
  /// In vi, this message translates to:
  /// **'Lũy kế đã thu / Tổng'**
  String get acctCumulativePaidTotal;

  /// No description provided for @acctErrRefundRange.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hoàn phải từ 1 đến {max}'**
  String acctErrRefundRange(Object max);

  /// No description provided for @acctErrRefundReasonMinLen.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn phí tối thiểu 5 ký tự'**
  String get acctErrRefundReasonMinLen;

  /// No description provided for @acctCreateRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu hoàn học phí'**
  String get acctCreateRefundTitle;

  /// No description provided for @acctSelectPaidInvoiceField.
  ///
  /// In vi, this message translates to:
  /// **'Chọn hóa đơn đã thu'**
  String get acctSelectPaidInvoiceField;

  /// No description provided for @acctInvoiceDropdownItem.
  ///
  /// In vi, this message translates to:
  /// **'{student} ({className}) · Đã thu {paid}'**
  String acctInvoiceDropdownItem(Object student, Object className, Object paid);

  /// No description provided for @acctProposedRefundVndField.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đề nghị hoàn (VNĐ)'**
  String get acctProposedRefundVndField;

  /// No description provided for @acctRefundReasonField.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn phí (tối thiểu 5 ký tự)'**
  String get acctRefundReasonField;

  /// No description provided for @acctSubmitRefundRequestBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề nghị hoàn phí'**
  String get acctSubmitRefundRequestBtn;

  /// No description provided for @acctErrPaidDateFormat.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi phải có định dạng YYYY-MM-DD'**
  String get acctErrPaidDateFormat;

  /// No description provided for @acctErrRefundDocRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập số chứng từ chi hoàn tiền'**
  String get acctErrRefundDocRequired;

  /// No description provided for @acctErrBankTransferRefRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản bắt buộc nhập mã giao dịch'**
  String get acctErrBankTransferRefRequired;

  /// No description provided for @acctPayTuitionRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi trả hoàn học phí'**
  String get acctPayTuitionRefundTitle;

  /// No description provided for @acctConfirmRefundPayoutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chi hoàn tiền'**
  String get acctConfirmRefundPayoutTitle;

  /// No description provided for @acctActualPaidDateField.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi thực tế (YYYY-MM-DD)'**
  String get acctActualPaidDateField;

  /// No description provided for @acctExpenseVoucherRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Số chứng từ chi *'**
  String get acctExpenseVoucherRequiredField;

  /// No description provided for @acctBankRefRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch chuyển khoản *'**
  String get acctBankRefRequiredField;

  /// No description provided for @acctSlideUnlockRefundHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ ngày chi, số chứng từ để mở khóa thanh trượt.'**
  String get acctSlideUnlockRefundHint;

  /// No description provided for @acctSlideUnlockRefundRefHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ ngày chi, số chứng từ và mã giao dịch để mở khóa thanh trượt.'**
  String get acctSlideUnlockRefundRefHint;

  /// No description provided for @acctSlideConfirmRefund.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận chi hoàn phí'**
  String get acctSlideConfirmRefund;

  /// No description provided for @acctSlideSubmittingRefund.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh chi hoàn'**
  String get acctSlideSubmittingRefund;

  /// No description provided for @acctRefundPayFailedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không thể ghi nhận chi hoàn học phí'**
  String get acctRefundPayFailedFallback;

  /// No description provided for @acctDeliveredOrdersCount.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã giao chờ chi ({count})'**
  String acctDeliveredOrdersCount(Object count);

  /// No description provided for @acctNoPendingOrdersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn mua sắm chờ thanh toán'**
  String get acctNoPendingOrdersTitle;

  /// No description provided for @acctNoPendingOrdersMsg.
  ///
  /// In vi, this message translates to:
  /// **'Mọi đơn đã giao đều đã được ghi chi đầy đủ.'**
  String get acctNoPendingOrdersMsg;

  /// No description provided for @acctOrderDateLine.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đặt: {date}'**
  String acctOrderDateLine(Object date);

  /// No description provided for @acctDeliveredBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao'**
  String get acctDeliveredBadge;

  /// No description provided for @acctOrderTotalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đơn'**
  String get acctOrderTotalLabel;

  /// No description provided for @acctRemainingToPayLabel.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải chi'**
  String get acctRemainingToPayLabel;

  /// No description provided for @acctPurchaseLedgerHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chi mua sắm kỳ {period} ({count})'**
  String acctPurchaseLedgerHeader(Object period, Object count);

  /// No description provided for @acctTotalPaidInPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đã chi trong kỳ'**
  String get acctTotalPaidInPeriod;

  /// No description provided for @acctNoPurchaseVouchersPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chứng từ chi mua sắm trong kỳ'**
  String get acctNoPurchaseVouchersPeriod;

  /// No description provided for @acctDocShort.
  ///
  /// In vi, this message translates to:
  /// **' · CT {doc}'**
  String acctDocShort(Object doc);

  /// No description provided for @acctOperatingRequestsCount.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất chi vận hành ({count})'**
  String acctOperatingRequestsCount(Object count);

  /// No description provided for @acctCreateProposalBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đề xuất'**
  String get acctCreateProposalBtn;

  /// No description provided for @acctNoOperatingRequestsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đề xuất chi vận hành'**
  String get acctNoOperatingRequestsTitle;

  /// No description provided for @acctNoOperatingRequestsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đề xuất chi điện, nước, bảo trì để Ban Giám hiệu phê duyệt trước khi chi.'**
  String get acctNoOperatingRequestsMsg;

  /// No description provided for @acctOperatingLedgerHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chi vận hành {month} ({count})'**
  String acctOperatingLedgerHeader(Object month, Object count);

  /// No description provided for @acctTotalOperatingMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi vận hành tháng'**
  String get acctTotalOperatingMonth;

  /// No description provided for @acctNoOperatingExpensesMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản chi vận hành trong tháng'**
  String get acctNoOperatingExpensesMonth;

  /// No description provided for @acctProposedAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đề xuất'**
  String get acctProposedAmountLabel;

  /// No description provided for @acctReviewCommentLine.
  ///
  /// In vi, this message translates to:
  /// **'Ý kiến duyệt: {note}'**
  String acctReviewCommentLine(Object note);

  /// No description provided for @acctSalaryProtectedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu lương đang được bảo vệ'**
  String get acctSalaryProtectedTitle;

  /// No description provided for @acctSalaryProtectedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn \"Hiện lương\" để đối chiếu tạm thời; hệ thống tự ẩn lại sau khi không thao tác.'**
  String get acctSalaryProtectedMsg;

  /// No description provided for @acctTotalPayrollMonthHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quỹ lương {month}'**
  String acctTotalPayrollMonthHeader(Object month);

  /// No description provided for @acctPayslipsFullCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu lương'**
  String acctPayslipsFullCount(Object count);

  /// No description provided for @acctTotalNetPayLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thực lĩnh'**
  String get acctTotalNetPayLabel;

  /// No description provided for @acctNoPayrollMonthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng lương tháng này'**
  String get acctNoPayrollMonthTitle;

  /// No description provided for @acctNoPayrollMonthMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận Nhân sự cần lập bảng lương nháp trước khi Kế toán đối soát và chi trả.'**
  String get acctNoPayrollMonthMsg;

  /// No description provided for @acctGrossShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lương gộp'**
  String get acctGrossShortLabel;

  /// No description provided for @acctNetShortLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh'**
  String get acctNetShortLabel;

  /// No description provided for @acctWorkAndInsuranceLine.
  ///
  /// In vi, this message translates to:
  /// **'Công: {actual}/{standard} · BHXH: {status}'**
  String acctWorkAndInsuranceLine(Object actual, Object standard, Object status);

  /// No description provided for @acctInsuranceConfirmHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác nhận BHXH và ghi căn cứ trong mục Điều chỉnh trước khi chuyển chờ HT duyệt.'**
  String get acctInsuranceConfirmHint;

  /// No description provided for @acctPaidOnDate.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {date}'**
  String acctPaidOnDate(Object date);

  /// No description provided for @acctErrPayeeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên đơn vị / người nhận tiền'**
  String get acctErrPayeeRequired;

  /// No description provided for @acctErrExpenseDescRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập nội dung khoản chi'**
  String get acctErrExpenseDescRequired;

  /// No description provided for @acctErrProposedAmountPositive.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đề xuất phải là số nguyên dương'**
  String get acctErrProposedAmountPositive;

  /// No description provided for @acctCreateOperatingRequestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đề xuất chi vận hành'**
  String get acctCreateOperatingRequestTitle;

  /// No description provided for @acctPayeeRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị / người nhận tiền *'**
  String get acctPayeeRequiredField;

  /// No description provided for @acctExpenseDescRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung khoản chi *'**
  String get acctExpenseDescRequiredField;

  /// No description provided for @acctProposedAmountVndField.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đề xuất (VNĐ) *'**
  String get acctProposedAmountVndField;

  /// No description provided for @acctSubmittingProposal.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi đề xuất...'**
  String get acctSubmittingProposal;

  /// No description provided for @acctSubmitProposalForApproval.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề xuất chờ duyệt'**
  String get acctSubmitProposalForApproval;

  /// No description provided for @acctOperatingRequestFailedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không thể gửi đề xuất chi vận hành'**
  String get acctOperatingRequestFailedFallback;

  /// No description provided for @acctErrAdjustmentsNonNegative.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản điều chỉnh phải là số nguyên không âm'**
  String get acctErrAdjustmentsNonNegative;

  /// No description provided for @acctErrInsuranceBasisRequired.
  ///
  /// In vi, this message translates to:
  /// **'Khi xác nhận BHXH, cần nhập căn cứ đối soát bảo hiểm'**
  String get acctErrInsuranceBasisRequired;

  /// No description provided for @acctAdjustPayslipTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh phiếu lương'**
  String get acctAdjustPayslipTitle;

  /// No description provided for @acctBonusAllowanceVndField.
  ///
  /// In vi, this message translates to:
  /// **'Thưởng / phụ cấp khác (VNĐ)'**
  String get acctBonusAllowanceVndField;

  /// No description provided for @acctInsuranceDedVndField.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ BHXH (VNĐ)'**
  String get acctInsuranceDedVndField;

  /// No description provided for @acctSalaryAdvanceVndField.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ứng lương (VNĐ)'**
  String get acctSalaryAdvanceVndField;

  /// No description provided for @acctOtherDedVndField.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ khác (VNĐ)'**
  String get acctOtherDedVndField;

  /// No description provided for @acctConfirmInsuranceSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã đối soát khoản BHXH'**
  String get acctConfirmInsuranceSwitch;

  /// No description provided for @acctInsuranceBasisField.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ đối soát BHXH'**
  String get acctInsuranceBasisField;

  /// No description provided for @acctInsuranceBasisHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Mức đóng 10.5% theo HĐLĐ'**
  String get acctInsuranceBasisHint;

  /// No description provided for @acctAccountantNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú kế toán'**
  String get acctAccountantNoteField;

  /// No description provided for @acctSavePayrollAdjustBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu điều chỉnh lương'**
  String get acctSavePayrollAdjustBtn;

  /// No description provided for @acctErrPayrollPaidDateFormat.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi trả phải có định dạng YYYY-MM-DD'**
  String get acctErrPayrollPaidDateFormat;

  /// No description provided for @acctErrPayrollRefRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc nhập số chứng từ / mã giao dịch chi lương'**
  String get acctErrPayrollRefRequired;

  /// No description provided for @acctConfirmPayrollPayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chi trả lương'**
  String get acctConfirmPayrollPayTitle;

  /// No description provided for @acctEmployeePeriodSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{employee} · Kỳ {month}/{year}'**
  String acctEmployeePeriodSubtitle(Object employee, Object month, Object year);

  /// No description provided for @acctConfirmApprovedPayrollAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chi trả lương đã duyệt'**
  String get acctConfirmApprovedPayrollAlertTitle;

  /// No description provided for @acctConfirmApprovedPayrollAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi gửi máy chủ xác nhận, trạng thái phiếu lương sẽ chuyển sang Đã chi và ghi sổ quỹ.'**
  String get acctConfirmApprovedPayrollAlertMsg;

  /// No description provided for @acctPayrollPaidDateField.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi lương (YYYY-MM-DD)'**
  String get acctPayrollPaidDateField;

  /// No description provided for @acctVoucherOrRefRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Số chứng từ / Mã giao dịch *'**
  String get acctVoucherOrRefRequiredField;

  /// No description provided for @acctSlideUnlockPayrollHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ngày chi và số chứng từ / mã giao dịch để mở khóa thanh trượt xác nhận.'**
  String get acctSlideUnlockPayrollHint;

  /// No description provided for @acctSlideConfirmPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận chi lương'**
  String get acctSlideConfirmPayroll;

  /// No description provided for @acctSlideSubmittingPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh chi lương'**
  String get acctSlideSubmittingPayroll;

  /// No description provided for @acctPoDisburseSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{code} · {supplier} (Còn {remaining})'**
  String acctPoDisburseSubtitle(Object code, Object supplier, Object remaining);

  /// No description provided for @acctSlideConfirmPurchase.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận chi mua sắm'**
  String get acctSlideConfirmPurchase;

  /// No description provided for @acctSlideSubmittingPurchase.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh chi mua sắm'**
  String get acctSlideSubmittingPurchase;

  /// No description provided for @acctRecordApprovedOperatingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi sổ chi vận hành đã duyệt'**
  String get acctRecordApprovedOperatingTitle;

  /// No description provided for @acctSlideConfirmOperating.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận chi vận hành'**
  String get acctSlideConfirmOperating;

  /// No description provided for @acctSlideSubmittingOperating.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lệnh chi vận hành'**
  String get acctSlideSubmittingOperating;

  /// No description provided for @acctErrDisburseRange.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền chi phải từ 1 đến {max}'**
  String acctErrDisburseRange(Object max);

  /// No description provided for @acctErrExpenseDocRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc nhập số chứng từ chi'**
  String get acctErrExpenseDocRequired;

  /// No description provided for @acctIdempotentDisburseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiền có khóa chống trùng phiên giao dịch'**
  String get acctIdempotentDisburseTitle;

  /// No description provided for @acctIdempotentDisburseMsg.
  ///
  /// In vi, this message translates to:
  /// **'Khóa chống trùng được giữ nguyên khi thử lại trong cùng hộp thoại này. Kiểm tra chứng từ trước khi trượt.'**
  String get acctIdempotentDisburseMsg;

  /// No description provided for @acctExpenseAmountVndField.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền chi (VNĐ)'**
  String get acctExpenseAmountVndField;

  /// No description provided for @acctDisburseFailedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không thể ghi nhận khoản chi'**
  String get acctDisburseFailedFallback;

  /// No description provided for @acctCashbookIssuesAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện {count} bút toán cần kiểm tra chứng từ'**
  String acctCashbookIssuesAlertTitle(Object count);

  /// No description provided for @acctUnreconciledDaysAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} ngày chưa đối soát quỹ cuối ngày'**
  String acctUnreconciledDaysAlertTitle(Object count);

  /// No description provided for @acctCashbookVerifyAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra sao kê ngân hàng và biên bản kiểm quỹ để đảm bảo khớp sổ trước khi chốt kỳ.'**
  String get acctCashbookVerifyAlertMsg;

  /// No description provided for @acctCashflowDistributionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ dòng tiền sổ quỹ'**
  String get acctCashflowDistributionTitle;

  /// No description provided for @acctNetDiffColon.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch ròng: {amount}'**
  String acctNetDiffColon(Object amount);

  /// No description provided for @acctTotalInflowLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu'**
  String get acctTotalInflowLabel;

  /// No description provided for @acctTotalOutflowLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi'**
  String get acctTotalOutflowLabel;

  /// No description provided for @acctInOutByChannelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cân đối Thu · Chi theo kênh thanh toán'**
  String get acctInOutByChannelTitle;

  /// No description provided for @acctPeriodTotalInflow.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu trong kỳ'**
  String get acctPeriodTotalInflow;

  /// No description provided for @acctPeriodTotalOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi trong kỳ'**
  String get acctPeriodTotalOutflow;

  /// No description provided for @acctPeriodEndingNet.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch ròng cuối kỳ'**
  String get acctPeriodEndingNet;

  /// No description provided for @acctCashInOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt (Thu / Chi)'**
  String get acctCashInOutLabel;

  /// No description provided for @acctBankInOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản (Thu / Chi)'**
  String get acctBankInOutLabel;

  /// No description provided for @acctWalletInOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử (Thu / Chi)'**
  String get acctWalletInOutLabel;

  /// No description provided for @acctDailyReconCountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát quỹ cuối ngày ({count} ngày)'**
  String acctDailyReconCountTitle(Object count);

  /// No description provided for @acctDaysUnreconciledCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày chưa đối soát'**
  String acctDaysUnreconciledCount(Object count);

  /// No description provided for @acctAllActiveDaysReconciled.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối soát đủ các ngày phát sinh'**
  String get acctAllActiveDaysReconciled;

  /// No description provided for @acctPendingCountShort.
  ///
  /// In vi, this message translates to:
  /// **'{count} chờ'**
  String acctPendingCountShort(Object count);

  /// No description provided for @acctCompleteShort.
  ///
  /// In vi, this message translates to:
  /// **'Đủ'**
  String get acctCompleteShort;

  /// No description provided for @acctCashbookEntriesCount.
  ///
  /// In vi, this message translates to:
  /// **'Bút toán sổ quỹ ({count})'**
  String acctCashbookEntriesCount(Object count);

  /// No description provided for @acctNoCashbookEntriesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phát sinh bút toán trong tháng'**
  String get acctNoCashbookEntriesTitle;

  /// No description provided for @acctNoCashbookEntriesMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản thu học phí, hoàn tiền, chi mua sắm, chi vận hành và chi lương sẽ tự động lên sổ.'**
  String get acctNoCashbookEntriesMsg;

  /// No description provided for @acctShowingCashbookPage.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiển thị {shown}/{total} bút toán (Trang {page}/{totalPages})'**
  String acctShowingCashbookPage(Object shown, Object total, Object page, Object totalPages);

  /// No description provided for @acctDayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date}'**
  String acctDayTitle(Object date);

  /// No description provided for @acctDaySummarySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} GD · Thu {inflow} · Chi {outflow}'**
  String acctDaySummarySubtitle(Object count, Object inflow, Object outflow);

  /// No description provided for @acctReconEvidenceLine.
  ///
  /// In vi, this message translates to:
  /// **'Chứng từ: {ref} · Bởi {actor} (Lần {rev})'**
  String acctReconEvidenceLine(Object ref, Object actor, Object rev);

  /// No description provided for @acctHistoryCountBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử ({count})'**
  String acctHistoryCountBtn(Object count);

  /// No description provided for @acctReconcileCashBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát quỹ'**
  String get acctReconcileCashBtn;

  /// No description provided for @acctUpdateReconBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật đối soát'**
  String get acctUpdateReconBtn;

  /// No description provided for @acctAuditBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký kiểm toán lương & kỳ kế toán'**
  String get acctAuditBannerTitle;

  /// No description provided for @acctAuditBannerMsg.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thao tác điều chỉnh BHXH, chuyển duyệt, chi trả lương và chốt/mở kỳ đều được lưu vết bất biến.'**
  String get acctAuditBannerMsg;

  /// No description provided for @acctAuditMobileScopeMsg.
  ///
  /// In vi, this message translates to:
  /// **'Trên di động xem nhật ký lương, lịch sử chốt/mở kỳ và nhật ký con (điều chỉnh hóa đơn, đối soát ngày). Nhật ký kiểm toán tài chính toàn trường nằm trên bản Web.'**
  String get acctAuditMobileScopeMsg;

  /// No description provided for @acctPeriodHistoryCount.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chốt / mở kỳ kế toán ({count})'**
  String acctPeriodHistoryCount(Object count);

  /// No description provided for @acctPayrollAuditCount.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký kiểm toán lương ({count})'**
  String acctPayrollAuditCount(Object count);

  /// No description provided for @acctNoPayrollAuditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhật ký kiểm toán lương'**
  String get acctNoPayrollAuditTitle;

  /// No description provided for @acctNoPayrollAuditMsg.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử điều chỉnh, đối soát và chi trả bảng lương sẽ được ghi nhận đầy đủ tại đây.'**
  String get acctNoPayrollAuditMsg;

  /// No description provided for @acctNoteWithText.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú: {note}'**
  String acctNoteWithText(Object note);

  /// No description provided for @acctChangedFieldsLine.
  ///
  /// In vi, this message translates to:
  /// **'Trường thay đổi: {fields}'**
  String acctChangedFieldsLine(Object fields);

  /// No description provided for @acctShowingRecordsCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiển thị {shown}/{total} bản ghi'**
  String acctShowingRecordsCount(Object shown, Object total);

  /// No description provided for @acctActionWithRevision.
  ///
  /// In vi, this message translates to:
  /// **'{action} (Lần {rev})'**
  String acctActionWithRevision(Object action, Object rev);

  /// No description provided for @acctNoAdditionalNote.
  ///
  /// In vi, this message translates to:
  /// **'Không có ghi chú bổ sung.'**
  String get acctNoAdditionalNote;

  /// No description provided for @acctErrReconNonNegative.
  ///
  /// In vi, this message translates to:
  /// **'Các số liệu kiểm kê phải là số nguyên không âm'**
  String get acctErrReconNonNegative;

  /// No description provided for @acctErrReconEvidenceRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc nhập mã sao kê ngân hàng hoặc số biên bản kiểm quỹ'**
  String get acctErrReconEvidenceRequired;

  /// No description provided for @acctErrReconReasonMinLen.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật đối soát cần ghi lý do thay đổi tối thiểu 5 ký tự'**
  String get acctErrReconReasonMinLen;

  /// No description provided for @acctReconSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát quỹ ngày {date}'**
  String acctReconSheetTitle(Object date);

  /// No description provided for @acctReconBookSummary.
  ///
  /// In vi, this message translates to:
  /// **'Sổ sách: TM {cashIn}/{cashOut} · NH {bankIn}/{bankOut}'**
  String acctReconBookSummary(Object cashIn, Object cashOut, Object bankIn, Object bankOut);

  /// No description provided for @acctActualCashInField.
  ///
  /// In vi, this message translates to:
  /// **'Thực thu Tiền mặt (VNĐ)'**
  String get acctActualCashInField;

  /// No description provided for @acctActualCashOutField.
  ///
  /// In vi, this message translates to:
  /// **'Thực chi Tiền mặt (VNĐ)'**
  String get acctActualCashOutField;

  /// No description provided for @acctActualBankInField.
  ///
  /// In vi, this message translates to:
  /// **'Thực thu Ngân hàng (VNĐ)'**
  String get acctActualBankInField;

  /// No description provided for @acctActualBankOutField.
  ///
  /// In vi, this message translates to:
  /// **'Thực chi Ngân hàng (VNĐ)'**
  String get acctActualBankOutField;

  /// No description provided for @acctActualWalletInField.
  ///
  /// In vi, this message translates to:
  /// **'Thực thu Ví điện tử (VNĐ)'**
  String get acctActualWalletInField;

  /// No description provided for @acctActualWalletOutField.
  ///
  /// In vi, this message translates to:
  /// **'Thực chi Ví điện tử (VNĐ)'**
  String get acctActualWalletOutField;

  /// No description provided for @acctReconEvidenceField.
  ///
  /// In vi, this message translates to:
  /// **'Mã sao kê / Chứng từ đối chiếu *'**
  String get acctReconEvidenceField;

  /// No description provided for @acctReconEvidenceHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: SK-VCB-20261203'**
  String get acctReconEvidenceHint;

  /// No description provided for @acctReconNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú đối soát'**
  String get acctReconNoteField;

  /// No description provided for @acctReconUpdateReasonField.
  ///
  /// In vi, this message translates to:
  /// **'Lý do cập nhật lại (tối thiểu 5 ký tự) *'**
  String get acctReconUpdateReasonField;

  /// No description provided for @acctSaveDailyReconBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu đối soát cuối ngày'**
  String get acctSaveDailyReconBtn;

  /// No description provided for @acctReconHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử đối soát ngày {date}'**
  String acctReconHistoryTitle(Object date);

  /// No description provided for @acctReconHistorySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiên bản kiểm quỹ đã lưu (đối chiếu thủ công với sao kê)'**
  String acctReconHistorySubtitle(Object count);

  /// No description provided for @acctRevisionNumber.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản #{rev}'**
  String acctRevisionNumber(Object rev);

  /// No description provided for @acctActualInOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thực tế (Thu / Chi)'**
  String get acctActualInOutLabel;

  /// No description provided for @acctBookInOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sổ sách (Thu / Chi)'**
  String get acctBookInOutLabel;

  /// No description provided for @acctEditReasonLine.
  ///
  /// In vi, this message translates to:
  /// **'Lý do sửa: {reason}'**
  String acctEditReasonLine(Object reason);

  /// No description provided for @acctPendingPaymentFixedIntent.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu đang chờ xác minh. Số tiền và nội dung được giữ nguyên. Sau khi tải lại sổ thu, bạn có thể xác nhận lại cùng yêu cầu; ứng dụng không tự gửi lại.'**
  String get acctPendingPaymentFixedIntent;

  /// No description provided for @acctRetryPendingPayment.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại khoản thu đang chờ'**
  String get acctRetryPendingPayment;

  /// No description provided for @acctPendingExpenseFixedIntent.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác chi/lương đang chờ xác minh kết quả từ máy chủ. Nội dung và khóa chống trùng được đóng băng để ngăn chi trùng.'**
  String get acctPendingExpenseFixedIntent;

  /// No description provided for @acctRetryPendingExpense.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại đúng khoản chi đang chờ'**
  String get acctRetryPendingExpense;

  /// No description provided for @acctRestoredPendingWriteNotice.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện một thao tác tài chính trước khi đóng ứng dụng chưa xác minh kết quả (mã tham chiếu: {target}). Hãy tải lại sổ để đối soát trước khi thao tác mới.'**
  String acctRestoredPendingWriteNotice(Object target);

  /// No description provided for @acctConfirmLedgerReconciled.
  ///
  /// In vi, this message translates to:
  /// **'Đã kiểm tra sổ thực tế — mở khóa thao tác'**
  String get acctConfirmLedgerReconciled;

  /// No description provided for @acctGeneratePayrollBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tính bảng lương tháng'**
  String get acctGeneratePayrollBtn;

  /// No description provided for @acctGeneratePayrollConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tính bảng lương nháp {month}'**
  String acctGeneratePayrollConfirmTitle(String month);

  /// No description provided for @acctGeneratePayrollConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống sẽ tổng hợp bảng chấm công tháng và định mức lương hợp đồng để sinh hoặc cập nhật các phiếu lương nháp trong kỳ.'**
  String get acctGeneratePayrollConfirmMsg;

  /// No description provided for @acctSalaryConfigBtn.
  ///
  /// In vi, this message translates to:
  /// **'Định mức lương HĐ'**
  String get acctSalaryConfigBtn;

  /// No description provided for @acctSalaryConfigSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Định mức lương hợp đồng'**
  String get acctSalaryConfigSheetTitle;

  /// No description provided for @acctSalaryConfigEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ nhân sự để cấu hình định mức lương.'**
  String get acctSalaryConfigEmpty;

  /// No description provided for @acctBaseSalaryField.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản tháng (₫)'**
  String get acctBaseSalaryField;

  /// No description provided for @acctPositionAllowanceField.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp chức vụ (₫)'**
  String get acctPositionAllowanceField;

  /// No description provided for @acctLunchAllowanceField.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa (₫)'**
  String get acctLunchAllowanceField;

  /// No description provided for @acctStandardWorkDaysField.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công chuẩn / tháng'**
  String get acctStandardWorkDaysField;

  /// No description provided for @acctSaveSalaryConfigBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu định mức lương'**
  String get acctSaveSalaryConfigBtn;

  /// No description provided for @announcementsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get announcementsTitle;

  /// No description provided for @announcementsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo lớp'**
  String get announcementsNewTitle;

  /// No description provided for @announcementsNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo'**
  String get announcementsNewAction;

  /// No description provided for @announcementsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo lớp'**
  String get announcementsEmptyTitle;

  /// No description provided for @announcementsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo mới của lớp sẽ hiện ở đây.'**
  String get announcementsEmptyMessage;

  /// No description provided for @announcementsTargetClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận tin'**
  String get announcementsTargetClass;

  /// No description provided for @announcementsTitleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get announcementsTitleLabel;

  /// No description provided for @announcementsTitleError.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề cần 1–160 ký tự.'**
  String get announcementsTitleError;

  /// No description provided for @announcementsContentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get announcementsContentLabel;

  /// No description provided for @announcementsContentError.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cần 1–2.000 ký tự.'**
  String get announcementsContentError;

  /// No description provided for @announcementsSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tới phụ huynh lớp'**
  String get announcementsSubmit;

  /// No description provided for @announcementsConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi thông báo?'**
  String get announcementsConfirmTitle;

  /// No description provided for @announcementsConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Gửi cho tất cả phụ huynh lớp {className}? Không thể thu hồi.'**
  String announcementsConfirmMessage(String className);

  /// No description provided for @announcementsCreatedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi tới phụ huynh lớp.'**
  String get announcementsCreatedSuccess;

  /// No description provided for @announcementsByAuthor.
  ///
  /// In vi, this message translates to:
  /// **'{author} · {time}'**
  String announcementsByAuthor(String author, String time);

  /// No description provided for @announcementsAllClasses.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lớp'**
  String get announcementsAllClasses;

  /// No description provided for @rdAnnOpenCareSameDay.
  ///
  /// In vi, this message translates to:
  /// **'Xem Sổ bé ngày này'**
  String get rdAnnOpenCareSameDay;

  /// No description provided for @rdAnnMessageTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi với giáo viên'**
  String get rdAnnMessageTeacher;

  /// No description provided for @rdAnnLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm hoạt động cũ hơn'**
  String get rdAnnLoadMore;

  /// No description provided for @rdAnnFilterMyChildClass.
  ///
  /// In vi, this message translates to:
  /// **'Theo lớp của bé'**
  String get rdAnnFilterMyChildClass;

  /// No description provided for @rdAnnFilterAllAnnouncements.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả thông báo'**
  String get rdAnnFilterAllAnnouncements;

  /// No description provided for @announcementsQuickTemplatesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu soạn nhanh'**
  String get announcementsQuickTemplatesLabel;

  /// No description provided for @announcementsTplSuppliesChip.
  ///
  /// In vi, this message translates to:
  /// **'Đồ dùng đầu tuần'**
  String get announcementsTplSuppliesChip;

  /// No description provided for @announcementsTplSuppliesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dặn dò chuẩn bị đồ dùng cá nhân đầu tuần cho các con'**
  String get announcementsTplSuppliesTitle;

  /// No description provided for @announcementsTplSuppliesBody.
  ///
  /// In vi, this message translates to:
  /// **'Kính gửi Quý Phụ huynh, đầu tuần mới nhờ bố mẹ chuẩn bị quần áo dự phòng, khăn mặt và bình nước cá nhân ghi tên bé trong ba lô giúp cô nhé. Trân trọng cảm ơn!'**
  String get announcementsTplSuppliesBody;

  /// No description provided for @announcementsTplWarmthChip.
  ///
  /// In vi, this message translates to:
  /// **'Giữ ấm giao mùa'**
  String get announcementsTplWarmthChip;

  /// No description provided for @announcementsTplWarmthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý giữ ấm sức khỏe cho các con khi chuyển mùa'**
  String get announcementsTplWarmthTitle;

  /// No description provided for @announcementsTplWarmthBody.
  ///
  /// In vi, this message translates to:
  /// **'Kính gửi Quý Phụ huynh, thời tiết sáng sớm và chiều muộn chuyển lạnh, nhờ bố mẹ mặc thêm áo khoác mỏng và gửi kèm 1–2 bộ đồ dài tay trong cặp cho các con ạ.'**
  String get announcementsTplWarmthBody;

  /// No description provided for @announcementsTplGrowthChip.
  ///
  /// In vi, this message translates to:
  /// **'Lịch cân đo'**
  String get announcementsTplGrowthChip;

  /// No description provided for @announcementsTplGrowthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lịch cân đo & theo dõi sức khỏe định kỳ'**
  String get announcementsTplGrowthTitle;

  /// No description provided for @announcementsTplGrowthBody.
  ///
  /// In vi, this message translates to:
  /// **'Kính gửi Quý Phụ huynh, tuần này lớp tổ chức cân đo chiều cao, cân nặng định kỳ và cập nhật trên ứng dụng. Nhờ bố mẹ cho các con đi học đầy đủ, đúng giờ nhé ạ!'**
  String get announcementsTplGrowthBody;

  /// No description provided for @announcementsTplActivityChip.
  ///
  /// In vi, this message translates to:
  /// **'Trải nghiệm lớp'**
  String get announcementsTplActivityChip;

  /// No description provided for @announcementsTplActivityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo hoạt động trải nghiệm & vui chơi tập thể'**
  String get announcementsTplActivityTitle;

  /// No description provided for @announcementsTplActivityBody.
  ///
  /// In vi, this message translates to:
  /// **'Kính gửi Quý Phụ huynh, lớp sẽ tổ chức hoạt động trải nghiệm kỹ năng cho các con. Nhờ bố mẹ cho bé mặc trang phục gọn gàng, thoải mái để con tham gia vui vẻ nhé!'**
  String get announcementsTplActivityBody;

  /// No description provided for @attendanceParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên cần'**
  String get attendanceParentTitle;

  /// No description provided for @attendanceTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh lớp'**
  String get attendanceTeacherTitle;

  /// No description provided for @attendanceNoChild.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa liên kết học sinh nào.'**
  String get attendanceNoChild;

  /// No description provided for @attendanceRequestLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ phép'**
  String get attendanceRequestLeave;

  /// No description provided for @attendancePrevMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get attendancePrevMonth;

  /// No description provided for @attendanceNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get attendanceNextMonth;

  /// No description provided for @attendanceSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan tháng'**
  String get attendanceSummaryTitle;

  /// No description provided for @attendanceCalendarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch điểm danh'**
  String get attendanceCalendarTitle;

  /// No description provided for @attendanceDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết theo ngày'**
  String get attendanceDetailsTitle;

  /// No description provided for @attendanceEmptyMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này chưa có điểm danh.'**
  String get attendanceEmptyMonth;

  /// No description provided for @attendanceShortPresent.
  ///
  /// In vi, this message translates to:
  /// **'CM'**
  String get attendanceShortPresent;

  /// No description provided for @attendanceShortLate.
  ///
  /// In vi, this message translates to:
  /// **'M'**
  String get attendanceShortLate;

  /// No description provided for @attendanceShortAbsent.
  ///
  /// In vi, this message translates to:
  /// **'V'**
  String get attendanceShortAbsent;

  /// No description provided for @attendanceShortAbsentPermission.
  ///
  /// In vi, this message translates to:
  /// **'P'**
  String get attendanceShortAbsentPermission;

  /// No description provided for @attendanceCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đến'**
  String get attendanceCheckIn;

  /// No description provided for @attendanceCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ về'**
  String get attendanceCheckOut;

  /// No description provided for @attendancePicker.
  ///
  /// In vi, this message translates to:
  /// **'Người đón'**
  String get attendancePicker;

  /// No description provided for @attendanceRecordedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi'**
  String get attendanceRecordedBy;

  /// No description provided for @attendanceEmptyClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có học sinh.'**
  String get attendanceEmptyClass;

  /// No description provided for @attendanceMarkAllPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt tất cả'**
  String get attendanceMarkAllPresent;

  /// No description provided for @attendanceUnsavedTag.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu'**
  String get attendanceUnsavedTag;

  /// No description provided for @attendanceAddNote.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ghi chú'**
  String get attendanceAddNote;

  /// No description provided for @attendanceEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ghi chú'**
  String get attendanceEditNote;

  /// No description provided for @attendanceNoteSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú · {name}'**
  String attendanceNoteSheetTitle(String name);

  /// No description provided for @attendanceClearNote.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ghi chú'**
  String get attendanceClearNote;

  /// No description provided for @attendanceSaveCount.
  ///
  /// In vi, this message translates to:
  /// **'Lưu điểm danh ({count})'**
  String attendanceSaveCount(int count);

  /// No description provided for @attendanceNoChanges.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi để lưu'**
  String get attendanceNoChanges;

  /// No description provided for @attendanceDiscardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi điểm danh chưa lưu sẽ bị mất.'**
  String get attendanceDiscardMessage;

  /// No description provided for @attendanceSaveAllSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu điểm danh cho {count} học sinh.'**
  String attendanceSaveAllSuccess(int count);

  /// No description provided for @attendanceSavePartial.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {saved} học sinh, {failed} học sinh chưa lưu được. Kiểm tra các dòng báo lỗi.'**
  String attendanceSavePartial(int saved, int failed);

  /// No description provided for @attendanceSaveUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Một số mục quá thời gian chờ. Đã tải lại để kiểm tra.'**
  String get attendanceSaveUnknown;

  /// No description provided for @attendanceRowUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Quá thời gian chờ. Kiểm tra lại trạng thái lưu.'**
  String get attendanceRowUnknown;

  /// No description provided for @attendanceRowAlreadyExists.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh đã có bản ghi. Đã cập nhật dữ liệu mới nhất.'**
  String get attendanceRowAlreadyExists;

  /// No description provided for @attendanceRowFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thất bại. Kiểm tra và thử lại.'**
  String get attendanceRowFailed;

  /// No description provided for @attendanceMonthlyRateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ chuyên cần'**
  String get attendanceMonthlyRateTitle;

  /// No description provided for @attendanceRateSummary.
  ///
  /// In vi, this message translates to:
  /// **'{rate}% · {attended}/{total} ngày'**
  String attendanceRateSummary(int rate, int attended, int total);

  /// No description provided for @attendanceDaysCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String attendanceDaysCount(int count);

  /// No description provided for @attendanceUnknownSaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận được kết quả lưu'**
  String get attendanceUnknownSaveTitle;

  /// No description provided for @attendanceReloadStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại trạng thái'**
  String get attendanceReloadStatus;

  /// No description provided for @attendanceUnsavedCount.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} thay đổi chưa lưu'**
  String attendanceUnsavedCount(int count);

  /// No description provided for @attendanceBulkMarkedPresent.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu có mặt cho {count} bé chưa chấm.'**
  String attendanceBulkMarkedPresent(int count);

  /// No description provided for @attendanceNoRecordForDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có điểm danh.'**
  String get attendanceNoRecordForDay;

  /// No description provided for @attendanceReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trước khi lưu'**
  String get attendanceReviewTitle;

  /// No description provided for @attendanceReviewDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date}'**
  String attendanceReviewDate(String date);

  /// No description provided for @attendanceReviewSummary.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ lưu {dirtyCount} thay đổi cho {total} học sinh.'**
  String attendanceReviewSummary(int dirtyCount, int total);

  /// No description provided for @attendanceReviewPermissionCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} có phép'**
  String attendanceReviewPermissionCount(int count);

  /// No description provided for @attendanceReviewUnmarked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm'**
  String get attendanceReviewUnmarked;

  /// No description provided for @attendanceReviewUnmarkedHint.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} bé chưa chọn trạng thái sẽ giữ nguyên và không bị ghi đè.'**
  String attendanceReviewUnmarkedHint(int count);

  /// No description provided for @attendanceReviewConfirmSave.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu điểm danh'**
  String get attendanceReviewConfirmSave;

  /// No description provided for @attendanceReviewBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại kiểm tra'**
  String get attendanceReviewBack;

  /// No description provided for @attendanceHeadcount.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số'**
  String get attendanceHeadcount;

  /// No description provided for @attendanceProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ điểm danh'**
  String get attendanceProgressTitle;

  /// No description provided for @attendanceProgressSummary.
  ///
  /// In vi, this message translates to:
  /// **'{recorded}/{total} bé'**
  String attendanceProgressSummary(int recorded, int total);

  /// No description provided for @attendanceBirthDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh: {date}'**
  String attendanceBirthDateLabel(String date);

  /// No description provided for @attendanceBirthDateMissing.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ngày sinh'**
  String get attendanceBirthDateMissing;

  /// No description provided for @attendanceViewChildIdentity.
  ///
  /// In vi, this message translates to:
  /// **'Xem khuôn mặt và ngày sinh của {name}'**
  String attendanceViewChildIdentity(String name);

  /// No description provided for @attendanceChildIdentityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận diện học sinh'**
  String get attendanceChildIdentityTitle;

  /// No description provided for @attendanceNoFacePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật ảnh khuôn mặt'**
  String get attendanceNoFacePhoto;

  /// No description provided for @chatNewMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn mới'**
  String get chatNewMessage;

  /// No description provided for @chatSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm người, bé hoặc lớp'**
  String get chatSearchHint;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc trò chuyện'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu trao đổi trực tiếp với giáo viên hoặc phụ huynh.'**
  String get chatEmptyMessage;

  /// No description provided for @chatSearchEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy trò chuyện'**
  String get chatSearchEmptyTitle;

  /// No description provided for @chatNoMessagesPreview.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn'**
  String get chatNoMessagesPreview;

  /// No description provided for @chatUnreadSemantic.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin nhắn chưa đọc'**
  String chatUnreadSemantic(int count);

  /// No description provided for @chatContactsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn mới'**
  String get chatContactsTitle;

  /// No description provided for @chatContactsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm người, bé hoặc lớp'**
  String get chatContactsSearchHint;

  /// No description provided for @chatContactsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có liên hệ'**
  String get chatContactsEmptyTitle;

  /// No description provided for @chatContactsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Danh bạ chỉ hiển thị giáo viên chủ nhiệm hoặc phụ huynh đang liên kết với học sinh.'**
  String get chatContactsEmptyMessage;

  /// No description provided for @chatThreadEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn'**
  String get chatThreadEmptyTitle;

  /// No description provided for @chatThreadEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy gửi tin nhắn đầu tiên để bắt đầu trao đổi.'**
  String get chatThreadEmptyMessage;

  /// No description provided for @chatLoadOlder.
  ///
  /// In vi, this message translates to:
  /// **'Tải tin nhắn cũ hơn'**
  String get chatLoadOlder;

  /// No description provided for @chatInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get chatInputHint;

  /// No description provided for @chatSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi'**
  String get chatSending;

  /// No description provided for @chatSendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thất bại'**
  String get chatSendFailed;

  /// No description provided for @chatSendUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ tin nhắn đã gửi hay chưa (hết thời gian chờ). Hãy tải lại để kiểm tra trước khi gửi lại.'**
  String get chatSendUnknown;

  /// No description provided for @chatCheckDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get chatCheckDelivery;

  /// No description provided for @chatRetrySend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại'**
  String get chatRetrySend;

  /// No description provided for @chatDiscardFailed.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tin'**
  String get chatDiscardFailed;

  /// No description provided for @chatEdited.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa'**
  String get chatEdited;

  /// No description provided for @chatDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn đã bị xóa'**
  String get chatDeleted;

  /// No description provided for @chatEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa tin nhắn'**
  String get chatEditAction;

  /// No description provided for @chatDeleteAction.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tin nhắn'**
  String get chatDeleteAction;

  /// No description provided for @chatEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa tin nhắn'**
  String get chatEditTitle;

  /// No description provided for @chatEditLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung tin nhắn'**
  String get chatEditLabel;

  /// No description provided for @chatDeleteConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tin nhắn?'**
  String get chatDeleteConfirmTitle;

  /// No description provided for @chatDeleteConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung tin nhắn sẽ bị ẩn với cả hai bên.'**
  String get chatDeleteConfirmMessage;

  /// No description provided for @chatRefreshTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại tin nhắn'**
  String get chatRefreshTooltip;

  /// No description provided for @chatStudentClass.
  ///
  /// In vi, this message translates to:
  /// **'{student} · {className}'**
  String chatStudentClass(String student, String className);

  /// No description provided for @chatMoreOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn cuộc trò chuyện'**
  String get chatMoreOptions;

  /// No description provided for @chatArchiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ cuộc trò chuyện'**
  String get chatArchiveAction;

  /// No description provided for @chatArchiveConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ cuộc trò chuyện?'**
  String get chatArchiveConfirmTitle;

  /// No description provided for @chatArchiveConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện sẽ được ẩn khỏi danh sách tin nhắn chính. Tin nhắn mới sau này vẫn có thể hiển thị lại theo quy định của nhà trường.'**
  String get chatArchiveConfirmMessage;

  /// No description provided for @chatArchivedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ cuộc trò chuyện.'**
  String get chatArchivedSuccess;

  /// No description provided for @chatSafetyAction.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn an toàn & phản ánh vi phạm'**
  String get chatSafetyAction;

  /// No description provided for @chatSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'An toàn khi nhắn tin'**
  String get chatSafetyTitle;

  /// No description provided for @chatSafetyBody.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tin nhắn Kindexa chỉ cho phép trao đổi giữa phụ huynh đã xác minh và giáo viên chủ nhiệm của bé.\n\n• Để ẩn cuộc trò chuyện khỏi hộp thư chính, chọn \"Lưu trữ cuộc trò chuyện\".\n• Nếu gặp nội dung không phù hợp hoặc cần hỗ trợ khẩn, vui lòng chụp màn hình và phản ánh trực tiếp tới Văn phòng nhà trường hoặc Ban Giám hiệu để được xử lý chính thức.'**
  String get chatSafetyBody;

  /// No description provided for @rdChatFilterInbox.
  ///
  /// In vi, this message translates to:
  /// **'Hộp thư'**
  String get rdChatFilterInbox;

  /// No description provided for @rdChatFilterArchived.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ'**
  String get rdChatFilterArchived;

  /// No description provided for @rdChatUnarchiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lưu trữ'**
  String get rdChatUnarchiveAction;

  /// No description provided for @rdChatUnarchivedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục hội thoại về hộp thư.'**
  String get rdChatUnarchivedNotice;

  /// No description provided for @rdChatFilterAllChildren.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả các bé'**
  String get rdChatFilterAllChildren;

  /// No description provided for @rdChatFilterAllClasses.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả các lớp'**
  String get rdChatFilterAllClasses;

  /// No description provided for @rdChatEmptyArchivedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin lưu trữ'**
  String get rdChatEmptyArchivedTitle;

  /// No description provided for @chatFilterUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc ({count})'**
  String chatFilterUnread(int count);

  /// No description provided for @chatSeen.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem'**
  String get chatSeen;

  /// No description provided for @chatSeenAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem · {time}'**
  String chatSeenAt(String time);

  /// No description provided for @chatCopyAction.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép tin nhắn'**
  String get chatCopyAction;

  /// No description provided for @chatCopiedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép nội dung tin nhắn'**
  String get chatCopiedToast;

  /// No description provided for @chatEditingBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đang chỉnh sửa tin nhắn'**
  String get chatEditingBanner;

  /// No description provided for @chatCancelEdit.
  ///
  /// In vi, this message translates to:
  /// **'Hủy sửa'**
  String get chatCancelEdit;

  /// No description provided for @chatDraftBadge.
  ///
  /// In vi, this message translates to:
  /// **'[Nháp] {draft}'**
  String chatDraftBadge(String draft);

  /// No description provided for @chatRoleHomeroomTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên chủ nhiệm'**
  String get chatRoleHomeroomTeacher;

  /// No description provided for @chatRoleParentOf.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh bé {student}'**
  String chatRoleParentOf(String student);

  /// No description provided for @chatUnreadDivider.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn chưa đọc'**
  String get chatUnreadDivider;

  /// No description provided for @chatJumpToLatest.
  ///
  /// In vi, this message translates to:
  /// **'Mới nhất'**
  String get chatJumpToLatest;

  /// No description provided for @chatJumpToNewCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin mới'**
  String chatJumpToNewCount(int count);

  /// No description provided for @chatArchivedThreadBanner.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện này đang ở mục Đã lưu trữ.'**
  String get chatArchivedThreadBanner;

  /// No description provided for @chatCharCount.
  ///
  /// In vi, this message translates to:
  /// **'{current}/{max}'**
  String chatCharCount(int current, int max);

  /// No description provided for @chatReportSafetyAction.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo / An toàn'**
  String get chatReportSafetyAction;

  /// No description provided for @chatSafetyCopyReportTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép phiếu báo trường'**
  String get chatSafetyCopyReportTemplate;

  /// No description provided for @chatSafetyReportTemplateCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép phiếu báo an toàn.'**
  String get chatSafetyReportTemplateCopied;

  /// No description provided for @chatSafetyOpenSupportLink.
  ///
  /// In vi, this message translates to:
  /// **'Kênh hỗ trợ trường'**
  String get chatSafetyOpenSupportLink;

  /// No description provided for @chatReportReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do báo cáo'**
  String get chatReportReasonLabel;

  /// No description provided for @chatReportReasonInappropriate.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chưa phù hợp môi trường sư phạm'**
  String get chatReportReasonInappropriate;

  /// No description provided for @chatReportReasonHarassment.
  ///
  /// In vi, this message translates to:
  /// **'Quấy rối hoặc ngôn từ thiếu tôn trọng'**
  String get chatReportReasonHarassment;

  /// No description provided for @chatReportReasonSpam.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn rác / lặp lại bất thường'**
  String get chatReportReasonSpam;

  /// No description provided for @chatReportReasonChildSafety.
  ///
  /// In vi, this message translates to:
  /// **'Lo ngại liên quan an toàn trẻ em'**
  String get chatReportReasonChildSafety;

  /// No description provided for @chatReportReasonPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ thông tin cá nhân không phù hợp'**
  String get chatReportReasonPrivacy;

  /// No description provided for @chatReportSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi Ban Giám hiệu'**
  String get chatReportSubmitBtn;

  /// No description provided for @chatReportSubmittedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo cáo tin nhắn tới Ban Giám hiệu nhà trường.'**
  String get chatReportSubmittedToast;

  /// No description provided for @chatBlockUserBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chặn tin nhắn người này'**
  String get chatBlockUserBtn;

  /// No description provided for @chatUnblockUserBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn'**
  String get chatUnblockUserBtn;

  /// No description provided for @chatBlockedThreadBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạm khóa nhắn tin. Thông báo điểm danh & đón trả vẫn gửi bình thường.'**
  String get chatBlockedThreadBanner;

  /// No description provided for @chatBlockUpdatedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật trạng thái chặn hội thoại 1:1.'**
  String get chatBlockUpdatedToast;

  /// No description provided for @chatYouPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Bạn: {message}'**
  String chatYouPrefix(String message);

  /// No description provided for @chatStudentAllergyContext.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý dị ứng: {allergies}'**
  String chatStudentAllergyContext(String allergies);

  /// No description provided for @chatQuickTemplatesTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu nhắn nhanh'**
  String get chatQuickTemplatesTooltip;

  /// No description provided for @chatQuickCatCare.
  ///
  /// In vi, this message translates to:
  /// **'Ăn ngủ'**
  String get chatQuickCatCare;

  /// No description provided for @chatQuickCatHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get chatQuickCatHealth;

  /// No description provided for @chatQuickCatPickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get chatQuickCatPickup;

  /// No description provided for @chatQuickCatGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Phối hợp'**
  String get chatQuickCatGeneral;

  /// No description provided for @chatQuickTeacherCare1.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay con ăn hết suất, ngủ trưa ngoan và chơi vui cùng bạn ạ.'**
  String get chatQuickTeacherCare1;

  /// No description provided for @chatQuickTeacherCare2.
  ///
  /// In vi, this message translates to:
  /// **'Trưa nay con ăn hơi chậm một chút, cô đã động viên con uống thêm sữa chiều ạ.'**
  String get chatQuickTeacherCare2;

  /// No description provided for @chatQuickTeacherHealth1.
  ///
  /// In vi, this message translates to:
  /// **'Dạ cô đã nhận lời dặn của gia đình, cô sẽ theo dõi sát sức khỏe con hôm nay ạ.'**
  String get chatQuickTeacherHealth1;

  /// No description provided for @chatQuickTeacherHealth2.
  ///
  /// In vi, this message translates to:
  /// **'Trời chuyển lạnh, mai nhờ bố/mẹ gửi thêm áo ấm trong ba lô cho con nhé ạ.'**
  String get chatQuickTeacherHealth2;

  /// No description provided for @chatQuickTeacherPickup1.
  ///
  /// In vi, this message translates to:
  /// **'Dạ cô đã ghi nhận người đón hôm nay. Nhờ gia đình nhắc mang CCCD đối chiếu ạ.'**
  String get chatQuickTeacherPickup1;

  /// No description provided for @chatQuickTeacherPickup2.
  ///
  /// In vi, this message translates to:
  /// **'Dạ không sao ạ, chiều nay cô sẽ trông con ở lớp chờ bố/mẹ tới đón ạ.'**
  String get chatQuickTeacherPickup2;

  /// No description provided for @chatQuickTeacherGeneral1.
  ///
  /// In vi, this message translates to:
  /// **'Dạ cô đã nhận thông tin ạ. Cảm ơn gia đình đã phối hợp cùng cô!'**
  String get chatQuickTeacherGeneral1;

  /// No description provided for @chatQuickTeacherGeneral2.
  ///
  /// In vi, this message translates to:
  /// **'Cô vừa cập nhật Sổ chăm sóc hôm nay, nhờ bố/mẹ mở xem thêm nhé ạ.'**
  String get chatQuickTeacherGeneral2;

  /// No description provided for @chatQuickParentCare1.
  ///
  /// In vi, this message translates to:
  /// **'Nhờ các cô hôm nay động viên con ăn thêm rau và uống đủ nước ấm giúp gia đình ạ.'**
  String get chatQuickParentCare1;

  /// No description provided for @chatQuickParentCare2.
  ///
  /// In vi, this message translates to:
  /// **'Cho gia đình hỏi hôm nay ở lớp con ăn trưa và ngủ có ngoan không ạ?'**
  String get chatQuickParentCare2;

  /// No description provided for @chatQuickParentHealth1.
  ///
  /// In vi, this message translates to:
  /// **'Sáng nay con hơi sổ mũi nhẹ, nhờ các cô để ý sức khỏe con giúp gia đình nhé ạ.'**
  String get chatQuickParentHealth1;

  /// No description provided for @chatQuickParentHealth2.
  ///
  /// In vi, this message translates to:
  /// **'Con mới đi học lại sau đợt ốm, nhờ các cô theo dõi thêm giúp bố/mẹ ạ.'**
  String get chatQuickParentHealth2;

  /// No description provided for @chatQuickParentPickup1.
  ///
  /// In vi, this message translates to:
  /// **'Chiều nay bố/mẹ kẹt xe xin đón muộn khoảng 15 phút, nhờ cô trông giúp con nhé ạ.'**
  String get chatQuickParentPickup1;

  /// No description provided for @chatQuickParentPickup2.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay người thân đã đăng ký trên ứng dụng sẽ tới đón con thay bố mẹ ạ.'**
  String get chatQuickParentPickup2;

  /// No description provided for @chatQuickParentGeneral1.
  ///
  /// In vi, this message translates to:
  /// **'Dạ gia đình đã nhận được tin nhắn của cô ạ. Cảm ơn các cô rất nhiều!'**
  String get chatQuickParentGeneral1;

  /// No description provided for @chatQuickParentGeneral2.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình đã đón bé về nhà an toàn rồi ạ, cảm ơn các cô!'**
  String get chatQuickParentGeneral2;

  /// No description provided for @classroomsSwitchClass.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lớp'**
  String get classroomsSwitchClass;

  /// No description provided for @classroomsStudentCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} học sinh'**
  String classroomsStudentCount(int count);

  /// No description provided for @classroomsNoClasses.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get classroomsNoClasses;

  /// No description provided for @classroomsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách lớp'**
  String get classroomsTitle;

  /// No description provided for @classroomsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên hoặc mã học sinh'**
  String get classroomsSearchHint;

  /// No description provided for @classroomsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get classroomsFilterAll;

  /// No description provided for @classroomsEmptyStudents.
  ///
  /// In vi, this message translates to:
  /// **'Lớp hiện chưa có học sinh nào.'**
  String get classroomsEmptyStudents;

  /// No description provided for @classroomsEmptySearch.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh khớp từ khóa.'**
  String get classroomsEmptySearch;

  /// No description provided for @classroomsEmptyFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh ở trạng thái này.'**
  String get classroomsEmptyFilter;

  /// No description provided for @classroomsClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get classroomsClearFilter;

  /// No description provided for @classroomsLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm học sinh'**
  String get classroomsLoadMore;

  /// No description provided for @classroomsStudentDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh'**
  String get classroomsStudentDetailTitle;

  /// No description provided for @classroomsHealthAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng & bệnh nền'**
  String get classroomsHealthAlertTitle;

  /// No description provided for @classroomsNoHealthAlert.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng hoặc bệnh nền.'**
  String get classroomsNoHealthAlert;

  /// No description provided for @classroomsAllergiesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get classroomsAllergiesLabel;

  /// No description provided for @classroomsDiseaseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền / lưu ý y tế'**
  String get classroomsDiseaseLabel;

  /// No description provided for @classroomsBasicInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cơ bản'**
  String get classroomsBasicInfoTitle;

  /// No description provided for @classroomsStudentCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã học sinh'**
  String get classroomsStudentCode;

  /// No description provided for @classroomsClassName.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get classroomsClassName;

  /// No description provided for @classroomsBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get classroomsBirthDate;

  /// No description provided for @classroomsGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get classroomsGender;

  /// No description provided for @classroomsGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get classroomsGenderMale;

  /// No description provided for @classroomsGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get classroomsGenderFemale;

  /// No description provided for @classroomsBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get classroomsBloodType;

  /// No description provided for @classroomsAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get classroomsAddress;

  /// No description provided for @classroomsEmergencyContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get classroomsEmergencyContact;

  /// No description provided for @classroomsAuthorizedPickersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get classroomsAuthorizedPickersTitle;

  /// No description provided for @classroomsNoPickers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người được ủy quyền đón trẻ.'**
  String get classroomsNoPickers;

  /// No description provided for @classroomsGrowthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tăng trưởng gần đây'**
  String get classroomsGrowthTitle;

  /// No description provided for @classroomsNoGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi tăng trưởng.'**
  String get classroomsNoGrowth;

  /// No description provided for @classroomsVaccinationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get classroomsVaccinationsTitle;

  /// No description provided for @classroomsNoVaccinations.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin tiêm chủng.'**
  String get classroomsNoVaccinations;

  /// No description provided for @classroomsAttendance30dTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh 30 ngày'**
  String get classroomsAttendance30dTitle;

  /// No description provided for @classroomsNoAttendance30d.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có điểm danh trong 30 ngày qua.'**
  String get classroomsNoAttendance30d;

  /// No description provided for @classroomsMessageParent.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn phụ huynh'**
  String get classroomsMessageParent;

  /// No description provided for @classroomsHeadcount.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số'**
  String get classroomsHeadcount;

  /// No description provided for @classroomsNotRecordedShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ĐD'**
  String get classroomsNotRecordedShort;

  /// No description provided for @classroomsAttendanceLoadFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được điểm danh hôm nay'**
  String get classroomsAttendanceLoadFailedTitle;

  /// No description provided for @classroomsAllergyReminderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý dị ứng & hồ sơ sức khỏe'**
  String get classroomsAllergyReminderTitle;

  /// No description provided for @classroomsAllergyReminderMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mở hồ sơ bé để xem dị ứng nặng và người được phép đón.'**
  String get classroomsAllergyReminderMessage;

  /// No description provided for @rdClsQuickAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh lớp'**
  String get rdClsQuickAttendance;

  /// No description provided for @rdClsStudentAllergyChip.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng: {summary}'**
  String rdClsStudentAllergyChip(String summary);

  /// No description provided for @rdClsStudentMedicalChip.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý y tế'**
  String get rdClsStudentMedicalChip;

  /// No description provided for @rdClsOpenPersonalCareBtn.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc riêng của bé'**
  String get rdClsOpenPersonalCareBtn;

  /// No description provided for @rdClsOpenMonthlyAttBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch điểm danh theo tháng'**
  String get rdClsOpenMonthlyAttBtn;

  /// No description provided for @rdClsAddStudentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm học sinh'**
  String get rdClsAddStudentBtn;

  /// No description provided for @rdClsEditStudentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ'**
  String get rdClsEditStudentBtn;

  /// No description provided for @rdClsStudentFormAddTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm học sinh vào lớp'**
  String get rdClsStudentFormAddTitle;

  /// No description provided for @rdClsStudentFormEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hồ sơ học sinh'**
  String get rdClsStudentFormEditTitle;

  /// No description provided for @rdClsStudentFormPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại hồ sơ'**
  String get rdClsStudentFormPreviewTitle;

  /// No description provided for @rdClsStudentFormSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thông tin học sinh thành công.'**
  String get rdClsStudentFormSaved;

  /// No description provided for @rdClsParentContactsSection.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh liên hệ'**
  String get rdClsParentContactsSection;

  /// No description provided for @rdClsParentPrimaryBadge.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ chính'**
  String get rdClsParentPrimaryBadge;

  /// No description provided for @rdClsHealthInsuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã BHYT'**
  String get rdClsHealthInsuranceLabel;

  /// No description provided for @rdClsBloodTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get rdClsBloodTypeLabel;

  /// No description provided for @rdClsGrowthAddBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi cân đo'**
  String get rdClsGrowthAddBtn;

  /// No description provided for @rdClsGrowthSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi cân đo'**
  String get rdClsGrowthSheetTitle;

  /// No description provided for @rdClsGrowthMonthLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng đo (YYYY-MM)'**
  String get rdClsGrowthMonthLabel;

  /// No description provided for @rdClsGrowthWeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng (kg, 1–120)'**
  String get rdClsGrowthWeightLabel;

  /// No description provided for @rdClsGrowthHeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao (cm, 30–200)'**
  String get rdClsGrowthHeightLabel;

  /// No description provided for @rdClsGrowthNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét thể trạng'**
  String get rdClsGrowthNoteLabel;

  /// No description provided for @rdClsGrowthInvalidInput.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tháng YYYY-MM, cân nặng 1–120 kg, chiều cao 30–200 cm và tỷ lệ BMI hợp lệ.'**
  String get rdClsGrowthInvalidInput;

  /// No description provided for @rdClsGrowthPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu chỉ số cân đo'**
  String get rdClsGrowthPreviewTitle;

  /// No description provided for @rdClsGrowthDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bản ghi cân đo?'**
  String get rdClsGrowthDeleteTitle;

  /// No description provided for @rdClsGrowthDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Xóa chỉ số cân đo tháng {month} của bé {studentName}?'**
  String rdClsGrowthDeleteBody(String month, String studentName);

  /// No description provided for @rdClsVaxAddBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mũi tiêm'**
  String get rdClsVaxAddBtn;

  /// No description provided for @rdClsVaxSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi mũi tiêm'**
  String get rdClsVaxSheetTitle;

  /// No description provided for @rdClsVaxNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên vắc-xin'**
  String get rdClsVaxNameLabel;

  /// No description provided for @rdClsVaxDoseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mũi số (1–20)'**
  String get rdClsVaxDoseLabel;

  /// No description provided for @rdClsVaxDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày tiêm'**
  String get rdClsVaxDateLabel;

  /// No description provided for @rdClsVaxFacilityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở tiêm chủng'**
  String get rdClsVaxFacilityLabel;

  /// No description provided for @rdClsVaxStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái mũi tiêm'**
  String get rdClsVaxStatusLabel;

  /// No description provided for @rdClsVaxInvalidInput.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên vắc-xin, số mũi (1–20) và ngày tiêm không trước ngày sinh của bé.'**
  String get rdClsVaxInvalidInput;

  /// No description provided for @rdClsVaxPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu mũi tiêm cho bé {studentName}'**
  String rdClsVaxPreviewTitle(String studentName);

  /// No description provided for @rdClsVaxDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mũi tiêm chủng?'**
  String get rdClsVaxDeleteTitle;

  /// No description provided for @rdClsVaxDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mũi tiêm {vaccineName} của bé {studentName}?'**
  String rdClsVaxDeleteBody(String vaccineName, String studentName);

  /// No description provided for @clsReconcileCandidatesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trùng họ tên và ngày sinh'**
  String get clsReconcileCandidatesTitle;

  /// No description provided for @clsReconcileCandidatesBody.
  ///
  /// In vi, this message translates to:
  /// **'Có thể là hai bé khác nhau. Kiểm tra mã học sinh trước khi tạo hồ sơ.'**
  String get clsReconcileCandidatesBody;

  /// No description provided for @clsReconcileConfirmExistingBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã tạo rồi — đóng biểu mẫu'**
  String get clsReconcileConfirmExistingBtn;

  /// No description provided for @clsReconcileConfirmDistinctBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đây là bé khác — mở khóa để gửi lại'**
  String get clsReconcileConfirmDistinctBtn;

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'Kindexa'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// No description provided for @commonSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get commonSend;

  /// No description provided for @commonClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// No description provided for @commonSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get commonSeeAll;

  /// No description provided for @commonLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get commonLoading;

  /// No description provided for @commonSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get commonSearch;

  /// No description provided for @commonToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get commonToday;

  /// No description provided for @commonNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get commonNote;

  /// No description provided for @commonOptional.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get commonOptional;

  /// No description provided for @commonUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lúc {time}'**
  String commonUpdatedAt(String time);

  /// No description provided for @commonStaleData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu có thể đã cũ — kéo xuống để tải lại'**
  String get commonStaleData;

  /// No description provided for @commonStaleShort.
  ///
  /// In vi, this message translates to:
  /// **'Có thể đã cũ'**
  String get commonStaleShort;

  /// No description provided for @commonOffline.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối mạng. Dữ liệu hiển thị có thể chưa mới nhất.'**
  String get commonOffline;

  /// No description provided for @commonDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi chưa lưu?'**
  String get commonDiscardTitle;

  /// No description provided for @commonDiscardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi bạn vừa nhập sẽ bị mất.'**
  String get commonDiscardMessage;

  /// No description provided for @commonDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get commonDiscard;

  /// No description provided for @commonKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get commonKeepEditing;

  /// No description provided for @commonEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get commonEmptyTitle;

  /// No description provided for @commonRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập thông tin này'**
  String get commonRequiredField;

  /// No description provided for @commonNotAvailable.
  ///
  /// In vi, this message translates to:
  /// **'—'**
  String get commonNotAvailable;

  /// No description provided for @commonUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get commonUnread;

  /// No description provided for @commonMessageOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn tin nhắn'**
  String get commonMessageOptions;

  /// No description provided for @commonSheetExpand.
  ///
  /// In vi, this message translates to:
  /// **'Mở rộng bảng'**
  String get commonSheetExpand;

  /// No description provided for @commonSheetCollapse.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn bảng'**
  String get commonSheetCollapse;

  /// No description provided for @commonDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get commonDetails;

  /// No description provided for @commonCollapse.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get commonCollapse;

  /// No description provided for @commonDismissAlert.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn thông báo'**
  String get commonDismissAlert;

  /// No description provided for @commonNewTag.
  ///
  /// In vi, this message translates to:
  /// **'MỚI'**
  String get commonNewTag;

  /// No description provided for @commonBannerResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục tin chạy'**
  String get commonBannerResume;

  /// No description provided for @commonBannerPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng tin chạy'**
  String get commonBannerPause;

  /// No description provided for @commonBannerNext.
  ///
  /// In vi, this message translates to:
  /// **'Tin tiếp theo'**
  String get commonBannerNext;

  /// No description provided for @commonBannerClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng dải tin'**
  String get commonBannerClose;

  /// No description provided for @commonApprove.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt'**
  String get commonApprove;

  /// No description provided for @commonReject.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get commonReject;

  /// No description provided for @commonProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get commonProcessing;

  /// No description provided for @commonApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã phê duyệt'**
  String get commonApproved;

  /// No description provided for @commonRejected.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối'**
  String get commonRejected;

  /// No description provided for @commonChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành hết hôm nay'**
  String get commonChecklistAllDone;

  /// No description provided for @commonChecklistProgressSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành {done} trên {total} việc'**
  String commonChecklistProgressSemantic(int done, int total);

  /// No description provided for @commonCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get commonCopied;

  /// No description provided for @commonOtpHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP 6 chữ số'**
  String get commonOtpHint;

  /// No description provided for @commonYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get commonYesterday;

  /// No description provided for @commonOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get commonOther;

  /// No description provided for @commonEdit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get commonEdit;

  /// No description provided for @commonUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get commonUndo;

  /// No description provided for @commonConfirmSend.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi'**
  String get commonConfirmSend;

  /// No description provided for @commonClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get commonClearFilter;

  /// No description provided for @commonNotSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get commonNotSelected;

  /// No description provided for @commonNotRecordedShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get commonNotRecordedShort;

  /// No description provided for @commonRecordedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi'**
  String get commonRecordedShort;

  /// No description provided for @commonModuleDisabledSnack.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng này hiện chưa được bật cho trường của bạn'**
  String get commonModuleDisabledSnack;

  /// No description provided for @errorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối tới máy chủ. Kiểm tra mạng và thử lại.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ phản hồi quá lâu. Vui lòng thử lại.'**
  String get errorTimeout;

  /// No description provided for @errorTimeoutMutation.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định được kết quả. Hãy tải lại để kiểm tra trước khi gửi lại.'**
  String get errorTimeoutMutation;

  /// No description provided for @errorBadRequest.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chưa hợp lệ.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập không còn hiệu lực.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền truy cập chức năng này.'**
  String get errorForbidden;

  /// No description provided for @errorModuleDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Phân hệ này chưa được kích hoạt cho trường của bạn.'**
  String get errorModuleDisabled;

  /// No description provided for @errorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy dữ liệu hoặc dữ liệu không thuộc phạm vi của bạn.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu vừa thay đổi. Vui lòng tải lại.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa đáp ứng điều kiện.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác quá nhanh. Vui lòng đợi một chút.'**
  String get errorRateLimited;

  /// No description provided for @errorModuleUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng chưa được triển khai hoặc chưa kích hoạt.'**
  String get errorModuleUnavailable;

  /// No description provided for @errorMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang bảo trì. Vui lòng quay lại sau.'**
  String get errorMaintenance;

  /// No description provided for @errorServer.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ gặp sự cố. Vui lòng thử lại sau.'**
  String get errorServer;

  /// No description provided for @errorMalformed.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trả về không đúng định dạng.'**
  String get errorMalformed;

  /// No description provided for @errorStorage.
  ///
  /// In vi, this message translates to:
  /// **'Không thể truy cập bộ nhớ bảo mật trên thiết bị. Vui lòng thử lại hoặc đăng nhập lại.'**
  String get errorStorage;

  /// No description provided for @errorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi không xác định.'**
  String get errorUnknown;

  /// No description provided for @authLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh & Nhân sự nhà trường'**
  String get authLoginSubtitle;

  /// No description provided for @authUsername.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authPassword;

  /// No description provided for @authSchoolCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã trường'**
  String get authSchoolCode;

  /// No description provided for @authSchoolCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: KINDEXA-A'**
  String get authSchoolCodeHint;

  /// No description provided for @authSchoolCodeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này tồn tại ở nhiều trường. Vui lòng nhập mã trường.'**
  String get authSchoolCodeRequired;

  /// No description provided for @authShowPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get authHidePassword;

  /// No description provided for @authSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSubmit;

  /// No description provided for @authForgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgotPassword;

  /// No description provided for @authForgotPasswordMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng liên hệ văn phòng nhà trường để được cấp lại mật khẩu. Ứng dụng không hỗ trợ tự đặt lại mật khẩu.'**
  String get authForgotPasswordMessage;

  /// No description provided for @authNoRegistration.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản trường cấp · không hỗ trợ tự đăng ký'**
  String get authNoRegistration;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập hoặc mật khẩu không đúng.'**
  String get authInvalidCredentials;

  /// No description provided for @authAccountLocked.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đã bị khóa. Vui lòng liên hệ nhà trường.'**
  String get authAccountLocked;

  /// No description provided for @authCampusLocked.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở của bạn hiện đang tạm khóa sử dụng hệ thống. Vui lòng liên hệ nhà trường.'**
  String get authCampusLocked;

  /// No description provided for @authTenantSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Trường đang tạm ngưng sử dụng hệ thống. Vui lòng liên hệ nhà trường.'**
  String get authTenantSuspended;

  /// No description provided for @authSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'**
  String get authSessionExpired;

  /// No description provided for @authLoggedOut.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đăng xuất.'**
  String get authLoggedOut;

  /// No description provided for @authLogoutAllConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất và thu hồi phiên trên tất cả thiết bị.'**
  String get authLogoutAllConfirmed;

  /// No description provided for @authLogoutAllUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này, nhưng chưa xác nhận được máy chủ đã thu hồi các thiết bị khác do mất kết nối. Hãy thử lại khi có mạng.'**
  String get authLogoutAllUnconfirmed;

  /// No description provided for @authLogoutAllFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này, nhưng không thể thu hồi phiên trên các thiết bị khác. Hãy đăng nhập lại và đổi mật khẩu nếu nghi ngờ rủi ro.'**
  String get authLogoutAllFailed;

  /// No description provided for @authLogoutLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này. Chưa thể báo máy chủ do lỗi kết nối.'**
  String get authLogoutLocalOnly;

  /// No description provided for @authLogoutLocalClearFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã thoát phiên hiện tại nhưng không thể xóa sạch bộ nhớ bảo mật thiết bị. Hãy kiểm tra lại thiết bị trước khi dùng chung.'**
  String get authLogoutLocalClearFailed;

  /// No description provided for @authPasswordChangedRelogin.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.'**
  String get authPasswordChangedRelogin;

  /// No description provided for @authEmptyCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên đăng nhập và mật khẩu.'**
  String get authEmptyCredentials;

  /// No description provided for @authSplashConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra phiên đăng nhập…'**
  String get authSplashConnecting;

  /// No description provided for @authSplashOffline.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ để kiểm tra phiên đăng nhập.'**
  String get authSplashOffline;

  /// No description provided for @authUnsupportedRoleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò chưa được hỗ trợ'**
  String get authUnsupportedRoleTitle;

  /// No description provided for @authUnsupportedRoleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng di động hỗ trợ Phụ huynh, Ban Giám đốc, Giáo viên, Bếp, Kế toán, Nhân sự và Bảo vệ. Vai trò quản trị \"{role}\" vui lòng sử dụng phiên bản web của nhà trường.'**
  String authUnsupportedRoleMessage(String role);

  /// No description provided for @authLogout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get authLogout;

  /// No description provided for @authLogoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn đăng xuất khỏi thiết bị này?'**
  String get authLogoutConfirm;

  /// No description provided for @authLogoutAllDevices.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tất cả thiết bị'**
  String get authLogoutAllDevices;

  /// No description provided for @authLogoutAllConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ phiên đăng nhập trên các thiết bị khác sẽ bị thu hồi ngay lập tức. Bạn muốn tiếp tục?'**
  String get authLogoutAllConfirm;

  /// No description provided for @authContactSchool.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ nhà trường'**
  String get authContactSchool;

  /// No description provided for @passwordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get passwordTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get passwordConfirm;

  /// No description provided for @passwordRule.
  ///
  /// In vi, this message translates to:
  /// **'Từ 8 đến 72 ký tự và khác mật khẩu hiện tại.'**
  String get passwordRule;

  /// No description provided for @passwordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp.'**
  String get passwordMismatch;

  /// No description provided for @passwordLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải từ 8 đến 72 ký tự.'**
  String get passwordLength;

  /// No description provided for @passwordSame.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải khác mật khẩu hiện tại.'**
  String get passwordSame;

  /// No description provided for @passwordWrongCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng.'**
  String get passwordWrongCurrent;

  /// No description provided for @passwordSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mật khẩu'**
  String get passwordSubmit;

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navCareBook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ bé'**
  String get navCareBook;

  /// No description provided for @navPickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get navPickup;

  /// No description provided for @navMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get navMessages;

  /// No description provided for @navAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get navAccount;

  /// No description provided for @navMenu.
  ///
  /// In vi, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get navToday;

  /// No description provided for @navClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get navClass;

  /// No description provided for @navCare.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc'**
  String get navCare;

  /// No description provided for @navPersonal.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get navPersonal;

  /// No description provided for @navOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navOverview;

  /// No description provided for @navApprovals.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt'**
  String get navApprovals;

  /// No description provided for @navOperations.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành'**
  String get navOperations;

  /// No description provided for @navReports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get navReports;

  /// No description provided for @navTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get navTuition;

  /// No description provided for @navExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get navExpenses;

  /// No description provided for @navCashbook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ quỹ'**
  String get navCashbook;

  /// No description provided for @navMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get navMenus;

  /// No description provided for @navKitchenInventory.
  ///
  /// In vi, this message translates to:
  /// **'Kho bếp'**
  String get navKitchenInventory;

  /// No description provided for @navTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ'**
  String get navTasks;

  /// No description provided for @navHr.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get navHr;

  /// No description provided for @navStaffing.
  ///
  /// In vi, this message translates to:
  /// **'Phân công'**
  String get navStaffing;

  /// No description provided for @navTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get navTimekeeping;

  /// No description provided for @navTimesheet.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công'**
  String get navTimesheet;

  /// No description provided for @navPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get navPayroll;

  /// No description provided for @navGateDuty.
  ///
  /// In vi, this message translates to:
  /// **'Trực cổng'**
  String get navGateDuty;

  /// No description provided for @navGatePickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get navGatePickup;

  /// No description provided for @navVisitors.
  ///
  /// In vi, this message translates to:
  /// **'Khách'**
  String get navVisitors;

  /// No description provided for @navSecurity.
  ///
  /// In vi, this message translates to:
  /// **'An ninh'**
  String get navSecurity;

  /// No description provided for @navWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Không gian'**
  String get navWorkspace;

  /// No description provided for @navTabBadgeSemantic.
  ///
  /// In vi, this message translates to:
  /// **'{label}, {count} mới'**
  String navTabBadgeSemantic(String label, String count);

  /// No description provided for @authBrandShort.
  ///
  /// In vi, this message translates to:
  /// **'Kindexa'**
  String get authBrandShort;

  /// No description provided for @authBrandPillPreschool.
  ///
  /// In vi, this message translates to:
  /// **'Mầm Non'**
  String get authBrandPillPreschool;

  /// No description provided for @authSplashWelcomePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến'**
  String get authSplashWelcomePrefix;

  /// No description provided for @authSplashTagline.
  ///
  /// In vi, this message translates to:
  /// **'Nơi bé bắt đầu hành trình\nhọc tập vui vẻ.'**
  String get authSplashTagline;

  /// No description provided for @authOnboardingSlide1Line1.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get authOnboardingSlide1Line1;

  /// No description provided for @authOnboardingSlide1Line2.
  ///
  /// In vi, this message translates to:
  /// **'ngôi trường'**
  String get authOnboardingSlide1Line2;

  /// No description provided for @authOnboardingSlide2Line1.
  ///
  /// In vi, this message translates to:
  /// **'Học mà'**
  String get authOnboardingSlide2Line1;

  /// No description provided for @authOnboardingSlide2Line2.
  ///
  /// In vi, this message translates to:
  /// **'chơi'**
  String get authOnboardingSlide2Line2;

  /// No description provided for @authOnboardingSlide3Line1.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get authOnboardingSlide3Line1;

  /// No description provided for @authOnboardingSlide3Line2.
  ///
  /// In vi, this message translates to:
  /// **'yêu thương'**
  String get authOnboardingSlide3Line2;

  /// No description provided for @authOnboardingSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get authOnboardingSkip;

  /// No description provided for @authOnboardingContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get authOnboardingContinue;

  /// No description provided for @authOnboardingStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get authOnboardingStart;

  /// No description provided for @authUsernameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên đăng nhập'**
  String get authUsernameRequired;

  /// No description provided for @authPasswordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get authPasswordRequired;

  /// No description provided for @authSupportShort.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get authSupportShort;

  /// No description provided for @greetingMorning.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi chiều'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi tối'**
  String get greetingEvening;

  /// No description provided for @statusPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get statusPresent;

  /// No description provided for @statusLate.
  ///
  /// In vi, this message translates to:
  /// **'Đi muộn'**
  String get statusLate;

  /// No description provided for @statusAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get statusAbsent;

  /// No description provided for @statusAbsentPermission.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ có phép'**
  String get statusAbsentPermission;

  /// No description provided for @statusNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh'**
  String get statusNotRecorded;

  /// No description provided for @statusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get statusCancelled;

  /// No description provided for @statusScheduled.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng ký'**
  String get statusScheduled;

  /// No description provided for @statusConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao'**
  String get statusConfirmed;

  /// No description provided for @statusResponded.
  ///
  /// In vi, this message translates to:
  /// **'Đã phản hồi'**
  String get statusResponded;

  /// No description provided for @statusPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán'**
  String get statusPaid;

  /// No description provided for @statusPartial.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán một phần'**
  String get statusPartial;

  /// No description provided for @statusUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thanh toán'**
  String get statusUnpaid;

  /// No description provided for @statusUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định'**
  String get statusUnknown;

  /// No description provided for @authSwitchAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập tài khoản khác'**
  String get authSwitchAccount;

  /// No description provided for @privacyShieldHint.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung được ẩn để bảo vệ thông tin học sinh'**
  String get privacyShieldHint;

  /// No description provided for @privacyShowSensitive.
  ///
  /// In vi, this message translates to:
  /// **'Hiện thông tin nhạy cảm'**
  String get privacyShowSensitive;

  /// No description provided for @privacyHideSensitive.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn thông tin nhạy cảm'**
  String get privacyHideSensitive;

  /// No description provided for @commonNotFoundRoute.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy màn hình yêu cầu'**
  String get commonNotFoundRoute;

  /// No description provided for @commonBackHome.
  ///
  /// In vi, this message translates to:
  /// **'Về trang chủ'**
  String get commonBackHome;

  /// No description provided for @bootstrapRecoveryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hoàn tất khởi động'**
  String get bootstrapRecoveryTitle;

  /// No description provided for @bootstrapRecoveryRecoverableBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng gặp sự cố tạm thời khi tải bộ nhớ thiết lập trên thiết bị. Dữ liệu của bạn vẫn an toàn — vui lòng bấm Thử lại.'**
  String get bootstrapRecoveryRecoverableBody;

  /// No description provided for @bootstrapRecoveryConfigBody.
  ///
  /// In vi, this message translates to:
  /// **'Cấu hình phiên bản hoặc môi trường không hợp lệ nên ứng dụng đã dừng an toàn. Vui lòng cập nhật bản chính thức hoặc liên hệ bộ phận kỹ thuật nhà trường.'**
  String get bootstrapRecoveryConfigBody;

  /// No description provided for @bootstrapRecoveryCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã chẩn đoán: {code}'**
  String bootstrapRecoveryCodeLabel(String code);

  /// No description provided for @errorWidgetFallbackMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thành phần giao diện tạm thời gặp lỗi hiển thị.'**
  String get errorWidgetFallbackMessage;

  /// No description provided for @errorVersionIncompatible.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản ứng dụng hiện tại không còn tương thích với hệ thống nhà trường. Vui lòng cập nhật phiên bản mới nhất để tiếp tục.'**
  String get errorVersionIncompatible;

  /// No description provided for @diagnosticsButtonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã chẩn đoán hỗ trợ'**
  String get diagnosticsButtonLabel;

  /// No description provided for @diagnosticsSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chẩn đoán an toàn'**
  String get diagnosticsSheetTitle;

  /// No description provided for @diagnosticsSheetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung dưới đây đã loại bỏ hoàn toàn mật khẩu, mã phiên và thông tin cá nhân của học sinh. Bạn có thể kiểm tra trước khi sao chép gửi bộ phận hỗ trợ.'**
  String get diagnosticsSheetSubtitle;

  /// No description provided for @diagnosticsCopyAction.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã chẩn đoán'**
  String get diagnosticsCopyAction;

  /// No description provided for @diagnosticsCopiedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép thông tin chẩn đoán an toàn'**
  String get diagnosticsCopiedToast;

  /// No description provided for @commonAverageShort.
  ///
  /// In vi, this message translates to:
  /// **'TB'**
  String get commonAverageShort;

  /// No description provided for @commonInsufficientTrendData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ điểm dữ liệu để vẽ đường biểu diễn'**
  String get commonInsufficientTrendData;

  /// No description provided for @commonSinglePointTrendNote.
  ///
  /// In vi, this message translates to:
  /// **'1 điểm dữ liệu thực tế (gốc 0)'**
  String get commonSinglePointTrendNote;

  /// No description provided for @mobileDetailAnalyticsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết chỉ số & biểu đồ'**
  String get mobileDetailAnalyticsTitle;

  /// No description provided for @mobileDetailAnalyticsSub.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để mở rộng phân tích chuyên sâu'**
  String get mobileDetailAnalyticsSub;

  /// No description provided for @mobileReconciliationDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng đối chiếu theo lớp & biến động kho'**
  String get mobileReconciliationDetailTitle;

  /// No description provided for @mobileShiftChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Checklist quy trình trực ca'**
  String get mobileShiftChecklistTitle;

  /// No description provided for @mobileShowAllItems.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ({count})'**
  String mobileShowAllItems(int count);

  /// No description provided for @mobileCollapseItems.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn danh sách'**
  String get mobileCollapseItems;

  /// No description provided for @ptFastLeavePresetToday.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ hôm nay'**
  String get ptFastLeavePresetToday;

  /// No description provided for @ptFastLeavePresetTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get ptFastLeavePresetTomorrow;

  /// No description provided for @ptFastLeavePresetTwoDays.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ 2 ngày'**
  String get ptFastLeavePresetTwoDays;

  /// No description provided for @ptFastPickupDateToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get ptFastPickupDateToday;

  /// No description provided for @ptFastPickupDateTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get ptFastPickupDateTomorrow;

  /// No description provided for @ptFastMessageTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn cô giáo'**
  String get ptFastMessageTeacher;

  /// No description provided for @ptFastCopyAmount.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép số tiền'**
  String get ptFastCopyAmount;

  /// No description provided for @ptFastCopiedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép số tiền: {amount}'**
  String ptFastCopiedAmount(String amount);

  /// No description provided for @ptFastCopyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép số điện thoại'**
  String get ptFastCopyPhone;

  /// No description provided for @ptFastCopiedPhone.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép SĐT: {phone}'**
  String ptFastCopiedPhone(String phone);

  /// No description provided for @ptFastProfileAdminSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hành chính khác (ít thay đổi)'**
  String get ptFastProfileAdminSection;

  /// No description provided for @ptFastAttLeaveApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ đã duyệt: {reason}'**
  String ptFastAttLeaveApproved(String reason);

  /// No description provided for @ptFastAttLeavePending.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ chờ duyệt: {reason}'**
  String ptFastAttLeavePending(String reason);

  /// No description provided for @ptFastAttUnsavedHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu · {count} bé'**
  String ptFastAttUnsavedHint(int count);

  /// No description provided for @ptFastAttAllSavedHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu điểm danh'**
  String get ptFastAttAllSavedHint;

  /// No description provided for @ptCalmAuthUsernameHint.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại hoặc tài khoản trường cấp'**
  String get ptCalmAuthUsernameHint;

  /// No description provided for @ptCalmAuthPasswordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu được bàn giao'**
  String get ptCalmAuthPasswordHint;

  /// No description provided for @ptCalmPersonalWithClassSub.
  ///
  /// In vi, this message translates to:
  /// **'Xem sinh hoạt chung trong sổ lớp.'**
  String get ptCalmPersonalWithClassSub;

  /// No description provided for @ptCalmPersonalMorningSub.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên sẽ cập nhật sổ trong ngày.'**
  String get ptCalmPersonalMorningSub;

  /// No description provided for @ptCalmTeacherCareExpandStudents.
  ///
  /// In vi, this message translates to:
  /// **'Xem danh sách ({count} bé)'**
  String ptCalmTeacherCareExpandStudents(int count);

  /// No description provided for @ptCalmTeacherCareCollapseStudents.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get ptCalmTeacherCareCollapseStudents;

  /// No description provided for @studentRfidBadgeAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ từ: {cardId}'**
  String studentRfidBadgeAssigned(String cardId);

  /// No description provided for @studentRfidBadgeUnassigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gán thẻ từ'**
  String get studentRfidBadgeUnassigned;

  /// No description provided for @studentMealBringOwnBadge.
  ///
  /// In vi, this message translates to:
  /// **'Mang cơm riêng'**
  String get studentMealBringOwnBadge;

  /// No description provided for @studentFoodTextureBadge.
  ///
  /// In vi, this message translates to:
  /// **'Kết cấu ăn: {texture}'**
  String studentFoodTextureBadge(String texture);

  /// No description provided for @dailyCareParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ bé'**
  String get dailyCareParentTitle;

  /// No description provided for @dailyCareTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get dailyCareTeacherTitle;

  /// No description provided for @dailyCareFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get dailyCareFilterAll;

  /// No description provided for @dailyCareActivities.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get dailyCareActivities;

  /// No description provided for @dailyCareMeals.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get dailyCareMeals;

  /// No description provided for @dailyCareSleep.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get dailyCareSleep;

  /// No description provided for @dailyCareHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get dailyCareHealth;

  /// No description provided for @dailyCareClassReport.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chung của lớp'**
  String get dailyCareClassReport;

  /// No description provided for @dailyCarePersonalReport.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng của bé'**
  String get dailyCarePersonalReport;

  /// No description provided for @dailyCarePrivateNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng'**
  String get dailyCarePrivateNote;

  /// No description provided for @dailyCareRecordedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi: {name}'**
  String dailyCareRecordedBy(String name);

  /// No description provided for @dailyCareSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {time}'**
  String dailyCareSentAt(String time);

  /// No description provided for @dailyCareNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get dailyCareNotRecorded;

  /// No description provided for @dailyCareEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sổ chăm sóc'**
  String get dailyCareEmptyTitle;

  /// No description provided for @dailyCareEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sổ sẽ hiện khi giáo viên gửi.'**
  String get dailyCareEmptyMessage;

  /// No description provided for @dailyCareEmptyFiltered.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có sổ.'**
  String get dailyCareEmptyFiltered;

  /// No description provided for @dailyCareClassSourceError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sổ chung của lớp'**
  String get dailyCareClassSourceError;

  /// No description provided for @dailyCarePersonalSourceError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký riêng của bé'**
  String get dailyCarePersonalSourceError;

  /// No description provided for @dailyCareNoClass.
  ///
  /// In vi, this message translates to:
  /// **'Bé chưa được xếp lớp nên chưa có sổ chung của lớp.'**
  String get dailyCareNoClass;

  /// No description provided for @dailyCareMediaNotice.
  ///
  /// In vi, this message translates to:
  /// **'Xem ảnh hoạt động trên web của trường.'**
  String get dailyCareMediaNotice;

  /// No description provided for @dailyCareFormDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày ghi sổ'**
  String get dailyCareFormDate;

  /// No description provided for @dailyCareStudentNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý từng bé'**
  String get dailyCareStudentNotesTitle;

  /// No description provided for @dailyCareStudentNotesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ phụ huynh của bé nhận được lưu ý này.'**
  String get dailyCareStudentNotesHelp;

  /// No description provided for @dailyCareAddNote.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lưu ý'**
  String get dailyCareAddNote;

  /// No description provided for @dailyCareEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Sửa lưu ý'**
  String get dailyCareEditNote;

  /// No description provided for @dailyCareNoteFor.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho {name}'**
  String dailyCareNoteFor(String name);

  /// No description provided for @dailyCareRemoveNote.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lưu ý'**
  String get dailyCareRemoveNote;

  /// No description provided for @dailyCarePersonalLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng'**
  String get dailyCarePersonalLog;

  /// No description provided for @dailyCarePersonalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng · {name}'**
  String dailyCarePersonalTitle(String name);

  /// No description provided for @dailyCarePersonalSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu nhật ký riêng của bé'**
  String get dailyCarePersonalSaved;

  /// No description provided for @dailyCarePreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get dailyCarePreview;

  /// No description provided for @dailyCarePreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước sổ'**
  String get dailyCarePreviewTitle;

  /// No description provided for @dailyCareSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi sổ'**
  String get dailyCareSubmit;

  /// No description provided for @dailyCareConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi sổ chăm sóc?'**
  String get dailyCareConfirmTitle;

  /// No description provided for @dailyCareConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chung sẽ được gửi tới phụ huynh của lớp {className}. Lưu ý riêng chỉ gửi tới phụ huynh của bé đó.'**
  String dailyCareConfirmMessage(String className);

  /// No description provided for @dailyCareSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi sổ chăm sóc'**
  String get dailyCareSubmitSuccess;

  /// No description provided for @dailyCareUnsaved.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp chưa gửi'**
  String get dailyCareUnsaved;

  /// No description provided for @dailyCareSentInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lúc {time} · {name}'**
  String dailyCareSentInfo(String time, String name);

  /// No description provided for @dailyCareNotSentYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi'**
  String get dailyCareNotSentYet;

  /// No description provided for @dailyCareDiscardChanges.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get dailyCareDiscardChanges;

  /// No description provided for @dailyCareErrorEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Nhập nhận xét chung hoặc lưu ý riêng.'**
  String get dailyCareErrorEmpty;

  /// No description provided for @dailyCareErrorTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi mục tối đa 1000 ký tự.'**
  String get dailyCareErrorTooLong;

  /// No description provided for @dailyCareErrorFuture.
  ///
  /// In vi, this message translates to:
  /// **'Không thể ghi sổ cho ngày tương lai.'**
  String get dailyCareErrorFuture;

  /// No description provided for @dailyCareHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ đã gửi'**
  String get dailyCareHistoryTitle;

  /// No description provided for @dailyCareStudentsError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách học sinh của lớp'**
  String get dailyCareStudentsError;

  /// No description provided for @dailyCareNoStudents.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có học sinh.'**
  String get dailyCareNoStudents;

  /// No description provided for @dailyCareNotesCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có lưu ý riêng} other{{count} lưu ý riêng}}'**
  String dailyCareNotesCount(int count);

  /// No description provided for @dailyCareNoClassAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get dailyCareNoClassAssigned;

  /// No description provided for @dailyCareChangeDateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngày khi chưa gửi?'**
  String get dailyCareChangeDateTitle;

  /// No description provided for @dailyCareChangeDateMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp chưa gửi chỉ được giữ trong phiên này.'**
  String get dailyCareChangeDateMessage;

  /// No description provided for @dailyCareLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời trang khi chưa gửi sổ?'**
  String get dailyCareLeaveTitle;

  /// No description provided for @dailyCareLeaveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung vừa nhập chưa gửi phụ huynh.'**
  String get dailyCareLeaveMessage;

  /// No description provided for @dailyCareCommonSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét cả lớp'**
  String get dailyCareCommonSection;

  /// No description provided for @dailyCareChangeClassTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi lớp khi chưa gửi?'**
  String get dailyCareChangeClassTitle;

  /// No description provided for @dailyCareChangeClassMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp chưa gửi chỉ được giữ trong phiên này.'**
  String get dailyCareChangeClassMessage;

  /// No description provided for @dailyCarePickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get dailyCarePickDate;

  /// No description provided for @dailyCareYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get dailyCareYesterday;

  /// No description provided for @dailyCareClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ngày'**
  String get dailyCareClearFilter;

  /// No description provided for @dailyCareOpenToEdit.
  ///
  /// In vi, this message translates to:
  /// **'Mở ngày này để sửa'**
  String get dailyCareOpenToEdit;

  /// No description provided for @dailyCareHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có sổ chăm sóc nào được gửi.'**
  String get dailyCareHistoryEmpty;

  /// No description provided for @dailyCareNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin bé để hiển thị sổ chăm sóc.'**
  String get dailyCareNoChildSelected;

  /// No description provided for @dailyCareDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác thay đổi?'**
  String get dailyCareDiscardTitle;

  /// No description provided for @dailyCareDiscardBody.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ các thay đổi chưa gửi của ngày này.'**
  String get dailyCareDiscardBody;

  /// No description provided for @dailyCareTodayProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký hôm nay'**
  String get dailyCareTodayProgressTitle;

  /// No description provided for @dailyCareSectionsFraction.
  ///
  /// In vi, this message translates to:
  /// **'{done}/4 mục'**
  String dailyCareSectionsFraction(int done);

  /// No description provided for @dailyCareSectionsRemaining.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục'**
  String dailyCareSectionsRemaining(int count);

  /// No description provided for @dailyCareAllergyLoadFailedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được cảnh báo dị ứng lớp'**
  String get dailyCareAllergyLoadFailedTitle;

  /// No description provided for @dailyCareAllergyLoadFailedMessage.
  ///
  /// In vi, this message translates to:
  /// **'{reason} — Chưa xác minh danh sách dị ứng, vui lòng kiểm tra hồ sơ trẻ trước khi cho ăn.'**
  String dailyCareAllergyLoadFailedMessage(String reason);

  /// No description provided for @dailyCareMealSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'An toàn bữa ăn lớp'**
  String get dailyCareMealSafetyTitle;

  /// No description provided for @dailyCareAllergyListStale.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách dị ứng (dữ liệu cũ)'**
  String get dailyCareAllergyListStale;

  /// No description provided for @dailyCareAllergyClassTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng & y tế của lớp'**
  String get dailyCareAllergyClassTitle;

  /// No description provided for @dailyCareChildrenCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} trẻ'**
  String dailyCareChildrenCount(int count);

  /// No description provided for @dailyCarePreviewAllergyUnverifiedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh cảnh báo dị ứng lớp'**
  String get dailyCarePreviewAllergyUnverifiedTitle;

  /// No description provided for @dailyCarePreviewAllergyUnverifiedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được dị ứng. Hãy kiểm tra hồ sơ trẻ trước khi gửi sổ.'**
  String get dailyCarePreviewAllergyUnverifiedMessage;

  /// No description provided for @dailyCarePreviewAllergyCountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lớp có {count} trẻ cần lưu ý dị ứng/y tế'**
  String dailyCarePreviewAllergyCountTitle(int count);

  /// No description provided for @dailyCareSleepPickStartHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ bắt đầu ngủ'**
  String get dailyCareSleepPickStartHelp;

  /// No description provided for @dailyCareSleepPickEndHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ thức dậy'**
  String get dailyCareSleepPickEndHelp;

  /// No description provided for @dailyCareSleepEndBeforeStartError.
  ///
  /// In vi, this message translates to:
  /// **'Giờ thức dậy phải sau giờ bắt đầu ngủ'**
  String get dailyCareSleepEndBeforeStartError;

  /// No description provided for @dailyCareSleepBothRequiredError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn cả giờ bắt đầu và giờ thức dậy'**
  String get dailyCareSleepBothRequiredError;

  /// No description provided for @dailyCareSleepSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ ngủ trưa'**
  String get dailyCareSleepSheetTitle;

  /// No description provided for @dailyCareSleepSheetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ ngủ và giờ thức thực tế.'**
  String get dailyCareSleepSheetSubtitle;

  /// No description provided for @dailyCareSleepStartLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu ngủ'**
  String get dailyCareSleepStartLabel;

  /// No description provided for @dailyCareSleepEndLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thức dậy'**
  String get dailyCareSleepEndLabel;

  /// No description provided for @dailyCareSleepInsertAction.
  ///
  /// In vi, this message translates to:
  /// **'Chèn giờ ngủ'**
  String get dailyCareSleepInsertAction;

  /// No description provided for @dailyCareSleepPickAction.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ ngủ'**
  String get dailyCareSleepPickAction;

  /// No description provided for @dailyCareTeacherProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ hôm nay'**
  String get dailyCareTeacherProgressTitle;

  /// No description provided for @dailyCareTeacherProgressSummary.
  ///
  /// In vi, this message translates to:
  /// **'{filled}/4 mục · {notesCount} lưu ý'**
  String dailyCareTeacherProgressSummary(int filled, int notesCount);

  /// No description provided for @dailyCareAllergyReminderMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý dị ứng và sức khỏe từng bé trước khi gửi sổ.'**
  String get dailyCareAllergyReminderMessage;

  /// No description provided for @rdCareStudentPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước nội dung gửi phụ huynh'**
  String get rdCareStudentPreviewTitle;

  /// No description provided for @rdCareStudentPreviewSub.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung này sẽ hiển thị trực tiếp trong Sổ bé của phụ huynh bé {studentName}.'**
  String rdCareStudentPreviewSub(String studentName);

  /// No description provided for @rdCareHistoryEmptyForDate.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có báo cáo chăm sóc nào được lưu cho ngày đã chọn.'**
  String get rdCareHistoryEmptyForDate;

  /// No description provided for @rdCareHistoryAllDatesBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ngày'**
  String get rdCareHistoryAllDatesBtn;

  /// No description provided for @dailyCareActivitiesHint.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động học, vui chơi và tâm trạng chung của lớp...'**
  String get dailyCareActivitiesHint;

  /// No description provided for @dailyCareMealsHint.
  ///
  /// In vi, this message translates to:
  /// **'Tình hình ăn uống, khẩu phần và món các con thích...'**
  String get dailyCareMealsHint;

  /// No description provided for @dailyCareSleepHint.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ ngủ trưa và chất lượng giấc ngủ của lớp...'**
  String get dailyCareSleepHint;

  /// No description provided for @dailyCareHealthHint.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe, vệ sinh và sinh hoạt chung trong ngày...'**
  String get dailyCareHealthHint;

  /// No description provided for @dailyCareSearchStudentHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên hoặc mã học sinh...'**
  String get dailyCareSearchStudentHint;

  /// No description provided for @dailyCareNoMatchingStudent.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp.'**
  String get dailyCareNoMatchingStudent;

  /// No description provided for @dailyCareSleepQuickRangesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhanh khung giờ ngủ trưa'**
  String get dailyCareSleepQuickRangesLabel;

  /// No description provided for @dailyCareFooterEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ít nhất 1 mục nhận xét chung hoặc 1 lưu ý riêng để gửi sổ'**
  String get dailyCareFooterEmptyHint;

  /// No description provided for @dailyCareRecordedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi'**
  String get dailyCareRecordedBadge;

  /// No description provided for @dailyCareNoteSeverityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức lưu ý'**
  String get dailyCareNoteSeverityLabel;

  /// No description provided for @dailyCareNoteSeverityMild.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get dailyCareNoteSeverityMild;

  /// No description provided for @dailyCareNoteSeverityMedium.
  ///
  /// In vi, this message translates to:
  /// **'Cần chú ý'**
  String get dailyCareNoteSeverityMedium;

  /// No description provided for @dailyCareNoteSeveritySevere.
  ///
  /// In vi, this message translates to:
  /// **'Quan trọng'**
  String get dailyCareNoteSeveritySevere;

  /// No description provided for @dailyCareQuickPresetBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý nhanh'**
  String get dailyCareQuickPresetBtn;

  /// No description provided for @dailyCareQuickPresetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhanh nhận xét'**
  String get dailyCareQuickPresetTitle;

  /// No description provided for @dailyCarePresetActivities1.
  ///
  /// In vi, this message translates to:
  /// **'Cả lớp học tập hào hứng, ngoan ngoãn và chơi đoàn kết cùng bạn.'**
  String get dailyCarePresetActivities1;

  /// No description provided for @dailyCarePresetActivities2.
  ///
  /// In vi, this message translates to:
  /// **'Các con tập thể dục sáng đều, tích cực tham gia tạo hình và góc vui chơi.'**
  String get dailyCarePresetActivities2;

  /// No description provided for @dailyCarePresetMeals1.
  ///
  /// In vi, this message translates to:
  /// **'Các con ăn ngon miệng, hết suất sáng – trưa và uống sữa xế đầy đủ.'**
  String get dailyCarePresetMeals1;

  /// No description provided for @dailyCarePresetMeals2.
  ///
  /// In vi, this message translates to:
  /// **'Đa số các con tự xúc ăn giỏi, hào hứng với món canh và tráng miệng hôm nay.'**
  String get dailyCarePresetMeals2;

  /// No description provided for @dailyCarePresetSleep1.
  ///
  /// In vi, this message translates to:
  /// **'Cả lớp ngủ trưa đúng giờ (11:30 – 14:00), giấc ngủ sâu và ngoan.'**
  String get dailyCarePresetSleep1;

  /// No description provided for @dailyCarePresetSleep2.
  ///
  /// In vi, this message translates to:
  /// **'Các con tự giác lên giường, ngủ đủ giấc và dậy tỉnh táo.'**
  String get dailyCarePresetSleep2;

  /// No description provided for @dailyCarePresetHealth1.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe cả lớp ổn định, rửa tay và vệ sinh cá nhân sạch sẽ trước bữa ăn.'**
  String get dailyCarePresetHealth1;

  /// No description provided for @dailyCarePresetHealth2.
  ///
  /// In vi, this message translates to:
  /// **'Thời tiết chuyển mùa, cô đã nhắc các con uống nước ấm đầy đủ trong ngày.'**
  String get dailyCarePresetHealth2;

  /// No description provided for @feedbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý nhà trường'**
  String get feedbackTitle;

  /// No description provided for @feedbackNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get feedbackNewTitle;

  /// No description provided for @feedbackNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý mới'**
  String get feedbackNewAction;

  /// No description provided for @feedbackEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có góp ý'**
  String get feedbackEmptyTitle;

  /// No description provided for @feedbackEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ ban quản lý nhà trường nhận được góp ý.'**
  String get feedbackEmptyMessage;

  /// No description provided for @feedbackCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm góp ý'**
  String get feedbackCategory;

  /// No description provided for @feedbackCategoryGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get feedbackCategoryGeneral;

  /// No description provided for @feedbackCategoryHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get feedbackCategoryHealth;

  /// No description provided for @feedbackCategoryTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get feedbackCategoryTuition;

  /// No description provided for @feedbackCategoryService.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ'**
  String get feedbackCategoryService;

  /// No description provided for @feedbackCategoryComplaint.
  ///
  /// In vi, this message translates to:
  /// **'Khiếu nại'**
  String get feedbackCategoryComplaint;

  /// No description provided for @feedbackSubject.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get feedbackSubject;

  /// No description provided for @feedbackSubjectError.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề cần từ 3 đến 160 ký tự'**
  String get feedbackSubjectError;

  /// No description provided for @feedbackMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get feedbackMessage;

  /// No description provided for @feedbackMessageError.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cần từ 10 đến 3000 ký tự'**
  String get feedbackMessageError;

  /// No description provided for @feedbackForChild.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý về bé {name}'**
  String feedbackForChild(String name);

  /// No description provided for @feedbackSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get feedbackSubmit;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi góp ý tới nhà trường.'**
  String get feedbackSubmitted;

  /// No description provided for @feedbackSchoolResponse.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường phản hồi'**
  String get feedbackSchoolResponse;

  /// No description provided for @feedbackResponder.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {time}'**
  String feedbackResponder(String name, String time);

  /// No description provided for @feedbackSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {time}'**
  String feedbackSentAt(String time);

  /// No description provided for @feedbackStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get feedbackStatusInProgress;

  /// No description provided for @feedbackStatusClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get feedbackStatusClosed;

  /// No description provided for @feedbackHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối nhà trường'**
  String get feedbackHeroEyebrow;

  /// No description provided for @feedbackHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý & phản hồi'**
  String get feedbackHeroTitle;

  /// No description provided for @feedbackHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi riêng với Ban quản lý'**
  String get feedbackHeroSubtitle;

  /// No description provided for @feedbackPrivacyAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật góp ý'**
  String get feedbackPrivacyAlertTitle;

  /// No description provided for @feedbackPrivacyAlertMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ban giám hiệu nhận góp ý riêng và phản hồi trong 24 giờ làm việc.'**
  String get feedbackPrivacyAlertMessage;

  /// No description provided for @feedbackStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng góp ý'**
  String get feedbackStatTotal;

  /// No description provided for @feedbackStatResponded.
  ///
  /// In vi, this message translates to:
  /// **'Đã phản hồi'**
  String get feedbackStatResponded;

  /// No description provided for @feedbackStatInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get feedbackStatInProgress;

  /// No description provided for @feedbackHistoryHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử góp ý'**
  String get feedbackHistoryHeader;

  /// No description provided for @guardNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get guardNotifications;

  /// No description provided for @guardGateLogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký cổng'**
  String get guardGateLogTitle;

  /// No description provided for @guardFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get guardFilterAll;

  /// No description provided for @guardLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get guardLoadMore;

  /// No description provided for @guardUpdateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get guardUpdateBtn;

  /// No description provided for @guardGateDirectionArrival.
  ///
  /// In vi, this message translates to:
  /// **'Đến cổng'**
  String get guardGateDirectionArrival;

  /// No description provided for @guardGateDirectionDeparture.
  ///
  /// In vi, this message translates to:
  /// **'Ra cổng'**
  String get guardGateDirectionDeparture;

  /// No description provided for @guardStatusWaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đón'**
  String get guardStatusWaitingPickup;

  /// No description provided for @guardStatusAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng mặt'**
  String get guardStatusAbsent;

  /// No description provided for @guardStatusOpen.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở'**
  String get guardStatusOpen;

  /// No description provided for @guardStatusNew.
  ///
  /// In vi, this message translates to:
  /// **'Mới ghi nhận'**
  String get guardStatusNew;

  /// No description provided for @guardStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get guardStatusInProgress;

  /// No description provided for @guardStatusHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao'**
  String get guardStatusHandedOver;

  /// No description provided for @guardStatusClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get guardStatusClosed;

  /// No description provided for @guardSeverityEmergency.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get guardSeverityEmergency;

  /// No description provided for @guardSeveritySerious.
  ///
  /// In vi, this message translates to:
  /// **'Nghiêm trọng'**
  String get guardSeveritySerious;

  /// No description provided for @guardSeverityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get guardSeverityNormal;

  /// No description provided for @guardPriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên cao'**
  String get guardPriorityHigh;

  /// No description provided for @guardPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get guardPhoneLabel;

  /// No description provided for @guardPhonePrefix.
  ///
  /// In vi, this message translates to:
  /// **'SĐT: {phone}'**
  String guardPhonePrefix(Object phone);

  /// No description provided for @guardPhoneFullPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại: {phone}'**
  String guardPhoneFullPrefix(Object phone);

  /// No description provided for @guardVehiclePlateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biển số xe'**
  String get guardVehiclePlateLabel;

  /// No description provided for @guardVehiclePlatePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Biển số: {plate}'**
  String guardVehiclePlatePrefix(Object plate);

  /// No description provided for @guardIdLast4Chip.
  ///
  /// In vi, this message translates to:
  /// **'CCCD ***{last4}'**
  String guardIdLast4Chip(Object last4);

  /// No description provided for @guardIdLast4ColonPrefix.
  ///
  /// In vi, this message translates to:
  /// **'CCCD: ****{last4}'**
  String guardIdLast4ColonPrefix(Object last4);

  /// No description provided for @guardIdLast4ParensPrefix.
  ///
  /// In vi, this message translates to:
  /// **'CCCD (4 số cuối): ****{last4}'**
  String guardIdLast4ParensPrefix(Object last4);

  /// No description provided for @guardConfirmIdLast4Line.
  ///
  /// In vi, this message translates to:
  /// **'CCCD 4 số cuối: ****{last4}'**
  String guardConfirmIdLast4Line(Object last4);

  /// No description provided for @guardCheckInAt.
  ///
  /// In vi, this message translates to:
  /// **'Vào {time}'**
  String guardCheckInAt(Object time);

  /// No description provided for @guardCheckOutAt.
  ///
  /// In vi, this message translates to:
  /// **'Ra {time}'**
  String guardCheckOutAt(Object time);

  /// No description provided for @guardHostPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Gặp: {host}'**
  String guardHostPrefix(Object host);

  /// No description provided for @guardPickerPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Người đón: {name}'**
  String guardPickerPrefix(Object name);

  /// No description provided for @guardNotePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú: {note}'**
  String guardNotePrefix(Object note);

  /// No description provided for @guardEmergencyContactLine.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp: {contact} · ***{phoneLast4}'**
  String guardEmergencyContactLine(Object contact, Object phoneLast4);

  /// No description provided for @guardChildLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bé {name}'**
  String guardChildLabel(Object name);

  /// No description provided for @guardChildWithClass.
  ///
  /// In vi, this message translates to:
  /// **'Bé {name} · {className}'**
  String guardChildWithClass(Object name, Object className);

  /// No description provided for @guardParentFallback.
  ///
  /// In vi, this message translates to:
  /// **'phụ huynh'**
  String get guardParentFallback;

  /// No description provided for @guardPersonalVehicleFallback.
  ///
  /// In vi, this message translates to:
  /// **'Xe cá nhân'**
  String get guardPersonalVehicleFallback;

  /// No description provided for @guardVehicleShortFallback.
  ///
  /// In vi, this message translates to:
  /// **'Xe'**
  String get guardVehicleShortFallback;

  /// No description provided for @guardVehicleInfoLine.
  ///
  /// In vi, this message translates to:
  /// **'Phương tiện: {info}'**
  String guardVehicleInfoLine(Object info);

  /// No description provided for @guardOtpProxyChip.
  ///
  /// In vi, this message translates to:
  /// **'OTP đón hộ'**
  String get guardOtpProxyChip;

  /// No description provided for @guardPhotoComparedCheckbox.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu ảnh chân dung người đón (Bắt buộc)'**
  String get guardPhotoComparedCheckbox;

  /// No description provided for @guardNoMatchingStudentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp'**
  String get guardNoMatchingStudentsTitle;

  /// No description provided for @guardRecordArrivalBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận bé đến cổng'**
  String get guardRecordArrivalBtn;

  /// No description provided for @guardAllowedAreaField.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực được phép đến'**
  String get guardAllowedAreaField;

  /// No description provided for @guardOrgField.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị / Công ty'**
  String get guardOrgField;

  /// No description provided for @guardBadgeNumberField.
  ///
  /// In vi, this message translates to:
  /// **'Số thẻ khách'**
  String get guardBadgeNumberField;

  /// No description provided for @guardRecordedByInField.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi nhận vào'**
  String get guardRecordedByInField;

  /// No description provided for @guardCheckedOutByField.
  ///
  /// In vi, this message translates to:
  /// **'Người xác nhận ra'**
  String get guardCheckedOutByField;

  /// No description provided for @guardBoardTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get guardBoardTasksTitle;

  /// No description provided for @guardHandoverNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bàn giao'**
  String get guardHandoverNoteField;

  /// No description provided for @guardPickerRelationField.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ với bé'**
  String get guardPickerRelationField;

  /// No description provided for @guardGatePickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cổng đón trẻ & QR'**
  String get guardGatePickupTitle;

  /// No description provided for @guardGatePickupLockedDesc.
  ///
  /// In vi, this message translates to:
  /// **'cổng đón trả trẻ, QR và OTP'**
  String get guardGatePickupLockedDesc;

  /// No description provided for @guardGateRosterTab.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả lớp'**
  String get guardGateRosterTab;

  /// No description provided for @guardGateArrivalTab.
  ///
  /// In vi, this message translates to:
  /// **'Đến cổng'**
  String get guardGateArrivalTab;

  /// No description provided for @guardGateQrOtpTab.
  ///
  /// In vi, this message translates to:
  /// **'QR & OTP'**
  String get guardGateQrOtpTab;

  /// No description provided for @guardUnknownOutcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận được kết quả thao tác'**
  String get guardUnknownOutcomeTitle;

  /// No description provided for @guardUnknownOutcomeFallback.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác vừa gửi bị mất kết nối hoặc quá thời gian chờ. Hãy tải lại trạng thái từ máy chủ để kiểm tra trước khi thực hiện lại.'**
  String get guardUnknownOutcomeFallback;

  /// No description provided for @guardUnknownOtpOutcomeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh được kết quả gửi hoặc xác thực mã OTP. Tải lại danh sách không xác nhận được thao tác này. Hãy đối chiếu với người phụ trách trước khi tiếp tục; ứng dụng đang khóa thao tác ghi để tránh gửi lặp.'**
  String get guardUnknownOtpOutcomeHint;

  /// No description provided for @guardReloadStatusBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại trạng thái'**
  String get guardReloadStatusBtn;

  /// No description provided for @guardHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BẢO VỆ CỔNG'**
  String get guardHomeEyebrow;

  /// No description provided for @guardHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trực cổng · {date}'**
  String guardHomeTitle(Object date);

  /// No description provided for @guardHomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm soát khách ra vào, đón trả trẻ an toàn, giao nhận hàng và xử lý sự cố.'**
  String get guardHomeSubtitle;

  /// No description provided for @guardHomeQuickActionsSection.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ trực cổng nhanh'**
  String get guardHomeQuickActionsSection;

  /// No description provided for @guardHomeVisitorsInsideSection.
  ///
  /// In vi, this message translates to:
  /// **'Khách đang ở trong trường'**
  String get guardHomeVisitorsInsideSection;

  /// No description provided for @guardHomeOpenIncidentsSection.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố an ninh đang theo dõi'**
  String get guardHomeOpenIncidentsSection;

  /// No description provided for @guardIncidentAtLocationSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết sự cố tại {location}'**
  String guardIncidentAtLocationSemantic(Object location);

  /// No description provided for @guardHomeLiveScansSection.
  ///
  /// In vi, this message translates to:
  /// **'Quét mặt Hikvision gần nhất'**
  String get guardHomeLiveScansSection;

  /// No description provided for @guardVisitorCheckoutConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận khách rời trường'**
  String get guardVisitorCheckoutConfirmTitle;

  /// No description provided for @guardVisitorCheckoutGateConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận khách {name} đã rời khỏi cổng trường?'**
  String guardVisitorCheckoutGateConfirmMsg(Object name);

  /// No description provided for @guardConfirmGateOutBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận ra cổng'**
  String get guardConfirmGateOutBtn;

  /// No description provided for @guardSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố & Bàn giao ca'**
  String get guardSafetyTitle;

  /// No description provided for @guardSafetyLockedDesc.
  ///
  /// In vi, this message translates to:
  /// **'sự cố an ninh, bàn giao ca và kích hoạt khẩn cấp'**
  String get guardSafetyLockedDesc;

  /// No description provided for @guardSafetyIncidentsTab.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố an ninh'**
  String get guardSafetyIncidentsTab;

  /// No description provided for @guardSafetyHandoversTab.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao ca'**
  String get guardSafetyHandoversTab;

  /// No description provided for @guardEmergencyCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ xử lý khẩn cấp'**
  String get guardEmergencyCardTitle;

  /// No description provided for @guardEmergencyCardDesc.
  ///
  /// In vi, this message translates to:
  /// **'Phát cảnh báo khẩn cấp tức thời tới Ban Giám hiệu, giáo viên và tổ bảo vệ khi xảy ra nguy cơ an ninh, cháy nổ hoặc y tế.'**
  String get guardEmergencyCardDesc;

  /// No description provided for @guardEmergencyActivateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kích hoạt chế độ khẩn cấp'**
  String get guardEmergencyActivateBtn;

  /// No description provided for @guardLogsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khách & Giao nhận hàng'**
  String get guardLogsTitle;

  /// No description provided for @guardLogsLockedDesc.
  ///
  /// In vi, this message translates to:
  /// **'sổ khách ra vào và giao nhận hàng NCC'**
  String get guardLogsLockedDesc;

  /// No description provided for @guardLogsVisitorsTab.
  ///
  /// In vi, this message translates to:
  /// **'Sổ khách ra vào'**
  String get guardLogsVisitorsTab;

  /// No description provided for @guardLogsDeliveriesTab.
  ///
  /// In vi, this message translates to:
  /// **'Giao nhận hàng NCC'**
  String get guardLogsDeliveriesTab;

  /// No description provided for @guardArrivalSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên bé, mã học sinh hoặc mã thẻ...'**
  String get guardArrivalSearchHint;

  /// No description provided for @guardArrivalRuleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc ghi nhận qua cổng'**
  String get guardArrivalRuleTitle;

  /// No description provided for @guardArrivalRuleMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tại đây bảo vệ chỉ ghi nhận bé ĐẾN cổng. Trả trẻ rời trường thực hiện ở mục Đón trả lớp.'**
  String get guardArrivalRuleMsg;

  /// No description provided for @guardArrivalLookupSection.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu học sinh & người đón'**
  String get guardArrivalLookupSection;

  /// No description provided for @guardArrivalEmptySearchMsg.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại tên bé, mã học sinh hoặc xóa bộ lọc tìm kiếm.'**
  String get guardArrivalEmptySearchMsg;

  /// No description provided for @guardArrivalNoStudentsCard.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách học sinh để tra cứu.'**
  String get guardArrivalNoStudentsCard;

  /// No description provided for @guardGateLogTodaySection.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký cổng hôm nay ({count})'**
  String guardGateLogTodaySection(Object count);

  /// No description provided for @guardGateLogEmptyToday.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lượt qua cổng nào trong ngày hôm nay.'**
  String get guardGateLogEmptyToday;

  /// No description provided for @guardConfirmPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đối chiếu & giao trẻ'**
  String get guardConfirmPickupTitle;

  /// No description provided for @guardConfirmMandatoryAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc đối chiếu trước khi bàn giao'**
  String get guardConfirmMandatoryAlertTitle;

  /// No description provided for @guardConfirmMandatoryAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ mở khóa xác nhận khi bảo vệ đã kiểm tra đủ giấy tờ, ảnh và biển số (nếu có).'**
  String get guardConfirmMandatoryAlertMsg;

  /// No description provided for @guardConfirmIdentityCheck.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu danh tính & giấy tờ người đón (Bắt buộc)'**
  String get guardConfirmIdentityCheck;

  /// No description provided for @guardConfirmVehicleCheck.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu phương tiện & biển số {plate} (Bắt buộc)'**
  String guardConfirmVehicleCheck(Object plate);

  /// No description provided for @guardConfirmAbsentOverride.
  ///
  /// In vi, this message translates to:
  /// **'Bé có mặt thực tế hôm nay (bàn giao ngoại lệ)'**
  String get guardConfirmAbsentOverride;

  /// No description provided for @guardHandoverNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bàn giao (tùy chọn)'**
  String get guardHandoverNoteOptional;

  /// No description provided for @guardConfirmPickupSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận giao trẻ'**
  String get guardConfirmPickupSubmitBtn;

  /// No description provided for @guardPickerHasPhotoHint.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ có ảnh nhận diện người đón — cần đối chiếu trực tiếp.'**
  String get guardPickerHasPhotoHint;

  /// No description provided for @guardDeliveryCheckoutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xe giao hàng rời trường'**
  String get guardDeliveryCheckoutTitle;

  /// No description provided for @guardDeliveryCheckoutMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận xe giao hàng của {supplier} đã rời khỏi cổng trường?'**
  String guardDeliveryCheckoutMsg(Object supplier);

  /// No description provided for @guardDeliveryCheckoutBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xe giao hàng ra'**
  String get guardDeliveryCheckoutBtn;

  /// No description provided for @guardDeliveryStatExpectedPo.
  ///
  /// In vi, this message translates to:
  /// **'PO chờ giao'**
  String get guardDeliveryStatExpectedPo;

  /// No description provided for @guardDeliveryStatTodayVehicles.
  ///
  /// In vi, this message translates to:
  /// **'Xe hôm nay'**
  String get guardDeliveryStatTodayVehicles;

  /// No description provided for @guardDeliveryStatusInside.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao'**
  String get guardDeliveryStatusInside;

  /// No description provided for @guardDeliveryStatusDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời cổng'**
  String get guardDeliveryStatusDeparted;

  /// No description provided for @guardDeliveryLogInBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận xe giao hàng vào'**
  String get guardDeliveryLogInBtn;

  /// No description provided for @guardDeliveryExpectedOrdersHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đơn PO đã duyệt chờ giao ({count})'**
  String guardDeliveryExpectedOrdersHeader(Object count);

  /// No description provided for @guardDeliveryLogHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sổ xe giao hàng ({total} · {inside} đang giao)'**
  String guardDeliveryLogHeader(Object total, Object inside);

  /// No description provided for @guardDeliverySearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm nhà cung cấp, tài xế, mã PO, SĐT, người nhận, biển số...'**
  String get guardDeliverySearchHint;

  /// No description provided for @guardDeliveryFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lượt giao hàng phù hợp'**
  String get guardDeliveryFilterEmptyTitle;

  /// No description provided for @guardDeliveryFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ sổ giao hàng.'**
  String get guardDeliveryFilterEmptyMsg;

  /// No description provided for @guardDeliveryEmptyDay.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lượt xe giao hàng nhà cung cấp nào trong ngày.'**
  String get guardDeliveryEmptyDay;

  /// No description provided for @guardDeliveryReceiveByPoBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp nhận xe theo PO này'**
  String get guardDeliveryReceiveByPoBtn;

  /// No description provided for @guardDeliveryDetailSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết giao hàng {supplier}'**
  String guardDeliveryDetailSemantic(Object supplier);

  /// No description provided for @guardDeliveryCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài xế: {driver}{plate} · Nhận: {recipient}'**
  String guardDeliveryCardSubtitle(Object driver, Object plate, Object recipient);

  /// No description provided for @guardDeliveryPoCodePrefix.
  ///
  /// In vi, this message translates to:
  /// **'PO: {code}'**
  String guardDeliveryPoCodePrefix(Object code);

  /// No description provided for @guardDeliveryValidationError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập nhà cung cấp, tài xế, hàng hóa và người nhận.'**
  String get guardDeliveryValidationError;

  /// No description provided for @guardDeliveryLinkPoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đơn mua hàng (PO)'**
  String get guardDeliveryLinkPoLabel;

  /// No description provided for @guardDeliveryNoPoOption.
  ///
  /// In vi, this message translates to:
  /// **'Không liên kết đơn mua hàng'**
  String get guardDeliveryNoPoOption;

  /// No description provided for @guardDeliverySupplierField.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cung cấp *'**
  String get guardDeliverySupplierField;

  /// No description provided for @guardDeliveryDriverField.
  ///
  /// In vi, this message translates to:
  /// **'Người giao hàng / Tài xế *'**
  String get guardDeliveryDriverField;

  /// No description provided for @guardDeliveryItemsField.
  ///
  /// In vi, this message translates to:
  /// **'Hàng hóa giao đến *'**
  String get guardDeliveryItemsField;

  /// No description provided for @guardDeliveryRecipientField.
  ///
  /// In vi, this message translates to:
  /// **'Người / Bộ phận nhận *'**
  String get guardDeliveryRecipientField;

  /// No description provided for @guardDeliverySubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận xe vào giao hàng'**
  String get guardDeliverySubmitBtn;

  /// No description provided for @guardDirectHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trẻ trực tiếp'**
  String get guardDirectHandoverTitle;

  /// No description provided for @guardSelectRegisteredPicker.
  ///
  /// In vi, this message translates to:
  /// **'Chọn người đón trong hồ sơ'**
  String get guardSelectRegisteredPicker;

  /// No description provided for @guardEnterOtherPicker.
  ///
  /// In vi, this message translates to:
  /// **'Nhập người đón khác'**
  String get guardEnterOtherPicker;

  /// No description provided for @guardUnregisteredPickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy định người đón chưa đăng ký'**
  String get guardUnregisteredPickerTitle;

  /// No description provided for @guardUnregisteredPickerMsg.
  ///
  /// In vi, this message translates to:
  /// **'Người đón ngoài danh sách ủy quyền bắt buộc có mã OTP xác thực từ phụ huynh hoặc xác nhận trực tiếp từ quản lý — không được bỏ qua quy trình xác minh.'**
  String get guardUnregisteredPickerMsg;

  /// No description provided for @guardPickerNameRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón *'**
  String get guardPickerNameRequiredField;

  /// No description provided for @guardPickerRelationHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Ông ngoại, Cô ruột'**
  String get guardPickerRelationHint;

  /// No description provided for @guardVerifiedOtpIdField.
  ///
  /// In vi, this message translates to:
  /// **'Mã phiên OTP đã xác thực (nếu có)'**
  String get guardVerifiedOtpIdField;

  /// No description provided for @guardDirectIdentityCheck.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu danh tính người đón (Bắt buộc)'**
  String get guardDirectIdentityCheck;

  /// No description provided for @guardDirectVehicleCheck.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu biển số {plate} (Bắt buộc)'**
  String guardDirectVehicleCheck(Object plate);

  /// No description provided for @guardDirectAbsentOverride.
  ///
  /// In vi, this message translates to:
  /// **'Bé có đi học thực tế hôm nay (bàn giao ngoại lệ)'**
  String get guardDirectAbsentOverride;

  /// No description provided for @guardDirectHandoverSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao trực tiếp'**
  String get guardDirectHandoverSubmitBtn;

  /// No description provided for @guardSchoolStaffFallback.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự trường'**
  String get guardSchoolStaffFallback;

  /// No description provided for @guardAtTimeSuffix.
  ///
  /// In vi, this message translates to:
  /// **' lúc {time}'**
  String guardAtTimeSuffix(Object time);

  /// No description provided for @guardActivatedByLine.
  ///
  /// In vi, this message translates to:
  /// **'Kích hoạt bởi {actor}{timeSuffix}'**
  String guardActivatedByLine(Object actor, Object timeSuffix);

  /// No description provided for @guardEmergencyActiveSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo chế độ khẩn cấp đang bật: {title}'**
  String guardEmergencyActiveSemantic(Object title);

  /// No description provided for @guardEmergencyActiveBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'CHẾ ĐỘ KHẨN CẤP ĐANG BẬT'**
  String get guardEmergencyActiveBannerTitle;

  /// No description provided for @guardEmergencyContactBoardNote.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ Ban Giám hiệu để kết thúc chế độ khẩn cấp.'**
  String get guardEmergencyContactBoardNote;

  /// No description provided for @guardMethodQr.
  ///
  /// In vi, this message translates to:
  /// **'Quét QR'**
  String get guardMethodQr;

  /// No description provided for @guardMethodOtp.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP'**
  String get guardMethodOtp;

  /// No description provided for @guardMethodGateDevice.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị cổng'**
  String get guardMethodGateDevice;

  /// No description provided for @guardMethodPickup.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trẻ'**
  String get guardMethodPickup;

  /// No description provided for @guardMethodManual.
  ///
  /// In vi, this message translates to:
  /// **'Thủ công'**
  String get guardMethodManual;

  /// No description provided for @guardGateLogSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử lượt học sinh đến cổng và bàn giao ra cổng theo ngày.'**
  String get guardGateLogSubtitle;

  /// No description provided for @guardReadOnlyChip.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đọc'**
  String get guardReadOnlyChip;

  /// No description provided for @guardGateLogEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lượt qua cổng'**
  String get guardGateLogEmptyTitle;

  /// No description provided for @guardGateLogEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Không có ghi nhận lượt đến cổng hay ra cổng trong ngày đang chọn.'**
  String get guardGateLogEmptyMsg;

  /// No description provided for @guardGateLogFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lượt phù hợp bộ lọc'**
  String get guardGateLogFilterEmptyTitle;

  /// No description provided for @guardGateLogFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử chọn lại bộ lọc để xem toàn bộ nhật ký cổng trong ngày.'**
  String get guardGateLogFilterEmptyMsg;

  /// No description provided for @guardRecordedByPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận: {name}'**
  String guardRecordedByPrefix(Object name);

  /// No description provided for @guardCreateHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo biên bản bàn giao ca trực'**
  String get guardCreateHandoverTitle;

  /// No description provided for @guardShiftField.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực *'**
  String get guardShiftField;

  /// No description provided for @guardNoReceiversMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản nhận bàn giao khả dụng.'**
  String get guardNoReceiversMsg;

  /// No description provided for @guardReceiverField.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận ca *'**
  String get guardReceiverField;

  /// No description provided for @guardKeysEquipmentField.
  ///
  /// In vi, this message translates to:
  /// **'Chìa khóa & trang thiết bị'**
  String get guardKeysEquipmentField;

  /// No description provided for @guardSaveSendHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu & gửi bàn giao ca'**
  String get guardSaveSendHandoverBtn;

  /// No description provided for @guardAcceptHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận ca trực'**
  String get guardAcceptHandoverTitle;

  /// No description provided for @guardAcceptHandoverAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu biên bản từ {name}'**
  String guardAcceptHandoverAlertTitle(Object name);

  /// No description provided for @guardAcceptHandoverAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Khách còn lại: {visitors} · Sự cố mở: {incidents}. Trượt thanh bên dưới sau khi đã kiểm đếm đủ chìa khóa và thiết bị.'**
  String guardAcceptHandoverAlertMsg(Object visitors, Object incidents);

  /// No description provided for @guardAcceptHandoverNoteField.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú tiếp nhận (tùy chọn)'**
  String get guardAcceptHandoverNoteField;

  /// No description provided for @guardSlideAcceptHandoverLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để xác nhận nhận ca'**
  String get guardSlideAcceptHandoverLabel;

  /// No description provided for @guardSlideAcceptHandoverConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận nhận ca'**
  String get guardSlideAcceptHandoverConfirmed;

  /// No description provided for @guardEmergencyOnlyBoardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ Ban Giám hiệu mới có quyền kết thúc'**
  String get guardEmergencyOnlyBoardTitle;

  /// No description provided for @guardEmergencyOnlyBoardMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ sử dụng khi có nguy cơ thực sự. Hệ thống sẽ phát cảnh báo ưu tiên tới Ban Giám hiệu, giáo viên và tổ bảo vệ.'**
  String get guardEmergencyOnlyBoardMsg;

  /// No description provided for @guardEmergencyTypeField.
  ///
  /// In vi, this message translates to:
  /// **'Loại tình huống khẩn cấp *'**
  String get guardEmergencyTypeField;

  /// No description provided for @guardEmergencyTitleField.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề cảnh báo *'**
  String get guardEmergencyTitleField;

  /// No description provided for @guardEmergencyInstructionsField.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn xử lý tức thời *'**
  String get guardEmergencyInstructionsField;

  /// No description provided for @guardSlideActivateEmergencyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để kích hoạt khẩn cấp'**
  String get guardSlideActivateEmergencyLabel;

  /// No description provided for @guardSlideActivateEmergencyConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đang phát cảnh báo khẩn cấp...'**
  String get guardSlideActivateEmergencyConfirmed;

  /// No description provided for @guardHandoverStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Biên bản'**
  String get guardHandoverStatTotal;

  /// No description provided for @guardHandoverStatPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận'**
  String get guardHandoverStatPending;

  /// No description provided for @guardHandoverStatAccepted.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận'**
  String get guardHandoverStatAccepted;

  /// No description provided for @guardHandoverSafeProcessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình bàn giao ca an toàn'**
  String get guardHandoverSafeProcessTitle;

  /// No description provided for @guardHandoverSafeProcessMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người được chỉ định nhận ca mới hiển thị nút xác nhận tiếp nhận bàn giao.'**
  String get guardHandoverSafeProcessMsg;

  /// No description provided for @guardCreateHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo bàn giao ca'**
  String get guardCreateHandoverBtn;

  /// No description provided for @guardHandoverEmptyDay.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có biên bản bàn giao ca nào trong ngày.'**
  String get guardHandoverEmptyDay;

  /// No description provided for @guardHandoverFromToLine.
  ///
  /// In vi, this message translates to:
  /// **'Giao: {from} → Nhận: {to}'**
  String guardHandoverFromToLine(Object from, Object to);

  /// No description provided for @guardHandoverAcceptedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận ca'**
  String get guardHandoverAcceptedChip;

  /// No description provided for @guardHandoverPendingChip.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xác nhận'**
  String get guardHandoverPendingChip;

  /// No description provided for @guardHandoverVisitorsRemainingChip.
  ///
  /// In vi, this message translates to:
  /// **'Khách còn lại: {count}'**
  String guardHandoverVisitorsRemainingChip(Object count);

  /// No description provided for @guardHandoverOpenIncidentsChip.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đang mở: {count}'**
  String guardHandoverOpenIncidentsChip(Object count);

  /// No description provided for @guardHandoverEquipmentPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Trang thiết bị & chìa khóa: {items}'**
  String guardHandoverEquipmentPrefix(Object items);

  /// No description provided for @guardHandoverAcceptNotePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú nhận ca: {note}'**
  String guardHandoverAcceptNotePrefix(Object note);

  /// No description provided for @guardHandoverCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Lập lúc {time}'**
  String guardHandoverCreatedAt(Object time);

  /// No description provided for @guardHandoverAcceptedAtSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Nhận lúc {time}'**
  String guardHandoverAcceptedAtSuffix(Object time);

  /// No description provided for @guardAcceptHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận ca'**
  String get guardAcceptHandoverBtn;

  /// No description provided for @guardShiftPendingBadge.
  ///
  /// In vi, this message translates to:
  /// **'{shift} · Chờ nhận ca'**
  String guardShiftPendingBadge(Object shift);

  /// No description provided for @guardShiftOnDutyBadge.
  ///
  /// In vi, this message translates to:
  /// **'{shift} · Đang trực'**
  String guardShiftOnDutyBadge(Object shift);

  /// No description provided for @guardQuickSearchBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trẻ / người đón'**
  String get guardQuickSearchBtn;

  /// No description provided for @guardReportIncidentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố'**
  String get guardReportIncidentBtn;

  /// No description provided for @guardHeroHeadlineVisitors.
  ///
  /// In vi, this message translates to:
  /// **'{count} khách đang trong trường'**
  String guardHeroHeadlineVisitors(Object count);

  /// No description provided for @guardHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'TRẠNG THÁI AN NINH CỔNG'**
  String get guardHeroEyebrow;

  /// No description provided for @guardHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{waiting} chờ đón · {verify} cần xác minh · {incidents} sự cố mở · {handovers} bàn giao chờ nhận'**
  String guardHeroSubtitle(Object waiting, Object verify, Object incidents, Object handovers);

  /// No description provided for @guardHeroBadgeAttention.
  ///
  /// In vi, this message translates to:
  /// **'Cần chú ý'**
  String get guardHeroBadgeAttention;

  /// No description provided for @guardHeroBadgeStable.
  ///
  /// In vi, this message translates to:
  /// **'Ổn định'**
  String get guardHeroBadgeStable;

  /// No description provided for @guardKpiWaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đón hôm nay'**
  String get guardKpiWaitingPickup;

  /// No description provided for @guardKpiNeedsVerification.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác minh'**
  String get guardKpiNeedsVerification;

  /// No description provided for @guardKpiVisitorsInside.
  ///
  /// In vi, this message translates to:
  /// **'Khách trong trường'**
  String get guardKpiVisitorsInside;

  /// No description provided for @guardKpiOpenIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố mở'**
  String get guardKpiOpenIncidents;

  /// No description provided for @guardKpiDeliveries.
  ///
  /// In vi, this message translates to:
  /// **'Giao hàng'**
  String get guardKpiDeliveries;

  /// No description provided for @guardChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Checklist trực ca & kiểm tra cổng'**
  String get guardChecklistTitle;

  /// No description provided for @guardChecklistSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chạm từng mục để xác nhận kiểm tra an ninh đầu ca'**
  String get guardChecklistSubtitle;

  /// No description provided for @guardChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất kiểm tra an ninh đầu ca trực'**
  String get guardChecklistAllDone;

  /// No description provided for @guardChecklistPerimeterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra khóa cổng, rào chắn & khu vực đón trả'**
  String get guardChecklistPerimeterTitle;

  /// No description provided for @guardChecklistPerimeterSub.
  ///
  /// In vi, this message translates to:
  /// **'Đảm bảo lối ra vào thông thoáng, an toàn cho trẻ'**
  String get guardChecklistPerimeterSub;

  /// No description provided for @guardChecklistPerimeterTag.
  ///
  /// In vi, this message translates to:
  /// **'Đầu ca'**
  String get guardChecklistPerimeterTag;

  /// No description provided for @guardChecklistDeviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thiết bị quét mặt Hikvision & thẻ khách'**
  String get guardChecklistDeviceTitle;

  /// No description provided for @guardChecklistDeviceActiveSub.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận {count} lượt quét gần đây'**
  String guardChecklistDeviceActiveSub(Object count);

  /// No description provided for @guardChecklistDeviceIdleSub.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xác nhận thiết bị cổng hoạt động bình thường'**
  String get guardChecklistDeviceIdleSub;

  /// No description provided for @guardChecklistDeviceTag.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị'**
  String get guardChecklistDeviceTag;

  /// No description provided for @guardChecklistHandoverTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu sổ bàn giao ca & chìa khóa'**
  String get guardChecklistHandoverTitle;

  /// No description provided for @guardChecklistHandoverPendingSub.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} biên bản bàn giao chờ nhận'**
  String guardChecklistHandoverPendingSub(Object count);

  /// No description provided for @guardChecklistHandoverClearSub.
  ///
  /// In vi, this message translates to:
  /// **'Không còn biên bản bàn giao tồn đọng'**
  String get guardChecklistHandoverClearSub;

  /// No description provided for @guardChecklistHandoverTag.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao'**
  String get guardChecklistHandoverTag;

  /// No description provided for @guardTileGatePickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ & QR'**
  String get guardTileGatePickup;

  /// No description provided for @guardTileVisitorsDeliveries.
  ///
  /// In vi, this message translates to:
  /// **'Khách & Hàng'**
  String get guardTileVisitorsDeliveries;

  /// No description provided for @guardTileSafetyShift.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố & Ca'**
  String get guardTileSafetyShift;

  /// No description provided for @guardTileTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get guardTileTimekeeping;

  /// No description provided for @guardTileSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trực'**
  String get guardTileSchedule;

  /// No description provided for @guardBoardTasksSecuritySub.
  ///
  /// In vi, this message translates to:
  /// **'Xem công việc phân công cho tổ bảo vệ trong ngày'**
  String get guardBoardTasksSecuritySub;

  /// No description provided for @guardNoVisitorsInside.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có khách ngoài nào đang ở trong khuôn viên trường.'**
  String get guardNoVisitorsInside;

  /// No description provided for @guardVisitorDetailViewSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết khách {name}'**
  String guardVisitorDetailViewSemantic(Object name);

  /// No description provided for @guardBadgePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ: {badge}'**
  String guardBadgePrefix(Object badge);

  /// No description provided for @guardCheckoutVisitorBtn.
  ///
  /// In vi, this message translates to:
  /// **'Check-out khách rời trường'**
  String get guardCheckoutVisitorBtn;

  /// No description provided for @guardNoLiveScans.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận lượt quét khuôn mặt gần đây từ thiết bị cổng.'**
  String get guardNoLiveScans;

  /// No description provided for @guardRolePrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu'**
  String get guardRolePrincipal;

  /// No description provided for @guardRoleVicePrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Phó Hiệu trưởng'**
  String get guardRoleVicePrincipal;

  /// No description provided for @guardRoleAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị trường'**
  String get guardRoleAdmin;

  /// No description provided for @guardRoleGuard.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ'**
  String get guardRoleGuard;

  /// No description provided for @guardRoleTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get guardRoleTeacher;

  /// No description provided for @guardRoleHr.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get guardRoleHr;

  /// No description provided for @guardRoleChef.
  ///
  /// In vi, this message translates to:
  /// **'Bếp / Dinh dưỡng'**
  String get guardRoleChef;

  /// No description provided for @guardRoleAccountant.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán'**
  String get guardRoleAccountant;

  /// No description provided for @guardRoleNurse.
  ///
  /// In vi, this message translates to:
  /// **'Y tế'**
  String get guardRoleNurse;

  /// No description provided for @guardRoleSystem.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống'**
  String get guardRoleSystem;

  /// No description provided for @guardRelatedStudentChip.
  ///
  /// In vi, this message translates to:
  /// **'Liên quan: {name}'**
  String guardRelatedStudentChip(Object name);

  /// No description provided for @guardIncidentDescLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả sự việc'**
  String get guardIncidentDescLabel;

  /// No description provided for @guardIncidentActionTakenLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biện pháp xử lý ban đầu'**
  String get guardIncidentActionTakenLabel;

  /// No description provided for @guardIncidentResolutionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cập nhật'**
  String get guardIncidentResolutionLabel;

  /// No description provided for @guardIncidentTimelineSection.
  ///
  /// In vi, this message translates to:
  /// **'Dòng thời gian xử lý'**
  String get guardIncidentTimelineSection;

  /// No description provided for @guardIncidentTimelineReported.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố'**
  String get guardIncidentTimelineReported;

  /// No description provided for @guardSecurityTeamFallback.
  ///
  /// In vi, this message translates to:
  /// **'Tổ bảo vệ'**
  String get guardSecurityTeamFallback;

  /// No description provided for @guardIncidentTimelineAck.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu tiếp nhận'**
  String get guardIncidentTimelineAck;

  /// No description provided for @guardSchoolMgmtFallback.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý trường'**
  String get guardSchoolMgmtFallback;

  /// No description provided for @guardIncidentTimelineDirective.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo quản lý'**
  String get guardIncidentTimelineDirective;

  /// No description provided for @guardIncidentActionHandOver.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao quản lý'**
  String get guardIncidentActionHandOver;

  /// No description provided for @guardIncidentLockedHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã bàn giao cho Ban Giám hiệu xử lý — không thể chỉnh sửa.'**
  String get guardIncidentLockedHandedOver;

  /// No description provided for @guardIncidentLockedClosed.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đã được đóng bởi Ban Giám hiệu.'**
  String get guardIncidentLockedClosed;

  /// No description provided for @guardIncidentReadOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ xem chi tiết chỉ đọc.'**
  String get guardIncidentReadOnlyHint;

  /// No description provided for @guardIncidentUpdateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật: {status}'**
  String guardIncidentUpdateTitle(Object status);

  /// No description provided for @guardIncidentResolutionNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú xử lý (tùy chọn)'**
  String get guardIncidentResolutionNoteLabel;

  /// No description provided for @guardReportIncidentSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố an ninh'**
  String get guardReportIncidentSheetTitle;

  /// No description provided for @guardOnSiteEmergencyAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý quy trình khẩn cấp tại chỗ'**
  String get guardOnSiteEmergencyAlertTitle;

  /// No description provided for @guardIncidentCategoryField.
  ///
  /// In vi, this message translates to:
  /// **'Loại sự cố *'**
  String get guardIncidentCategoryField;

  /// No description provided for @guardIncidentSeverityField.
  ///
  /// In vi, this message translates to:
  /// **'Mức độ nghiêm trọng *'**
  String get guardIncidentSeverityField;

  /// No description provided for @guardIncidentSeverityNormalOpt.
  ///
  /// In vi, this message translates to:
  /// **'Thông thường'**
  String get guardIncidentSeverityNormalOpt;

  /// No description provided for @guardIncidentSeveritySeriousOpt.
  ///
  /// In vi, this message translates to:
  /// **'Nghiêm trọng (cảnh báo BGH)'**
  String get guardIncidentSeveritySeriousOpt;

  /// No description provided for @guardIncidentSeverityEmergencyOpt.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp (cảnh báo ưu tiên)'**
  String get guardIncidentSeverityEmergencyOpt;

  /// No description provided for @guardIncidentLocationField.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí xảy ra *'**
  String get guardIncidentLocationField;

  /// No description provided for @guardIncidentDescField.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả sự việc *'**
  String get guardIncidentDescField;

  /// No description provided for @guardIncidentSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo sự cố'**
  String get guardIncidentSubmitBtn;

  /// No description provided for @guardIncidentStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng sự cố'**
  String get guardIncidentStatTotal;

  /// No description provided for @guardIncidentCreateNewBtn.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sự cố mới'**
  String get guardIncidentCreateNewBtn;

  /// No description provided for @guardIncidentEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận sự cố an ninh nào.'**
  String get guardIncidentEmpty;

  /// No description provided for @guardIncidentFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có sự cố phù hợp bộ lọc'**
  String get guardIncidentFilterEmptyTitle;

  /// No description provided for @guardIncidentFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự cố nào thuộc mức độ hoặc trạng thái đang chọn.'**
  String get guardIncidentFilterEmptyMsg;

  /// No description provided for @guardIncidentDetailSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết sự cố {category} tại {location}'**
  String guardIncidentDetailSemantic(Object category, Object location);

  /// No description provided for @guardIncidentActionTakenPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý ban đầu: {action}'**
  String guardIncidentActionTakenPrefix(Object action);

  /// No description provided for @guardResolutionNotePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cập nhật: {note}'**
  String guardResolutionNotePrefix(Object note);

  /// No description provided for @guardBoardDirectivesHeading.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo từ Ban Giám hiệu:'**
  String get guardBoardDirectivesHeading;

  /// No description provided for @guardOtpStep1Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1: Gửi mã OTP tới phụ huynh'**
  String get guardOtpStep1Title;

  /// No description provided for @guardOtpNoStudentsHint.
  ///
  /// In vi, this message translates to:
  /// **'Hãy tìm học sinh ở mục \"Đến cổng\" trước khi gửi OTP.'**
  String get guardOtpNoStudentsHint;

  /// No description provided for @guardSelectStudentField.
  ///
  /// In vi, this message translates to:
  /// **'Chọn học sinh *'**
  String get guardSelectStudentField;

  /// No description provided for @guardOtpProxyNameField.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón hộ *'**
  String get guardOtpProxyNameField;

  /// No description provided for @guardOtpProxyPhoneField.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người đón *'**
  String get guardOtpProxyPhoneField;

  /// No description provided for @guardOtpIdLast4Field.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD (tùy chọn)'**
  String get guardOtpIdLast4Field;

  /// No description provided for @guardOtpPlateField.
  ///
  /// In vi, this message translates to:
  /// **'Biển số xe (tùy chọn)'**
  String get guardOtpPlateField;

  /// No description provided for @guardOtpSendBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi OTP tới phụ huynh'**
  String get guardOtpSendBtn;

  /// No description provided for @guardOtpStep2Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2: Nhập mã OTP từ phụ huynh'**
  String get guardOtpStep2Title;

  /// No description provided for @guardOtpWaitingChip.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ OTP'**
  String get guardOtpWaitingChip;

  /// No description provided for @guardOtpPickerPhoneLine.
  ///
  /// In vi, this message translates to:
  /// **'SĐT người đón: ***{last4}'**
  String guardOtpPickerPhoneLine(Object last4);

  /// No description provided for @guardOtpExpiresAtSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Hết hạn lúc {time}'**
  String guardOtpExpiresAtSuffix(Object time);

  /// No description provided for @guardOtpSixDigitsField.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP 6 chữ số *'**
  String get guardOtpSixDigitsField;

  /// No description provided for @guardOtpVerifyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực OTP'**
  String get guardOtpVerifyBtn;

  /// No description provided for @guardOtpNewRequestBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu OTP mới'**
  String get guardOtpNewRequestBtn;

  /// No description provided for @guardOtpValidCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'OTP hợp lệ · Bé {studentName}'**
  String guardOtpValidCardTitle(Object studentName);

  /// No description provided for @guardOtpProxyPickerLine.
  ///
  /// In vi, this message translates to:
  /// **'Người đón hộ: {name}'**
  String guardOtpProxyPickerLine(Object name);

  /// No description provided for @guardOtpVerifiedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác thực OTP'**
  String get guardOtpVerifiedChip;

  /// No description provided for @guardOtpConfirmNowBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu & xác nhận giao trẻ ngay'**
  String get guardOtpConfirmNowBtn;

  /// No description provided for @guardOtpResetBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất / Tạo phiên OTP khác'**
  String get guardOtpResetBtn;

  /// No description provided for @guardPickerPhotoDefaultLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chân dung người đón đã đăng ký'**
  String get guardPickerPhotoDefaultLabel;

  /// No description provided for @guardPickerPhotoNamedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chân dung người đón · {name}'**
  String guardPickerPhotoNamedLabel(Object name);

  /// No description provided for @guardPickerPhotoErrorMsg.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh hồ sơ người đón — vui lòng kiểm tra trực tiếp giấy tờ tùy thân trước khi xác nhận.'**
  String get guardPickerPhotoErrorMsg;

  /// No description provided for @guardPickupSafetyAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý an toàn bàn giao trẻ'**
  String get guardPickupSafetyAlertTitle;

  /// No description provided for @guardPickupSafetyAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký người đón chưa phải xác minh — vui lòng đối chiếu giấy tờ, ảnh và biển số tại cổng trước khi bàn giao.'**
  String get guardPickupSafetyAlertMsg;

  /// No description provided for @guardScheduledPickupSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lịch đón đã đăng ký'**
  String get guardScheduledPickupSection;

  /// No description provided for @guardRegisteredPickersSection.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách người đón đã đăng ký ({count})'**
  String guardRegisteredPickersSection(Object count);

  /// No description provided for @guardNoRegisteredPickersMsg.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh chưa có người đón đăng ký sẵn — cần OTP từ phụ huynh hoặc xác minh Ban Giám hiệu.'**
  String get guardNoRegisteredPickersMsg;

  /// No description provided for @guardHandedOverToLine.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao cho {picker}{timeSuffix}{confirmedSuffix}'**
  String guardHandedOverToLine(Object picker, Object timeSuffix, Object confirmedSuffix);

  /// No description provided for @guardConfirmedBySuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Xác nhận: {name}'**
  String guardConfirmedBySuffix(Object name);

  /// No description provided for @guardProceedVerifyHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tiến hành đối chiếu & bàn giao'**
  String get guardProceedVerifyHandoverBtn;

  /// No description provided for @guardDirectHandoverOtherPickerBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trực tiếp (người đón khác)'**
  String get guardDirectHandoverOtherPickerBtn;

  /// No description provided for @guardProceedDirectHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tiến hành đối chiếu & bàn giao trực tiếp'**
  String get guardProceedDirectHandoverBtn;

  /// No description provided for @guardAuthorizedRegisteredChip.
  ///
  /// In vi, this message translates to:
  /// **'Ủy quyền đăng ký'**
  String get guardAuthorizedRegisteredChip;

  /// No description provided for @guardExpectedPickupTimeLine.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đón dự kiến: {time}'**
  String guardExpectedPickupTimeLine(Object time);

  /// No description provided for @guardParentNotePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú phụ huynh: {note}'**
  String guardParentNotePrefix(Object note);

  /// No description provided for @guardScheduledPickupSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết lịch đón bé {studentName}'**
  String guardScheduledPickupSemantic(Object studentName);

  /// No description provided for @guardAwaitingHandoverChip.
  ///
  /// In vi, this message translates to:
  /// **'Chờ giao'**
  String get guardAwaitingHandoverChip;

  /// No description provided for @guardViewDetailVerifyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết & đối chiếu'**
  String get guardViewDetailVerifyBtn;

  /// No description provided for @guardRosterStudentSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đón trẻ bé {studentName}'**
  String guardRosterStudentSemantic(Object studentName);

  /// No description provided for @guardDepartedShortLine.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao cho {picker}{timeSuffix}'**
  String guardDepartedShortLine(Object picker, Object timeSuffix);

  /// No description provided for @guardUndoHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác bàn giao'**
  String get guardUndoHandoverBtn;

  /// No description provided for @guardUndoHandoverDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác bàn giao trẻ'**
  String get guardUndoHandoverDialogTitle;

  /// No description provided for @guardUndoHandoverReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn tác *'**
  String get guardUndoHandoverReasonLabel;

  /// No description provided for @guardUndoHandoverDialogMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống sẽ gửi thông báo đính chính tới phụ huynh của bé {studentName}.'**
  String guardUndoHandoverDialogMsg(Object studentName);

  /// No description provided for @guardViewDetailConfirmBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết & xác nhận giao trẻ'**
  String get guardViewDetailConfirmBtn;

  /// No description provided for @guardViewDetailHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết & bàn giao'**
  String get guardViewDetailHandoverBtn;

  /// No description provided for @guardNoActiveClassrooms.
  ///
  /// In vi, this message translates to:
  /// **'Hiện chưa có lớp học hoạt động nào để theo dõi đón trả.'**
  String get guardNoActiveClassrooms;

  /// No description provided for @guardRosterSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên bé, mã học sinh hoặc người đón...'**
  String get guardRosterSearchHint;

  /// No description provided for @guardScheduledPickupsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón đăng ký trước'**
  String get guardScheduledPickupsHeader;

  /// No description provided for @guardStudentListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách học sinh ({count})'**
  String guardStudentListHeader(Object count);

  /// No description provided for @guardClassroomNoStudents.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có học sinh đang theo học.'**
  String get guardClassroomNoStudents;

  /// No description provided for @guardRosterFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ danh sách lớp.'**
  String get guardRosterFilterEmptyMsg;

  /// No description provided for @guardSelectClassroomPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một lớp để xem danh sách trả trẻ hôm nay.'**
  String get guardSelectClassroomPrompt;

  /// No description provided for @guardQrCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra mã QR tại cổng'**
  String get guardQrCardTitle;

  /// No description provided for @guardQrCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập hoặc dán mã QR lịch đón (PICKUP:...) hoặc mã thẻ học sinh (STUDENT:...).'**
  String get guardQrCardSubtitle;

  /// No description provided for @guardQrInputLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã QR / Mã thẻ'**
  String get guardQrInputLabel;

  /// No description provided for @guardQrInputHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: PICKUP:A1B2C3D4 hoặc HS001'**
  String get guardQrInputHint;

  /// No description provided for @guardQrCheckBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra mã QR'**
  String get guardQrCheckBtn;

  /// No description provided for @guardOtpSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'OTP đón hộ cho người chưa ủy quyền'**
  String get guardOtpSectionTitle;

  /// No description provided for @guardQrPickupResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón: {studentName}'**
  String guardQrPickupResultTitle(Object studentName);

  /// No description provided for @guardQrValidChip.
  ///
  /// In vi, this message translates to:
  /// **'Hợp lệ'**
  String get guardQrValidChip;

  /// No description provided for @guardVerifyConfirmHandoverBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu & xác nhận giao trẻ'**
  String get guardVerifyConfirmHandoverBtn;

  /// No description provided for @guardGateStatusArrived.
  ///
  /// In vi, this message translates to:
  /// **'Đã vào trường'**
  String get guardGateStatusArrived;

  /// No description provided for @guardGateStatusNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa qua cổng'**
  String get guardGateStatusNotRecorded;

  /// No description provided for @guardQuickSearchTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu nhanh học sinh & người đón'**
  String get guardQuickSearchTitle;

  /// No description provided for @guardQuickSearchSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tìm xuyên tất cả lớp học — chỉ hiển thị 4 số cuối SĐT/CCCD để bảo vệ thông tin trẻ.'**
  String get guardQuickSearchSubtitle;

  /// No description provided for @guardQuickSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên bé, mã học sinh hoặc mã thẻ...'**
  String get guardQuickSearchHint;

  /// No description provided for @guardQuickSearchFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại tên bé, mã học sinh hoặc xóa bộ lọc.'**
  String get guardQuickSearchFilterEmptyMsg;

  /// No description provided for @guardQuickSearchEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách học sinh'**
  String get guardQuickSearchEmptyTitle;

  /// No description provided for @guardQuickSearchEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên hoặc mã học sinh để tra cứu nhanh.'**
  String get guardQuickSearchEmptyMsg;

  /// No description provided for @guardRecordArrivalShortBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận đến cổng'**
  String get guardRecordArrivalShortBtn;

  /// No description provided for @guardOpenGatePickupBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở cổng đón trẻ'**
  String get guardOpenGatePickupBtn;

  /// No description provided for @guardSecurityOnlyBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng dành riêng cho bảo vệ trực cổng'**
  String get guardSecurityOnlyBannerTitle;

  /// No description provided for @guardSecurityOnlyBannerMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản nhân viên hỗ trợ không sử dụng mục {feature}. Vui lòng quay lại không gian làm việc của bạn để chấm công, xem lịch và thông báo.'**
  String guardSecurityOnlyBannerMsg(Object feature);

  /// No description provided for @guardBackToSupportWorkspaceBtn.
  ///
  /// In vi, this message translates to:
  /// **'Về không gian nhân viên hỗ trợ'**
  String get guardBackToSupportWorkspaceBtn;

  /// No description provided for @guardSupportEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'NHÂN VIÊN HỖ TRỢ'**
  String get guardSupportEyebrow;

  /// No description provided for @guardSupportHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian nhân viên hỗ trợ'**
  String get guardSupportHomeTitle;

  /// No description provided for @guardSupportHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'HỒ SƠ CÔNG TÁC'**
  String get guardSupportHeroEyebrow;

  /// No description provided for @guardSupportHelloHeadline.
  ///
  /// In vi, this message translates to:
  /// **'{name}'**
  String guardSupportHelloHeadline(Object name);

  /// No description provided for @guardSupportCodePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Mã: {code}'**
  String guardSupportCodePrefix(Object code);

  /// No description provided for @guardSupportDailyToolsSection.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích công việc hằng ngày'**
  String get guardSupportDailyToolsSection;

  /// No description provided for @guardSupportDailyChecklistSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc trong ngày'**
  String get guardSupportDailyChecklistSection;

  /// No description provided for @guardSupportChecklistSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chạm từng mục để đánh dấu công việc đã kiểm tra hôm nay'**
  String get guardSupportChecklistSubtitle;

  /// No description provided for @guardSupportChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất mọi đầu việc nhắc nhở hôm nay'**
  String get guardSupportChecklistAllDone;

  /// No description provided for @guardVerifyReasonOtp.
  ///
  /// In vi, this message translates to:
  /// **'Đón hộ qua mã OTP'**
  String get guardVerifyReasonOtp;

  /// No description provided for @guardVerifyReasonPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Cần đối chiếu ảnh chân dung'**
  String get guardVerifyReasonPhoto;

  /// No description provided for @guardVerifyReasonVehicle.
  ///
  /// In vi, this message translates to:
  /// **'Cần đối chiếu biển số {plate}'**
  String guardVerifyReasonVehicle(Object plate);

  /// No description provided for @guardVerifyReasonAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Bé đang điểm danh vắng mặt'**
  String get guardVerifyReasonAbsent;

  /// No description provided for @guardVerificationQueueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trường hợp cần xác minh'**
  String get guardVerificationQueueTitle;

  /// No description provided for @guardVerificationQueueCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} trường hợp'**
  String guardVerificationQueueCountChip(Object count);

  /// No description provided for @guardVerificationNoBypassTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không bỏ qua quy trình xác minh'**
  String get guardVerificationNoBypassTitle;

  /// No description provided for @guardVerificationNoBypassMsg.
  ///
  /// In vi, this message translates to:
  /// **'Mọi trường hợp dưới đây cần đối chiếu kỹ tại Cổng đón trẻ hoặc liên hệ trực tiếp Ban Giám hiệu khi có sai khác.'**
  String get guardVerificationNoBypassMsg;

  /// No description provided for @guardVerificationEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có trường hợp cần xác minh đặc biệt'**
  String get guardVerificationEmptyTitle;

  /// No description provided for @guardVerificationEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các lượt đón và an ninh cổng hiện đang ổn định.'**
  String get guardVerificationEmptyMsg;

  /// No description provided for @guardVerificationIncidentsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo an ninh cổng ({count})'**
  String guardVerificationIncidentsHeader(Object count);

  /// No description provided for @guardVerificationPickupsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón cần đối chiếu kỹ ({count})'**
  String guardVerificationPickupsHeader(Object count);

  /// No description provided for @guardOtpChip.
  ///
  /// In vi, this message translates to:
  /// **'OTP'**
  String get guardOtpChip;

  /// No description provided for @guardVerifyChip.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu'**
  String get guardVerifyChip;

  /// No description provided for @guardOpenGateToVerifyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở cổng đón trẻ để xác minh'**
  String get guardOpenGateToVerifyBtn;

  /// No description provided for @guardAlertChip.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get guardAlertChip;

  /// No description provided for @guardHoldChildSafeWarning.
  ///
  /// In vi, this message translates to:
  /// **'Giữ trẻ an toàn tại khu vực cổng và liên hệ ngay Ban Giám hiệu để xác minh.'**
  String get guardHoldChildSafeWarning;

  /// No description provided for @guardViewIncidentDetailBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết sự cố'**
  String get guardViewIncidentDetailBtn;

  /// No description provided for @guardVisitorDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khách ra vào · {date}'**
  String guardVisitorDetailSubtitle(Object date);

  /// No description provided for @guardVisitorStatusInside.
  ///
  /// In vi, this message translates to:
  /// **'Đang trong trường'**
  String get guardVisitorStatusInside;

  /// No description provided for @guardVisitorStatusCheckedOut.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời trường'**
  String get guardVisitorStatusCheckedOut;

  /// No description provided for @guardPurposeField.
  ///
  /// In vi, this message translates to:
  /// **'Mục đích'**
  String get guardPurposeField;

  /// No description provided for @guardVisitorHostDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Người / bộ phận tiếp đón'**
  String get guardVisitorHostDetailField;

  /// No description provided for @guardVisitorAllowedAreaDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực được phép'**
  String get guardVisitorAllowedAreaDetailField;

  /// No description provided for @guardIdLast4DetailField.
  ///
  /// In vi, this message translates to:
  /// **'CCCD (4 số cuối)'**
  String get guardIdLast4DetailField;

  /// No description provided for @guardVisitorCheckInTimeField.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào cổng'**
  String get guardVisitorCheckInTimeField;

  /// No description provided for @guardVisitorCheckOutTimeField.
  ///
  /// In vi, this message translates to:
  /// **'Giờ rời cổng'**
  String get guardVisitorCheckOutTimeField;

  /// No description provided for @guardDeliveryDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao nhận hàng NCC · {date}'**
  String guardDeliveryDetailSubtitle(Object date);

  /// No description provided for @guardDeliveryPoCodeField.
  ///
  /// In vi, this message translates to:
  /// **'Mã đơn PO'**
  String get guardDeliveryPoCodeField;

  /// No description provided for @guardDeliveryDriverDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Tài xế giao hàng'**
  String get guardDeliveryDriverDetailField;

  /// No description provided for @guardDeliveryItemsDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Hàng hóa giao nhận'**
  String get guardDeliveryItemsDetailField;

  /// No description provided for @guardDeliveryRecipientDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận tại trường'**
  String get guardDeliveryRecipientDetailField;

  /// No description provided for @guardDeliveryAreaDetailField.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực giao nhận'**
  String get guardDeliveryAreaDetailField;

  /// No description provided for @guardDeliveryCheckInTimeField.
  ///
  /// In vi, this message translates to:
  /// **'Giờ xe vào cổng'**
  String get guardDeliveryCheckInTimeField;

  /// No description provided for @guardDeliveryCheckOutTimeField.
  ///
  /// In vi, this message translates to:
  /// **'Giờ xe rời cổng'**
  String get guardDeliveryCheckOutTimeField;

  /// No description provided for @guardDeliveryCheckoutConfirmBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xe giao hàng ra'**
  String get guardDeliveryCheckoutConfirmBtn;

  /// No description provided for @guardVisitorValidationRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ tên khách, mục đích và người cần gặp.'**
  String get guardVisitorValidationRequired;

  /// No description provided for @guardVisitorValidationId4.
  ///
  /// In vi, this message translates to:
  /// **'Giấy tờ tùy thân chỉ nhập đúng 4 chữ số cuối.'**
  String get guardVisitorValidationId4;

  /// No description provided for @guardCreateVisitorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận khách vào trường'**
  String get guardCreateVisitorTitle;

  /// No description provided for @guardVisitorNameField.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên khách *'**
  String get guardVisitorNameField;

  /// No description provided for @guardVisitorPurposeField.
  ///
  /// In vi, this message translates to:
  /// **'Mục đích liên hệ *'**
  String get guardVisitorPurposeField;

  /// No description provided for @guardVisitorHostField.
  ///
  /// In vi, this message translates to:
  /// **'Người / bộ phận cần gặp *'**
  String get guardVisitorHostField;

  /// No description provided for @guardIdLast4ShortField.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD'**
  String get guardIdLast4ShortField;

  /// No description provided for @guardSaveVisitorBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu khách vào trường'**
  String get guardSaveVisitorBtn;

  /// No description provided for @guardVisitorCheckoutCampusConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận khách {name} đã rời khỏi trường?'**
  String guardVisitorCheckoutCampusConfirmMsg(Object name);

  /// No description provided for @guardVisitorCheckoutBtn.
  ///
  /// In vi, this message translates to:
  /// **'Khách rời trường'**
  String get guardVisitorCheckoutBtn;

  /// No description provided for @guardVisitorStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng khách'**
  String get guardVisitorStatTotal;

  /// No description provided for @guardVisitorStatInside.
  ///
  /// In vi, this message translates to:
  /// **'Trong trường'**
  String get guardVisitorStatInside;

  /// No description provided for @guardVisitorStatOut.
  ///
  /// In vi, this message translates to:
  /// **'Đã rời'**
  String get guardVisitorStatOut;

  /// No description provided for @guardVisitorLogInBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận khách vào'**
  String get guardVisitorLogInBtn;

  /// No description provided for @guardVisitorSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên khách, đơn vị, thẻ, SĐT, người gặp, biển số...'**
  String get guardVisitorSearchHint;

  /// No description provided for @guardVisitorFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lượt khách phù hợp bộ lọc'**
  String get guardVisitorFilterEmptyTitle;

  /// No description provided for @guardVisitorFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử từ khóa khác hoặc xóa bộ lọc để xem toàn bộ sổ khách.'**
  String get guardVisitorFilterEmptyMsg;

  /// No description provided for @guardVisitorEmptyDay.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lượt khách ra vào nào trong ngày.'**
  String get guardVisitorEmptyDay;

  /// No description provided for @guardVisitorDetailSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết khách {name}'**
  String guardVisitorDetailSemantic(Object name);

  /// No description provided for @guardBadgeShortPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ {badge}'**
  String guardBadgeShortPrefix(Object badge);

  /// No description provided for @guardResolveEmergencyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc chế độ khẩn cấp'**
  String get guardResolveEmergencyBtn;

  /// No description provided for @guardResolveEmergencyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc chế độ khẩn cấp'**
  String get guardResolveEmergencyTitle;

  /// No description provided for @guardResolveEmergencyNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biên bản xử lý & xác nhận an toàn *'**
  String get guardResolveEmergencyNoteLabel;

  /// No description provided for @guardResolveEmergencyNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập kết quả kiểm tra an toàn (tối thiểu 5 ký tự)'**
  String get guardResolveEmergencyNoteHint;

  /// No description provided for @guardResolveEmergencyNoteMinError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tối thiểu 5 ký tự biên bản kết thúc.'**
  String get guardResolveEmergencyNoteMinError;

  /// No description provided for @guardOtpFirstGuideNote.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên xác thực bằng mã OTP 6 số từ phụ huynh và đối chiếu CCCD người đón ủy quyền.'**
  String get guardOtpFirstGuideNote;

  /// No description provided for @healthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe của bé'**
  String get healthTitle;

  /// No description provided for @healthProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé'**
  String get healthProfileTitle;

  /// No description provided for @healthHeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao'**
  String get healthHeightLabel;

  /// No description provided for @healthWeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng'**
  String get healthWeightLabel;

  /// No description provided for @healthCmValue.
  ///
  /// In vi, this message translates to:
  /// **'{value} cm'**
  String healthCmValue(String value);

  /// No description provided for @healthKgValue.
  ///
  /// In vi, this message translates to:
  /// **'{value} kg'**
  String healthKgValue(String value);

  /// No description provided for @healthGrowthSection.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ tăng trưởng'**
  String get healthGrowthSection;

  /// No description provided for @healthGrowthEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số đo chiều cao, cân nặng.'**
  String get healthGrowthEmpty;

  /// No description provided for @healthGrowthSeriesHeight.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao (cm)'**
  String get healthGrowthSeriesHeight;

  /// No description provided for @healthGrowthSeriesWeight.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng (kg)'**
  String get healthGrowthSeriesWeight;

  /// No description provided for @healthGrowthChartSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ tăng trưởng {metric} với {count} lần đo. {summary}'**
  String healthGrowthChartSemantics(String metric, int count, String summary);

  /// No description provided for @healthGrowthSinglePointNote.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 2 lần đo để vẽ xu hướng.'**
  String get healthGrowthSinglePointNote;

  /// No description provided for @healthAllergiesSection.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get healthAllergiesSection;

  /// No description provided for @healthAllergiesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận dị ứng.'**
  String get healthAllergiesEmpty;

  /// No description provided for @healthConditionsSection.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền & lưu ý y tế'**
  String get healthConditionsSection;

  /// No description provided for @healthConditionsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận bệnh nền.'**
  String get healthConditionsEmpty;

  /// No description provided for @healthBloodTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get healthBloodTypeLabel;

  /// No description provided for @healthBloodTypeUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get healthBloodTypeUnknown;

  /// No description provided for @healthVaccinationsSection.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get healthVaccinationsSection;

  /// No description provided for @healthVaccinationsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận mũi tiêm nào.'**
  String get healthVaccinationsEmpty;

  /// No description provided for @healthEmergencySection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get healthEmergencySection;

  /// No description provided for @healthEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ'**
  String get healthEmergencyName;

  /// No description provided for @healthEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get healthEmergencyPhone;

  /// No description provided for @healthEmergencyEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật liên hệ khẩn cấp.'**
  String get healthEmergencyEmpty;

  /// No description provided for @healthRequestUpdateButton.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị sửa hồ sơ'**
  String get healthRequestUpdateButton;

  /// No description provided for @healthProfileRequestUpdateButton.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get healthProfileRequestUpdateButton;

  /// No description provided for @healthInfoSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cơ bản'**
  String get healthInfoSection;

  /// No description provided for @healthStudentCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã học sinh'**
  String get healthStudentCode;

  /// No description provided for @healthFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get healthFullName;

  /// No description provided for @healthBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get healthBirthDate;

  /// No description provided for @healthGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get healthGender;

  /// No description provided for @healthGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get healthGenderMale;

  /// No description provided for @healthGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get healthGenderFemale;

  /// No description provided for @healthClassName.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get healthClassName;

  /// No description provided for @healthAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get healthAddress;

  /// No description provided for @healthPickersSection.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get healthPickersSection;

  /// No description provided for @healthPickersEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách người được phép đón.'**
  String get healthPickersEmpty;

  /// No description provided for @healthNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn học sinh để xem thông tin.'**
  String get healthNoChildSelected;

  /// No description provided for @healthRecordDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu lấy nguyên trạng từ hồ sơ nhà trường, không thay thế tư vấn y tế.'**
  String get healthRecordDisclaimer;

  /// No description provided for @healthVaccinationDose.
  ///
  /// In vi, this message translates to:
  /// **'Mũi {dose}'**
  String healthVaccinationDose(int dose);

  /// No description provided for @healthGenderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get healthGenderOther;

  /// No description provided for @healthLatestMeasuredDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đo gần nhất: {date}'**
  String healthLatestMeasuredDate(String date);

  /// No description provided for @rdHealthParentContactSection.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh liên kết'**
  String get rdHealthParentContactSection;

  /// No description provided for @rdHealthEmergencyContactSection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get rdHealthEmergencyContactSection;

  /// No description provided for @rdHealthSchoolVerifiedSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin nhà trường xác nhận'**
  String get rdHealthSchoolVerifiedSection;

  /// No description provided for @rdHealthAdmissionDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nhập học'**
  String get rdHealthAdmissionDateLabel;

  /// No description provided for @rdHealthSchoolYearLabel.
  ///
  /// In vi, this message translates to:
  /// **'Năm học'**
  String get rdHealthSchoolYearLabel;

  /// No description provided for @rdHealthSummarySection.
  ///
  /// In vi, this message translates to:
  /// **'Tóm tắt sức khỏe & lưu ý'**
  String get rdHealthSummarySection;

  /// No description provided for @rdHealthOpenFullBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết sức khỏe & biểu đồ'**
  String get rdHealthOpenFullBtn;

  /// No description provided for @rdHealthViewProfileRequestsBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem các yêu cầu sửa hồ sơ đã gửi'**
  String get rdHealthViewProfileRequestsBtn;

  /// No description provided for @rdHealthTransferHistorySection.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chuyển lớp'**
  String get rdHealthTransferHistorySection;

  /// No description provided for @rdHealthTransferHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bé chưa phát sinh lịch sử chuyển lớp.'**
  String get rdHealthTransferHistoryEmpty;

  /// No description provided for @rdHealthTransferArrow.
  ///
  /// In vi, this message translates to:
  /// **'{fromClass} → {toClass}'**
  String rdHealthTransferArrow(String fromClass, String toClass);

  /// No description provided for @rdHealthVaxStatusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiêm'**
  String get rdHealthVaxStatusCompleted;

  /// No description provided for @rdHealthVaxStatusScheduled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hẹn lịch'**
  String get rdHealthVaxStatusScheduled;

  /// No description provided for @rdHealthVaxStatusMissed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tiêm / Hoãn'**
  String get rdHealthVaxStatusMissed;

  /// No description provided for @rdHealthVaxFacility.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở tiêm: {facility}'**
  String rdHealthVaxFacility(String facility);

  /// No description provided for @healthGrowthSequenceAxisNote.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu ngày đo nên biểu đồ xếp theo thứ tự lần đo.'**
  String get healthGrowthSequenceAxisNote;

  /// No description provided for @healthGrowthDataTableHeader.
  ///
  /// In vi, this message translates to:
  /// **'Các lần đo'**
  String get healthGrowthDataTableHeader;

  /// No description provided for @hrOpsPrevMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get hrOpsPrevMonth;

  /// No description provided for @hrOpsNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get hrOpsNextMonth;

  /// No description provided for @hrOpsNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get hrOpsNotifications;

  /// No description provided for @hrOpsNotificationsSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhân sự'**
  String get hrOpsNotificationsSemantic;

  /// No description provided for @hrOpsPersonalAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công cá nhân'**
  String get hrOpsPersonalAttendance;

  /// No description provided for @hrOpsBoardTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get hrOpsBoardTasks;

  /// No description provided for @hrOpsAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get hrOpsAll;

  /// No description provided for @hrOpsReasonPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lý do: {reason}'**
  String hrOpsReasonPrefix(Object reason);

  /// No description provided for @hrOpsReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get hrOpsReasonLabel;

  /// No description provided for @hrOpsNoReason.
  ///
  /// In vi, this message translates to:
  /// **'Không ghi lý do'**
  String get hrOpsNoReason;

  /// No description provided for @hrOpsNoValue.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get hrOpsNoValue;

  /// No description provided for @hrOpsPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get hrOpsPhone;

  /// No description provided for @hrOpsPhoneShort.
  ///
  /// In vi, this message translates to:
  /// **'SĐT'**
  String get hrOpsPhoneShort;

  /// No description provided for @hrOpsEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get hrOpsEmail;

  /// No description provided for @hrOpsSaveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get hrOpsSaveChanges;

  /// No description provided for @hrOpsUpdate.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get hrOpsUpdate;

  /// No description provided for @hrOpsDepartmentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổ / bộ phận'**
  String get hrOpsDepartmentLabel;

  /// No description provided for @hrOpsContractLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hợp đồng'**
  String get hrOpsContractLabel;

  /// No description provided for @hrOpsByActorAt.
  ///
  /// In vi, this message translates to:
  /// **'Bởi @{username} · {time}'**
  String hrOpsByActorAt(Object username, Object time);

  /// No description provided for @hrOpsAssignReplacement.
  ///
  /// In vi, this message translates to:
  /// **'Điều động thay thế'**
  String get hrOpsAssignReplacement;

  /// No description provided for @hrOpsUncovered.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phủ'**
  String get hrOpsUncovered;

  /// No description provided for @hrOpsOnDuty.
  ///
  /// In vi, this message translates to:
  /// **'Đang trực'**
  String get hrOpsOnDuty;

  /// No description provided for @hrOpsMissingTeachersChip.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {count} GV'**
  String hrOpsMissingTeachersChip(Object count);

  /// No description provided for @hrOpsPresentTeachersRatio.
  ///
  /// In vi, this message translates to:
  /// **'Hiện diện {present}/{required} GV'**
  String hrOpsPresentTeachersRatio(Object present, Object required);

  /// No description provided for @hrOpsTeacherShortageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu GV'**
  String get hrOpsTeacherShortageLabel;

  /// No description provided for @hrOpsUncoveredShiftsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ca trống'**
  String get hrOpsUncoveredShiftsLabel;

  /// No description provided for @hrOpsUnassigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công'**
  String get hrOpsUnassigned;

  /// No description provided for @hrOpsAbsentSuffix.
  ///
  /// In vi, this message translates to:
  /// **'{name} (vắng)'**
  String hrOpsAbsentSuffix(Object name);

  /// No description provided for @hrOpsReplacedByShort.
  ///
  /// In vi, this message translates to:
  /// **'Thay: {name}'**
  String hrOpsReplacedByShort(Object name);

  /// No description provided for @hrOpsActiveShort.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get hrOpsActiveShort;

  /// No description provided for @hrOpsOnLeave.
  ///
  /// In vi, this message translates to:
  /// **'Tạm nghỉ'**
  String get hrOpsOnLeave;

  /// No description provided for @hrOpsResignedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghỉ'**
  String get hrOpsResignedShort;

  /// No description provided for @hrOpsFullNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên *'**
  String get hrOpsFullNameRequired;

  /// No description provided for @hrOpsPositionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Chức danh *'**
  String get hrOpsPositionRequired;

  /// No description provided for @hrOpsPendingPrincipalShort.
  ///
  /// In vi, this message translates to:
  /// **'Chờ HT duyệt'**
  String get hrOpsPendingPrincipalShort;

  /// No description provided for @hrOpsPendingPrincipalFull.
  ///
  /// In vi, this message translates to:
  /// **'Chờ Hiệu trưởng duyệt'**
  String get hrOpsPendingPrincipalFull;

  /// No description provided for @hrOpsCheckInOutLine.
  ///
  /// In vi, this message translates to:
  /// **'Vào: {checkIn} · Ra: {checkOut}'**
  String hrOpsCheckInOutLine(Object checkIn, Object checkOut);

  /// No description provided for @hrOpsNoPunch.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm'**
  String get hrOpsNoPunch;

  /// No description provided for @hrOpsMissingPunch.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu lượt'**
  String get hrOpsMissingPunch;

  /// No description provided for @hrOpsLateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đi muộn'**
  String get hrOpsLateLabel;

  /// No description provided for @hrOpsEarlyLeaveLabel.
  ///
  /// In vi, this message translates to:
  /// **'Về sớm'**
  String get hrOpsEarlyLeaveLabel;

  /// No description provided for @hrOpsCompletePunch.
  ///
  /// In vi, this message translates to:
  /// **'Đủ lượt'**
  String get hrOpsCompletePunch;

  /// No description provided for @hrOpsFinalizedShort.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt'**
  String get hrOpsFinalizedShort;

  /// No description provided for @hrOpsLeaveTab.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép'**
  String get hrOpsLeaveTab;

  /// No description provided for @hrOpsAttendanceTab.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get hrOpsAttendanceTab;

  /// No description provided for @hrOpsApprovalsFilter.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt nghỉ & Công'**
  String get hrOpsApprovalsFilter;

  /// No description provided for @hrOpsDeactivate.
  ///
  /// In vi, this message translates to:
  /// **'Vô hiệu hóa'**
  String get hrOpsDeactivate;

  /// No description provided for @hrOpsCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get hrOpsCreateAccount;

  /// No description provided for @hrOpsChangeRole.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò'**
  String get hrOpsChangeRole;

  /// No description provided for @hrOpsStudentShort.
  ///
  /// In vi, this message translates to:
  /// **'HS'**
  String get hrOpsStudentShort;

  /// No description provided for @hrOpsStaffShort.
  ///
  /// In vi, this message translates to:
  /// **'NV'**
  String get hrOpsStaffShort;

  /// No description provided for @hrOpsStudentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get hrOpsStudentLabel;

  /// No description provided for @hrOpsStaffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get hrOpsStaffLabel;

  /// No description provided for @hrOpsPayrollTab.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương'**
  String get hrOpsPayrollTab;

  /// No description provided for @hrOpsNoHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử biến động'**
  String get hrOpsNoHistoryTitle;

  /// No description provided for @hrOpsMinutesValue.
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String hrOpsMinutesValue(Object minutes);

  /// No description provided for @hrOpsLunchAllowance.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa'**
  String get hrOpsLunchAllowance;

  /// No description provided for @hrOpsHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'NHÂN SỰ & LƯƠNG'**
  String get hrOpsHomeEyebrow;

  /// No description provided for @hrOpsHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị Nhân sự & Tài khoản'**
  String get hrOpsHomeTitle;

  /// No description provided for @hrOpsHomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ hợp đồng, phân bổ bộ phận, tài khoản nội bộ và lịch sử biến động.'**
  String get hrOpsHomeSubtitle;

  /// No description provided for @hrOpsSegEmployees.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ nhân sự'**
  String get hrOpsSegEmployees;

  /// No description provided for @hrOpsSegAccounts.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản nội bộ'**
  String get hrOpsSegAccounts;

  /// No description provided for @hrOpsStaffingTopTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân công & Chuyển lớp'**
  String get hrOpsStaffingTopTitle;

  /// No description provided for @hrOpsStaffingEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'NHÂN SỰ · PHÂN CÔNG'**
  String get hrOpsStaffingEyebrow;

  /// No description provided for @hrOpsStaffingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối Phân công & Lớp học'**
  String get hrOpsStaffingTitle;

  /// No description provided for @hrOpsStaffingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gán GV chủ nhiệm, chia ca trực bếp/bảo vệ, dạy thay và chuyển lớp học sinh an toàn.'**
  String get hrOpsStaffingSubtitle;

  /// No description provided for @hrOpsSegClassrooms.
  ///
  /// In vi, this message translates to:
  /// **'Lớp & GV'**
  String get hrOpsSegClassrooms;

  /// No description provided for @hrOpsSegShifts.
  ///
  /// In vi, this message translates to:
  /// **'Ca & Thay'**
  String get hrOpsSegShifts;

  /// No description provided for @hrOpsSegTransfers.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lớp'**
  String get hrOpsSegTransfers;

  /// No description provided for @hrOpsAttendanceTopTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công & Sinh trắc học'**
  String get hrOpsAttendanceTopTitle;

  /// No description provided for @hrOpsAttendanceEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'NHÂN SỰ · CHẤM CÔNG'**
  String get hrOpsAttendanceEyebrow;

  /// No description provided for @hrOpsAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công, Nghỉ phép & Sinh trắc'**
  String get hrOpsAttendanceTitle;

  /// No description provided for @hrOpsAttendanceSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi công toàn trường, cảnh báo thiếu hụt và quản trị ánh xạ thiết bị.'**
  String get hrOpsAttendanceSubtitle;

  /// No description provided for @hrOpsSegBiometrics.
  ///
  /// In vi, this message translates to:
  /// **'Sinh trắc'**
  String get hrOpsSegBiometrics;

  /// No description provided for @hrOpsPayrollTopTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lương & Nội bộ'**
  String get hrOpsPayrollTopTitle;

  /// No description provided for @hrOpsPayrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương, Nội bộ & Kiểm toán'**
  String get hrOpsPayrollTitle;

  /// No description provided for @hrOpsPayrollSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Lập bảng lương nháp, phát hành bảng công, gửi thông báo và tra cứu nhật ký HR.'**
  String get hrOpsPayrollSubtitle;

  /// No description provided for @hrOpsSegInternal.
  ///
  /// In vi, this message translates to:
  /// **'Công & TB'**
  String get hrOpsSegInternal;

  /// No description provided for @hrOpsSegAudit.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm toán'**
  String get hrOpsSegAudit;

  /// No description provided for @hrOpsHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'TỔNG QUAN NHÂN SỰ'**
  String get hrOpsHeroEyebrow;

  /// No description provided for @hrOpsHeroActiveHeadline.
  ///
  /// In vi, this message translates to:
  /// **'{active}/{total} đang làm'**
  String hrOpsHeroActiveHeadline(Object active, Object total);

  /// No description provided for @hrOpsHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{departments} tổ/bộ phận · {accounts} tài khoản nội bộ'**
  String hrOpsHeroSubtitle(Object departments, Object accounts);

  /// No description provided for @hrOpsMeterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu trạng thái nhân sự'**
  String get hrOpsMeterTitle;

  /// No description provided for @hrOpsMeterSummary.
  ///
  /// In vi, this message translates to:
  /// **'{active}/{total} hoạt động'**
  String hrOpsMeterSummary(Object active, Object total);

  /// No description provided for @hrOpsRoleChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ nhân sự theo khối'**
  String get hrOpsRoleChartTitle;

  /// No description provided for @hrOpsRoleChartTotal.
  ///
  /// In vi, this message translates to:
  /// **'{total} nhân sự'**
  String hrOpsRoleChartTotal(Object total);

  /// No description provided for @hrOpsRoleChartActive.
  ///
  /// In vi, this message translates to:
  /// **'{active} hoạt động'**
  String hrOpsRoleChartActive(Object active);

  /// No description provided for @hrOpsPrivacyGuardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ dữ liệu & phân cấp HR'**
  String get hrOpsPrivacyGuardTitle;

  /// No description provided for @hrOpsPrivacyGuardMsg.
  ///
  /// In vi, this message translates to:
  /// **'SĐT và Email mặc định được che bằng PrivacyMask; CCCD, STK và lương chỉ hiển thị trong biểu mẫu hồ sơ. Hồ sơ Hiệu trưởng và Admin được khóa chỉnh sửa theo phân quyền.'**
  String get hrOpsPrivacyGuardMsg;

  /// No description provided for @hrOpsQuickActionsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ nhân sự nhanh'**
  String get hrOpsQuickActionsHeader;

  /// No description provided for @hrOpsTileStaffing.
  ///
  /// In vi, this message translates to:
  /// **'Phân công'**
  String get hrOpsTileStaffing;

  /// No description provided for @hrOpsTileSchoolAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công trường'**
  String get hrOpsTileSchoolAttendance;

  /// No description provided for @hrOpsTilePayrollComms.
  ///
  /// In vi, this message translates to:
  /// **'Lương & Tin'**
  String get hrOpsTilePayrollComms;

  /// No description provided for @hrOpsTileMyAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công tôi'**
  String get hrOpsTileMyAttendance;

  /// No description provided for @hrOpsTileWorkSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get hrOpsTileWorkSchedule;

  /// No description provided for @hrOpsShortcutsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt nhanh'**
  String get hrOpsShortcutsHeader;

  /// No description provided for @hrOpsBoardTasksSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi và cập nhật tiến độ đầu việc được giao cho phòng Nhân sự'**
  String get hrOpsBoardTasksSubtitle;

  /// No description provided for @hrOpsSystemNotifsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhân sự & hệ thống'**
  String get hrOpsSystemNotifsTitle;

  /// No description provided for @hrOpsSystemNotifsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem thông báo chấm công, hồ sơ và nhắc việc nội bộ'**
  String get hrOpsSystemNotifsSubtitle;

  /// No description provided for @hrOpsBarTeachersShort.
  ///
  /// In vi, this message translates to:
  /// **'GV'**
  String get hrOpsBarTeachersShort;

  /// No description provided for @hrOpsBarTeachersFull.
  ///
  /// In vi, this message translates to:
  /// **'Khối Giáo viên'**
  String get hrOpsBarTeachersFull;

  /// No description provided for @hrOpsBarKitchenShort.
  ///
  /// In vi, this message translates to:
  /// **'Bếp'**
  String get hrOpsBarKitchenShort;

  /// No description provided for @hrOpsBarKitchenFull.
  ///
  /// In vi, this message translates to:
  /// **'Khối Bếp & Dinh dưỡng'**
  String get hrOpsBarKitchenFull;

  /// No description provided for @hrOpsBarSupportShort.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get hrOpsBarSupportShort;

  /// No description provided for @hrOpsBarSupportFull.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ & Hỗ trợ'**
  String get hrOpsBarSupportFull;

  /// No description provided for @hrOpsBarOfficeShort.
  ///
  /// In vi, this message translates to:
  /// **'VP/BGH'**
  String get hrOpsBarOfficeShort;

  /// No description provided for @hrOpsBarOfficeFull.
  ///
  /// In vi, this message translates to:
  /// **'Văn phòng & Quản lý'**
  String get hrOpsBarOfficeFull;

  /// No description provided for @hrOpsPeopleCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String hrOpsPeopleCount(Object count);

  /// No description provided for @hrOpsTriageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần xử lý hôm nay'**
  String get hrOpsTriageTitle;

  /// No description provided for @hrOpsTriagePartialTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu hôm nay chưa tải được'**
  String get hrOpsTriagePartialTitle;

  /// No description provided for @hrOpsTriagePartialMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải: {labels}. Nhân sự chưa có bản ghi chấm công không được tính là vắng mặt.'**
  String hrOpsTriagePartialMsg(Object labels);

  /// No description provided for @hrOpsTriageClassStaffing.
  ///
  /// In vi, this message translates to:
  /// **'Phân công lớp'**
  String get hrOpsTriageClassStaffing;

  /// No description provided for @hrOpsTriageShortageChip.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {count}'**
  String hrOpsTriageShortageChip(Object count);

  /// No description provided for @hrOpsTriageSufficientChip.
  ///
  /// In vi, this message translates to:
  /// **'Đủ người'**
  String get hrOpsTriageSufficientChip;

  /// No description provided for @hrOpsTriageAttendanceLeave.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công & đơn nghỉ'**
  String get hrOpsTriageAttendanceLeave;

  /// No description provided for @hrOpsTriagePendingPrincipalCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} chờ HT'**
  String hrOpsTriagePendingPrincipalCount(Object count);

  /// No description provided for @hrOpsTriagePayrollExceptionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ bảng lương {month}'**
  String hrOpsTriagePayrollExceptionsTitle(Object month);

  /// No description provided for @hrOpsTriageExceptionCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngoại lệ'**
  String hrOpsTriageExceptionCount(Object count);

  /// No description provided for @hrOpsTriageStable.
  ///
  /// In vi, this message translates to:
  /// **'Ổn định'**
  String get hrOpsTriageStable;

  /// No description provided for @hrOpsTriageSchedule7Days.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc 7 ngày'**
  String get hrOpsTriageSchedule7Days;

  /// No description provided for @hrOpsTriageHeaderShortages.
  ///
  /// In vi, this message translates to:
  /// **'{count} thiếu nhân sự'**
  String hrOpsTriageHeaderShortages(Object count);

  /// No description provided for @hrOpsTriageHeaderOnLeave.
  ///
  /// In vi, this message translates to:
  /// **'{count} tạm nghỉ'**
  String hrOpsTriageHeaderOnLeave(Object count);

  /// No description provided for @hrOpsTriageHeaderQuick.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ nhanh'**
  String get hrOpsTriageHeaderQuick;

  /// No description provided for @hrOpsTriageShortageSubDefault.
  ///
  /// In vi, this message translates to:
  /// **'Rà soát thiếu giáo viên đứng lớp và điều phối lịch trực tuần'**
  String get hrOpsTriageShortageSubDefault;

  /// No description provided for @hrOpsTriageShortageSubAlert.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {teachers} GV đứng lớp · {shifts} ca trống · Bấm điều động thay thế'**
  String hrOpsTriageShortageSubAlert(Object teachers, Object shifts);

  /// No description provided for @hrOpsTriageShortageSubOk.
  ///
  /// In vi, this message translates to:
  /// **'Đủ định biên {count} lớp và ca trực hôm nay'**
  String hrOpsTriageShortageSubOk(Object count);

  /// No description provided for @hrOpsTriagePendingSubDefault.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi chấm công ngày, đơn bù công và tổng hợp nghỉ phép'**
  String get hrOpsTriagePendingSubDefault;

  /// No description provided for @hrOpsTriagePendingSubCounts.
  ///
  /// In vi, this message translates to:
  /// **'Chờ Hiệu trưởng duyệt: {leaves} đơn nghỉ · {corrections} bù công (chỉ xem)'**
  String hrOpsTriagePendingSubCounts(Object leaves, Object corrections);

  /// No description provided for @hrOpsTriagePayrollSubNotLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu bảng lương tháng này'**
  String get hrOpsTriagePayrollSubNotLoaded;

  /// No description provided for @hrOpsTriagePayrollSubExceptions.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu cần rà soát (lương cơ bản thấp / khấu trừ / BHXH)'**
  String hrOpsTriagePayrollSubExceptions(Object count);

  /// No description provided for @hrOpsTriagePayrollSubOk.
  ///
  /// In vi, this message translates to:
  /// **'Đã tổng hợp {count} phiếu lương · Không có ngoại lệ'**
  String hrOpsTriagePayrollSubOk(Object count);

  /// No description provided for @hrOpsTriagePayrollSubEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo bảng lương nháp kỳ này'**
  String get hrOpsTriagePayrollSubEmpty;

  /// No description provided for @hrOpsTriageScheduleSubDefault.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch phân công giáo viên và ca trực 7 ngày tới'**
  String get hrOpsTriageScheduleSubDefault;

  /// No description provided for @hrOpsTriageScheduleSubLoaded.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay: {classrooms} lớp học · {duties} ca trực hỗ trợ · Bấm xem 7 ngày'**
  String hrOpsTriageScheduleSubLoaded(Object classrooms, Object duties);

  /// No description provided for @hrOpsPresenceCheckedIn.
  ///
  /// In vi, this message translates to:
  /// **'Đã chấm công'**
  String get hrOpsPresenceCheckedIn;

  /// No description provided for @hrOpsPresenceNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu công'**
  String get hrOpsPresenceNoData;

  /// No description provided for @hrOpsNotLoadedShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải'**
  String get hrOpsNotLoadedShort;

  /// No description provided for @hrOpsEmpSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên, mã NV, SĐT, bộ phận...'**
  String get hrOpsEmpSearchHint;

  /// No description provided for @hrOpsEmpAllDepts.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tổ/bộ phận'**
  String get hrOpsEmpAllDepts;

  /// No description provided for @hrOpsEmpAddBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm hồ sơ nhân sự'**
  String get hrOpsEmpAddBtn;

  /// No description provided for @hrOpsEmpFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy hồ sơ nhân sự phù hợp'**
  String get hrOpsEmpFilterEmptyTitle;

  /// No description provided for @hrOpsEmpFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử điều chỉnh từ khóa, trạng thái hoặc bộ phận đang lọc.'**
  String get hrOpsEmpFilterEmptyMsg;

  /// No description provided for @hrOpsEmpEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ nhân sự'**
  String get hrOpsEmpEmptyTitle;

  /// No description provided for @hrOpsEmpEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Thêm hồ sơ nhân sự để tạo hồ sơ đầu tiên.'**
  String get hrOpsEmpEmptyMsg;

  /// No description provided for @hrOpsEmpResignTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận cho nghỉ việc'**
  String get hrOpsEmpResignTitle;

  /// No description provided for @hrOpsEmpResignMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển hồ sơ \"{fullName}\" ({employeeCode}) sang trạng thái Đã nghỉ việc? Tài khoản liên kết sẽ tự động vô hiệu hóa.'**
  String hrOpsEmpResignMsg(Object fullName, Object employeeCode);

  /// No description provided for @hrOpsEmpResignBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cho nghỉ việc'**
  String get hrOpsEmpResignBtn;

  /// No description provided for @hrOpsEmpRestrictedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ nằm ngoài phạm vi sửa đổi theo phân cấp quản trị HR.'**
  String get hrOpsEmpRestrictedMsg;

  /// No description provided for @hrOpsEmpEditBtn.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hồ sơ'**
  String get hrOpsEmpEditBtn;

  /// No description provided for @hrOpsEmpHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get hrOpsEmpHistoryBtn;

  /// No description provided for @hrOpsEmpFormNameError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ và tên nhân sự.'**
  String get hrOpsEmpFormNameError;

  /// No description provided for @hrOpsEmpFormEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ & hợp đồng'**
  String get hrOpsEmpFormEditTitle;

  /// No description provided for @hrOpsEmpFormAddTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm hồ sơ nhân sự mới'**
  String get hrOpsEmpFormAddTitle;

  /// No description provided for @hrOpsEmpFormCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhân viên (để trống để tự sinh)'**
  String get hrOpsEmpFormCodeLabel;

  /// No description provided for @hrOpsEmpFormPositionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chức danh công tác *'**
  String get hrOpsEmpFormPositionLabel;

  /// No description provided for @hrOpsEmpFormAutoDept.
  ///
  /// In vi, this message translates to:
  /// **'Tự động theo chức danh'**
  String get hrOpsEmpFormAutoDept;

  /// No description provided for @hrOpsEmpFormContractTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại hợp đồng'**
  String get hrOpsEmpFormContractTypeLabel;

  /// No description provided for @hrOpsEmpFormNotUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get hrOpsEmpFormNotUpdated;

  /// No description provided for @hrOpsEmpFormWorkStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái làm việc'**
  String get hrOpsEmpFormWorkStatusLabel;

  /// No description provided for @hrOpsEmpStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm việc'**
  String get hrOpsEmpStatusActive;

  /// No description provided for @hrOpsEmpStatusResigned.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghỉ việc'**
  String get hrOpsEmpStatusResigned;

  /// No description provided for @hrOpsEmpFormIdCardLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số CCCD / CMND'**
  String get hrOpsEmpFormIdCardLabel;

  /// No description provided for @hrOpsEmpFormBaseSalaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản tháng (VNĐ)'**
  String get hrOpsEmpFormBaseSalaryLabel;

  /// No description provided for @hrOpsEmpFormPosAllowLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp chức vụ'**
  String get hrOpsEmpFormPosAllowLabel;

  /// No description provided for @hrOpsEmpFormBankLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng nhận lương'**
  String get hrOpsEmpFormBankLabel;

  /// No description provided for @hrOpsEmpFormBankAccLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản ngân hàng'**
  String get hrOpsEmpFormBankAccLabel;

  /// No description provided for @hrOpsEmpFormCreateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ'**
  String get hrOpsEmpFormCreateBtn;

  /// No description provided for @hrOpsProfileWorkInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin công tác'**
  String get hrOpsProfileWorkInfo;

  /// No description provided for @hrOpsProfileRoleGroup.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò khối'**
  String get hrOpsProfileRoleGroup;

  /// No description provided for @hrOpsProfileNoDept.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gán bộ phận'**
  String get hrOpsProfileNoDept;

  /// No description provided for @hrOpsProfileCampus.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở'**
  String get hrOpsProfileCampus;

  /// No description provided for @hrOpsProfileWorkPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT công việc'**
  String get hrOpsProfileWorkPhone;

  /// No description provided for @hrOpsProfileWorkEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email công việc'**
  String get hrOpsProfileWorkEmail;

  /// No description provided for @hrOpsProfileClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp phụ trách'**
  String get hrOpsProfileClasses;

  /// No description provided for @hrOpsProfileShifts.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực'**
  String get hrOpsProfileShifts;

  /// No description provided for @hrOpsProfilePrivacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ bảo vệ quyền riêng tư'**
  String get hrOpsProfilePrivacyTitle;

  /// No description provided for @hrOpsProfilePrivacyMsg.
  ///
  /// In vi, this message translates to:
  /// **'CCCD, tài khoản ngân hàng và mức lương được ẩn trên hồ sơ điều hành này.'**
  String get hrOpsProfilePrivacyMsg;

  /// No description provided for @hrOpsProfileViewHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch sử biến động hồ sơ'**
  String get hrOpsProfileViewHistoryBtn;

  /// No description provided for @hrOpsHistorySheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử biến động — {name}'**
  String hrOpsHistorySheetTitle(Object name);

  /// No description provided for @hrOpsHistoryEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi hợp đồng, chức danh và lương sẽ được ghi nhận tại đây.'**
  String get hrOpsHistoryEmptyMsg;

  /// No description provided for @hrOpsHistoryChangedFields.
  ///
  /// In vi, this message translates to:
  /// **'Trường thay đổi: {fields}'**
  String hrOpsHistoryChangedFields(Object fields);

  /// No description provided for @hrOpsAccLimitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giới hạn phân quyền Nhân sự (HR)'**
  String get hrOpsAccLimitTitle;

  /// No description provided for @hrOpsAccLimitMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR được quản lý tài khoản Giáo viên, Bếp, Kế toán, HR, Bảo vệ và Phó Hiệu trưởng. Không thể tạo/sửa tài khoản Admin, Hiệu trưởng hoặc chính mình.'**
  String get hrOpsAccLimitMsg;

  /// No description provided for @hrOpsAccSyncBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ TK ↔ HS'**
  String get hrOpsAccSyncBtn;

  /// No description provided for @hrOpsAccSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tài khoản theo tên, username, mã NV...'**
  String get hrOpsAccSearchHint;

  /// No description provided for @hrOpsAccEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản nội bộ phù hợp'**
  String get hrOpsAccEmptyTitle;

  /// No description provided for @hrOpsAccEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Tạo tài khoản hoặc Đồng bộ TK ↔ HS để liên kết hồ sơ.'**
  String get hrOpsAccEmptyMsg;

  /// No description provided for @hrOpsAccDeactivateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vô hiệu hóa tài khoản'**
  String get hrOpsAccDeactivateTitle;

  /// No description provided for @hrOpsAccDeactivateMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi quyền truy cập của \"@{username}\" ({fullName})? Phiên đăng nhập hiện tại sẽ bị khóa.'**
  String hrOpsAccDeactivateMsg(Object username, Object fullName);

  /// No description provided for @hrOpsAccContactLine.
  ///
  /// In vi, this message translates to:
  /// **'SĐT: {phone} · Email: {email}'**
  String hrOpsAccContactLine(Object phone, Object email);

  /// No description provided for @hrOpsAccFormValidation.
  ///
  /// In vi, this message translates to:
  /// **'Username ≥ 3 ký tự, mật khẩu ≥ 8 ký tự và họ tên bắt buộc.'**
  String get hrOpsAccFormValidation;

  /// No description provided for @hrOpsAccFormCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản nội bộ'**
  String get hrOpsAccFormCreateTitle;

  /// No description provided for @hrOpsAccFormUsername.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập *'**
  String get hrOpsAccFormUsername;

  /// No description provided for @hrOpsAccFormPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu (tối thiểu 8 ký tự) *'**
  String get hrOpsAccFormPassword;

  /// No description provided for @hrOpsAccFormRoleGroup.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm vai trò *'**
  String get hrOpsAccFormRoleGroup;

  /// No description provided for @hrOpsAccFormEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật @{username}'**
  String hrOpsAccFormEditTitle(Object username);

  /// No description provided for @hrOpsAccFormStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái tài khoản'**
  String get hrOpsAccFormStatusLabel;

  /// No description provided for @hrOpsAccStatusActive.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get hrOpsAccStatusActive;

  /// No description provided for @hrOpsAccStatusSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ngưng'**
  String get hrOpsAccStatusSuspended;

  /// No description provided for @hrOpsAccFormResetPass.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu mới (tùy chọn, ≥ 8 ký tự)'**
  String get hrOpsAccFormResetPass;

  /// No description provided for @hrOpsAccFormChangeRoleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi vai trò — @{username}'**
  String hrOpsAccFormChangeRoleTitle(Object username);

  /// No description provided for @hrOpsAccFormNewRole.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò mới *'**
  String get hrOpsAccFormNewRole;

  /// No description provided for @hrOpsAccFormReleaseClasses.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ phân công lớp đang đứng nếu có'**
  String get hrOpsAccFormReleaseClasses;

  /// No description provided for @hrOpsAccFormConfirmRole.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đổi vai trò'**
  String get hrOpsAccFormConfirmRole;

  /// No description provided for @hrOpsStaffingTotalClasses.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số lớp'**
  String get hrOpsStaffingTotalClasses;

  /// No description provided for @hrOpsStaffingShortageBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nhân sự'**
  String get hrOpsStaffingShortageBtn;

  /// No description provided for @hrOpsStaffingSchedule7dBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch 7 ngày'**
  String get hrOpsStaffingSchedule7dBtn;

  /// No description provided for @hrOpsStaffingSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm lớp học, giáo viên hoặc ca trực hỗ trợ...'**
  String get hrOpsStaffingSearchHint;

  /// No description provided for @hrOpsStaffingFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy lớp học hoặc nhân sự phù hợp'**
  String get hrOpsStaffingFilterEmptyTitle;

  /// No description provided for @hrOpsStaffingFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử nhập tên lớp, giáo viên khác hoặc xóa từ khóa tìm kiếm.'**
  String get hrOpsStaffingFilterEmptyMsg;

  /// No description provided for @hrOpsStaffingClassesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Phân công giáo viên theo lớp'**
  String get hrOpsStaffingClassesHeader;

  /// No description provided for @hrOpsStaffingClassesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lớp học đang hoạt động'**
  String get hrOpsStaffingClassesEmpty;

  /// No description provided for @hrOpsStaffingDutiesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực hỗ trợ hôm nay ({count})'**
  String hrOpsStaffingDutiesHeader(Object count);

  /// No description provided for @hrOpsQuotaOff.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ lớp'**
  String get hrOpsQuotaOff;

  /// No description provided for @hrOpsQuotaSurplus.
  ///
  /// In vi, this message translates to:
  /// **'Dư định biên'**
  String get hrOpsQuotaSurplus;

  /// No description provided for @hrOpsQuotaSufficient.
  ///
  /// In vi, this message translates to:
  /// **'Đủ định biên'**
  String get hrOpsQuotaSufficient;

  /// No description provided for @hrOpsAssignedTeachersLabel.
  ///
  /// In vi, this message translates to:
  /// **'GV phân công'**
  String get hrOpsAssignedTeachersLabel;

  /// No description provided for @hrOpsAssignHomeroomBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gán GV chủ nhiệm'**
  String get hrOpsAssignHomeroomBtn;

  /// No description provided for @hrOpsAssignClassStaffBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phân công GV lớp'**
  String get hrOpsAssignClassStaffBtn;

  /// No description provided for @hrOpsDutyReplacedBy.
  ///
  /// In vi, this message translates to:
  /// **' · Người thay: {name}'**
  String hrOpsDutyReplacedBy(Object name);

  /// No description provided for @hrOpsHomeroomSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'GV chủ nhiệm — {className}'**
  String hrOpsHomeroomSheetTitle(Object className);

  /// No description provided for @hrOpsHomeroomSelectLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giáo viên chủ nhiệm'**
  String get hrOpsHomeroomSelectLabel;

  /// No description provided for @hrOpsHomeroomUnassignOption.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ phân công GV chủ nhiệm'**
  String get hrOpsHomeroomUnassignOption;

  /// No description provided for @hrOpsHomeroomSaveBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu GV chủ nhiệm'**
  String get hrOpsHomeroomSaveBtn;

  /// No description provided for @hrOpsClassStaffSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân công GV lớp — {className}'**
  String hrOpsClassStaffSheetTitle(Object className);

  /// No description provided for @hrOpsHomeroomLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên chủ nhiệm'**
  String get hrOpsHomeroomLabel;

  /// No description provided for @hrOpsNotAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gán'**
  String get hrOpsNotAssigned;

  /// No description provided for @hrOpsQuotaPerClassLabel.
  ///
  /// In vi, this message translates to:
  /// **'Định biên số giáo viên / lớp'**
  String get hrOpsQuotaPerClassLabel;

  /// No description provided for @hrOpsTeachersCountOption.
  ///
  /// In vi, this message translates to:
  /// **'{count} giáo viên'**
  String hrOpsTeachersCountOption(Object count);

  /// No description provided for @hrOpsSupportTeachersLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên hỗ trợ / phụ trách cùng'**
  String get hrOpsSupportTeachersLabel;

  /// No description provided for @hrOpsSaveClassStaffBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu phân công lớp'**
  String get hrOpsSaveClassStaffBtn;

  /// No description provided for @hrOpsStatShifts.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực'**
  String get hrOpsStatShifts;

  /// No description provided for @hrOpsStatReplacements.
  ///
  /// In vi, this message translates to:
  /// **'Thay thế'**
  String get hrOpsStatReplacements;

  /// No description provided for @hrOpsCreateShiftBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ca trực'**
  String get hrOpsCreateShiftBtn;

  /// No description provided for @hrOpsAssignSubBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phân dạy thay'**
  String get hrOpsAssignSubBtn;

  /// No description provided for @hrOpsActiveShiftsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực đang hiệu lực (Bếp / Bảo vệ)'**
  String get hrOpsActiveShiftsHeader;

  /// No description provided for @hrOpsShiftsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ca trực trong ngày'**
  String get hrOpsShiftsEmptyTitle;

  /// No description provided for @hrOpsShiftsEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Tạo ca trực để phân ca cho nhân viên bếp hoặc bảo vệ.'**
  String get hrOpsShiftsEmptyMsg;

  /// No description provided for @hrOpsEffectivePeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu lực'**
  String get hrOpsEffectivePeriodLabel;

  /// No description provided for @hrOpsEndShiftBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc ca trực'**
  String get hrOpsEndShiftBtn;

  /// No description provided for @hrOpsReplacementsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Phân công dạy thay / thay ca'**
  String get hrOpsReplacementsHeader;

  /// No description provided for @hrOpsReplacementsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phân công thay thế trong ngày'**
  String get hrOpsReplacementsEmptyTitle;

  /// No description provided for @hrOpsClassTitlePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lớp {name}'**
  String hrOpsClassTitlePrefix(Object name);

  /// No description provided for @hrOpsShiftTitlePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Ca {name}'**
  String hrOpsShiftTitlePrefix(Object name);

  /// No description provided for @hrOpsSubCoversAbsent.
  ///
  /// In vi, this message translates to:
  /// **'{replacement} thay {absent}'**
  String hrOpsSubCoversAbsent(Object replacement, Object absent);

  /// No description provided for @hrOpsSubKindClassroom.
  ///
  /// In vi, this message translates to:
  /// **'Dạy thay'**
  String get hrOpsSubKindClassroom;

  /// No description provided for @hrOpsSubKindShift.
  ///
  /// In vi, this message translates to:
  /// **'Thay ca'**
  String get hrOpsSubKindShift;

  /// No description provided for @hrOpsDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get hrOpsDateLabel;

  /// No description provided for @hrOpsAbsentStaffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người vắng'**
  String get hrOpsAbsentStaffLabel;

  /// No description provided for @hrOpsReplacementStaffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người thay'**
  String get hrOpsReplacementStaffLabel;

  /// No description provided for @hrOpsCancelAssignmentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hủy phân công'**
  String get hrOpsCancelAssignmentBtn;

  /// No description provided for @hrOpsEndShiftDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc ca trực?'**
  String get hrOpsEndShiftDialogTitle;

  /// No description provided for @hrOpsEndShiftDialogMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hủy ca \"{name}\" ({start}–{end}) của {employee}?'**
  String hrOpsEndShiftDialogMsg(Object name, Object start, Object end, Object employee);

  /// No description provided for @hrOpsEndShiftConfirmBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc ca'**
  String get hrOpsEndShiftConfirmBtn;

  /// No description provided for @hrOpsCancelSubDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy phân công thay thế?'**
  String get hrOpsCancelSubDialogTitle;

  /// No description provided for @hrOpsCancelSubDialogMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hủy phân công {replacement} thay cho {absent} ngày {date}?'**
  String hrOpsCancelSubDialogMsg(Object replacement, Object absent, Object date);

  /// No description provided for @hrOpsCreateShiftTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ca trực (Bếp / Bảo vệ)'**
  String get hrOpsCreateShiftTitle;

  /// No description provided for @hrOpsShiftStaffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên bếp / bảo vệ *'**
  String get hrOpsShiftStaffLabel;

  /// No description provided for @hrOpsShiftNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên ca trực *'**
  String get hrOpsShiftNameLabel;

  /// No description provided for @hrOpsShiftStartLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào (HH:mm)'**
  String get hrOpsShiftStartLabel;

  /// No description provided for @hrOpsShiftEndLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ra (HH:mm)'**
  String get hrOpsShiftEndLabel;

  /// No description provided for @hrOpsShiftFromLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày (YYYY-MM-DD)'**
  String get hrOpsShiftFromLabel;

  /// No description provided for @hrOpsShiftUntilLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày (YYYY-MM-DD)'**
  String get hrOpsShiftUntilLabel;

  /// No description provided for @hrOpsSaveShiftBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ca trực'**
  String get hrOpsSaveShiftBtn;

  /// No description provided for @hrOpsShiftValidationErr.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn nhân viên và nhập tên ca.'**
  String get hrOpsShiftValidationErr;

  /// No description provided for @hrOpsCreateSubTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân công dạy thay / thay ca ({date})'**
  String hrOpsCreateSubTitle(Object date);

  /// No description provided for @hrOpsSubTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại thay thế'**
  String get hrOpsSubTypeLabel;

  /// No description provided for @hrOpsSubTypeClassroom.
  ///
  /// In vi, this message translates to:
  /// **'Dạy thay lớp (Giáo viên)'**
  String get hrOpsSubTypeClassroom;

  /// No description provided for @hrOpsSubTypeShift.
  ///
  /// In vi, this message translates to:
  /// **'Thay ca trực (Bếp / Bảo vệ)'**
  String get hrOpsSubTypeShift;

  /// No description provided for @hrOpsSubClassLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lớp cần dạy thay *'**
  String get hrOpsSubClassLabel;

  /// No description provided for @hrOpsSubShiftLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực cần thay *'**
  String get hrOpsSubShiftLabel;

  /// No description provided for @hrOpsSubAbsentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên vắng (đã duyệt nghỉ) *'**
  String get hrOpsSubAbsentLabel;

  /// No description provided for @hrOpsSubReplacementLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người thay thế *'**
  String get hrOpsSubReplacementLabel;

  /// No description provided for @hrOpsSaveSubBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu phân công thay thế'**
  String get hrOpsSaveSubBtn;

  /// No description provided for @hrOpsSubValidationErr.
  ///
  /// In vi, this message translates to:
  /// **'Chọn 2 nhân sự khác nhau cho người vắng và người thay.'**
  String get hrOpsSubValidationErr;

  /// No description provided for @hrOpsShortageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nhân sự · {date}'**
  String hrOpsShortageTitle(Object date);

  /// No description provided for @hrOpsShortageSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Rà soát lớp thiếu giáo viên, ca trực chưa phủ và điều động người thay kịp thời.'**
  String get hrOpsShortageSubtitle;

  /// No description provided for @hrOpsShortageNeedsCover.
  ///
  /// In vi, this message translates to:
  /// **'Cần điều động'**
  String get hrOpsShortageNeedsCover;

  /// No description provided for @hrOpsShortageSufficient.
  ///
  /// In vi, this message translates to:
  /// **'Đủ nhân sự'**
  String get hrOpsShortageSufficient;

  /// No description provided for @hrOpsShortageEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đủ giáo viên đứng lớp và ca trực'**
  String get hrOpsShortageEmptyTitle;

  /// No description provided for @hrOpsShortageEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không ghi nhận lớp thiếu định biên hoặc ca trực bếp/bảo vệ bị trống.'**
  String get hrOpsShortageEmptyMsg;

  /// No description provided for @hrOpsShortageClassesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lớp thiếu giáo viên'**
  String get hrOpsShortageClassesHeader;

  /// No description provided for @hrOpsShortageDutiesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực hỗ trợ chưa phủ (Bếp / Bảo vệ)'**
  String get hrOpsShortageDutiesHeader;

  /// No description provided for @hrOpsShortageLeaveImpactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hưởng từ nghỉ phép hôm nay'**
  String get hrOpsShortageLeaveImpactTitle;

  /// No description provided for @hrOpsShortageLeaveClassesLine.
  ///
  /// In vi, this message translates to:
  /// **'Lớp thiếu GV: {classes}'**
  String hrOpsShortageLeaveClassesLine(Object classes);

  /// No description provided for @hrOpsShortageLeaveShiftsLine.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực trống: {shifts}'**
  String hrOpsShortageLeaveShiftsLine(Object shifts);

  /// No description provided for @hrOpsAbsentTeachersLabel.
  ///
  /// In vi, this message translates to:
  /// **'GV vắng'**
  String get hrOpsAbsentTeachersLabel;

  /// No description provided for @hrOpsTimetableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc {days} ngày'**
  String hrOpsTimetableTitle(Object days);

  /// No description provided for @hrOpsTimetableShortagesChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} cảnh báo thiếu'**
  String hrOpsTimetableShortagesChip(Object count);

  /// No description provided for @hrOpsTimetableFullChip.
  ///
  /// In vi, this message translates to:
  /// **'Đủ lịch'**
  String get hrOpsTimetableFullChip;

  /// No description provided for @hrOpsTimetableReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch nhiều ngày chỉ xem trên di động'**
  String get hrOpsTimetableReadOnlyTitle;

  /// No description provided for @hrOpsTimetableReadOnlyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Lập và chỉnh sửa lịch phân công hàng loạt được thực hiện trên giao diện Web.'**
  String get hrOpsTimetableReadOnlyMsg;

  /// No description provided for @hrOpsTimetablePrev7d.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày trước'**
  String get hrOpsTimetablePrev7d;

  /// No description provided for @hrOpsTimetableNext7d.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày sau'**
  String get hrOpsTimetableNext7d;

  /// No description provided for @hrOpsTimetableEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu lịch làm việc'**
  String get hrOpsTimetableEmptyTitle;

  /// No description provided for @hrOpsTimetableEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Không có phân công lớp học hoặc ca trực trong khoảng ngày đã chọn.'**
  String get hrOpsTimetableEmptyMsg;

  /// No description provided for @hrOpsTimetableDayEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch phân công trong ngày này'**
  String get hrOpsTimetableDayEmpty;

  /// No description provided for @hrOpsTimetableClassesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học ({count})'**
  String hrOpsTimetableClassesHeader(Object count);

  /// No description provided for @hrOpsTimetableDutiesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực hỗ trợ ({count})'**
  String hrOpsTimetableDutiesHeader(Object count);

  /// No description provided for @hrOpsTimetableShiftCovered.
  ///
  /// In vi, this message translates to:
  /// **'Đủ ca'**
  String get hrOpsTimetableShiftCovered;

  /// No description provided for @hrOpsTimetableClassOff.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ lớp'**
  String get hrOpsTimetableClassOff;

  /// No description provided for @hrOpsTimetableClassOk.
  ///
  /// In vi, this message translates to:
  /// **'Đủ GV'**
  String get hrOpsTimetableClassOk;

  /// No description provided for @hrOpsTeachersLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get hrOpsTeachersLabel;

  /// No description provided for @hrOpsTransferSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm học sinh theo họ tên hoặc mã HS...'**
  String get hrOpsTransferSearchHint;

  /// No description provided for @hrOpsTransferEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp'**
  String get hrOpsTransferEmptyTitle;

  /// No description provided for @hrOpsTransferEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhập họ tên hoặc mã học sinh để thực hiện chuyển lớp.'**
  String get hrOpsTransferEmptyMsg;

  /// No description provided for @hrOpsTransferNoOtherClass.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lớp học khác để chuyển đến.'**
  String get hrOpsTransferNoOtherClass;

  /// No description provided for @hrOpsTransferCurrentClassLine.
  ///
  /// In vi, this message translates to:
  /// **'{code} · Lớp hiện tại: {className}'**
  String hrOpsTransferCurrentClassLine(Object code, Object className);

  /// No description provided for @hrOpsTransferNoClass.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xếp lớp'**
  String get hrOpsTransferNoClass;

  /// No description provided for @hrOpsTransferEnrolled.
  ///
  /// In vi, this message translates to:
  /// **'Đang học'**
  String get hrOpsTransferEnrolled;

  /// No description provided for @hrOpsTransferHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chuyển lớp'**
  String get hrOpsTransferHistoryBtn;

  /// No description provided for @hrOpsTransferReasonErr.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do chuyển lớp.'**
  String get hrOpsTransferReasonErr;

  /// No description provided for @hrOpsTransferFailedFallback.
  ///
  /// In vi, this message translates to:
  /// **'Không thể chuyển lớp học sinh.'**
  String get hrOpsTransferFailedFallback;

  /// No description provided for @hrOpsTransferSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lớp — {name}'**
  String hrOpsTransferSheetTitle(Object name);

  /// No description provided for @hrOpsTransferCurrentClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp hiện tại: {className}'**
  String hrOpsTransferCurrentClass(Object className);

  /// No description provided for @hrOpsTransferTargetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chuyển đến *'**
  String get hrOpsTransferTargetLabel;

  /// No description provided for @hrOpsTransferClassOption.
  ///
  /// In vi, this message translates to:
  /// **'{name} ({current}/{max} HS · {schoolYear})'**
  String hrOpsTransferClassOption(Object name, Object current, Object max, Object schoolYear);

  /// No description provided for @hrOpsTransferReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do chuyển lớp *'**
  String get hrOpsTransferReasonLabel;

  /// No description provided for @hrOpsTransferSubmitting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuyển lớp...'**
  String get hrOpsTransferSubmitting;

  /// No description provided for @hrOpsTransferConfirmBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chuyển lớp'**
  String get hrOpsTransferConfirmBtn;

  /// No description provided for @hrOpsTransferHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chuyển lớp — {name}'**
  String hrOpsTransferHistoryTitle(Object name);

  /// No description provided for @hrOpsTransferHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh chưa từng chuyển lớp'**
  String get hrOpsTransferHistoryEmpty;

  /// No description provided for @hrOpsTransferEffectiveBy.
  ///
  /// In vi, this message translates to:
  /// **'Ngày hiệu lực: {date} · Bởi {actor}'**
  String hrOpsTransferEffectiveBy(Object date, Object actor);

  /// No description provided for @hrOpsAttStatRecords.
  ///
  /// In vi, this message translates to:
  /// **'Bản ghi'**
  String get hrOpsAttStatRecords;

  /// No description provided for @hrOpsAttStatCheckedIn.
  ///
  /// In vi, this message translates to:
  /// **'Chấm vào'**
  String get hrOpsAttStatCheckedIn;

  /// No description provided for @hrOpsAttSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên, mã NV, ca trực hoặc lý do...'**
  String get hrOpsAttSearchHint;

  /// No description provided for @hrOpsAttFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nhân sự phù hợp'**
  String get hrOpsAttFilterEmptyTitle;

  /// No description provided for @hrOpsAttFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử nhập tên, mã nhân viên khác hoặc xóa bộ lọc đang chọn.'**
  String get hrOpsAttFilterEmptyMsg;

  /// No description provided for @hrOpsAttSectionDaily.
  ///
  /// In vi, this message translates to:
  /// **'Bảng chấm công ngày'**
  String get hrOpsAttSectionDaily;

  /// No description provided for @hrOpsAttStatusEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có bản công khớp trạng thái lọc'**
  String get hrOpsAttStatusEmptyTitle;

  /// No description provided for @hrOpsAttStatusEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử chọn trạng thái khác hoặc xóa bộ lọc đang áp dụng.'**
  String get hrOpsAttStatusEmptyMsg;

  /// No description provided for @hrOpsAttDayEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chấm công ngày này'**
  String get hrOpsAttDayEmptyTitle;

  /// No description provided for @hrOpsAttDayEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày khác hoặc kiểm tra đồng bộ máy chấm công.'**
  String get hrOpsAttDayEmptyMsg;

  /// No description provided for @hrOpsAttSectionCorrections.
  ///
  /// In vi, this message translates to:
  /// **'Đơn bổ sung công chờ duyệt ({count})'**
  String hrOpsAttSectionCorrections(Object count);

  /// No description provided for @hrOpsAttMonitorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ theo dõi chấm công HR'**
  String get hrOpsAttMonitorTitle;

  /// No description provided for @hrOpsAttMonitorMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu trưởng / Quản trị trường trực tiếp phê duyệt đơn bổ sung công của nhân sự.'**
  String get hrOpsAttMonitorMsg;

  /// No description provided for @hrOpsAttApprovalHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử duyệt chấm công & nghỉ phép'**
  String get hrOpsAttApprovalHistoryBtn;

  /// No description provided for @hrOpsAttNoCorrections.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn bổ sung chấm công nào đang chờ duyệt.'**
  String get hrOpsAttNoCorrections;

  /// No description provided for @hrOpsAttCorrectionSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date} · {type} ({time})'**
  String hrOpsAttCorrectionSubtitle(Object date, Object type, Object time);

  /// No description provided for @hrOpsAttSectionLive.
  ///
  /// In vi, this message translates to:
  /// **'Luồng quét trực tiếp gần đây'**
  String get hrOpsAttSectionLive;

  /// No description provided for @hrOpsAttNoLiveEvents.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận lượt quét trực tiếp mới từ máy chấm công.'**
  String get hrOpsAttNoLiveEvents;

  /// No description provided for @hrOpsAttLateShort.
  ///
  /// In vi, this message translates to:
  /// **' · Đi muộn {minutes}p'**
  String hrOpsAttLateShort(Object minutes);

  /// No description provided for @hrOpsAttEarlyShort.
  ///
  /// In vi, this message translates to:
  /// **' · Về sớm {minutes}p'**
  String hrOpsAttEarlyShort(Object minutes);

  /// No description provided for @hrOpsAttScheduledStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào chuẩn {time}'**
  String hrOpsAttScheduledStart(Object time);

  /// No description provided for @hrOpsAttNoShift.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gán ca trực'**
  String get hrOpsAttNoShift;

  /// No description provided for @hrOpsAttFinalizedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt công'**
  String get hrOpsAttFinalizedChip;

  /// No description provided for @hrOpsAttUnfinalizedChip.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chốt công'**
  String get hrOpsAttUnfinalizedChip;

  /// No description provided for @hrOpsAttSourceChip.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {source}'**
  String hrOpsAttSourceChip(Object source);

  /// No description provided for @hrOpsAttDetailSection.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết ca & lượt chấm'**
  String get hrOpsAttDetailSection;

  /// No description provided for @hrOpsAttWorkShiftLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm việc'**
  String get hrOpsAttWorkShiftLabel;

  /// No description provided for @hrOpsAttScheduledStartLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào chuẩn'**
  String get hrOpsAttScheduledStartLabel;

  /// No description provided for @hrOpsAttCheckInLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào'**
  String get hrOpsAttCheckInLabel;

  /// No description provided for @hrOpsAttCheckOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ra'**
  String get hrOpsAttCheckOutLabel;

  /// No description provided for @hrOpsAttTotalDurationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thời gian'**
  String get hrOpsAttTotalDurationLabel;

  /// No description provided for @hrOpsAttOvertimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca'**
  String get hrOpsAttOvertimeLabel;

  /// No description provided for @hrOpsAttReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bản công chỉ xem đối với HR'**
  String get hrOpsAttReadOnlyTitle;

  /// No description provided for @hrOpsAttReadOnlyMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR không chỉnh sửa trực tiếp giờ chấm công. Nhân sự cần gửi đơn bổ sung công để Hiệu trưởng duyệt.'**
  String get hrOpsAttReadOnlyMsg;

  /// No description provided for @hrOpsLeavePrincipalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu trưởng phê duyệt đơn nghỉ phép'**
  String get hrOpsLeavePrincipalTitle;

  /// No description provided for @hrOpsLeavePrincipalMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR theo dõi tổng hợp ngày nghỉ và ảnh hưởng thiếu giáo viên/ca trực để sắp xếp người thay thế kịp thời.'**
  String get hrOpsLeavePrincipalMsg;

  /// No description provided for @hrOpsLeaveApprovalHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử duyệt nghỉ & công'**
  String get hrOpsLeaveApprovalHistoryBtn;

  /// No description provided for @hrOpsLeaveStatRequests.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ'**
  String get hrOpsLeaveStatRequests;

  /// No description provided for @hrOpsLeaveShortageClassesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lớp thiếu giáo viên ngày {date}'**
  String hrOpsLeaveShortageClassesTitle(Object date);

  /// No description provided for @hrOpsLeaveUncoveredShiftsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực chưa có người thay'**
  String get hrOpsLeaveUncoveredShiftsTitle;

  /// No description provided for @hrOpsLeaveSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên nhân sự, mã NV hoặc lý do nghỉ...'**
  String get hrOpsLeaveSearchHint;

  /// No description provided for @hrOpsLeaveFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy đơn nghỉ phù hợp'**
  String get hrOpsLeaveFilterEmptyTitle;

  /// No description provided for @hrOpsLeaveFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử nhập tên, mã nhân viên khác hoặc xóa bộ lọc tìm kiếm.'**
  String get hrOpsLeaveFilterEmptyMsg;

  /// No description provided for @hrOpsLeaveListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách đơn nghỉ phép'**
  String get hrOpsLeaveListHeader;

  /// No description provided for @hrOpsLeaveEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn nghỉ phép trong năm'**
  String get hrOpsLeaveEmptyTitle;

  /// No description provided for @hrOpsLeaveEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các đơn nghỉ phép nhân sự sẽ hiển thị tại đây ở chế độ theo dõi.'**
  String get hrOpsLeaveEmptyMsg;

  /// No description provided for @hrOpsLeaveYearlyHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tổng ngày nghỉ năm {year}'**
  String hrOpsLeaveYearlyHeader(Object year);

  /// No description provided for @hrOpsLeaveDaysSummaryChip.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt {approved} ngày · Chờ {pending} ngày'**
  String hrOpsLeaveDaysSummaryChip(Object approved, Object pending);

  /// No description provided for @hrOpsLeaveCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{code} · {type} · {days} ngày'**
  String hrOpsLeaveCardSubtitle(Object code, Object type, Object days);

  /// No description provided for @hrOpsLeaveApproverLine.
  ///
  /// In vi, this message translates to:
  /// **'Người xử lý: {name}'**
  String hrOpsLeaveApproverLine(Object name);

  /// No description provided for @hrOpsLeaveRejectionLine.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối: {reason}'**
  String hrOpsLeaveRejectionLine(Object reason);

  /// No description provided for @hrOpsLeaveDetailPrincipalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền duyệt thuộc Hiệu trưởng'**
  String get hrOpsLeaveDetailPrincipalTitle;

  /// No description provided for @hrOpsLeaveDetailPrincipalMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR xem chi tiết đơn nghỉ để theo dõi ảnh hưởng đứng lớp và chủ động điều động người thay.'**
  String get hrOpsLeaveDetailPrincipalMsg;

  /// No description provided for @hrOpsLeaveDateRangeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng ngày'**
  String get hrOpsLeaveDateRangeLabel;

  /// No description provided for @hrOpsLeaveDateRangeValue.
  ///
  /// In vi, this message translates to:
  /// **'{start} → {end} ({days} ngày)'**
  String hrOpsLeaveDateRangeValue(Object start, Object end, Object days);

  /// No description provided for @hrOpsLeaveReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do nghỉ'**
  String get hrOpsLeaveReasonLabel;

  /// No description provided for @hrOpsLeaveApproverLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người xử lý'**
  String get hrOpsLeaveApproverLabel;

  /// No description provided for @hrOpsLeaveYearlyTotalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng nghỉ năm'**
  String get hrOpsLeaveYearlyTotalLabel;

  /// No description provided for @hrOpsLeaveYearlyTotalValue.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt {approved} ngày · Đang chờ {pending} ngày'**
  String hrOpsLeaveYearlyTotalValue(Object approved, Object pending);

  /// No description provided for @hrOpsLeaveWorkDatesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Các ngày công nghỉ ({count})'**
  String hrOpsLeaveWorkDatesLabel(Object count);

  /// No description provided for @hrOpsLeaveRejectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối'**
  String get hrOpsLeaveRejectionTitle;

  /// No description provided for @hrOpsLeaveImpactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hưởng phân công hiện tại'**
  String get hrOpsLeaveImpactTitle;

  /// No description provided for @hrOpsLeaveImpactShifts.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực trống liên quan: {shifts}'**
  String hrOpsLeaveImpactShifts(Object shifts);

  /// No description provided for @hrOpsLeaveImpactClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp đang thiếu GV: {classes}'**
  String hrOpsLeaveImpactClasses(Object classes);

  /// No description provided for @hrOpsCorrNoMatch.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi chấm công khớp trong ngày đang xem'**
  String get hrOpsCorrNoMatch;

  /// No description provided for @hrOpsCorrWorkDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công {date}'**
  String hrOpsCorrWorkDate(Object date);

  /// No description provided for @hrOpsCorrVersionChip.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản v{version}'**
  String hrOpsCorrVersionChip(Object version);

  /// No description provided for @hrOpsCorrCurrentPunchLabel.
  ///
  /// In vi, this message translates to:
  /// **'Công hiện tại'**
  String get hrOpsCorrCurrentPunchLabel;

  /// No description provided for @hrOpsCorrRequestedTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đề nghị'**
  String get hrOpsCorrRequestedTimeLabel;

  /// No description provided for @hrOpsCorrRequestedAtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mốc đề nghị'**
  String get hrOpsCorrRequestedAtLabel;

  /// No description provided for @hrOpsCorrSubmittedAtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc'**
  String get hrOpsCorrSubmittedAtLabel;

  /// No description provided for @hrOpsCorrFullReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do đầy đủ'**
  String get hrOpsCorrFullReasonLabel;

  /// No description provided for @hrOpsCorrReadOnlyMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR theo dõi đơn bổ sung chấm công ở chế độ chỉ xem; quyền phê duyệt hoặc từ chối thuộc Hiệu trưởng.'**
  String get hrOpsCorrReadOnlyMsg;

  /// No description provided for @hrOpsBioKpiDevices.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chấm công'**
  String get hrOpsBioKpiDevices;

  /// No description provided for @hrOpsBioKpiFaces.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ có khuôn mặt'**
  String get hrOpsBioKpiFaces;

  /// No description provided for @hrOpsBioKpiSlots.
  ///
  /// In vi, this message translates to:
  /// **'Slot đã nạp máy'**
  String get hrOpsBioKpiSlots;

  /// No description provided for @hrOpsBioKpiUnmatched.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khớp hồ sơ'**
  String get hrOpsBioKpiUnmatched;

  /// No description provided for @hrOpsBioDevicesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách thiết bị'**
  String get hrOpsBioDevicesHeader;

  /// No description provided for @hrOpsBioDevicesEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thiết bị chấm công'**
  String get hrOpsBioDevicesEmptyTitle;

  /// No description provided for @hrOpsBioDevicesEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị trường sẽ khai báo máy Hikvision/chấm công để HR ánh xạ nhân sự.'**
  String get hrOpsBioDevicesEmptyMsg;

  /// No description provided for @hrOpsBioUnmappedHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện quét chưa ánh xạ'**
  String get hrOpsBioUnmappedHeader;

  /// No description provided for @hrOpsBioUnmappedEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả sự kiện quét từ thiết bị đã được ánh xạ đầy đủ.'**
  String get hrOpsBioUnmappedEmpty;

  /// No description provided for @hrOpsBioDeviceIdPrefix.
  ///
  /// In vi, this message translates to:
  /// **'ID máy: {id}'**
  String hrOpsBioDeviceIdPrefix(Object id);

  /// No description provided for @hrOpsBioEventSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị {code} · {method} · {time}'**
  String hrOpsBioEventSubtitle(Object code, Object method, Object time);

  /// No description provided for @hrOpsBioUnmappedChip.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ánh xạ'**
  String get hrOpsBioUnmappedChip;

  /// No description provided for @hrOpsBioMemoryLine.
  ///
  /// In vi, this message translates to:
  /// **'Bộ nhớ: {stored}/{capacity} người · {faces} khuôn mặt · Chưa ánh xạ: {unmapped}'**
  String hrOpsBioMemoryLine(Object stored, Object capacity, Object faces, Object unmapped);

  /// No description provided for @hrOpsBioLastSeen.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối gần nhất: {time}'**
  String hrOpsBioLastSeen(Object time);

  /// No description provided for @hrOpsBioManageMappingsBtn.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý ánh xạ khuôn mặt / ID máy'**
  String get hrOpsBioManageMappingsBtn;

  /// No description provided for @hrOpsMapValidationErr.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập ID trên máy và chọn hồ sơ nhân sự/học sinh.'**
  String get hrOpsMapValidationErr;

  /// No description provided for @hrOpsMapSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ánh xạ ID máy — {device}'**
  String hrOpsMapSheetTitle(Object device);

  /// No description provided for @hrOpsMapSubjectTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đối tượng ánh xạ'**
  String get hrOpsMapSubjectTypeLabel;

  /// No description provided for @hrOpsMapSubjectEmployee.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự (EMPLOYEE)'**
  String get hrOpsMapSubjectEmployee;

  /// No description provided for @hrOpsMapSubjectStudent.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh (STUDENT)'**
  String get hrOpsMapSubjectStudent;

  /// No description provided for @hrOpsMapExternalIdLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã ID trên máy chấm công (externalPersonId) *'**
  String get hrOpsMapExternalIdLabel;

  /// No description provided for @hrOpsMapSelectProfileLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn hồ sơ trên hệ thống *'**
  String get hrOpsMapSelectProfileLabel;

  /// No description provided for @hrOpsMapObjectIdLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã đối tượng hệ thống (User/Student ObjectId) *'**
  String get hrOpsMapObjectIdLabel;

  /// No description provided for @hrOpsMapNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (tùy chọn)'**
  String get hrOpsMapNoteLabel;

  /// No description provided for @hrOpsMapSaveBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ánh xạ'**
  String get hrOpsMapSaveBtn;

  /// No description provided for @hrOpsMapListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách ánh xạ hiện có'**
  String get hrOpsMapListHeader;

  /// No description provided for @hrOpsMapEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ánh xạ nào trên thiết bị này'**
  String get hrOpsMapEmpty;

  /// No description provided for @hrOpsMapDeleteBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ánh xạ'**
  String get hrOpsMapDeleteBtn;

  /// No description provided for @hrOpsMapDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bản ghi ánh xạ'**
  String get hrOpsMapDeleteTitle;

  /// No description provided for @hrOpsMapDeleteMsg.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ ánh xạ ID máy \"{externalId}\" khỏi {displayName}?'**
  String hrOpsMapDeleteMsg(Object externalId, Object displayName);

  /// No description provided for @hrOpsPayRoleSepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tách vai trò bảng lương'**
  String get hrOpsPayRoleSepTitle;

  /// No description provided for @hrOpsPayRoleSepMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR lập bảng lương nháp và theo dõi trạng thái. Kế toán đối soát/chi trả và Hiệu trưởng phê duyệt.'**
  String get hrOpsPayRoleSepMsg;

  /// No description provided for @hrOpsPayGenerateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo bảng lương nháp'**
  String get hrOpsPayGenerateBtn;

  /// No description provided for @hrOpsPayShowSalary.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lương'**
  String get hrOpsPayShowSalary;

  /// No description provided for @hrOpsPayHideSalary.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn lương'**
  String get hrOpsPayHideSalary;

  /// No description provided for @hrOpsPayStatSlips.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get hrOpsPayStatSlips;

  /// No description provided for @hrOpsPayStatTotalNet.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thực lĩnh'**
  String get hrOpsPayStatTotalNet;

  /// No description provided for @hrOpsPayExceptionSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết ngoại lệ bảng lương'**
  String get hrOpsPayExceptionSemantic;

  /// No description provided for @hrOpsPayExceptionBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần rà soát ngoại lệ bảng lương'**
  String get hrOpsPayExceptionBannerTitle;

  /// No description provided for @hrOpsPayEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng lương {month}'**
  String hrOpsPayEmptyTitle(Object month);

  /// No description provided for @hrOpsPayEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Tạo bảng lương nháp để tổng hợp công và nghỉ phép của kỳ lương này.'**
  String get hrOpsPayEmptyMsg;

  /// No description provided for @hrOpsPayExLowBase.
  ///
  /// In vi, this message translates to:
  /// **'{count} hồ sơ lương cơ bản thấp bất thường'**
  String hrOpsPayExLowBase(Object count);

  /// No description provided for @hrOpsPayExShortfall.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu khấu trừ vượt lương gộp'**
  String hrOpsPayExShortfall(Object count);

  /// No description provided for @hrOpsPayExUnconfirmedIns.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu chưa xác nhận BHXH'**
  String hrOpsPayExUnconfirmedIns(Object count);

  /// No description provided for @hrOpsPayExDefaultMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm để xem chi tiết phiếu lương cần rà soát.'**
  String get hrOpsPayExDefaultMsg;

  /// No description provided for @hrOpsPayExJoinedMsg.
  ///
  /// In vi, this message translates to:
  /// **'{summary}. Bấm để xem chi tiết.'**
  String hrOpsPayExJoinedMsg(Object summary);

  /// No description provided for @hrOpsPayGenSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo bảng lương nháp · {month}'**
  String hrOpsPayGenSheetTitle(Object month);

  /// No description provided for @hrOpsPayGenPreserveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo toàn phiếu đã duyệt'**
  String get hrOpsPayGenPreserveTitle;

  /// No description provided for @hrOpsPayGenPreserveMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tính lại toàn bộ phiếu lương ở trạng thái Nháp cho {month}. Các phiếu đã đối soát, phê duyệt hoặc chi trả sẽ được giữ nguyên.'**
  String hrOpsPayGenPreserveMsg(Object month);

  /// No description provided for @hrOpsPayGenSlideLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để tạo bảng lương nháp'**
  String get hrOpsPayGenSlideLabel;

  /// No description provided for @hrOpsPayGenSlideDone.
  ///
  /// In vi, this message translates to:
  /// **'Đang tổng hợp bảng lương...'**
  String get hrOpsPayGenSlideDone;

  /// No description provided for @hrOpsPayChipLowBase.
  ///
  /// In vi, this message translates to:
  /// **'Lương CB thấp'**
  String get hrOpsPayChipLowBase;

  /// No description provided for @hrOpsPayChipShortfall.
  ///
  /// In vi, this message translates to:
  /// **'Vượt khấu trừ'**
  String get hrOpsPayChipShortfall;

  /// No description provided for @hrOpsPayChipNoIns.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận BHXH'**
  String get hrOpsPayChipNoIns;

  /// No description provided for @hrOpsPayWorkdaysLine.
  ///
  /// In vi, this message translates to:
  /// **'Công thực tế: {actual}/{standard} ngày · Nghỉ hưởng lương: {paid} · Không lương: {unpaid}'**
  String hrOpsPayWorkdaysLine(Object actual, Object standard, Object paid, Object unpaid);

  /// No description provided for @hrOpsPayGrossLine.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu nhập: {amount}'**
  String hrOpsPayGrossLine(Object amount);

  /// No description provided for @hrOpsPayNetLine.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh: {amount}'**
  String hrOpsPayNetLine(Object amount);

  /// No description provided for @hrOpsPayDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{code} · {position} · Tháng {month}/{year}'**
  String hrOpsPayDetailSubtitle(Object code, Object position, Object month, Object year);

  /// No description provided for @hrOpsPayShowAmounts.
  ///
  /// In vi, this message translates to:
  /// **'Hiện số tiền'**
  String get hrOpsPayShowAmounts;

  /// No description provided for @hrOpsPayHideAmounts.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn số tiền'**
  String get hrOpsPayHideAmounts;

  /// No description provided for @hrOpsPayAnomaliesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ cần lưu ý ({count})'**
  String hrOpsPayAnomaliesTitle(Object count);

  /// No description provided for @hrOpsPayDetailServerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết bảng lương (dữ liệu từ máy chủ)'**
  String get hrOpsPayDetailServerTitle;

  /// No description provided for @hrOpsPayBaseSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get hrOpsPayBaseSalary;

  /// No description provided for @hrOpsPayActualDaysLabel.
  ///
  /// In vi, this message translates to:
  /// **'Công thực tế'**
  String get hrOpsPayActualDaysLabel;

  /// No description provided for @hrOpsPayActualDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{actual}/{standard} ngày'**
  String hrOpsPayActualDaysValue(Object actual, Object standard);

  /// No description provided for @hrOpsPayLeaveBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Hưởng lương {paid} · Không lương {unpaid}'**
  String hrOpsPayLeaveBreakdown(Object paid, Object unpaid);

  /// No description provided for @hrOpsPayPosAllowance.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp CV'**
  String get hrOpsPayPosAllowance;

  /// No description provided for @hrOpsPayOtherAllowance.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp khác'**
  String get hrOpsPayOtherAllowance;

  /// No description provided for @hrOpsPayOvertime.
  ///
  /// In vi, this message translates to:
  /// **'Làm thêm giờ'**
  String get hrOpsPayOvertime;

  /// No description provided for @hrOpsPayInsDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ BHXH'**
  String get hrOpsPayInsDeduction;

  /// No description provided for @hrOpsPayAdvance.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ứng'**
  String get hrOpsPayAdvance;

  /// No description provided for @hrOpsPayOtherDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ khác'**
  String get hrOpsPayOtherDeduction;

  /// No description provided for @hrOpsPayShortfallLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu hụt KT'**
  String get hrOpsPayShortfallLabel;

  /// No description provided for @hrOpsPayGrossLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu nhập'**
  String get hrOpsPayGrossLabel;

  /// No description provided for @hrOpsPayNetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh'**
  String get hrOpsPayNetLabel;

  /// No description provided for @hrOpsPayInsTimelineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo hiểm & mốc xử lý'**
  String get hrOpsPayInsTimelineTitle;

  /// No description provided for @hrOpsPayInsConfirmLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận BHXH'**
  String get hrOpsPayInsConfirmLabel;

  /// No description provided for @hrOpsPayInsConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get hrOpsPayInsConfirmed;

  /// No description provided for @hrOpsPayInsUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận'**
  String get hrOpsPayInsUnconfirmed;

  /// No description provided for @hrOpsPayInsBasisLabel.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ BHXH'**
  String get hrOpsPayInsBasisLabel;

  /// No description provided for @hrOpsPayReviewedAt.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán đối soát'**
  String get hrOpsPayReviewedAt;

  /// No description provided for @hrOpsPayConfirmedAt.
  ///
  /// In vi, this message translates to:
  /// **'Hiệu trưởng duyệt'**
  String get hrOpsPayConfirmedAt;

  /// No description provided for @hrOpsPayPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi trả'**
  String get hrOpsPayPaidAt;

  /// No description provided for @hrOpsPayReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem đối với Nhân sự (HR)'**
  String get hrOpsPayReadOnlyTitle;

  /// No description provided for @hrOpsPayReadOnlyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh phụ cấp/khấu trừ, đối soát, xác nhận và chi trả lương thuộc quyền Kế toán / Hiệu trưởng trên Web.'**
  String get hrOpsPayReadOnlyMsg;

  /// No description provided for @hrOpsPayAnomalyLowBase.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản thấp bất thường ({amount}, dưới 1.000.000 ₫/tháng).'**
  String hrOpsPayAnomalyLowBase(Object amount);

  /// No description provided for @hrOpsPayAnomalyShortfall.
  ///
  /// In vi, this message translates to:
  /// **'Tổng khấu trừ vượt lương gộp ({amount}).'**
  String hrOpsPayAnomalyShortfall(Object amount);

  /// No description provided for @hrOpsPayAnomalyNoIns.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận căn cứ bảo hiểm (BHXH) hoặc thiếu ghi chú căn cứ.'**
  String get hrOpsPayAnomalyNoIns;

  /// No description provided for @hrOpsCommRulesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc truyền thông nội bộ HR'**
  String get hrOpsCommRulesTitle;

  /// No description provided for @hrOpsCommRulesMsg.
  ///
  /// In vi, this message translates to:
  /// **'HR gửi thông báo mức Bình thường (Thông báo chung, Lịch họp, Ca làm). Thông báo Chỉ đạo và mức Khẩn cấp dành riêng cho Ban Giám hiệu.'**
  String get hrOpsCommRulesMsg;

  /// No description provided for @hrOpsCommPublishTimesheetBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phát hành bảng công'**
  String get hrOpsCommPublishTimesheetBtn;

  /// No description provided for @hrOpsCommSendNoticeBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo'**
  String get hrOpsCommSendNoticeBtn;

  /// No description provided for @hrOpsCommPublishedHeader.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công tháng đã phát hành'**
  String get hrOpsCommPublishedHeader;

  /// No description provided for @hrOpsCommPublishedEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng công nào được phát hành'**
  String get hrOpsCommPublishedEmptyTitle;

  /// No description provided for @hrOpsCommPublishedEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Phát hành bảng công các tháng đã kết thúc để nhân sự đối chiếu và xác nhận.'**
  String get hrOpsCommPublishedEmptyMsg;

  /// No description provided for @hrOpsCommNoticesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ đã gửi'**
  String get hrOpsCommNoticesHeader;

  /// No description provided for @hrOpsCommNoticesEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nội bộ nào'**
  String get hrOpsCommNoticesEmptyTitle;

  /// No description provided for @hrOpsCommNoticesEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Gửi thông báo để thông tin tới nhân sự các bộ phận.'**
  String get hrOpsCommNoticesEmptyMsg;

  /// No description provided for @hrOpsCommNoticeMeta.
  ///
  /// In vi, this message translates to:
  /// **'{category} · {count} người nhận · {time}'**
  String hrOpsCommNoticeMeta(Object category, Object count, Object time);

  /// No description provided for @hrOpsCommEventAtPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm: {time}'**
  String hrOpsCommEventAtPrefix(Object time);

  /// No description provided for @hrOpsCommLocationPrefix.
  ///
  /// In vi, this message translates to:
  /// **' · Địa điểm: {location}'**
  String hrOpsCommLocationPrefix(Object location);

  /// No description provided for @hrOpsCommTimesheetMeta.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period} · {days} công · Lần gửi #{revision}'**
  String hrOpsCommTimesheetMeta(Object period, Object days, Object revision);

  /// No description provided for @hrOpsCommStaffFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi NV: {note}'**
  String hrOpsCommStaffFeedback(Object note);

  /// No description provided for @hrOpsPubTsValidationErr.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhân sự và nhập kỳ hợp lệ dạng YYYY-MM.'**
  String get hrOpsPubTsValidationErr;

  /// No description provided for @hrOpsPubTsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phát hành bảng công tháng'**
  String get hrOpsPubTsTitle;

  /// No description provided for @hrOpsPubTsRuleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều kiện phát hành bảng công'**
  String get hrOpsPubTsRuleTitle;

  /// No description provided for @hrOpsPubTsRuleMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ phát hành được cho các tháng đã kết thúc (định dạng YYYY-MM) và đã chốt công.'**
  String get hrOpsPubTsRuleMsg;

  /// No description provided for @hrOpsPubTsNoStaff.
  ///
  /// In vi, this message translates to:
  /// **'Không có nhân sự nào có tài khoản đang hoạt động để phát hành bảng công.'**
  String get hrOpsPubTsNoStaff;

  /// No description provided for @hrOpsPubTsStaffLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự nhận bảng công *'**
  String get hrOpsPubTsStaffLabel;

  /// No description provided for @hrOpsPubTsPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ bảng công (YYYY-MM) *'**
  String get hrOpsPubTsPeriodLabel;

  /// No description provided for @hrOpsPubTsSlideLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để phát hành bảng công'**
  String get hrOpsPubTsSlideLabel;

  /// No description provided for @hrOpsPubTsSlideDone.
  ///
  /// In vi, this message translates to:
  /// **'Đang phát hành bảng công...'**
  String get hrOpsPubTsSlideDone;

  /// No description provided for @hrOpsSendAnnErrContent.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tiêu đề và nội dung thông báo.'**
  String get hrOpsSendAnnErrContent;

  /// No description provided for @hrOpsSendAnnErrRoles.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ít nhất một nhóm vai trò nhận thông báo.'**
  String get hrOpsSendAnnErrRoles;

  /// No description provided for @hrOpsSendAnnErrEventAt.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lịch họp/ca làm cần chọn thời điểm ở tương lai.'**
  String get hrOpsSendAnnErrEventAt;

  /// No description provided for @hrOpsSendAnnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo nội bộ'**
  String get hrOpsSendAnnTitle;

  /// No description provided for @hrOpsSendAnnMissingInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu thông tin'**
  String get hrOpsSendAnnMissingInfo;

  /// No description provided for @hrOpsSendAnnCategoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại thông báo (Mức Bình thường) *'**
  String get hrOpsSendAnnCategoryLabel;

  /// No description provided for @hrOpsSendAnnTitleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề *'**
  String get hrOpsSendAnnTitleLabel;

  /// No description provided for @hrOpsSendAnnBodyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung thông báo *'**
  String get hrOpsSendAnnBodyLabel;

  /// No description provided for @hrOpsSendAnnPickEventAt.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thời điểm họp / ca làm *'**
  String get hrOpsSendAnnPickEventAt;

  /// No description provided for @hrOpsSendAnnLocationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm (tùy chọn)'**
  String get hrOpsSendAnnLocationLabel;

  /// No description provided for @hrOpsSendAnnRecipientsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm nhân sự nhận thông báo *'**
  String get hrOpsSendAnnRecipientsLabel;

  /// No description provided for @hrOpsAuditAllGroups.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả nhóm'**
  String get hrOpsAuditAllGroups;

  /// No description provided for @hrOpsAuditApprovalsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có nhật ký Duyệt nghỉ & Công'**
  String get hrOpsAuditApprovalsEmptyTitle;

  /// No description provided for @hrOpsAuditApprovalsEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử tải thêm nhật ký hoặc chuyển sang xem tất cả nhóm kiểm toán.'**
  String get hrOpsAuditApprovalsEmptyMsg;

  /// No description provided for @hrOpsAuditEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi nhật ký kiểm toán'**
  String get hrOpsAuditEmptyTitle;

  /// No description provided for @hrOpsAuditEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký truy cập & thay đổi hồ sơ, phân công, công và lương sẽ hiển thị tại đây.'**
  String get hrOpsAuditEmptyMsg;

  /// No description provided for @hrOpsAuditBlockedChip.
  ///
  /// In vi, this message translates to:
  /// **'Bị chặn'**
  String get hrOpsAuditBlockedChip;

  /// No description provided for @hrOpsAuditTargetPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Đối tượng: {target}'**
  String hrOpsAuditTargetPrefix(Object target);

  /// No description provided for @hrOpsAuditChangesPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi: {changes}'**
  String hrOpsAuditChangesPrefix(Object changes);

  /// No description provided for @hrOpsAuditLoadMoreBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm nhật ký'**
  String get hrOpsAuditLoadMoreBtn;

  /// No description provided for @hrOpsAuditImmutableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký bất biến · Chỉ xem'**
  String get hrOpsAuditImmutableTitle;

  /// No description provided for @hrOpsAuditImmutableMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bản ghi kiểm toán không thể sửa hoặc xóa, dùng để đối chiếu mọi thay đổi dữ liệu HR.'**
  String get hrOpsAuditImmutableMsg;

  /// No description provided for @hrOpsAuditOpLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác'**
  String get hrOpsAuditOpLabel;

  /// No description provided for @hrOpsAuditSourceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn ghi nhận'**
  String get hrOpsAuditSourceLabel;

  /// No description provided for @hrOpsAuditTargetLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đối tượng'**
  String get hrOpsAuditTargetLabel;

  /// No description provided for @hrOpsAuditNoDiffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi trường dữ liệu'**
  String get hrOpsAuditNoDiffTitle;

  /// No description provided for @hrOpsAuditNoDiffMsg.
  ///
  /// In vi, this message translates to:
  /// **'Bản ghi này ghi nhận lượt truy cập xem hoặc sự kiện không thay đổi giá trị trước/sau.'**
  String get hrOpsAuditNoDiffMsg;

  /// No description provided for @hrOpsAuditDiffHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thay đổi ({count})'**
  String hrOpsAuditDiffHeader(Object count);

  /// No description provided for @hrOpsAuditBefore.
  ///
  /// In vi, this message translates to:
  /// **'Trước'**
  String get hrOpsAuditBefore;

  /// No description provided for @hrOpsAuditAfter.
  ///
  /// In vi, this message translates to:
  /// **'Sau'**
  String get hrOpsAuditAfter;

  /// No description provided for @hrOpsAuditApprovalSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử duyệt Nghỉ phép & Chấm công'**
  String get hrOpsAuditApprovalSheetTitle;

  /// No description provided for @hrOpsAuditApprovalEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử duyệt trong nhóm này'**
  String get hrOpsAuditApprovalEmpty;

  /// No description provided for @hrOpsTimesheetTopTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công & Nội bộ'**
  String get hrOpsTimesheetTopTitle;

  /// No description provided for @hrOpsTimesheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng chấm công tháng & Truyền thông nội bộ'**
  String get hrOpsTimesheetTitle;

  /// No description provided for @hrOpsTimesheetTab.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công'**
  String get hrOpsTimesheetTab;

  /// No description provided for @hrOpsTimesheetRoleSepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tách quyền Bảng công & Lương'**
  String get hrOpsTimesheetRoleSepTitle;

  /// No description provided for @hrOpsTimesheetRoleSepMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự (HR) theo dõi ngày công, giờ làm và cảnh báo chấm công tháng. Định mức lương hợp đồng và tính bảng lương do Kế toán phụ trách.'**
  String get hrOpsTimesheetRoleSepMsg;

  /// No description provided for @hrOpsTimesheetStatStaff.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get hrOpsTimesheetStatStaff;

  /// No description provided for @hrOpsTimesheetStatActive.
  ///
  /// In vi, this message translates to:
  /// **'Có công'**
  String get hrOpsTimesheetStatActive;

  /// No description provided for @hrOpsTimesheetStatTotalCong.
  ///
  /// In vi, this message translates to:
  /// **'Tổng công'**
  String get hrOpsTimesheetStatTotalCong;

  /// No description provided for @hrOpsTimesheetStatAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get hrOpsTimesheetStatAlerts;

  /// No description provided for @hrOpsTimesheetEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng chấm công {month}'**
  String hrOpsTimesheetEmptyTitle(String month);

  /// No description provided for @hrOpsTimesheetEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu ngày công và giờ làm thực tế của nhân sự trong tháng sẽ hiển thị tại đây.'**
  String get hrOpsTimesheetEmptyMsg;

  /// No description provided for @hrOpsTimesheetCongLine.
  ///
  /// In vi, this message translates to:
  /// **'Công: {totalCong}/{standardDays} · Có mặt {presentDays} ngày · Nghỉ phép {paidLeave} ngày'**
  String hrOpsTimesheetCongLine(String totalCong, int standardDays, int presentDays, String paidLeave);

  /// No description provided for @hrOpsTimesheetHoursLine.
  ///
  /// In vi, this message translates to:
  /// **'Giờ chuẩn: {normalHours}g · Tăng ca: {overtimeHours}g'**
  String hrOpsTimesheetHoursLine(String normalHours, String overtimeHours);

  /// No description provided for @hrOpsTimesheetLateChip.
  ///
  /// In vi, this message translates to:
  /// **'Muộn {count} lần ({mins}p)'**
  String hrOpsTimesheetLateChip(int count, int mins);

  /// No description provided for @hrOpsTimesheetMissingOutChip.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu giờ ra: {count}'**
  String hrOpsTimesheetMissingOutChip(int count);

  /// No description provided for @hrOpsContinuityAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo liên tục giáo viên lớp ({count} lớp)'**
  String hrOpsContinuityAlertTitle(int count);

  /// No description provided for @hrOpsContinuityAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'{critical} lớp trống GV · {absent} lớp có GV vắng · {orphan} lớp lệch dữ liệu tham chiếu'**
  String hrOpsContinuityAlertMsg(int critical, int absent, int orphan);

  /// No description provided for @hrOpsContinuityReconcileBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ & xử lý thiếu GV'**
  String get hrOpsContinuityReconcileBtn;

  /// No description provided for @hrOpsRfidAssignBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ từ RFID'**
  String get hrOpsRfidAssignBtn;

  /// No description provided for @hrOpsRfidSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gán thẻ từ điểm danh — {studentName}'**
  String hrOpsRfidSheetTitle(String studentName);

  /// No description provided for @hrOpsRfidInputLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã thẻ từ RFID'**
  String get hrOpsRfidInputLabel;

  /// No description provided for @hrOpsRfidInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã thẻ từ (để trống nếu gỡ thẻ)'**
  String get hrOpsRfidInputHint;

  /// No description provided for @hrOpsRfidSaveBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thẻ từ'**
  String get hrOpsRfidSaveBtn;

  /// No description provided for @hrOpsBioStudentCardsStat.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ từ HS'**
  String get hrOpsBioStudentCardsStat;

  /// No description provided for @kitchFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get kitchFilterAll;

  /// No description provided for @kitchFilterAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String kitchFilterAllCount(Object count);

  /// No description provided for @kitchClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get kitchClearFilter;

  /// No description provided for @kitchRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get kitchRetry;

  /// No description provided for @kitchDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get kitchDetails;

  /// No description provided for @kitchEdit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get kitchEdit;

  /// No description provided for @kitchDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get kitchDelete;

  /// No description provided for @kitchConfirmDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xóa'**
  String get kitchConfirmDelete;

  /// No description provided for @kitchToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get kitchToday;

  /// No description provided for @kitchNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get kitchNoData;

  /// No description provided for @kitchPass.
  ///
  /// In vi, this message translates to:
  /// **'Đạt'**
  String get kitchPass;

  /// No description provided for @kitchIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong'**
  String get kitchIncomplete;

  /// No description provided for @kitchTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng'**
  String get kitchTotal;

  /// No description provided for @kitchNoteColon.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú: {note}'**
  String kitchNoteColon(Object note);

  /// No description provided for @kitchFieldNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get kitchFieldNote;

  /// No description provided for @kitchFieldUnit.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị'**
  String get kitchFieldUnit;

  /// No description provided for @kitchFieldUnitReq.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị *'**
  String get kitchFieldUnitReq;

  /// No description provided for @kitchFieldUnitLong.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tính'**
  String get kitchFieldUnitLong;

  /// No description provided for @kitchFieldQtyReq.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng *'**
  String get kitchFieldQtyReq;

  /// No description provided for @kitchFieldUnitPriceVnd.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giá (₫)'**
  String get kitchFieldUnitPriceVnd;

  /// No description provided for @kitchBtnPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get kitchBtnPickDate;

  /// No description provided for @kitchWeekNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week}'**
  String kitchWeekNumber(Object week);

  /// No description provided for @kitchWeekClassHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week} · {className}'**
  String kitchWeekClassHeader(Object week, Object className);

  /// No description provided for @kitchWeekDateRange.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week} ({start} – {end})'**
  String kitchWeekDateRange(Object week, Object start, Object end);

  /// No description provided for @kitchSchoolYearLabel.
  ///
  /// In vi, this message translates to:
  /// **'Năm học {year}'**
  String kitchSchoolYearLabel(Object year);

  /// No description provided for @kitchLotPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lô {batch}'**
  String kitchLotPrefix(Object batch);

  /// No description provided for @kitchCodeColon.
  ///
  /// In vi, this message translates to:
  /// **'Mã: {code}'**
  String kitchCodeColon(Object code);

  /// No description provided for @kitchSupplierChip.
  ///
  /// In vi, this message translates to:
  /// **'NCC: {supplier}'**
  String kitchSupplierChip(Object supplier);

  /// No description provided for @kitchUnitMismatchWarn.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo khác đơn vị tính'**
  String get kitchUnitMismatchWarn;

  /// No description provided for @kitchUnitMismatchShort.
  ///
  /// In vi, this message translates to:
  /// **'Khác đơn vị tính'**
  String get kitchUnitMismatchShort;

  /// No description provided for @kitchNotificationsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhà bếp'**
  String get kitchNotificationsTooltip;

  /// No description provided for @kitchEmptyActiveClassesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lớp học hoạt động'**
  String get kitchEmptyActiveClassesTitle;

  /// No description provided for @kitchEmptyServingPlanMsg.
  ///
  /// In vi, this message translates to:
  /// **'Không có kế hoạch suất ăn nào cho ngày đã chọn.'**
  String get kitchEmptyServingPlanMsg;

  /// No description provided for @kitchEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BẾP & DINH DƯỠNG'**
  String get kitchEyebrow;

  /// No description provided for @kitchHomeTitleHelper.
  ///
  /// In vi, this message translates to:
  /// **'Ca phụ bếp hôm nay'**
  String get kitchHomeTitleHelper;

  /// No description provided for @kitchHomeTitleChef.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối nhà bếp hôm nay'**
  String get kitchHomeTitleChef;

  /// No description provided for @kitchHomeSubtitleHelper.
  ///
  /// In vi, this message translates to:
  /// **'Tập trung số suất theo lớp, khay dị ứng và xác nhận nấu/giao lớp.'**
  String get kitchHomeSubtitleHelper;

  /// No description provided for @kitchHomeSubtitleChef.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi điểm danh, nấu & giao suất từng lớp và chốt đối soát cuối ngày.'**
  String get kitchHomeSubtitleChef;

  /// No description provided for @kitchQuickActionsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ nhà bếp nhanh'**
  String get kitchQuickActionsHeader;

  /// No description provided for @kitchServingsByClassHeader.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn theo lớp'**
  String get kitchServingsByClassHeader;

  /// No description provided for @kitchBreakdownAction.
  ///
  /// In vi, this message translates to:
  /// **'Bảng chi tiết'**
  String get kitchBreakdownAction;

  /// No description provided for @kitchFilterEmptyClassesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lớp phù hợp bộ lọc'**
  String get kitchFilterEmptyClassesTitle;

  /// No description provided for @kitchFilterEmptyClassesMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử chọn lại toàn bộ lớp để xem đủ danh sách suất ăn.'**
  String get kitchFilterEmptyClassesMsg;

  /// No description provided for @kitchShortcutsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt nhanh'**
  String get kitchShortcutsHeader;

  /// No description provided for @kitchFilterMissingAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ ĐD'**
  String get kitchFilterMissingAttendance;

  /// No description provided for @kitchFilterHasAllergy.
  ///
  /// In vi, this message translates to:
  /// **'Có dị ứng'**
  String get kitchFilterHasAllergy;

  /// No description provided for @kitchFilterNotCooked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nấu'**
  String get kitchFilterNotCooked;

  /// No description provided for @kitchFilterNotDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Chưa giao'**
  String get kitchFilterNotDelivered;

  /// No description provided for @kitchInventorySafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kho & ATTP'**
  String get kitchInventorySafetyTitle;

  /// No description provided for @kitchTabSafetySamples.
  ///
  /// In vi, this message translates to:
  /// **'ATTP & Mẫu'**
  String get kitchTabSafetySamples;

  /// No description provided for @kitchTabFefoStock.
  ///
  /// In vi, this message translates to:
  /// **'Kho FEFO'**
  String get kitchTabFefoStock;

  /// No description provided for @kitchTabRequestsEquip.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất & TB'**
  String get kitchTabRequestsEquip;

  /// No description provided for @kitchMenusDishesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn & Món ăn'**
  String get kitchMenusDishesTitle;

  /// No description provided for @kitchTabWeeklyMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần'**
  String get kitchTabWeeklyMenus;

  /// No description provided for @kitchTabDishesCatalog.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục món ăn'**
  String get kitchTabDishesCatalog;

  /// No description provided for @kitchChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ phục vụ suất ăn hôm nay'**
  String get kitchChecklistTitle;

  /// No description provided for @kitchChecklistSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi điểm danh, nấu suất và bàn giao từng lớp'**
  String get kitchChecklistSubtitle;

  /// No description provided for @kitchChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất đủ 3 chặng phục vụ suất ăn hôm nay'**
  String get kitchChecklistAllDone;

  /// No description provided for @kitchChecklistStep1Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1 · Đủ điểm danh các lớp'**
  String get kitchChecklistStep1Title;

  /// No description provided for @kitchChecklistStep1Done.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ {count} lớp đã chốt điểm danh hôm nay'**
  String kitchChecklistStep1Done(Object count);

  /// No description provided for @kitchChecklistStep1Pending.
  ///
  /// In vi, this message translates to:
  /// **'{confirmed}/{total} lớp đã chốt · còn lớp chưa hoàn tất điểm danh'**
  String kitchChecklistStep1Pending(Object confirmed, Object total);

  /// No description provided for @kitchChecklistStep1Tag.
  ///
  /// In vi, this message translates to:
  /// **'Đủ điểm danh'**
  String get kitchChecklistStep1Tag;

  /// No description provided for @kitchChecklistStep2Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2 · Đã nấu suất ăn theo lớp'**
  String get kitchChecklistStep2Title;

  /// No description provided for @kitchChecklistStep2Sub.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu {cooked}/{planned} suất theo kế hoạch'**
  String kitchChecklistStep2Sub(Object cooked, Object planned);

  /// No description provided for @kitchChecklistStep2Tag.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu suất'**
  String get kitchChecklistStep2Tag;

  /// No description provided for @kitchChecklistStep3Title.
  ///
  /// In vi, this message translates to:
  /// **'Bước 3 · Đã giao suất tới lớp & đối soát'**
  String get kitchChecklistStep3Title;

  /// No description provided for @kitchChecklistStep3Sub.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao {delivered}/{planned} suất · Lớp nhận: {received}'**
  String kitchChecklistStep3Sub(Object delivered, Object planned, Object received);

  /// No description provided for @kitchChecklistStep3Tag.
  ///
  /// In vi, this message translates to:
  /// **'Giao lớp'**
  String get kitchChecklistStep3Tag;

  /// No description provided for @kitchQuickAllergyDirectory.
  ///
  /// In vi, this message translates to:
  /// **'Sổ dị ứng'**
  String get kitchQuickAllergyDirectory;

  /// No description provided for @kitchQuickMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get kitchQuickMenus;

  /// No description provided for @kitchQuickTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ'**
  String get kitchQuickTasks;

  /// No description provided for @kitchQuickTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get kitchQuickTimekeeping;

  /// No description provided for @kitchQuickSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get kitchQuickSchedule;

  /// No description provided for @kitchReconciliationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát suất ăn cuối ngày'**
  String get kitchReconciliationTitle;

  /// No description provided for @kitchReconciliationStatusClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt'**
  String get kitchReconciliationStatusClosed;

  /// No description provided for @kitchReconciliationStatusReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng chốt'**
  String get kitchReconciliationStatusReady;

  /// No description provided for @kitchReconciliationStatusBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Còn vướng mắc'**
  String get kitchReconciliationStatusBlocked;

  /// No description provided for @kitchReconciliationClosedMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date} đã được chốt sổ an toàn.'**
  String kitchReconciliationClosedMsg(Object date);

  /// No description provided for @kitchReconciliationClosedAtMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date} đã được chốt sổ an toàn lúc {time}.'**
  String kitchReconciliationClosedAtMsg(Object date, Object time);

  /// No description provided for @kitchReconciliationHeadChefOnly.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác chốt đối soát cuối ngày dành cho Bếp trưởng.'**
  String get kitchReconciliationHeadChefOnly;

  /// No description provided for @kitchReconciliationCloseAction.
  ///
  /// In vi, this message translates to:
  /// **'Chốt đối soát suất ăn'**
  String get kitchReconciliationCloseAction;

  /// No description provided for @kitchShortcutSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ kiểm thực 3 bước & Lưu mẫu 24h'**
  String get kitchShortcutSafetyTitle;

  /// No description provided for @kitchShortcutSafetySub.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận kiểm thực theo bữa và theo dõi khóa hủy 24 giờ'**
  String get kitchShortcutSafetySub;

  /// No description provided for @kitchShortcutNotifTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhà bếp & hệ thống'**
  String get kitchShortcutNotifTitle;

  /// No description provided for @kitchShortcutNotifSub.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật phê duyệt thực đơn, mua sắm và nhắc việc từ BGH'**
  String get kitchShortcutNotifSub;

  /// No description provided for @kitchPortionsRatio.
  ///
  /// In vi, this message translates to:
  /// **'{cooked}/{planned} suất'**
  String kitchPortionsRatio(Object cooked, Object planned);

  /// No description provided for @kitchHeroAllergyMissing.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu dữ liệu dị ứng ({count} lớp)'**
  String kitchHeroAllergyMissing(Object count);

  /// No description provided for @kitchAllergyStudentsBadge.
  ///
  /// In vi, this message translates to:
  /// **'{count} bé dị ứng/bệnh lý'**
  String kitchAllergyStudentsBadge(Object count);

  /// No description provided for @kitchHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'SUẤT ĂN HÔM NAY'**
  String get kitchHeroEyebrow;

  /// No description provided for @kitchHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao: {delivered} · Lớp nhận: {received} · {allergyText}'**
  String kitchHeroSubtitle(Object delivered, Object received, Object allergyText);

  /// No description provided for @kitchStatusClosedBook.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt sổ'**
  String get kitchStatusClosedBook;

  /// No description provided for @kitchStatusOperating.
  ///
  /// In vi, this message translates to:
  /// **'Đang vận hành'**
  String get kitchStatusOperating;

  /// No description provided for @kitchAllergyFailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu dị ứng ({count} lớp)'**
  String kitchAllergyFailTitle(Object count);

  /// No description provided for @kitchAllergyFailMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu dị ứng của {count} lớp ({names}) — KHÔNG suy diễn là không có dị ứng.'**
  String kitchAllergyFailMessage(Object count, Object names);

  /// No description provided for @kitchAllergyNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý {count} bé dị ứng / chế độ ăn riêng'**
  String kitchAllergyNoticeTitle(Object count);

  /// No description provided for @kitchAllergyNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tách khay và dán nhãn tên bé rõ ràng trước khi bàn giao suất ăn cho giáo viên lớp.'**
  String get kitchAllergyNoticeMessage;

  /// No description provided for @kitchOpenAllergyDirectoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu sổ dị ứng'**
  String get kitchOpenAllergyDirectoryBtn;

  /// No description provided for @kitchStatConfirmedAtt.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt ĐD'**
  String get kitchStatConfirmedAtt;

  /// No description provided for @kitchStatProjected.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến'**
  String get kitchStatProjected;

  /// No description provided for @kitchStatCooked.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu'**
  String get kitchStatCooked;

  /// No description provided for @kitchServingsTableBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bảng suất theo lớp & lịch sử'**
  String get kitchServingsTableBtn;

  /// No description provided for @kitchMeterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ nấu & chia suất'**
  String get kitchMeterTitle;

  /// No description provided for @kitchMeterSummary.
  ///
  /// In vi, this message translates to:
  /// **'{received}/{planned} nhận'**
  String kitchMeterSummary(Object received, Object planned);

  /// No description provided for @kitchMeterReceived.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận'**
  String get kitchMeterReceived;

  /// No description provided for @kitchMeterInTransit.
  ///
  /// In vi, this message translates to:
  /// **'Đang giao'**
  String get kitchMeterInTransit;

  /// No description provided for @kitchMeterWaitingDeliver.
  ///
  /// In vi, this message translates to:
  /// **'Chờ giao'**
  String get kitchMeterWaitingDeliver;

  /// No description provided for @kitchClosedBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt đối soát suất ăn cuối ngày'**
  String get kitchClosedBannerTitle;

  /// No description provided for @kitchClosedAtPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Chốt lúc {time} · '**
  String kitchClosedAtPrefix(Object time);

  /// No description provided for @kitchClosedCounts.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại: {leftover} suất · Hủy: {disposed} suất'**
  String kitchClosedCounts(Object leftover, Object disposed);

  /// No description provided for @kitchMissingAttTitle.
  ///
  /// In vi, this message translates to:
  /// **'{classCount} lớp chưa hoàn tất điểm danh ({unmarked} trẻ)'**
  String kitchMissingAttTitle(Object classCount, Object unmarked);

  /// No description provided for @kitchMissingAttClassItem.
  ///
  /// In vi, this message translates to:
  /// **'{className} (còn {count})'**
  String kitchMissingAttClassItem(Object className, Object count);

  /// No description provided for @kitchMissingAttDetails.
  ///
  /// In vi, this message translates to:
  /// **'Số suất dự kiến sẽ tự cập nhật ngay khi giáo viên hoàn tất điểm danh. Bếp nên kiểm tra lại trước khi nấu mẻ cuối.'**
  String get kitchMissingAttDetails;

  /// No description provided for @kitchMissingAttDetailsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý chia suất'**
  String get kitchMissingAttDetailsLabel;

  /// No description provided for @kitchMeterAllergyFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải đủ dữ liệu dị ứng ({count} lớp lỗi) — KHÔNG suy diễn là không có dị ứng.'**
  String kitchMeterAllergyFailed(Object count);

  /// No description provided for @kitchMeterAllergyPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} bé cần khay dị ứng/bệnh lý riêng hôm nay.'**
  String kitchMeterAllergyPresent(Object count);

  /// No description provided for @kitchMeterAllergyNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo khay dị ứng phát sinh hôm nay.'**
  String get kitchMeterAllergyNone;

  /// No description provided for @kitchMealShortBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get kitchMealShortBreakfast;

  /// No description provided for @kitchMealMorningSnack.
  ///
  /// In vi, this message translates to:
  /// **'Phụ sáng'**
  String get kitchMealMorningSnack;

  /// No description provided for @kitchMealShortLunch.
  ///
  /// In vi, this message translates to:
  /// **'Trưa'**
  String get kitchMealShortLunch;

  /// No description provided for @kitchMealShortAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Phụ chiều'**
  String get kitchMealShortAfternoon;

  /// No description provided for @kitchTodayMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn hôm nay'**
  String get kitchTodayMenuTitle;

  /// No description provided for @kitchViewWeeklyMenuBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem thực đơn tuần'**
  String get kitchViewWeeklyMenuBtn;

  /// No description provided for @kitchAllergyDirTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ theo dõi dị ứng & chế độ ăn riêng'**
  String get kitchAllergyDirTitle;

  /// No description provided for @kitchAllergyDirSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiển thị thông tin tối thiểu cho nhà bếp để tách khay an toàn.'**
  String get kitchAllergyDirSubtitle;

  /// No description provided for @kitchAllergyDirSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo lớp, tên bé hoặc dị nguyên...'**
  String get kitchAllergyDirSearchHint;

  /// No description provided for @kitchAllergyDirPartialTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải đủ dữ liệu dị ứng ({count} lớp)'**
  String kitchAllergyDirPartialTitle(Object count);

  /// No description provided for @kitchAllergyDirEmptyFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh dị ứng phù hợp bộ lọc'**
  String get kitchAllergyDirEmptyFilterTitle;

  /// No description provided for @kitchAllergyDirEmptyFilterMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử xóa từ khóa hoặc chọn lại toàn bộ lớp.'**
  String get kitchAllergyDirEmptyFilterMsg;

  /// No description provided for @kitchAllergyDirEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng trong danh sách lớp'**
  String get kitchAllergyDirEmptyTitle;

  /// No description provided for @kitchAllergyDirEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lớp đã tải thành công và chưa ghi nhận học sinh dị ứng hoặc bệnh lý dinh dưỡng.'**
  String get kitchAllergyDirEmptyMsg;

  /// No description provided for @kitchPresentTodayBadge.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt hôm nay'**
  String get kitchPresentTodayBadge;

  /// No description provided for @kitchClassRecordBadge.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ lớp'**
  String get kitchClassRecordBadge;

  /// No description provided for @kitchAllergyInstruction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ dẫn cần thiết ({allergen}): {note}'**
  String kitchAllergyInstruction(Object allergen, Object note);

  /// No description provided for @kitchMedicalNoteLine.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý bệnh lý: {note}'**
  String kitchMedicalNoteLine(Object note);

  /// No description provided for @kitchClassPresentCount.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt: {present}/{enrolled}'**
  String kitchClassPresentCount(Object present, Object enrolled);

  /// No description provided for @kitchClassAbsentSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Nghỉ: {count}'**
  String kitchClassAbsentSuffix(Object count);

  /// No description provided for @kitchClassUnmarkedSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · Chưa ĐD: {count}'**
  String kitchClassUnmarkedSuffix(Object count);

  /// No description provided for @kitchRecommendedServings.
  ///
  /// In vi, this message translates to:
  /// **'Khuyến nghị: {count} suất'**
  String kitchRecommendedServings(Object count);

  /// No description provided for @kitchAllergyPortionsUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ suất dị ứng'**
  String get kitchAllergyPortionsUnknown;

  /// No description provided for @kitchRegularPortions.
  ///
  /// In vi, this message translates to:
  /// **'Suất thường: {count}'**
  String kitchRegularPortions(Object count);

  /// No description provided for @kitchSpecialPortions.
  ///
  /// In vi, this message translates to:
  /// **'Suất đặc biệt: {count}'**
  String kitchSpecialPortions(Object count);

  /// No description provided for @kitchCookedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu: {count}'**
  String kitchCookedChip(Object count);

  /// No description provided for @kitchDeliveredChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao: {count}'**
  String kitchDeliveredChip(Object count);

  /// No description provided for @kitchReceivedChip.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận: {count}'**
  String kitchReceivedChip(Object count);

  /// No description provided for @kitchDeliveredAtTime.
  ///
  /// In vi, this message translates to:
  /// **'Giao lớp lúc {time}'**
  String kitchDeliveredAtTime(Object time);

  /// No description provided for @kitchReceivedAtTime.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận lúc {time}'**
  String kitchReceivedAtTime(Object time);

  /// No description provided for @kitchActionNoteLine.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú ({action}): {note}'**
  String kitchActionNoteLine(Object action, Object note);

  /// No description provided for @kitchClassAllergyFailMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu dị ứng của lớp này — KHÔNG suy diễn là không có dị ứng.'**
  String get kitchClassAllergyFailMsg;

  /// No description provided for @kitchSeparateTraysNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý khay riêng cho {count} học sinh'**
  String kitchSeparateTraysNote(Object count);

  /// No description provided for @kitchExcludeAllergensLine.
  ///
  /// In vi, this message translates to:
  /// **'Loại trừ: {allergens}'**
  String kitchExcludeAllergensLine(Object allergens);

  /// No description provided for @kitchMedicalNoteInline.
  ///
  /// In vi, this message translates to:
  /// **' · Bệnh lý: {note}'**
  String kitchMedicalNoteInline(Object note);

  /// No description provided for @kitchBtnCookedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu xong'**
  String get kitchBtnCookedDone;

  /// No description provided for @kitchBtnEditCooked.
  ///
  /// In vi, this message translates to:
  /// **'Sửa số nấu'**
  String get kitchBtnEditCooked;

  /// No description provided for @kitchBtnUpdateDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật giao lớp'**
  String get kitchBtnUpdateDelivery;

  /// No description provided for @kitchBtnDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Đã giao lớp'**
  String get kitchBtnDelivered;

  /// No description provided for @kitchStatusWaitingCook.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nấu'**
  String get kitchStatusWaitingCook;

  /// No description provided for @kitchStatusClassReceived.
  ///
  /// In vi, this message translates to:
  /// **'Lớp đã nhận'**
  String get kitchStatusClassReceived;

  /// No description provided for @kitchRecTableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu suất theo lớp ({count} lớp)'**
  String kitchRecTableTitle(Object count);

  /// No description provided for @kitchRecSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng kiểm thực 3 bước theo bữa'**
  String get kitchRecSafetyTitle;

  /// No description provided for @kitchRecSafetyChip.
  ///
  /// In vi, this message translates to:
  /// **'{meal}: {status}'**
  String kitchRecSafetyChip(Object meal, Object status);

  /// No description provided for @kitchAllergyConflictSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · {count} dị ứng'**
  String kitchAllergyConflictSuffix(Object count);

  /// No description provided for @kitchRecStockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Biến động kho trong ngày ({count} nguyên liệu)'**
  String kitchRecStockTitle(Object count);

  /// No description provided for @kitchMoveExport.
  ///
  /// In vi, this message translates to:
  /// **'Xuất {qty} {unit}'**
  String kitchMoveExport(Object qty, Object unit);

  /// No description provided for @kitchMoveReturn.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn {qty} {unit}'**
  String kitchMoveReturn(Object qty, Object unit);

  /// No description provided for @kitchMoveSpoil.
  ///
  /// In vi, this message translates to:
  /// **'Hủy {qty} {unit}'**
  String kitchMoveSpoil(Object qty, Object unit);

  /// No description provided for @kitchMoveAdjust.
  ///
  /// In vi, this message translates to:
  /// **'ĐC {qty} {unit}'**
  String kitchMoveAdjust(Object qty, Object unit);

  /// No description provided for @kitchColClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp'**
  String get kitchColClass;

  /// No description provided for @kitchColPlan.
  ///
  /// In vi, this message translates to:
  /// **'KH'**
  String get kitchColPlan;

  /// No description provided for @kitchColCook.
  ///
  /// In vi, this message translates to:
  /// **'Nấu'**
  String get kitchColCook;

  /// No description provided for @kitchColDeliver.
  ///
  /// In vi, this message translates to:
  /// **'Giao'**
  String get kitchColDeliver;

  /// No description provided for @kitchColReceive.
  ///
  /// In vi, this message translates to:
  /// **'Nhận'**
  String get kitchColReceive;

  /// No description provided for @kitchTimeCooked.
  ///
  /// In vi, this message translates to:
  /// **'Nấu {time}'**
  String kitchTimeCooked(Object time);

  /// No description provided for @kitchTimeDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Giao {time}'**
  String kitchTimeDelivered(Object time);

  /// No description provided for @kitchTimeReceived.
  ///
  /// In vi, this message translates to:
  /// **'Nhận {time}'**
  String kitchTimeReceived(Object time);

  /// No description provided for @kitchErrNonNegativePortions.
  ///
  /// In vi, this message translates to:
  /// **'Số suất phải là số nguyên không âm'**
  String get kitchErrNonNegativePortions;

  /// No description provided for @kitchErrDeliveryExceedsCooked.
  ///
  /// In vi, this message translates to:
  /// **'Số suất giao không thể vượt quá số suất đã nấu ({max})'**
  String kitchErrDeliveryExceedsCooked(Object max);

  /// No description provided for @kitchErrDeliveryDiffReason.
  ///
  /// In vi, this message translates to:
  /// **'Số suất giao khác số đã nấu; vui lòng nhập lý do'**
  String get kitchErrDeliveryDiffReason;

  /// No description provided for @kitchErrCookedDiffReason.
  ///
  /// In vi, this message translates to:
  /// **'Số suất nấu khác số điểm danh; vui lòng nhập lý do'**
  String get kitchErrCookedDiffReason;

  /// No description provided for @kitchSheetRecordDeliveryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận đã giao lớp'**
  String get kitchSheetRecordDeliveryTitle;

  /// No description provided for @kitchSheetRecordCookedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận đã nấu xong'**
  String get kitchSheetRecordCookedTitle;

  /// No description provided for @kitchHintCookedCount.
  ///
  /// In vi, this message translates to:
  /// **'Số suất đã nấu: {count} suất'**
  String kitchHintCookedCount(Object count);

  /// No description provided for @kitchHintRecommendedCount.
  ///
  /// In vi, this message translates to:
  /// **'Số suất khuyến nghị theo điểm danh: {count} suất'**
  String kitchHintRecommendedCount(Object count);

  /// No description provided for @kitchFieldActualDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Số suất thực giao *'**
  String get kitchFieldActualDelivered;

  /// No description provided for @kitchFieldActualCooked.
  ///
  /// In vi, this message translates to:
  /// **'Số suất thực nấu *'**
  String get kitchFieldActualCooked;

  /// No description provided for @kitchFieldVarianceNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú / Lý do chênh lệch'**
  String get kitchFieldVarianceNote;

  /// No description provided for @kitchFieldVarianceHint.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc nếu số suất khác kế hoạch'**
  String get kitchFieldVarianceHint;

  /// No description provided for @kitchBtnConfirmSave.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu'**
  String get kitchBtnConfirmSave;

  /// No description provided for @kitchErrCloseNonNegative.
  ///
  /// In vi, this message translates to:
  /// **'Số suất còn lại và số suất hủy phải là số nguyên không âm.'**
  String get kitchErrCloseNonNegative;

  /// No description provided for @kitchErrCloseSumMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Tổng suất còn lại + hủy phải bằng đúng {count} suất nấu chưa giao.'**
  String kitchErrCloseSumMismatch(Object count);

  /// No description provided for @kitchErrCloseVarianceNote.
  ///
  /// In vi, this message translates to:
  /// **'Có chênh lệch suất hoặc suất hủy; cần ghi rõ lý do trước khi chốt.'**
  String get kitchErrCloseVarianceNote;

  /// No description provided for @kitchSheetCloseRecTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chốt đối soát suất ăn cuối ngày'**
  String get kitchSheetCloseRecTitle;

  /// No description provided for @kitchCloseRecSummary.
  ///
  /// In vi, this message translates to:
  /// **'Nấu: {cooked} · Giao: {delivered} · Nhận: {received} · Chưa giao: {undelivered} suất'**
  String kitchCloseRecSummary(Object cooked, Object delivered, Object received, Object undelivered);

  /// No description provided for @kitchCloseLockAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa dữ liệu sau khi chốt sổ'**
  String get kitchCloseLockAlertTitle;

  /// No description provided for @kitchCloseLockAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi chốt sổ ngày {date}, bếp sẽ không thể chỉnh sửa số suất nấu/giao của ngày này.'**
  String kitchCloseLockAlertMsg(Object date);

  /// No description provided for @kitchFieldLeftoverPortions.
  ///
  /// In vi, this message translates to:
  /// **'Suất còn lại'**
  String get kitchFieldLeftoverPortions;

  /// No description provided for @kitchFieldDisposedPortions.
  ///
  /// In vi, this message translates to:
  /// **'Suất đã hủy'**
  String get kitchFieldDisposedPortions;

  /// No description provided for @kitchFieldVarianceExplainReq.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú giải trình chênh lệch *'**
  String get kitchFieldVarianceExplainReq;

  /// No description provided for @kitchFieldEndOfDayNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cuối ngày'**
  String get kitchFieldEndOfDayNote;

  /// No description provided for @kitchSlideToCloseRec.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để chốt đối soát cuối ngày'**
  String get kitchSlideToCloseRec;

  /// No description provided for @kitchSlideConfirmedRec.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt đối soát'**
  String get kitchSlideConfirmedRec;

  /// No description provided for @kitchBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng suất ăn theo lớp · {date}'**
  String kitchBreakdownTitle(Object date);

  /// No description provided for @kitchBreakdownSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tách suất đã chốt điểm danh, suất dự kiến và khay dị ứng có mặt theo từng lớp.'**
  String get kitchBreakdownSubtitle;

  /// No description provided for @kitchStatTotalCooked.
  ///
  /// In vi, this message translates to:
  /// **'Tổng nấu'**
  String get kitchStatTotalCooked;

  /// No description provided for @kitchClosedEndOfDayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt sổ cuối ngày'**
  String get kitchClosedEndOfDayTitle;

  /// No description provided for @kitchClosedBreakdownMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm chốt: {time} · Còn lại: {leftover} · Hủy: {disposed}'**
  String kitchClosedBreakdownMsg(Object time, Object leftover, Object disposed);

  /// No description provided for @kitchSpecialDietIncompleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ dữ liệu suất đặc biệt'**
  String get kitchSpecialDietIncompleteTitle;

  /// No description provided for @kitchBreakdownEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu suất ăn theo lớp'**
  String get kitchBreakdownEmpty;

  /// No description provided for @kitchChipPlan.
  ///
  /// In vi, this message translates to:
  /// **'KH: {count}'**
  String kitchChipPlan(Object count);

  /// No description provided for @kitchChipCook.
  ///
  /// In vi, this message translates to:
  /// **'Nấu: {value}'**
  String kitchChipCook(Object value);

  /// No description provided for @kitchChipDeliver.
  ///
  /// In vi, this message translates to:
  /// **'Giao: {value}'**
  String kitchChipDeliver(Object value);

  /// No description provided for @kitchChipReceive.
  ///
  /// In vi, this message translates to:
  /// **'Nhận: {value}'**
  String kitchChipReceive(Object value);

  /// No description provided for @kitchAllergyAbsentTodayNote.
  ///
  /// In vi, this message translates to:
  /// **'Lớp có {count} bé thuộc hồ sơ dị ứng (hôm nay không có mặt trong danh sách điểm danh).'**
  String kitchAllergyAbsentTodayNote(Object count);

  /// No description provided for @kitchDeliveredColonTime.
  ///
  /// In vi, this message translates to:
  /// **'Giao lớp: {time}'**
  String kitchDeliveredColonTime(Object time);

  /// No description provided for @kitchClassConfirmedColonTime.
  ///
  /// In vi, this message translates to:
  /// **'Lớp xác nhận: {time}'**
  String kitchClassConfirmedColonTime(Object time);

  /// No description provided for @kitchRecordHistoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử ghi nhận:'**
  String get kitchRecordHistoryLabel;

  /// No description provided for @kitchHistoryBulletPortions.
  ///
  /// In vi, this message translates to:
  /// **'• {action}: {count} suất'**
  String kitchHistoryBulletPortions(Object action, Object count);

  /// No description provided for @kitchNoAgeGroup.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gắn độ tuổi'**
  String get kitchNoAgeGroup;

  /// No description provided for @kitchDishDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{category} · Định lượng {grams}g/suất'**
  String kitchDishDetailSubtitle(Object category, Object grams);

  /// No description provided for @kitchNutritionPerServingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị dinh dưỡng (1 khẩu phần)'**
  String get kitchNutritionPerServingTitle;

  /// No description provided for @kitchNoNutritionData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu dinh dưỡng'**
  String get kitchNoNutritionData;

  /// No description provided for @kitchMacroProtein.
  ///
  /// In vi, this message translates to:
  /// **'Đạm {value}g'**
  String kitchMacroProtein(Object value);

  /// No description provided for @kitchMacroFat.
  ///
  /// In vi, this message translates to:
  /// **'Béo {value}g'**
  String kitchMacroFat(Object value);

  /// No description provided for @kitchMacroCarbs.
  ///
  /// In vi, this message translates to:
  /// **'Bột {value}g'**
  String kitchMacroCarbs(Object value);

  /// No description provided for @kitchAllergenWarningTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị nguyên'**
  String get kitchAllergenWarningTitle;

  /// No description provided for @kitchNoMajorAllergens.
  ///
  /// In vi, this message translates to:
  /// **'Không khai báo dị nguyên chính.'**
  String get kitchNoMajorAllergens;

  /// No description provided for @kitchDishIngredientsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thành phần nguyên liệu ({count})'**
  String kitchDishIngredientsTitle(Object count);

  /// No description provided for @kitchNoIngredientsDeclared.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khai báo định mức nguyên liệu.'**
  String get kitchNoIngredientsDeclared;

  /// No description provided for @kitchRecipeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn chế biến'**
  String get kitchRecipeTitle;

  /// No description provided for @kitchNoRecipeYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật công thức chế biến.'**
  String get kitchNoRecipeYet;

  /// No description provided for @kitchErrDishNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên món ăn'**
  String get kitchErrDishNameRequired;

  /// No description provided for @kitchAddDishTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm món ăn mới'**
  String get kitchAddDishTitle;

  /// No description provided for @kitchEditDishTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa món ăn'**
  String get kitchEditDishTitle;

  /// No description provided for @kitchFieldDishName.
  ///
  /// In vi, this message translates to:
  /// **'Tên món ăn *'**
  String get kitchFieldDishName;

  /// No description provided for @kitchFieldDishCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm món'**
  String get kitchFieldDishCategory;

  /// No description provided for @kitchFieldCalories.
  ///
  /// In vi, this message translates to:
  /// **'Năng lượng (kcal)'**
  String get kitchFieldCalories;

  /// No description provided for @kitchFieldServingSize.
  ///
  /// In vi, this message translates to:
  /// **'Khẩu phần (g)'**
  String get kitchFieldServingSize;

  /// No description provided for @kitchFieldProtein.
  ///
  /// In vi, this message translates to:
  /// **'Đạm (g)'**
  String get kitchFieldProtein;

  /// No description provided for @kitchFieldFat.
  ///
  /// In vi, this message translates to:
  /// **'Béo (g)'**
  String get kitchFieldFat;

  /// No description provided for @kitchFieldCarbs.
  ///
  /// In vi, this message translates to:
  /// **'Tinh bột (g)'**
  String get kitchFieldCarbs;

  /// No description provided for @kitchFieldDishAllergens.
  ///
  /// In vi, this message translates to:
  /// **'Dị nguyên có trong món (chọn để tự cảnh báo)'**
  String get kitchFieldDishAllergens;

  /// No description provided for @kitchFieldRecipeNotes.
  ///
  /// In vi, this message translates to:
  /// **'Cách chế biến / ghi chú'**
  String get kitchFieldRecipeNotes;

  /// No description provided for @kitchBtnSaveDish.
  ///
  /// In vi, this message translates to:
  /// **'Lưu món ăn'**
  String get kitchBtnSaveDish;

  /// No description provided for @kitchSearchDishesHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm món ăn...'**
  String get kitchSearchDishesHint;

  /// No description provided for @kitchDishesFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy món ăn phù hợp'**
  String get kitchDishesFilterEmptyTitle;

  /// No description provided for @kitchDishesFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử xóa từ khóa hoặc đổi nhóm món để xem toàn bộ danh mục.'**
  String get kitchDishesFilterEmptyMsg;

  /// No description provided for @kitchDishesEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có món ăn trong danh mục'**
  String get kitchDishesEmptyTitle;

  /// No description provided for @kitchDishCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{category} · {grams}g/suất'**
  String kitchDishCardSubtitle(Object category, Object grams);

  /// No description provided for @kitchDishIngCountSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · {count} nguyên liệu'**
  String kitchDishIngCountSuffix(Object count);

  /// No description provided for @kitchDeleteDishConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa món \"{name}\"?'**
  String kitchDeleteDishConfirmTitle(Object name);

  /// No description provided for @kitchDeleteDishConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Nếu món đã nằm trong thực đơn cũ, hệ thống sẽ chuyển sang ngừng sử dụng để giữ lịch sử dị ứng.'**
  String get kitchDeleteDishConfirmMsg;

  /// No description provided for @kitchDailyCaloriesChip.
  ///
  /// In vi, this message translates to:
  /// **'Năng lượng ngày: {value}'**
  String kitchDailyCaloriesChip(Object value);

  /// No description provided for @kitchDayAllergyWarningsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng trong ngày ({count})'**
  String kitchDayAllergyWarningsTitle(Object count);

  /// No description provided for @kitchDayAllergyWarningLine.
  ///
  /// In vi, this message translates to:
  /// **'• {student}: dị ứng {allergen} ({severity}) — món \"{dish}\"'**
  String kitchDayAllergyWarningLine(Object student, Object allergen, Object severity, Object dish);

  /// No description provided for @kitchMealBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Bữa sáng'**
  String get kitchMealBreakfast;

  /// No description provided for @kitchMealBreakfastItems.
  ///
  /// In vi, this message translates to:
  /// **'Món sáng'**
  String get kitchMealBreakfastItems;

  /// No description provided for @kitchMealMorningSnackItems.
  ///
  /// In vi, this message translates to:
  /// **'Món phụ sáng'**
  String get kitchMealMorningSnackItems;

  /// No description provided for @kitchMealLunch4Groups.
  ///
  /// In vi, this message translates to:
  /// **'Bữa trưa (4 nhóm món)'**
  String get kitchMealLunch4Groups;

  /// No description provided for @kitchDishMainCourse.
  ///
  /// In vi, this message translates to:
  /// **'Món mặn chính'**
  String get kitchDishMainCourse;

  /// No description provided for @kitchDishStirFry.
  ///
  /// In vi, this message translates to:
  /// **'Món xào / Rau'**
  String get kitchDishStirFry;

  /// No description provided for @kitchDishSoup.
  ///
  /// In vi, this message translates to:
  /// **'Món canh'**
  String get kitchDishSoup;

  /// No description provided for @kitchDishDessert.
  ///
  /// In vi, this message translates to:
  /// **'Tráng miệng'**
  String get kitchDishDessert;

  /// No description provided for @kitchMealAfternoonSnack.
  ///
  /// In vi, this message translates to:
  /// **'Xế chiều'**
  String get kitchMealAfternoonSnack;

  /// No description provided for @kitchMealAfternoonSnackItems.
  ///
  /// In vi, this message translates to:
  /// **'Món xế chiều'**
  String get kitchMealAfternoonSnackItems;

  /// No description provided for @kitchNutritionExclusionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú dinh dưỡng & loại trừ dị nguyên'**
  String get kitchNutritionExclusionsTitle;

  /// No description provided for @kitchMealNoteLine.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bữa: {note}'**
  String kitchMealNoteLine(Object note);

  /// No description provided for @kitchCloneMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép thực đơn tuần {week}'**
  String kitchCloneMenuTitle(Object week);

  /// No description provided for @kitchCloneMenuSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {className} · Tạo bản nháp mới và tự động quét dị ứng lớp đích.'**
  String kitchCloneMenuSubtitle(Object className);

  /// No description provided for @kitchFieldTargetClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học đích *'**
  String get kitchFieldTargetClass;

  /// No description provided for @kitchBtnPickWeek.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tuần'**
  String get kitchBtnPickWeek;

  /// No description provided for @kitchBtnCloneMenu.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép thực đơn'**
  String get kitchBtnCloneMenu;

  /// No description provided for @kitchErrMenuNoDish.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ít nhất một món ăn cho thực đơn.'**
  String get kitchErrMenuNoDish;

  /// No description provided for @kitchCreateMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thực đơn tuần · {className}'**
  String kitchCreateMenuTitle(Object className);

  /// No description provided for @kitchEditMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thực đơn · {className}'**
  String kitchEditMenuTitle(Object className);

  /// No description provided for @kitchMenuMondayStart.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai bắt đầu: {date} (Tuần {week})'**
  String kitchMenuMondayStart(Object date, Object week);

  /// No description provided for @kitchBtnChangeWeek.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tuần'**
  String get kitchBtnChangeWeek;

  /// No description provided for @kitchFieldDietaryType.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ dinh dưỡng'**
  String get kitchFieldDietaryType;

  /// No description provided for @kitchDietStandard.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu chuẩn'**
  String get kitchDietStandard;

  /// No description provided for @kitchDietAllergyAdjusted.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh dị ứng'**
  String get kitchDietAllergyAdjusted;

  /// No description provided for @kitchDietMedical.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ bệnh lý'**
  String get kitchDietMedical;

  /// No description provided for @kitchDietCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh'**
  String get kitchDietCustom;

  /// No description provided for @kitchSlotLunchMain.
  ///
  /// In vi, this message translates to:
  /// **'Trưa · Món mặn chính'**
  String get kitchSlotLunchMain;

  /// No description provided for @kitchSlotLunchStirFry.
  ///
  /// In vi, this message translates to:
  /// **'Trưa · Món xào / Rau'**
  String get kitchSlotLunchStirFry;

  /// No description provided for @kitchSlotLunchSoup.
  ///
  /// In vi, this message translates to:
  /// **'Trưa · Món canh'**
  String get kitchSlotLunchSoup;

  /// No description provided for @kitchSlotLunchDessert.
  ///
  /// In vi, this message translates to:
  /// **'Trưa · Tráng miệng'**
  String get kitchSlotLunchDessert;

  /// No description provided for @kitchFieldMedicalAllergyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú y tế / dị ứng'**
  String get kitchFieldMedicalAllergyNote;

  /// No description provided for @kitchBtnCheckAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm dị ứng'**
  String get kitchBtnCheckAllergies;

  /// No description provided for @kitchBtnSaveMenu.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thực đơn'**
  String get kitchBtnSaveMenu;

  /// No description provided for @kitchDropdownUnselected.
  ///
  /// In vi, this message translates to:
  /// **'— Chưa chọn —'**
  String get kitchDropdownUnselected;

  /// No description provided for @kitchApprovalNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú phê duyệt từ Ban Giám hiệu'**
  String get kitchApprovalNoteTitle;

  /// No description provided for @kitchLunchUnset.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật món trưa'**
  String get kitchLunchUnset;

  /// No description provided for @kitchLunchPreview.
  ///
  /// In vi, this message translates to:
  /// **'Trưa: {dishes}'**
  String kitchLunchPreview(Object dishes);

  /// No description provided for @kitchBtnClone.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get kitchBtnClone;

  /// No description provided for @kitchBtnSubmitForApproval.
  ///
  /// In vi, this message translates to:
  /// **'Gửi BGH duyệt'**
  String get kitchBtnSubmitForApproval;

  /// No description provided for @kitchDayShortMon.
  ///
  /// In vi, this message translates to:
  /// **'T2'**
  String get kitchDayShortMon;

  /// No description provided for @kitchDayShortTue.
  ///
  /// In vi, this message translates to:
  /// **'T3'**
  String get kitchDayShortTue;

  /// No description provided for @kitchDayShortWed.
  ///
  /// In vi, this message translates to:
  /// **'T4'**
  String get kitchDayShortWed;

  /// No description provided for @kitchDayShortThu.
  ///
  /// In vi, this message translates to:
  /// **'T5'**
  String get kitchDayShortThu;

  /// No description provided for @kitchDayShortFri.
  ///
  /// In vi, this message translates to:
  /// **'T6'**
  String get kitchDayShortFri;

  /// No description provided for @kitchDayShortSat.
  ///
  /// In vi, this message translates to:
  /// **'T7'**
  String get kitchDayShortSat;

  /// No description provided for @kitchDayShortFallback.
  ///
  /// In vi, this message translates to:
  /// **'NG'**
  String get kitchDayShortFallback;

  /// No description provided for @kitchSubmitMenuConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi Ban Giám hiệu duyệt?'**
  String get kitchSubmitMenuConfirmTitle;

  /// No description provided for @kitchSubmitMenuConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần {week} lớp {className} sẽ chuyển sang trạng thái chờ phê duyệt.'**
  String kitchSubmitMenuConfirmMsg(Object week, Object className);

  /// No description provided for @kitchBtnSendApproval.
  ///
  /// In vi, this message translates to:
  /// **'Gửi duyệt'**
  String get kitchBtnSendApproval;

  /// No description provided for @kitchLunchMainShort.
  ///
  /// In vi, this message translates to:
  /// **'Trưa chính'**
  String get kitchLunchMainShort;

  /// No description provided for @kitchLunchStirFryShort.
  ///
  /// In vi, this message translates to:
  /// **'Món xào'**
  String get kitchLunchStirFryShort;

  /// No description provided for @kitchLunchSoupShort.
  ///
  /// In vi, this message translates to:
  /// **'Canh trưa'**
  String get kitchLunchSoupShort;

  /// No description provided for @kitchViewDayDetailsBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết ngày'**
  String get kitchViewDayDetailsBtn;

  /// No description provided for @kitchStatClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get kitchStatClasses;

  /// No description provided for @kitchStatMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get kitchStatMenus;

  /// No description provided for @kitchStatDishes.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn'**
  String get kitchStatDishes;

  /// No description provided for @kitchAllergyCheckSafeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả kiểm tra dị ứng: An toàn (0 xung đột)'**
  String get kitchAllergyCheckSafeTitle;

  /// No description provided for @kitchAllergyCheckFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện {count} xung đột dị ứng'**
  String kitchAllergyCheckFoundTitle(Object count);

  /// No description provided for @kitchAllergyCheckSafeMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn phù hợp với danh sách dị ứng của lớp đang chọn.'**
  String get kitchAllergyCheckSafeMsg;

  /// No description provided for @kitchAllergyCheckFoundMsg.
  ///
  /// In vi, this message translates to:
  /// **'Cần điều chỉnh món ăn hoặc đánh dấu khay thay thế cho các bé sau.'**
  String get kitchAllergyCheckFoundMsg;

  /// No description provided for @kitchAllergyCheckLine.
  ///
  /// In vi, this message translates to:
  /// **'• {student}: dị ứng {allergen} ({severity}) — món \"{dish}\" ({day})'**
  String kitchAllergyCheckLine(Object student, Object allergen, Object severity, Object dish, Object day);

  /// No description provided for @kitchViewConflictsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xem danh sách xung đột'**
  String get kitchViewConflictsLabel;

  /// No description provided for @kitchBtnCreateWeeklyMenu.
  ///
  /// In vi, this message translates to:
  /// **'Tạo thực đơn tuần mới'**
  String get kitchBtnCreateWeeklyMenu;

  /// No description provided for @kitchNoMenusForClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp {className} chưa có thực đơn tuần nào.'**
  String kitchNoMenusForClass(Object className);

  /// No description provided for @kitchClassAllergyBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng lớp {className} ({count} học sinh)'**
  String kitchClassAllergyBannerTitle(Object className, Object count);

  /// No description provided for @kitchClassAllergyBannerGeneric.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} học sinh cần theo dõi chế độ ăn riêng.'**
  String kitchClassAllergyBannerGeneric(Object count);

  /// No description provided for @kitchClassAllergyBannerBlocked.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm dị nguyên cần loại trừ: {allergens}.'**
  String kitchClassAllergyBannerBlocked(Object allergens);

  /// No description provided for @kitchAllergyStudentsListLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách học sinh dị ứng'**
  String get kitchAllergyStudentsListLabel;

  /// No description provided for @kitchStat3StepPassed.
  ///
  /// In vi, this message translates to:
  /// **'Đạt 3 bước'**
  String get kitchStat3StepPassed;

  /// No description provided for @kitchStatSamples.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu lưu'**
  String get kitchStatSamples;

  /// No description provided for @kitchStatLocked24h.
  ///
  /// In vi, this message translates to:
  /// **'Khóa 24h'**
  String get kitchStatLocked24h;

  /// No description provided for @kitchPartialSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu ATTP/kho chưa tải đủ'**
  String get kitchPartialSafetyTitle;

  /// No description provided for @kitchPartialLoadListMsg.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được: {items}.'**
  String kitchPartialLoadListMsg(Object items);

  /// No description provided for @kitchKitchenHistoryFullBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bếp (kiểm thực · mẫu 24h · kho · đối soát)'**
  String get kitchKitchenHistoryFullBtn;

  /// No description provided for @kitchMissingPublishedMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu thực đơn công bố trong ngày'**
  String get kitchMissingPublishedMenuTitle;

  /// No description provided for @kitchMissingPublishedMenuMsg.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} lớp chưa có thực đơn công bố cho ngày này.'**
  String kitchMissingPublishedMenuMsg(Object count);

  /// No description provided for @kitchSampleLock24hTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa hủy mẫu trước 24 giờ'**
  String get kitchSampleLock24hTitle;

  /// No description provided for @kitchSampleLock24hMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hiện có {count} mẫu thức ăn đang trong thời hạn lưu mẫu bắt buộc 24 giờ; chỉ có thể niêm phong hoặc gửi xét nghiệm trước thời hạn.'**
  String kitchSampleLock24hMsg(Object count);

  /// No description provided for @kitchSafety3StepHeader.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm thực 3 bước theo bữa'**
  String get kitchSafety3StepHeader;

  /// No description provided for @kitchSampleLogHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sổ lưu mẫu thức ăn 24h ({count})'**
  String kitchSampleLogHeader(Object count);

  /// No description provided for @kitchAddSampleAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Lưu mẫu mới'**
  String get kitchAddSampleAction;

  /// No description provided for @kitchNoFoodSamplesMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mẫu thức ăn nào được ghi nhận.'**
  String get kitchNoFoodSamplesMsg;

  /// No description provided for @kitchNoPublishedDishesSub.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có món trong thực đơn công bố'**
  String get kitchNoPublishedDishesSub;

  /// No description provided for @kitchSafetyAll3Done.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất đủ 3 bước kiểm thực · Sẵn sàng chia suất'**
  String get kitchSafetyAll3Done;

  /// No description provided for @kitchStep1DoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'B1 · Nguyên liệu (Đạt)'**
  String get kitchStep1DoneTitle;

  /// No description provided for @kitchStep1TodoTitle.
  ///
  /// In vi, this message translates to:
  /// **'B1 · Nguyên liệu đầu vào'**
  String get kitchStep1TodoTitle;

  /// No description provided for @kitchStep1Sub.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn gốc, bao bì & cảm quan nguyên liệu tươi mới'**
  String get kitchStep1Sub;

  /// No description provided for @kitchTagInspect.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get kitchTagInspect;

  /// No description provided for @kitchTagLocked.
  ///
  /// In vi, this message translates to:
  /// **'Khóa'**
  String get kitchTagLocked;

  /// No description provided for @kitchStep2DoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'B2 · Chế biến (Đạt)'**
  String get kitchStep2DoneTitle;

  /// No description provided for @kitchStep2TodoTitle.
  ///
  /// In vi, this message translates to:
  /// **'B2 · Quá trình chế biến'**
  String get kitchStep2TodoTitle;

  /// No description provided for @kitchStep2Sub.
  ///
  /// In vi, this message translates to:
  /// **'Vệ sinh bếp, dụng cụ, tách sống-chín & nhiệt độ nấu'**
  String get kitchStep2Sub;

  /// No description provided for @kitchTagWaitS1.
  ///
  /// In vi, this message translates to:
  /// **'Chờ B1'**
  String get kitchTagWaitS1;

  /// No description provided for @kitchStep3DoneTitle.
  ///
  /// In vi, this message translates to:
  /// **'B3 · Chia suất (Đạt)'**
  String get kitchStep3DoneTitle;

  /// No description provided for @kitchStep3TodoTitle.
  ///
  /// In vi, this message translates to:
  /// **'B3 · Trước khi chia suất & ăn'**
  String get kitchStep3TodoTitle;

  /// No description provided for @kitchStep3Sub.
  ///
  /// In vi, this message translates to:
  /// **'Cảm quan món chín, khử khuẩn khay & đã lưu mẫu 24h'**
  String get kitchStep3Sub;

  /// No description provided for @kitchTagWaitS2.
  ///
  /// In vi, this message translates to:
  /// **'Chờ B2'**
  String get kitchTagWaitS2;

  /// No description provided for @kitchSafetyAllergyConflictTitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} xung đột dị ứng cần xử lý trước B3'**
  String kitchSafetyAllergyConflictTitle(Object count);

  /// No description provided for @kitchSafetyAllergyConflictMsg.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thực đơn {meal} và ghi nhận món thay thế cho bé dị ứng.'**
  String kitchSafetyAllergyConflictMsg(Object meal);

  /// No description provided for @kitchSampleStoredChip.
  ///
  /// In vi, this message translates to:
  /// **'Lưu: {time}'**
  String kitchSampleStoredChip(Object time);

  /// No description provided for @kitchSampleDisposeBtnReady.
  ///
  /// In vi, this message translates to:
  /// **'Hủy mẫu sau 24h / Xử lý'**
  String get kitchSampleDisposeBtnReady;

  /// No description provided for @kitchSampleDisposeBtnLocked.
  ///
  /// In vi, this message translates to:
  /// **'Niêm phong / Gửi xét nghiệm (khóa hủy 24h)'**
  String get kitchSampleDisposeBtnLocked;

  /// No description provided for @kitchCheckS1Source.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn gốc, hóa đơn & chứng từ nguyên liệu hợp lệ'**
  String get kitchCheckS1Source;

  /// No description provided for @kitchCheckS1Packaging.
  ///
  /// In vi, this message translates to:
  /// **'Bao bì nguyên vẹn, còn hạn sử dụng rõ ràng'**
  String get kitchCheckS1Packaging;

  /// No description provided for @kitchCheckS1Sensory.
  ///
  /// In vi, this message translates to:
  /// **'Cảm quan nguyên liệu tươi mới, không mùi lạ'**
  String get kitchCheckS1Sensory;

  /// No description provided for @kitchCheckS2Kitchen.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực chế biến sạch sẽ, sàn khô ráo'**
  String get kitchCheckS2Kitchen;

  /// No description provided for @kitchCheckS2Equipment.
  ///
  /// In vi, this message translates to:
  /// **'Dụng cụ, dao thớt vệ sinh đúng quy trình'**
  String get kitchCheckS2Equipment;

  /// No description provided for @kitchCheckS2Staff.
  ///
  /// In vi, this message translates to:
  /// **'Nhân viên bếp đủ bảo hộ, găng tay, tạp dề'**
  String get kitchCheckS2Staff;

  /// No description provided for @kitchCheckS2Separated.
  ///
  /// In vi, this message translates to:
  /// **'Phân tách nghiêm ngặt thực phẩm sống và chín'**
  String get kitchCheckS2Separated;

  /// No description provided for @kitchCheckS2Cooking.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm soát nhiệt độ nấu chín kỹ đạt yêu cầu'**
  String get kitchCheckS2Cooking;

  /// No description provided for @kitchCheckS3Sensory.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn chín đều, màu sắc & mùi vị đạt chuẩn'**
  String get kitchCheckS3Sensory;

  /// No description provided for @kitchCheckS3Utensils.
  ///
  /// In vi, this message translates to:
  /// **'Khay, thìa, bát chia suất sạch và đã khử khuẩn'**
  String get kitchCheckS3Utensils;

  /// No description provided for @kitchStep1FullTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bước 1 · Nguyên liệu đầu vào'**
  String get kitchStep1FullTitle;

  /// No description provided for @kitchStep2FullTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bước 2 · Quá trình chế biến'**
  String get kitchStep2FullTitle;

  /// No description provided for @kitchStep3FullTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bước 3 · Trước khi chia suất & ăn'**
  String get kitchStep3FullTitle;

  /// No description provided for @kitchErrSafetyFailedNoteReq.
  ///
  /// In vi, this message translates to:
  /// **'Có mục chưa đạt; bắt buộc nhập ghi chú xử lý'**
  String get kitchErrSafetyFailedNoteReq;

  /// No description provided for @kitchStep3SampleReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều kiện lưu mẫu trước Bước 3'**
  String get kitchStep3SampleReqTitle;

  /// No description provided for @kitchStep3SampleReqMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống yêu cầu đã lưu mẫu đủ các món trong thực đơn bữa này trước khi xác nhận đạt Bước 3.'**
  String get kitchStep3SampleReqMsg;

  /// No description provided for @kitchFieldSafetyNoteOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú kiểm thực (không bắt buộc)'**
  String get kitchFieldSafetyNoteOptional;

  /// No description provided for @kitchFieldSafetyNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú xử lý mục chưa đạt *'**
  String get kitchFieldSafetyNoteRequired;

  /// No description provided for @kitchBtnConfirmStepPass.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đạt Bước {step}'**
  String kitchBtnConfirmStepPass(Object step);

  /// No description provided for @kitchBtnRecordHeld.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận tạm giữ (chưa đạt)'**
  String get kitchBtnRecordHeld;

  /// No description provided for @kitchErrSampleFieldsReq.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ mã mẫu, tên món và tủ bảo quản.'**
  String get kitchErrSampleFieldsReq;

  /// No description provided for @kitchErrSampleMinWeight.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu đặc tối thiểu 100 g, mẫu lỏng tối thiểu 150 ml.'**
  String get kitchErrSampleMinWeight;

  /// No description provided for @kitchErrSampleTempRange.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệt độ tủ lưu mẫu phải trong khoảng 2–8°C.'**
  String get kitchErrSampleTempRange;

  /// No description provided for @kitchCreateSampleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu thức ăn 24 giờ'**
  String get kitchCreateSampleTitle;

  /// No description provided for @kitchFieldMealRequired.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn *'**
  String get kitchFieldMealRequired;

  /// No description provided for @kitchFieldSampleCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã mẫu *'**
  String get kitchFieldSampleCode;

  /// No description provided for @kitchFieldSampleDishName.
  ///
  /// In vi, this message translates to:
  /// **'Tên món lưu mẫu *'**
  String get kitchFieldSampleDishName;

  /// No description provided for @kitchFieldSampleVolume.
  ///
  /// In vi, this message translates to:
  /// **'Thể tích (≥150ml)'**
  String get kitchFieldSampleVolume;

  /// No description provided for @kitchFieldSampleWeight.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng (≥100g)'**
  String get kitchFieldSampleWeight;

  /// No description provided for @kitchFieldSampleTemp.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệt độ (2-8°C)'**
  String get kitchFieldSampleTemp;

  /// No description provided for @kitchFieldSampleFridge.
  ///
  /// In vi, this message translates to:
  /// **'Tủ lưu mẫu *'**
  String get kitchFieldSampleFridge;

  /// No description provided for @kitchFieldSensoryNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cảm quan'**
  String get kitchFieldSensoryNote;

  /// No description provided for @kitchBtnSaveSample24h.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu 24h'**
  String get kitchBtnSaveSample24h;

  /// No description provided for @kitchErrSampleIncidentReason.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do sự cố khi niêm phong hoặc gửi xét nghiệm.'**
  String get kitchErrSampleIncidentReason;

  /// No description provided for @kitchDisposeSampleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý mẫu · {dishName}'**
  String kitchDisposeSampleTitle(Object dishName);

  /// No description provided for @kitchDisposeSampleSub.
  ///
  /// In vi, this message translates to:
  /// **'Mã {code} · Lưu lúc {time}'**
  String kitchDisposeSampleSub(Object code, Object time);

  /// No description provided for @kitchDisposeSampleLockedBanner.
  ///
  /// In vi, this message translates to:
  /// **'{remaining}. Hệ thống khóa hủy mẫu thường trước 24 giờ; chỉ cho phép niêm phong kiểm tra hoặc gửi xét nghiệm khi nghi ngờ sự cố ATTP.'**
  String kitchDisposeSampleLockedBanner(Object remaining);

  /// No description provided for @kitchSampleOptDisposeNormal.
  ///
  /// In vi, this message translates to:
  /// **'Hủy thường (sau 24h)'**
  String get kitchSampleOptDisposeNormal;

  /// No description provided for @kitchSampleOptSeal.
  ///
  /// In vi, this message translates to:
  /// **'Niêm phong kiểm tra'**
  String get kitchSampleOptSeal;

  /// No description provided for @kitchSampleOptLab.
  ///
  /// In vi, this message translates to:
  /// **'Gửi xét nghiệm ATTP'**
  String get kitchSampleOptLab;

  /// No description provided for @kitchFieldSampleDisposeNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú hủy mẫu'**
  String get kitchFieldSampleDisposeNote;

  /// No description provided for @kitchFieldSampleSealReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do sự cố / niêm phong *'**
  String get kitchFieldSampleSealReason;

  /// No description provided for @kitchBtnConfirmDispose24h.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hủy mẫu sau 24h'**
  String get kitchBtnConfirmDispose24h;

  /// No description provided for @kitchBtnConfirmUpdateSample.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận cập nhật mẫu'**
  String get kitchBtnConfirmUpdateSample;

  /// No description provided for @kitchStatLots.
  ///
  /// In vi, this message translates to:
  /// **'Lô tồn'**
  String get kitchStatLots;

  /// No description provided for @kitchStatAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get kitchStatAlerts;

  /// No description provided for @kitchStatIngredients.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu'**
  String get kitchStatIngredients;

  /// No description provided for @kitchPartialInventoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu kho/ATTP chưa tải đủ'**
  String get kitchPartialInventoryTitle;

  /// No description provided for @kitchBtnImportStock.
  ///
  /// In vi, this message translates to:
  /// **'Nhập kho'**
  String get kitchBtnImportStock;

  /// No description provided for @kitchBtnExportFefo.
  ///
  /// In vi, this message translates to:
  /// **'Xuất bếp FEFO'**
  String get kitchBtnExportFefo;

  /// No description provided for @kitchBtnAddIngredient.
  ///
  /// In vi, this message translates to:
  /// **'+ Nguyên liệu'**
  String get kitchBtnAddIngredient;

  /// No description provided for @kitchSearchInventoryHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm nguyên liệu, mã hoặc nhà cung cấp...'**
  String get kitchSearchInventoryHint;

  /// No description provided for @kitchInventoryLotsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách lô tồn kho ({count})'**
  String kitchInventoryLotsHeader(Object count);

  /// No description provided for @kitchInvFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nguyên liệu phù hợp'**
  String get kitchInvFilterEmptyTitle;

  /// No description provided for @kitchInvFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử xóa từ khóa hoặc chọn lại bộ lọc kho.'**
  String get kitchInvFilterEmptyMsg;

  /// No description provided for @kitchInvEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lô nguyên liệu nào trong kho'**
  String get kitchInvEmptyTitle;

  /// No description provided for @kitchZeroLotLowStockSub.
  ///
  /// In vi, this message translates to:
  /// **'Còn {current} {unit} (ngưỡng {min}) · Chưa có lô tồn'**
  String kitchZeroLotLowStockSub(Object current, Object unit, Object min);

  /// No description provided for @kitchFilterLowStock.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết'**
  String get kitchFilterLowStock;

  /// No description provided for @kitchFilterExpiring.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết hạn'**
  String get kitchFilterExpiring;

  /// No description provided for @kitchFilterExpired.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn'**
  String get kitchFilterExpired;

  /// No description provided for @kitchKitchenHistoryCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bếp'**
  String get kitchKitchenHistoryCardTitle;

  /// No description provided for @kitchKitchenHistoryCardSub.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu phiếu xuất/nhập kho, sổ kiểm thực 3 bước, mẫu lưu 24h & đối soát ngày'**
  String get kitchKitchenHistoryCardSub;

  /// No description provided for @kitchAlertExpiredLots.
  ///
  /// In vi, this message translates to:
  /// **'{count} lô hết hạn'**
  String kitchAlertExpiredLots(Object count);

  /// No description provided for @kitchAlertExpiringLots.
  ///
  /// In vi, this message translates to:
  /// **'{count} lô cận date'**
  String kitchAlertExpiringLots(Object count);

  /// No description provided for @kitchAlertLowStockCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} nguyên liệu tồn thấp'**
  String kitchAlertLowStockCount(Object count);

  /// No description provided for @kitchAlertLowStockBullet.
  ///
  /// In vi, this message translates to:
  /// **'• {name}: còn {current} {unit} (ngưỡng {min})'**
  String kitchAlertLowStockBullet(Object name, Object current, Object unit, Object min);

  /// No description provided for @kitchFefoAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo kho FEFO ({count})'**
  String kitchFefoAlertsTitle(Object count);

  /// No description provided for @kitchViewLowStockLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xem nguyên liệu tồn thấp'**
  String get kitchViewLowStockLabel;

  /// No description provided for @kitchLotBatchExpiry.
  ///
  /// In vi, this message translates to:
  /// **'Lô {batch} · HSD: {expiry}'**
  String kitchLotBatchExpiry(Object batch, Object expiry);

  /// No description provided for @kitchLotStockQty.
  ///
  /// In vi, this message translates to:
  /// **'Tồn kho: {qty} {unit}'**
  String kitchLotStockQty(Object qty, Object unit);

  /// No description provided for @kitchLotSupplierSuffix.
  ///
  /// In vi, this message translates to:
  /// **' · NCC: {supplier}'**
  String kitchLotSupplierSuffix(Object supplier);

  /// No description provided for @kitchBtnReturnLot.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn trả kho'**
  String get kitchBtnReturnLot;

  /// No description provided for @kitchBtnDisposeLot.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lô'**
  String get kitchBtnDisposeLot;

  /// No description provided for @kitchStdUnitColon.
  ///
  /// In vi, this message translates to:
  /// **'ĐVT chuẩn: {unit}'**
  String kitchStdUnitColon(Object unit);

  /// No description provided for @kitchCurrentStockChip.
  ///
  /// In vi, this message translates to:
  /// **'Tồn hiện tại: {qty} {unit}'**
  String kitchCurrentStockChip(Object qty, Object unit);

  /// No description provided for @kitchMinStockChip.
  ///
  /// In vi, this message translates to:
  /// **'Ngưỡng cảnh báo: {qty} {unit}'**
  String kitchMinStockChip(Object qty, Object unit);

  /// No description provided for @kitchUnitMismatchDetailMsg.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} lô có đơn vị tính khác với ĐVT chuẩn ({unit}). Tổng tồn ở trên chỉ cộng các lô cùng đơn vị.'**
  String kitchUnitMismatchDetailMsg(Object count, Object unit);

  /// No description provided for @kitchIngredientLotsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Các lô hàng trong kho ({count})'**
  String kitchIngredientLotsHeader(Object count);

  /// No description provided for @kitchIngredientNoLotsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có lô hàng tồn kho nào (không hiển thị hạn sử dụng giả định).'**
  String get kitchIngredientNoLotsMsg;

  /// No description provided for @kitchRecentTxHeader.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch kho gần đây ({count})'**
  String kitchRecentTxHeader(Object count);

  /// No description provided for @kitchNoRecentTxMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch gần đây cho nguyên liệu này.'**
  String get kitchNoRecentTxMsg;

  /// No description provided for @kitchLotDetailSub.
  ///
  /// In vi, this message translates to:
  /// **'HSD: {expiry} · Tồn: {qty} {unit}'**
  String kitchLotDetailSub(Object expiry, Object qty, Object unit);

  /// No description provided for @kitchUnitPriceChip.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giá: {price}'**
  String kitchUnitPriceChip(Object price);

  /// No description provided for @kitchLocationChip.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí: {location}'**
  String kitchLocationChip(Object location);

  /// No description provided for @kitchUpdatedAtColon.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật: {time}'**
  String kitchUpdatedAtColon(Object time);

  /// No description provided for @kitchErrIngredientNameReq.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên nguyên liệu'**
  String get kitchErrIngredientNameReq;

  /// No description provided for @kitchCreateIngredientTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nguyên liệu mới'**
  String get kitchCreateIngredientTitle;

  /// No description provided for @kitchFieldIngredientName.
  ///
  /// In vi, this message translates to:
  /// **'Tên nguyên liệu *'**
  String get kitchFieldIngredientName;

  /// No description provided for @kitchFieldIngredientCat.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm nguyên liệu'**
  String get kitchFieldIngredientCat;

  /// No description provided for @kitchFieldMinStockAlert.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo tồn thấp'**
  String get kitchFieldMinStockAlert;

  /// No description provided for @kitchFieldDescSpec.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả / quy cách'**
  String get kitchFieldDescSpec;

  /// No description provided for @kitchBtnSaveIngredient.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nguyên liệu'**
  String get kitchBtnSaveIngredient;

  /// No description provided for @kitchErrImportInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn nguyên liệu, số lượng > 0, nhà cung cấp và vị trí bảo quản.'**
  String get kitchErrImportInvalid;

  /// No description provided for @kitchImportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập kho nguyên liệu'**
  String get kitchImportTitle;

  /// No description provided for @kitchFieldIngredientReq.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu *'**
  String get kitchFieldIngredientReq;

  /// No description provided for @kitchFieldImportQty.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng nhập *'**
  String get kitchFieldImportQty;

  /// No description provided for @kitchExpiryDateColon.
  ///
  /// In vi, this message translates to:
  /// **'Hạn sử dụng: {date}'**
  String kitchExpiryDateColon(Object date);

  /// No description provided for @kitchFieldSelectSupplier.
  ///
  /// In vi, this message translates to:
  /// **'Chọn NCC có sẵn'**
  String get kitchFieldSelectSupplier;

  /// No description provided for @kitchDropdownEnterSupplierBelow.
  ///
  /// In vi, this message translates to:
  /// **'— Nhập tên NCC bên dưới —'**
  String get kitchDropdownEnterSupplierBelow;

  /// No description provided for @kitchFieldSupplierNameReq.
  ///
  /// In vi, this message translates to:
  /// **'Tên nhà cung cấp *'**
  String get kitchFieldSupplierNameReq;

  /// No description provided for @kitchFieldStorageLocReq.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí bảo quản *'**
  String get kitchFieldStorageLocReq;

  /// No description provided for @kitchFieldBatchOptional.
  ///
  /// In vi, this message translates to:
  /// **'Số lô (để trống hệ thống tự sinh)'**
  String get kitchFieldBatchOptional;

  /// No description provided for @kitchBtnConfirmImport.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhập kho'**
  String get kitchBtnConfirmImport;

  /// No description provided for @kitchErrExportInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn nguyên liệu và số lượng xuất lớn hơn 0.'**
  String get kitchErrExportInvalid;

  /// No description provided for @kitchExportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất bếp theo FEFO'**
  String get kitchExportTitle;

  /// No description provided for @kitchExportSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tự động ưu tiên trừ các lô còn hạn có ngày hết hạn sớm nhất.'**
  String get kitchExportSubtitle;

  /// No description provided for @kitchFieldExportIngredient.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu xuất *'**
  String get kitchFieldExportIngredient;

  /// No description provided for @kitchExportAvailLine.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tính: {unit} · Tồn khả dụng: {qty} {unit}'**
  String kitchExportAvailLine(Object unit, Object qty);

  /// No description provided for @kitchFieldExportQty.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng xuất *'**
  String get kitchFieldExportQty;

  /// No description provided for @kitchFieldExportQtyUnit.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng xuất ({unit}) *'**
  String kitchFieldExportQtyUnit(Object unit);

  /// No description provided for @kitchFieldMeal.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn'**
  String get kitchFieldMeal;

  /// No description provided for @kitchMealGeneralAllDay.
  ///
  /// In vi, this message translates to:
  /// **'Chung cả ngày'**
  String get kitchMealGeneralAllDay;

  /// No description provided for @kitchFieldExportReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do xuất kho'**
  String get kitchFieldExportReason;

  /// No description provided for @kitchBtnConfirmExportFefo.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận xuất FEFO'**
  String get kitchBtnConfirmExportFefo;

  /// No description provided for @kitchErrReturnSourceReq.
  ///
  /// In vi, this message translates to:
  /// **'Cần chọn phiếu xuất nguồn hợp lệ của lô hàng này.'**
  String get kitchErrReturnSourceReq;

  /// No description provided for @kitchErrReturnRawSafeReq.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hoàn trả nguyên liệu chưa chế biến, còn nguyên trạng và ATTP.'**
  String get kitchErrReturnRawSafeReq;

  /// No description provided for @kitchErrReturnQtyPositive.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng hoàn trả phải lớn hơn 0.'**
  String get kitchErrReturnQtyPositive;

  /// No description provided for @kitchReturnLotTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn trả về lô · {name}'**
  String kitchReturnLotTitle(Object name);

  /// No description provided for @kitchReturnLotSub.
  ///
  /// In vi, this message translates to:
  /// **'Lô {batch} · Còn {qty} {unit}'**
  String kitchReturnLotSub(Object batch, Object qty, Object unit);

  /// No description provided for @kitchReturnNoSourceTx.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy phiếu xuất FEFO gần đây thuộc lô {batch} để đối chiếu hoàn trả.'**
  String kitchReturnNoSourceTx(Object batch);

  /// No description provided for @kitchFieldSourceExportTx.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu xuất nguồn *'**
  String get kitchFieldSourceExportTx;

  /// No description provided for @kitchExportTxOption.
  ///
  /// In vi, this message translates to:
  /// **'{time} · Xuất {qty} {unit}'**
  String kitchExportTxOption(Object time, Object qty, Object unit);

  /// No description provided for @kitchFieldReturnQty.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng hoàn trả *'**
  String get kitchFieldReturnQty;

  /// No description provided for @kitchCheckReturnRawSafe.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nguyên liệu chưa chế biến, còn nguyên trạng và bảo đảm ATTP'**
  String get kitchCheckReturnRawSafe;

  /// No description provided for @kitchFieldReturnReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn trả'**
  String get kitchFieldReturnReason;

  /// No description provided for @kitchBtnConfirmReturn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hoàn trả'**
  String get kitchBtnConfirmReturn;

  /// No description provided for @kitchDisposeLotConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lô {batch}?'**
  String kitchDisposeLotConfirmTitle(Object batch);

  /// No description provided for @kitchFieldDisposeReasonReq.
  ///
  /// In vi, this message translates to:
  /// **'Lý do xử lý hàng hết hạn / hư hỏng *'**
  String get kitchFieldDisposeReasonReq;

  /// No description provided for @kitchDisposeLotConfirmMsg.
  ///
  /// In vi, this message translates to:
  /// **'{name} · Tồn hiện tại: {qty} {unit}'**
  String kitchDisposeLotConfirmMsg(Object name, Object qty, Object unit);

  /// No description provided for @kitchBtnConfirmDisposeLot.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hủy lô'**
  String get kitchBtnConfirmDisposeLot;

  /// No description provided for @kitchHistorySheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bếp (chỉ đọc)'**
  String get kitchHistorySheetTitle;

  /// No description provided for @kitchHistorySheetSub.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu phiếu xuất/nhập kho, sổ kiểm thực 3 bước, sổ mẫu lưu 24h và đối soát ngày.'**
  String get kitchHistorySheetSub;

  /// No description provided for @kitchFilterExportShort.
  ///
  /// In vi, this message translates to:
  /// **'Xuất bếp'**
  String get kitchFilterExportShort;

  /// No description provided for @kitchFilterReturnShort.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn trả'**
  String get kitchFilterReturnShort;

  /// No description provided for @kitchFromDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get kitchFromDate;

  /// No description provided for @kitchFromDateValue.
  ///
  /// In vi, this message translates to:
  /// **'Từ {date}'**
  String kitchFromDateValue(Object date);

  /// No description provided for @kitchToDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get kitchToDate;

  /// No description provided for @kitchToDateValue.
  ///
  /// In vi, this message translates to:
  /// **'Đến {date}'**
  String kitchToDateValue(Object date);

  /// No description provided for @kitchClearDates.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ngày'**
  String get kitchClearDates;

  /// No description provided for @kitchHistoryTxFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch kho phù hợp bộ lọc'**
  String get kitchHistoryTxFilterEmptyTitle;

  /// No description provided for @kitchHistoryTxFilterEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử xóa loại phiếu hoặc khoảng ngày để xem toàn bộ lịch sử.'**
  String get kitchHistoryTxFilterEmptyMsg;

  /// No description provided for @kitchHistoryTxEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch kho nào'**
  String get kitchHistoryTxEmptyTitle;

  /// No description provided for @kitchHistoryTxEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các phiếu nhập, xuất FEFO, hoàn trả và hủy lô sẽ hiển thị tại đây.'**
  String get kitchHistoryTxEmptyMsg;

  /// No description provided for @kitchHistoryInspEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử sổ kiểm thực 3 bước'**
  String get kitchHistoryInspEmpty;

  /// No description provided for @kitchInspectorColon.
  ///
  /// In vi, this message translates to:
  /// **'Người kiểm: {name}'**
  String kitchInspectorColon(Object name);

  /// No description provided for @kitchStepShort.
  ///
  /// In vi, this message translates to:
  /// **'B{step}'**
  String kitchStepShort(Object step);

  /// No description provided for @kitchStepChipPass.
  ///
  /// In vi, this message translates to:
  /// **'{code}: Đạt'**
  String kitchStepChipPass(Object code);

  /// No description provided for @kitchStepChipFail.
  ///
  /// In vi, this message translates to:
  /// **'{code}: Chưa đạt'**
  String kitchStepChipFail(Object code);

  /// No description provided for @kitchStepChipNone.
  ///
  /// In vi, this message translates to:
  /// **'{code}: —'**
  String kitchStepChipNone(Object code);

  /// No description provided for @kitchHistorySampleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử mẫu lưu 24h'**
  String get kitchHistorySampleEmpty;

  /// No description provided for @kitchByPerson.
  ///
  /// In vi, this message translates to:
  /// **'Bởi {name}'**
  String kitchByPerson(Object name);

  /// No description provided for @kitchDisposedAtColon.
  ///
  /// In vi, this message translates to:
  /// **'Hủy/xử lý: {time}'**
  String kitchDisposedAtColon(Object time);

  /// No description provided for @kitchHistoryRecEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu đối soát cho ngày này'**
  String get kitchHistoryRecEmpty;

  /// No description provided for @kitchHistoryRecClosedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt sổ ngày {date}'**
  String kitchHistoryRecClosedTitle(Object date);

  /// No description provided for @kitchAtTimePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lúc {time} · '**
  String kitchAtTimePrefix(Object time);

  /// No description provided for @kitchHistoryRecClosedCounts.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại: {leftover} · Hủy: {disposed}'**
  String kitchHistoryRecClosedCounts(Object leftover, Object disposed);

  /// No description provided for @kitchKitchenRequestsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất nhà bếp ({count})'**
  String kitchKitchenRequestsHeader(Object count);

  /// No description provided for @kitchAddRequestAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Tạo đề xuất'**
  String get kitchAddRequestAction;

  /// No description provided for @kitchNoKitchenRequestsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu đề xuất nhà bếp.'**
  String get kitchNoKitchenRequestsMsg;

  /// No description provided for @kitchProcurementRequestsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất mua sắm ({count})'**
  String kitchProcurementRequestsHeader(Object count);

  /// No description provided for @kitchAddProcurementAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Đề xuất mua'**
  String get kitchAddProcurementAction;

  /// No description provided for @kitchNoProcurementMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đề xuất mua sắm tập trung.'**
  String get kitchNoProcurementMsg;

  /// No description provided for @kitchSuppliersHeader.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cung cấp ({count})'**
  String kitchSuppliersHeader(Object count);

  /// No description provided for @kitchAddSupplierAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Thêm NCC'**
  String get kitchAddSupplierAction;

  /// No description provided for @kitchNoSuppliersMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách nhà cung cấp.'**
  String get kitchNoSuppliersMsg;

  /// No description provided for @kitchEquipmentsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị nhà bếp ({count})'**
  String kitchEquipmentsHeader(Object count);

  /// No description provided for @kitchAddEquipmentAction.
  ///
  /// In vi, this message translates to:
  /// **'+ Thêm thiết bị'**
  String get kitchAddEquipmentAction;

  /// No description provided for @kitchNoEquipmentsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thiết bị nhà bếp được khai báo.'**
  String get kitchNoEquipmentsMsg;

  /// No description provided for @kitchResponseColon.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi: {note}'**
  String kitchResponseColon(Object note);

  /// No description provided for @kitchProcurementEstSub.
  ///
  /// In vi, this message translates to:
  /// **'{reason} · Dự kiến {cost}'**
  String kitchProcurementEstSub(Object reason, Object cost);

  /// No description provided for @kitchEquipmentSub.
  ///
  /// In vi, this message translates to:
  /// **'{category} · {location} · {count} lần bảo dưỡng'**
  String kitchEquipmentSub(Object category, Object location, Object count);

  /// No description provided for @kitchBtnLogMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhật ký bảo dưỡng'**
  String get kitchBtnLogMaintenance;

  /// No description provided for @kitchErrKitchenReqFields.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ mã phiếu, tiêu đề và thông tin hạng mục.'**
  String get kitchErrKitchenReqFields;

  /// No description provided for @kitchCreateKitchenReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo phiếu đề xuất nhà bếp'**
  String get kitchCreateKitchenReqTitle;

  /// No description provided for @kitchFieldRequestCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã phiếu *'**
  String get kitchFieldRequestCode;

  /// No description provided for @kitchFieldRequestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề đề xuất *'**
  String get kitchFieldRequestTitle;

  /// No description provided for @kitchFieldRequestType.
  ///
  /// In vi, this message translates to:
  /// **'Loại đề xuất'**
  String get kitchFieldRequestType;

  /// No description provided for @kitchReqTypeIngredient.
  ///
  /// In vi, this message translates to:
  /// **'Mua thực phẩm'**
  String get kitchReqTypeIngredient;

  /// No description provided for @kitchReqTypeEqRepair.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thiết bị'**
  String get kitchReqTypeEqRepair;

  /// No description provided for @kitchReqTypeBuyEquipShort.
  ///
  /// In vi, this message translates to:
  /// **'Mua thiết bị'**
  String get kitchReqTypeBuyEquipShort;

  /// No description provided for @kitchReqTypeSpecialDietShort.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ ăn riêng'**
  String get kitchReqTypeSpecialDietShort;

  /// No description provided for @kitchReqTypeCleaning.
  ///
  /// In vi, this message translates to:
  /// **'Vật tư vệ sinh'**
  String get kitchReqTypeCleaning;

  /// No description provided for @kitchFieldPriority.
  ///
  /// In vi, this message translates to:
  /// **'Mức ưu tiên'**
  String get kitchFieldPriority;

  /// No description provided for @kitchPriorityLow.
  ///
  /// In vi, this message translates to:
  /// **'Thấp'**
  String get kitchPriorityLow;

  /// No description provided for @kitchPriorityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get kitchPriorityNormal;

  /// No description provided for @kitchPriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Cao'**
  String get kitchPriorityHigh;

  /// No description provided for @kitchPriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get kitchPriorityUrgent;

  /// No description provided for @kitchFieldItemNameReq.
  ///
  /// In vi, this message translates to:
  /// **'Tên hạng mục *'**
  String get kitchFieldItemNameReq;

  /// No description provided for @kitchFieldEstCostVnd.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến (₫)'**
  String get kitchFieldEstCostVnd;

  /// No description provided for @kitchBtnSendKitchenReq.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề xuất bếp'**
  String get kitchBtnSendKitchenReq;

  /// No description provided for @kitchErrProcurementFields.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên mặt hàng, số lượng > 0 và lý do mua sắm.'**
  String get kitchErrProcurementFields;

  /// No description provided for @kitchCreateProcurementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất mua sắm chung'**
  String get kitchCreateProcurementTitle;

  /// No description provided for @kitchFieldCatalogOptional.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ danh mục vật tư (tùy chọn)'**
  String get kitchFieldCatalogOptional;

  /// No description provided for @kitchDropdownManualItem.
  ///
  /// In vi, this message translates to:
  /// **'— Nhập tay mặt hàng —'**
  String get kitchDropdownManualItem;

  /// No description provided for @kitchFieldCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get kitchFieldCategory;

  /// No description provided for @kitchProcCatFood.
  ///
  /// In vi, this message translates to:
  /// **'Thực phẩm'**
  String get kitchProcCatFood;

  /// No description provided for @kitchProcCatEquip.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị'**
  String get kitchProcCatEquip;

  /// No description provided for @kitchProcCatOther.
  ///
  /// In vi, this message translates to:
  /// **'Vật tư khác'**
  String get kitchProcCatOther;

  /// No description provided for @kitchFieldUrgency.
  ///
  /// In vi, this message translates to:
  /// **'Độ khẩn'**
  String get kitchFieldUrgency;

  /// No description provided for @kitchUrgencyUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Gấp'**
  String get kitchUrgencyUrgent;

  /// No description provided for @kitchUrgencyCritical.
  ///
  /// In vi, this message translates to:
  /// **'Rất khẩn'**
  String get kitchUrgencyCritical;

  /// No description provided for @kitchFieldProcItemNameReq.
  ///
  /// In vi, this message translates to:
  /// **'Tên mặt hàng *'**
  String get kitchFieldProcItemNameReq;

  /// No description provided for @kitchFieldProcReasonReq.
  ///
  /// In vi, this message translates to:
  /// **'Lý do đề xuất mua sắm *'**
  String get kitchFieldProcReasonReq;

  /// No description provided for @kitchBtnSendProcurement.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đề xuất mua sắm'**
  String get kitchBtnSendProcurement;

  /// No description provided for @kitchErrSupplierFields.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ tên, mã NCC và số điện thoại.'**
  String get kitchErrSupplierFields;

  /// No description provided for @kitchCreateSupplierTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm nhà cung cấp mới'**
  String get kitchCreateSupplierTitle;

  /// No description provided for @kitchFieldSupplierCodeReq.
  ///
  /// In vi, this message translates to:
  /// **'Mã NCC *'**
  String get kitchFieldSupplierCodeReq;

  /// No description provided for @kitchFieldPhoneReq.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại *'**
  String get kitchFieldPhoneReq;

  /// No description provided for @kitchFieldContactPerson.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ'**
  String get kitchFieldContactPerson;

  /// No description provided for @kitchFieldAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get kitchFieldAddress;

  /// No description provided for @kitchBtnSaveSupplier.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nhà cung cấp'**
  String get kitchBtnSaveSupplier;

  /// No description provided for @kitchErrEquipmentFields.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên và mã thiết bị.'**
  String get kitchErrEquipmentFields;

  /// No description provided for @kitchCreateEquipmentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thiết bị nhà bếp'**
  String get kitchCreateEquipmentTitle;

  /// No description provided for @kitchFieldEquipNameReq.
  ///
  /// In vi, this message translates to:
  /// **'Tên thiết bị *'**
  String get kitchFieldEquipNameReq;

  /// No description provided for @kitchFieldEquipCodeReq.
  ///
  /// In vi, this message translates to:
  /// **'Mã thiết bị *'**
  String get kitchFieldEquipCodeReq;

  /// No description provided for @kitchFieldEquipCat.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm thiết bị'**
  String get kitchFieldEquipCat;

  /// No description provided for @kitchFieldCondition.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng'**
  String get kitchFieldCondition;

  /// No description provided for @kitchFieldEquipLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí đặt thiết bị'**
  String get kitchFieldEquipLocation;

  /// No description provided for @kitchBtnSaveEquipment.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thiết bị'**
  String get kitchBtnSaveEquipment;

  /// No description provided for @kitchErrMaintDescReq.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng mô tả nội dung bảo dưỡng/sửa chữa.'**
  String get kitchErrMaintDescReq;

  /// No description provided for @kitchMaintenanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo dưỡng · {name}'**
  String kitchMaintenanceTitle(Object name);

  /// No description provided for @kitchFieldMaintDescReq.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bảo dưỡng / kiểm tra *'**
  String get kitchFieldMaintDescReq;

  /// No description provided for @kitchFieldCostVnd.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí (₫)'**
  String get kitchFieldCostVnd;

  /// No description provided for @kitchFieldTechnician.
  ///
  /// In vi, this message translates to:
  /// **'Kỹ thuật viên / Đơn vị'**
  String get kitchFieldTechnician;

  /// No description provided for @kitchFieldConditionAfter.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng sau bảo dưỡng'**
  String get kitchFieldConditionAfter;

  /// No description provided for @kitchFieldExtraNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú thêm'**
  String get kitchFieldExtraNote;

  /// No description provided for @kitchBtnSaveMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nhật ký bảo dưỡng'**
  String get kitchBtnSaveMaintenance;

  /// No description provided for @kitchRecNoteMin5Error.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập ghi chú giải trình tối thiểu 5 ký tự khi có chênh lệch hoặc cảnh báo.'**
  String get kitchRecNoteMin5Error;

  /// No description provided for @kitchRecWarningsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo đối soát ({count})'**
  String kitchRecWarningsTitle(int count);

  /// No description provided for @kitchRecSkippedClassesHint.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua {count} lớp chưa có thực đơn công bố hôm nay'**
  String kitchRecSkippedClassesHint(int count);

  /// No description provided for @kitchAllergyTraysBadge.
  ///
  /// In vi, this message translates to:
  /// **'{count} khay thay thế dị ứng'**
  String kitchAllergyTraysBadge(int count);

  /// No description provided for @kitchExcludedServingsBadge.
  ///
  /// In vi, this message translates to:
  /// **'{count} suất mang cơm riêng'**
  String kitchExcludedServingsBadge(int count);

  /// No description provided for @leaveRequestsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ'**
  String get leaveRequestsTitle;

  /// No description provided for @leaveRequestsTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ của lớp'**
  String get leaveRequestsTeacherTitle;

  /// No description provided for @leaveRequestsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn xin nghỉ'**
  String get leaveRequestsNewTitle;

  /// No description provided for @leaveRequestsNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn mới'**
  String get leaveRequestsNewAction;

  /// No description provided for @leaveRequestsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn xin nghỉ'**
  String get leaveRequestsEmptyTitle;

  /// No description provided for @leaveRequestsEmptyParentMessage.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn khi bé cần nghỉ học.'**
  String get leaveRequestsEmptyParentMessage;

  /// No description provided for @leaveRequestsEmptyTeacherMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn phù hợp.'**
  String get leaveRequestsEmptyTeacherMessage;

  /// No description provided for @leaveRequestsForChild.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ cho bé {name}'**
  String leaveRequestsForChild(String name);

  /// No description provided for @leaveRequestsStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get leaveRequestsStartDate;

  /// No description provided for @leaveRequestsEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get leaveRequestsEndDate;

  /// No description provided for @leaveRequestsDateRange.
  ///
  /// In vi, this message translates to:
  /// **'{start} – {end}'**
  String leaveRequestsDateRange(String start, String end);

  /// No description provided for @leaveRequestsReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do xin nghỉ'**
  String get leaveRequestsReason;

  /// No description provided for @leaveRequestsReasonError.
  ///
  /// In vi, this message translates to:
  /// **'Lý do cần từ 5 đến 500 ký tự'**
  String get leaveRequestsReasonError;

  /// No description provided for @leaveRequestsDateOrderError.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu'**
  String get leaveRequestsDateOrderError;

  /// No description provided for @leaveRequestsNoSchoolDayError.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất một ngày học (Thứ Hai – Thứ Sáu)'**
  String get leaveRequestsNoSchoolDayError;

  /// No description provided for @leaveRequestsSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn xin nghỉ'**
  String get leaveRequestsSubmit;

  /// No description provided for @leaveRequestsSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn xin nghỉ tới nhà trường.'**
  String get leaveRequestsSubmitted;

  /// No description provided for @leaveRequestsRequester.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi: {name}'**
  String leaveRequestsRequester(String name);

  /// No description provided for @leaveRequestsReviewSection.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi'**
  String get leaveRequestsReviewSection;

  /// No description provided for @leaveRequestsReviewer.
  ///
  /// In vi, this message translates to:
  /// **'Người duyệt: {name}'**
  String leaveRequestsReviewer(String name);

  /// No description provided for @leaveRequestsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get leaveRequestsFilterAll;

  /// No description provided for @leaveRequestsTeacherReadOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên theo dõi lịch nghỉ. Ban giám hiệu duyệt đơn.'**
  String get leaveRequestsTeacherReadOnlyHint;

  /// No description provided for @leaveRequestsMaxDaysError.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ tối đa 60 ngày học.'**
  String get leaveRequestsMaxDaysError;

  /// No description provided for @leaveRequestsHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ phép'**
  String get leaveRequestsHeroEyebrow;

  /// No description provided for @leaveRequestsHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ của bé'**
  String get leaveRequestsHeroTitle;

  /// No description provided for @leaveRequestsHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi trước 08:00 để trường kịp sắp xếp'**
  String get leaveRequestsHeroSubtitle;

  /// No description provided for @leaveRequestsCutoffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhận đơn'**
  String get leaveRequestsCutoffTitle;

  /// No description provided for @leaveRequestsCutoffMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đơn gửi trước 08:00 cập nhật vào điểm danh và suất ăn sau khi được duyệt.'**
  String get leaveRequestsCutoffMessage;

  /// No description provided for @leaveRequestsStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng đơn'**
  String get leaveRequestsStatTotal;

  /// No description provided for @leaveRequestsSubmittedHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã gửi'**
  String get leaveRequestsSubmittedHeader;

  /// No description provided for @leaveRequestsEmptyFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn phù hợp bộ lọc'**
  String get leaveRequestsEmptyFilterTitle;

  /// No description provided for @leaveRequestsEmptyFilterMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trạng thái khác hoặc xóa bộ lọc để xem mọi đơn.'**
  String get leaveRequestsEmptyFilterMessage;

  /// No description provided for @rdLeaveFilterCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get rdLeaveFilterCancelled;

  /// No description provided for @rdLeaveStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get rdLeaveStatusCancelled;

  /// No description provided for @rdLeaveFilterAllMonths.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả tháng'**
  String get rdLeaveFilterAllMonths;

  /// No description provided for @rdLeaveCancelBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn nghỉ'**
  String get rdLeaveCancelBtn;

  /// No description provided for @rdLeaveCancelConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hủy đơn xin nghỉ'**
  String get rdLeaveCancelConfirmTitle;

  /// No description provided for @rdLeaveCancelConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn xin nghỉ của bé {studentName} ({dateRange})?\nLý do: {reason}'**
  String rdLeaveCancelConfirmBody(String studentName, String dateRange, String reason);

  /// No description provided for @rdLeaveCancelSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn xin nghỉ học.'**
  String get rdLeaveCancelSuccess;

  /// No description provided for @rdLeaveCancelNotOpenYet.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa mở chức năng hủy đơn. Vui lòng liên hệ giáo viên lớp.'**
  String get rdLeaveCancelNotOpenYet;

  /// No description provided for @rdLeaveCancelNoLongerAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã được xử lý, không thể hủy.'**
  String get rdLeaveCancelNoLongerAllowed;

  /// No description provided for @rdLeaveTeacherAttStatus.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh trong ngày: {status}'**
  String rdLeaveTeacherAttStatus(String status);

  /// No description provided for @rdLeaveTeacherOpenAttBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở điểm danh lớp'**
  String get rdLeaveTeacherOpenAttBtn;

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationsTitle;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get notificationsFilterUnread;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In vi, this message translates to:
  /// **'Đọc tất cả'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsAllMarkedRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu tất cả là đã đọc.'**
  String get notificationsAllMarkedRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyUnreadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc hết thông báo'**
  String get notificationsEmptyUnreadTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo của trường và lớp sẽ hiện ở đây.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thông báo'**
  String get notificationsDetailTitle;

  /// No description provided for @pushBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo đẩy ngoài màn hình'**
  String get pushBannerTitle;

  /// No description provided for @pushBannerBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhận ngay tin nhắn từ giáo viên/phụ huynh và thông báo đón trả của bé trên thanh trạng thái và màn hình khóa.'**
  String get pushBannerBody;

  /// No description provided for @pushBannerAllowAction.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép thông báo'**
  String get pushBannerAllowAction;

  /// No description provided for @pushBannerLaterAction.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get pushBannerLaterAction;

  /// No description provided for @pushBannerDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo hệ thống đang tắt'**
  String get pushBannerDeniedTitle;

  /// No description provided for @pushBannerDeniedBody.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt thông báo của thiết bị để bật lại chuông báo tin nhắn và đón trả trẻ.'**
  String get pushBannerDeniedBody;

  /// No description provided for @pushOpenSettingsAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt máy'**
  String get pushOpenSettingsAction;

  /// No description provided for @pushGrantedToast.
  ///
  /// In vi, this message translates to:
  /// **'Đã bật thông báo đẩy ngoài màn hình.'**
  String get pushGrantedToast;

  /// No description provided for @nutritionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần'**
  String get nutritionTitle;

  /// No description provided for @nutritionWeekLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week}'**
  String nutritionWeekLabel(int week);

  /// No description provided for @nutritionDateRange.
  ///
  /// In vi, this message translates to:
  /// **'{start} – {end}'**
  String nutritionDateRange(String start, String end);

  /// No description provided for @nutritionEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thực đơn'**
  String get nutritionEmptyTitle;

  /// No description provided for @nutritionEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có thực đơn công bố.'**
  String get nutritionEmptyMessage;

  /// No description provided for @nutritionEmptyDays.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có món ăn theo ngày.'**
  String get nutritionEmptyDays;

  /// No description provided for @nutritionCalories.
  ///
  /// In vi, this message translates to:
  /// **'{calories} kcal'**
  String nutritionCalories(int calories);

  /// No description provided for @nutritionMealBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Bữa sáng'**
  String get nutritionMealBreakfast;

  /// No description provided for @nutritionMealMorningSnack.
  ///
  /// In vi, this message translates to:
  /// **'Bữa phụ sáng'**
  String get nutritionMealMorningSnack;

  /// No description provided for @nutritionMealLunch.
  ///
  /// In vi, this message translates to:
  /// **'Bữa trưa'**
  String get nutritionMealLunch;

  /// No description provided for @nutritionMealAfternoonSnack.
  ///
  /// In vi, this message translates to:
  /// **'Bữa xế chiều'**
  String get nutritionMealAfternoonSnack;

  /// No description provided for @nutritionMealDinner.
  ///
  /// In vi, this message translates to:
  /// **'Bữa tối'**
  String get nutritionMealDinner;

  /// No description provided for @nutritionLunchMain.
  ///
  /// In vi, this message translates to:
  /// **'Món mặn'**
  String get nutritionLunchMain;

  /// No description provided for @nutritionLunchStirFry.
  ///
  /// In vi, this message translates to:
  /// **'Món xào'**
  String get nutritionLunchStirFry;

  /// No description provided for @nutritionLunchSoup.
  ///
  /// In vi, this message translates to:
  /// **'Canh'**
  String get nutritionLunchSoup;

  /// No description provided for @nutritionLunchDessert.
  ///
  /// In vi, this message translates to:
  /// **'Tráng miệng'**
  String get nutritionLunchDessert;

  /// No description provided for @nutritionDayMonday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai'**
  String get nutritionDayMonday;

  /// No description provided for @nutritionDayTuesday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Ba'**
  String get nutritionDayTuesday;

  /// No description provided for @nutritionDayWednesday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Tư'**
  String get nutritionDayWednesday;

  /// No description provided for @nutritionDayThursday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Năm'**
  String get nutritionDayThursday;

  /// No description provided for @nutritionDayFriday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Sáu'**
  String get nutritionDayFriday;

  /// No description provided for @nutritionDaySaturday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Bảy'**
  String get nutritionDaySaturday;

  /// No description provided for @nutritionDietStandard.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu chuẩn'**
  String get nutritionDietStandard;

  /// No description provided for @nutritionDietAllergyAdjusted.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh dị ứng'**
  String get nutritionDietAllergyAdjusted;

  /// No description provided for @nutritionDietMedical.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ y tế'**
  String get nutritionDietMedical;

  /// No description provided for @nutritionDietCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh'**
  String get nutritionDietCustom;

  /// No description provided for @nutritionDietaryAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get nutritionDietaryAlertsTitle;

  /// No description provided for @nutritionDietaryAlertsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} trẻ cần lưu ý'**
  String nutritionDietaryAlertsCount(int count);

  /// No description provided for @nutritionDietaryAlertsNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận dị ứng hoặc chế độ ăn y tế.'**
  String get nutritionDietaryAlertsNone;

  /// No description provided for @nutritionBlockedAllergens.
  ///
  /// In vi, this message translates to:
  /// **'Cần tránh'**
  String get nutritionBlockedAllergens;

  /// No description provided for @nutritionMedicalReviewBadge.
  ///
  /// In vi, this message translates to:
  /// **'Cần lưu ý y tế'**
  String get nutritionMedicalReviewBadge;

  /// No description provided for @nutritionSeverityMild.
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ'**
  String get nutritionSeverityMild;

  /// No description provided for @nutritionSeverityModerate.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình'**
  String get nutritionSeverityModerate;

  /// No description provided for @nutritionSeveritySevere.
  ///
  /// In vi, this message translates to:
  /// **'Nặng'**
  String get nutritionSeveritySevere;

  /// No description provided for @nutritionSeverityAnaphylaxis.
  ///
  /// In vi, this message translates to:
  /// **'Sốc phản vệ'**
  String get nutritionSeverityAnaphylaxis;

  /// No description provided for @nutritionStatusPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đã công bố'**
  String get nutritionStatusPublished;

  /// No description provided for @nutritionStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get nutritionStatusDraft;

  /// No description provided for @nutritionStatusPendingApproval.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get nutritionStatusPendingApproval;

  /// No description provided for @nutritionStatusArchived.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ'**
  String get nutritionStatusArchived;

  /// No description provided for @nutritionServingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn lớp'**
  String get nutritionServingTitle;

  /// No description provided for @nutritionServingPlanned.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến: {count} suất'**
  String nutritionServingPlanned(int count);

  /// No description provided for @nutritionServingCooked.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã nấu: {count} suất'**
  String nutritionServingCooked(int count);

  /// No description provided for @nutritionServingDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã giao: {count} suất'**
  String nutritionServingDelivered(int count);

  /// No description provided for @nutritionServingReceived.
  ///
  /// In vi, this message translates to:
  /// **'Lớp đã nhận: {count} suất'**
  String nutritionServingReceived(int count);

  /// No description provided for @nutritionServingWaitingKitchen.
  ///
  /// In vi, this message translates to:
  /// **'Bếp chưa giao suất ăn cho lớp hôm nay.'**
  String get nutritionServingWaitingKitchen;

  /// No description provided for @nutritionServingReadyConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã giao, chờ giáo viên xác nhận.'**
  String get nutritionServingReadyConfirm;

  /// No description provided for @nutritionServingConfirmedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận suất'**
  String get nutritionServingConfirmedBadge;

  /// No description provided for @nutritionServingConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đã nhận'**
  String get nutritionServingConfirmAction;

  /// No description provided for @nutritionServingCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số suất thực nhận'**
  String get nutritionServingCountLabel;

  /// No description provided for @nutritionServingCountInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số nguyên từ 0 đến {max} suất bếp đã giao'**
  String nutritionServingCountInvalid(int max);

  /// No description provided for @nutritionServingNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc ghi chú nếu lệch suất'**
  String get nutritionServingNoteLabel;

  /// No description provided for @nutritionServingNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nêu lý do nếu số suất nhận khác số bếp giao.'**
  String get nutritionServingNoteRequired;

  /// No description provided for @nutritionServingConfirmSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận số suất ăn.'**
  String get nutritionServingConfirmSuccess;

  /// No description provided for @nutritionServingTodayOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận nhận suất cho ngày hôm nay.'**
  String get nutritionServingTodayOnly;

  /// No description provided for @nutritionAlertsRefreshErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không cập nhật được cảnh báo dị ứng'**
  String get nutritionAlertsRefreshErrorTitle;

  /// No description provided for @nutritionAlertsRefreshErrorMessage.
  ///
  /// In vi, this message translates to:
  /// **'{reason}. Dữ liệu cũ. Tải lại trước khi chia suất.'**
  String nutritionAlertsRefreshErrorMessage(String reason);

  /// No description provided for @nutritionAllergyAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng thực phẩm'**
  String get nutritionAllergyAlertTitle;

  /// No description provided for @nutritionSpecialDietTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ ăn điều chỉnh riêng'**
  String get nutritionSpecialDietTitle;

  /// No description provided for @nutritionAllergyNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý dị ứng & khẩu phần'**
  String get nutritionAllergyNoteTitle;

  /// No description provided for @nutritionAllergensExcludedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã ghi nhận loại trừ: {allergens} khỏi khẩu phần của bé.'**
  String nutritionAllergensExcludedMessage(String allergens);

  /// No description provided for @nutritionSpecialDietMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn đã được điều chỉnh phù hợp chế độ dinh dưỡng/dị ứng của lớp.'**
  String get nutritionSpecialDietMessage;

  /// No description provided for @nutritionNewAllergyHint.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bé có dị ứng mới, hãy cập nhật Sức khỏe hoặc nhắn giáo viên.'**
  String get nutritionNewAllergyHint;

  /// No description provided for @rdNutrAllDays.
  ///
  /// In vi, this message translates to:
  /// **'Cả tuần'**
  String get rdNutrAllDays;

  /// No description provided for @rdNutrTodayBadge.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get rdNutrTodayBadge;

  /// No description provided for @rdNutrDayNoDishes.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này không có món ăn trong thực đơn.'**
  String get rdNutrDayNoDishes;

  /// No description provided for @rdNutrMenuUnpublishedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần chưa được công bố'**
  String get rdNutrMenuUnpublishedTitle;

  /// No description provided for @rdNutrMenuUnpublishedSub.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường đang hoàn thiện và duyệt thực đơn cho tuần này.'**
  String get rdNutrMenuUnpublishedSub;

  /// No description provided for @rdNutrChildAllergyChip.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý dị ứng của bé: {allergens}'**
  String rdNutrChildAllergyChip(String allergens);

  /// No description provided for @rdNutrClassDayDetailBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết bữa ăn & suất lớp'**
  String get rdNutrClassDayDetailBtn;

  /// No description provided for @rdNutrClassDayDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết bữa ăn lớp — {dayLabel}'**
  String rdNutrClassDayDetailTitle(String dayLabel);

  /// No description provided for @rdNutrPlannedServings.
  ///
  /// In vi, this message translates to:
  /// **'Theo sĩ số: {count} suất'**
  String rdNutrPlannedServings(String count);

  /// No description provided for @rdNutrAffectedStudents.
  ///
  /// In vi, this message translates to:
  /// **'Bé cần lưu ý dị ứng: {names}'**
  String rdNutrAffectedStudents(String names);

  /// No description provided for @rdNutrServingStatusNone.
  ///
  /// In vi, this message translates to:
  /// **'Bếp chưa cập nhật số suất giao cho ngày này.'**
  String get rdNutrServingStatusNone;

  /// No description provided for @rdNutrReceiptPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra số suất nhận'**
  String get rdNutrReceiptPreviewTitle;

  /// No description provided for @rdNutrReceiptPreviewBody.
  ///
  /// In vi, this message translates to:
  /// **'Lớp: {className}\nNgày: {dateLabel}\nSuất bếp giao: {delivered}\nSuất lớp xác nhận nhận: {received}'**
  String rdNutrReceiptPreviewBody(String className, String dateLabel, String delivered, String received);

  /// No description provided for @rdNutrServingHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử giao nhận suất ăn'**
  String get rdNutrServingHistoryTitle;

  /// No description provided for @rdNutrServingHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có giao nhận.'**
  String get rdNutrServingHistoryEmpty;

  /// No description provided for @rdNutrHistoryCooked.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã nấu: {count} suất'**
  String rdNutrHistoryCooked(String count);

  /// No description provided for @rdNutrHistoryDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã giao: {count} suất'**
  String rdNutrHistoryDelivered(String count);

  /// No description provided for @rdNutrHistoryReceived.
  ///
  /// In vi, this message translates to:
  /// **'Lớp đã nhận: {count} suất'**
  String rdNutrHistoryReceived(String count);

  /// No description provided for @nutritionKitchenReplacement.
  ///
  /// In vi, this message translates to:
  /// **'Phương án Bếp: {dish}'**
  String nutritionKitchenReplacement(String dish);

  /// No description provided for @nutritionBringOwnMealNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bé mang suất ăn riêng từ gia đình (đã loại trừ khỏi suất bếp tiêu chuẩn).'**
  String get nutritionBringOwnMealNotice;

  /// No description provided for @parentHomeNotificationsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get parentHomeNotificationsTooltip;

  /// No description provided for @parentHomeUnreadCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} thông báo chưa đọc'**
  String parentHomeUnreadCount(int count);

  /// No description provided for @parentHomeAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh hôm nay'**
  String get parentHomeAttendanceTitle;

  /// No description provided for @parentHomeCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đến: {time}'**
  String parentHomeCheckIn(String time);

  /// No description provided for @parentHomeCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ về: {time}'**
  String parentHomeCheckOut(String time);

  /// No description provided for @parentHomeAttendanceEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có điểm danh.'**
  String get parentHomeAttendanceEmpty;

  /// No description provided for @parentHomeCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc hôm nay'**
  String get parentHomeCareTitle;

  /// No description provided for @parentHomeCareEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có sổ chăm sóc.'**
  String get parentHomeCareEmpty;

  /// No description provided for @parentHomeCareActivities.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get parentHomeCareActivities;

  /// No description provided for @parentHomeCareMeals.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn'**
  String get parentHomeCareMeals;

  /// No description provided for @parentHomeCareSleep.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get parentHomeCareSleep;

  /// No description provided for @parentHomeCareHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get parentHomeCareHealth;

  /// No description provided for @parentHomeCarePrivateNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho bé'**
  String get parentHomeCarePrivateNote;

  /// No description provided for @parentHomeMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn hôm nay'**
  String get parentHomeMenuTitle;

  /// No description provided for @parentHomeMenuEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có thực đơn.'**
  String get parentHomeMenuEmpty;

  /// No description provided for @parentHomeMenuBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get parentHomeMenuBreakfast;

  /// No description provided for @parentHomeMenuLunch.
  ///
  /// In vi, this message translates to:
  /// **'Trưa'**
  String get parentHomeMenuLunch;

  /// No description provided for @parentHomeMenuSnack.
  ///
  /// In vi, this message translates to:
  /// **'Xế'**
  String get parentHomeMenuSnack;

  /// No description provided for @parentHomeMenuCalories.
  ///
  /// In vi, this message translates to:
  /// **'{kcal} kcal'**
  String parentHomeMenuCalories(int kcal);

  /// No description provided for @parentHomeTuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí cần đóng'**
  String get parentHomeTuitionTitle;

  /// No description provided for @parentHomeTuitionAllPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất học phí'**
  String get parentHomeTuitionAllPaid;

  /// No description provided for @parentHomeTuitionEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn học phí.'**
  String get parentHomeTuitionEmpty;

  /// No description provided for @parentHomeTuitionUnpaidCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn chưa hoàn tất'**
  String parentHomeTuitionUnpaidCount(int count);

  /// No description provided for @parentHomeTuitionNearestDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn gần nhất: {date}'**
  String parentHomeTuitionNearestDue(String date);

  /// No description provided for @parentHomeAnnouncementsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp mới'**
  String get parentHomeAnnouncementsTitle;

  /// No description provided for @parentHomeAnnouncementsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo lớp mới.'**
  String get parentHomeAnnouncementsEmpty;

  /// No description provided for @parentHomeQuickAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy cập nhanh'**
  String get parentHomeQuickAccessTitle;

  /// No description provided for @parentHomeQuickLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ'**
  String get parentHomeQuickLeave;

  /// No description provided for @parentHomeQuickAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get parentHomeQuickAttendance;

  /// No description provided for @parentHomeQuickCare.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get parentHomeQuickCare;

  /// No description provided for @parentHomeQuickPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get parentHomeQuickPickups;

  /// No description provided for @parentHomeQuickMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get parentHomeQuickMenu;

  /// No description provided for @parentHomeQuickTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get parentHomeQuickTuition;

  /// No description provided for @parentHomeQuickHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get parentHomeQuickHealth;

  /// No description provided for @parentHomeQuickFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý'**
  String get parentHomeQuickFeedback;

  /// No description provided for @parentHomeChatTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get parentHomeChatTooltip;

  /// No description provided for @parentHomeTodayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay của bé'**
  String get parentHomeTodayTitle;

  /// No description provided for @parentHomeSeeDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get parentHomeSeeDetail;

  /// No description provided for @parentHomeArrivedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đến trường'**
  String get parentHomeArrivedLabel;

  /// No description provided for @parentHomeMealsShort.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get parentHomeMealsShort;

  /// No description provided for @parentHomeSleepShort.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get parentHomeSleepShort;

  /// No description provided for @parentHomeActivityShort.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get parentHomeActivityShort;

  /// No description provided for @parentHomeNotYetShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get parentHomeNotYetShort;

  /// No description provided for @parentHomeExploreBannerLine1.
  ///
  /// In vi, this message translates to:
  /// **'Cùng bé khám phá'**
  String get parentHomeExploreBannerLine1;

  /// No description provided for @parentHomeExploreBannerLine2.
  ///
  /// In vi, this message translates to:
  /// **'mỗi ngày tại Kindexa'**
  String get parentHomeExploreBannerLine2;

  /// No description provided for @parentHomeUnverifiedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh'**
  String get parentHomeUnverifiedBadge;

  /// No description provided for @parentHomeUnverifiedAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh trạng thái điểm danh'**
  String get parentHomeUnverifiedAttendanceTitle;

  /// No description provided for @parentHomeUnverifiedAttendanceBody.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được điểm danh. Vui lòng thử lại.'**
  String get parentHomeUnverifiedAttendanceBody;

  /// No description provided for @parentHomeUnverifiedCareBody.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký. Vui lòng thử lại.'**
  String get parentHomeUnverifiedCareBody;

  /// No description provided for @parentHomeLoadErrorBadge.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải dữ liệu'**
  String get parentHomeLoadErrorBadge;

  /// No description provided for @parentHomeQuickProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé'**
  String get parentHomeQuickProfile;

  /// No description provided for @parentHomeQuickHealthGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Y tế & Cân đo'**
  String get parentHomeQuickHealthGrowth;

  /// No description provided for @parentHomeQuickSchoolFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý trường'**
  String get parentHomeQuickSchoolFeedback;

  /// No description provided for @rdParentQuickMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get rdParentQuickMessages;

  /// No description provided for @parentHomeMenuDinner.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get parentHomeMenuDinner;

  /// No description provided for @personalProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get personalProfileTitle;

  /// No description provided for @personalProfileEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get personalProfileEditAction;

  /// No description provided for @personalProfileEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hồ sơ cá nhân'**
  String get personalProfileEditTitle;

  /// No description provided for @personalProfileSaveSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu cập nhật hồ sơ cá nhân.'**
  String get personalProfileSaveSuccess;

  /// No description provided for @personalProfileSectionBasic.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get personalProfileSectionBasic;

  /// No description provided for @personalProfileSectionFamily.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình & liên hệ khẩn cấp'**
  String get personalProfileSectionFamily;

  /// No description provided for @personalProfileSectionWork.
  ///
  /// In vi, this message translates to:
  /// **'Công tác & hợp đồng'**
  String get personalProfileSectionWork;

  /// No description provided for @personalProfileSectionLegal.
  ///
  /// In vi, this message translates to:
  /// **'Giấy tờ pháp lý & bảo hiểm'**
  String get personalProfileSectionLegal;

  /// No description provided for @personalProfileSectionBank.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng và lương'**
  String get personalProfileSectionBank;

  /// No description provided for @personalProfileSectionClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp phụ trách'**
  String get personalProfileSectionClasses;

  /// No description provided for @personalProfileSectionChildren.
  ///
  /// In vi, this message translates to:
  /// **'Con đang theo học'**
  String get personalProfileSectionChildren;

  /// No description provided for @personalProfileFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get personalProfileFullName;

  /// No description provided for @personalProfileGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get personalProfileGender;

  /// No description provided for @personalProfileGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get personalProfileGenderMale;

  /// No description provided for @personalProfileGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get personalProfileGenderFemale;

  /// No description provided for @personalProfileGenderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get personalProfileGenderOther;

  /// No description provided for @personalProfileBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get personalProfileBirthDate;

  /// No description provided for @personalProfileAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get personalProfileAddress;

  /// No description provided for @personalProfileHometown.
  ///
  /// In vi, this message translates to:
  /// **'Quê quán'**
  String get personalProfileHometown;

  /// No description provided for @personalProfileEthnicity.
  ///
  /// In vi, this message translates to:
  /// **'Dân tộc'**
  String get personalProfileEthnicity;

  /// No description provided for @personalProfileIdCard.
  ///
  /// In vi, this message translates to:
  /// **'Số CCCD / CMND'**
  String get personalProfileIdCard;

  /// No description provided for @personalProfileIdCardDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày cấp CCCD'**
  String get personalProfileIdCardDate;

  /// No description provided for @personalProfileIdCardPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi cấp CCCD'**
  String get personalProfileIdCardPlace;

  /// No description provided for @personalProfileTaxCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã số thuế'**
  String get personalProfileTaxCode;

  /// No description provided for @personalProfileSocialInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Số sổ BHXH'**
  String get personalProfileSocialInsurance;

  /// No description provided for @personalProfileLegalReadOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận nhân sự quản lý thông tin pháp lý và bằng cấp.'**
  String get personalProfileLegalReadOnlyNote;

  /// No description provided for @personalProfileMaritalStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng hôn nhân'**
  String get personalProfileMaritalStatus;

  /// No description provided for @personalProfileSpouseName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên vợ / chồng'**
  String get personalProfileSpouseName;

  /// No description provided for @personalProfileSpousePhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT vợ / chồng'**
  String get personalProfileSpousePhone;

  /// No description provided for @personalProfileChildrenCount.
  ///
  /// In vi, this message translates to:
  /// **'Số con'**
  String get personalProfileChildrenCount;

  /// No description provided for @personalProfileEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ khẩn cấp'**
  String get personalProfileEmergencyName;

  /// No description provided for @personalProfileEmergencyRelation.
  ///
  /// In vi, this message translates to:
  /// **'Mối quan hệ'**
  String get personalProfileEmergencyRelation;

  /// No description provided for @personalProfileEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT liên hệ khẩn cấp'**
  String get personalProfileEmergencyPhone;

  /// No description provided for @personalProfileFamilyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú gia đình'**
  String get personalProfileFamilyNote;

  /// No description provided for @personalProfileEmployeeCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhân sự'**
  String get personalProfileEmployeeCode;

  /// No description provided for @personalProfilePosition.
  ///
  /// In vi, this message translates to:
  /// **'Chức danh'**
  String get personalProfilePosition;

  /// No description provided for @personalProfileDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Phòng ban / Tổ'**
  String get personalProfileDepartment;

  /// No description provided for @personalProfileCampus.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở'**
  String get personalProfileCampus;

  /// No description provided for @personalProfileContract.
  ///
  /// In vi, this message translates to:
  /// **'Hợp đồng'**
  String get personalProfileContract;

  /// No description provided for @personalProfileQualification.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên môn'**
  String get personalProfileQualification;

  /// No description provided for @personalProfileBankName.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get personalProfileBankName;

  /// No description provided for @personalProfileBankAccount.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản'**
  String get personalProfileBankAccount;

  /// No description provided for @personalProfileBankHolder.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài khoản'**
  String get personalProfileBankHolder;

  /// No description provided for @personalProfileBaseSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get personalProfileBaseSalary;

  /// No description provided for @personalProfileErrorFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên phải từ 2 đến 120 ký tự.'**
  String get personalProfileErrorFullName;

  /// No description provided for @personalProfileErrorPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại chưa đúng định dạng (8–20 ký tự).'**
  String get personalProfileErrorPhone;

  /// No description provided for @personalProfileErrorEmail.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ email chưa đúng định dạng.'**
  String get personalProfileErrorEmail;

  /// No description provided for @personalProfileErrorBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh không hợp lệ hoặc nằm trong tương lai.'**
  String get personalProfileErrorBirthDate;

  /// No description provided for @personalProfileCopyEmployeeCode.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã nhân sự'**
  String get personalProfileCopyEmployeeCode;

  /// No description provided for @pickupsParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get pickupsParentTitle;

  /// No description provided for @pickupsTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trả trẻ'**
  String get pickupsTeacherTitle;

  /// No description provided for @pickupsCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký người đón'**
  String get pickupsCreateTitle;

  /// No description provided for @pickupsAuthorizedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get pickupsAuthorizedTitle;

  /// No description provided for @pickupsAuthorizedEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người được ủy quyền.'**
  String get pickupsAuthorizedEmpty;

  /// No description provided for @pickupsAuthorizedGuide.
  ///
  /// In vi, this message translates to:
  /// **'Muốn thêm hoặc sửa người đón, hãy gửi yêu cầu cập nhật hồ sơ tới nhà trường.'**
  String get pickupsAuthorizedGuide;

  /// No description provided for @pickupsRequestChangePickers.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đổi danh sách đón'**
  String get pickupsRequestChangePickers;

  /// No description provided for @pickupsPickersLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách người được phép đón'**
  String get pickupsPickersLoadError;

  /// No description provided for @pickupsRecordsLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch đón trẻ'**
  String get pickupsRecordsLoadError;

  /// No description provided for @pickupsSectionUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get pickupsSectionUpcoming;

  /// No description provided for @pickupsSectionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get pickupsSectionHistory;

  /// No description provided for @pickupsUpcomingEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có lịch chờ đón.'**
  String get pickupsUpcomingEmpty;

  /// No description provided for @pickupsHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử bàn giao hoặc lịch hủy trong ngày này.'**
  String get pickupsHistoryEmpty;

  /// No description provided for @pickupsRegisterAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký người đón'**
  String get pickupsRegisterAction;

  /// No description provided for @pickupsTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get pickupsTomorrow;

  /// No description provided for @pickupsPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get pickupsPickDate;

  /// No description provided for @pickupsDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đón'**
  String get pickupsDateLabel;

  /// No description provided for @pickupsExpectedTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đón (tùy chọn)'**
  String get pickupsExpectedTimeLabel;

  /// No description provided for @pickupsExpectedTimeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ dự kiến'**
  String get pickupsExpectedTimeHint;

  /// No description provided for @pickupsClearTime.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giờ'**
  String get pickupsClearTime;

  /// No description provided for @pickupsPickerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người đón'**
  String get pickupsPickerLabel;

  /// No description provided for @pickupsSelectPickerPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chọn người được ủy quyền đón bé'**
  String get pickupsSelectPickerPrompt;

  /// No description provided for @pickupsNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cho giáo viên'**
  String get pickupsNoteLabel;

  /// No description provided for @pickupsSubmitCreate.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đăng ký đón'**
  String get pickupsSubmitCreate;

  /// No description provided for @pickupsCreateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng ký người đón.'**
  String get pickupsCreateSuccess;

  /// No description provided for @pickupsCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lịch đón'**
  String get pickupsCancelAction;

  /// No description provided for @pickupsCancelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lịch đón trẻ?'**
  String get pickupsCancelTitle;

  /// No description provided for @pickupsCancelMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường sẽ nhận được thông báo hủy lịch đón này.'**
  String get pickupsCancelMessage;

  /// No description provided for @pickupsCancelReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hủy lịch'**
  String get pickupsCancelReasonLabel;

  /// No description provided for @pickupsCancelSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy lịch đón trẻ.'**
  String get pickupsCancelSuccess;

  /// No description provided for @pickupsConfirmedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người bàn giao'**
  String get pickupsConfirmedBy;

  /// No description provided for @pickupsConfirmedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian bàn giao'**
  String get pickupsConfirmedAt;

  /// No description provided for @pickupsCancellationReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hủy'**
  String get pickupsCancellationReason;

  /// No description provided for @pickupsSummaryTotal.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số lớp'**
  String get pickupsSummaryTotal;

  /// No description provided for @pickupsSummaryPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get pickupsSummaryPresent;

  /// No description provided for @pickupsSummaryDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get pickupsSummaryDeparted;

  /// No description provided for @pickupsSummaryWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get pickupsSummaryWaiting;

  /// No description provided for @pickupsFilterWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get pickupsFilterWaiting;

  /// No description provided for @pickupsFilterUnmarked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh'**
  String get pickupsFilterUnmarked;

  /// No description provided for @pickupsFilterDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get pickupsFilterDeparted;

  /// No description provided for @pickupsFilterAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get pickupsFilterAbsent;

  /// No description provided for @pickupsUnmarkedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} học sinh chưa điểm danh hôm nay — xem mục \"Chưa điểm danh\" để đối chiếu trước khi bàn giao.'**
  String pickupsUnmarkedNotice(int count);

  /// No description provided for @pickupsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên hoặc mã học sinh'**
  String get pickupsSearchHint;

  /// No description provided for @pickupsScheduledBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lịch: {name}'**
  String pickupsScheduledBadge(String name);

  /// No description provided for @pickupsDepartedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người đón: {name}'**
  String pickupsDepartedBy(String name);

  /// No description provided for @pickupsHandoverAction.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao'**
  String get pickupsHandoverAction;

  /// No description provided for @pickupsHandoverSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao trẻ'**
  String get pickupsHandoverSheetTitle;

  /// No description provided for @pickupsScheduledOptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người đón theo lịch hẹn'**
  String get pickupsScheduledOptionLabel;

  /// No description provided for @pickupsOtherPickersLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người đón trong hồ sơ bé'**
  String get pickupsOtherPickersLabel;

  /// No description provided for @pickupsNoPickerOptions.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé chưa có thông tin người đón.'**
  String get pickupsNoPickerOptions;

  /// No description provided for @pickupsVerifyIdentityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu danh tính người đón'**
  String get pickupsVerifyIdentityLabel;

  /// No description provided for @pickupsVerifyIdentityHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc kiểm tra trực tiếp người đón trước khi bàn giao.'**
  String get pickupsVerifyIdentityHelp;

  /// No description provided for @pickupsPhotoComparedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu ảnh người đón'**
  String get pickupsPhotoComparedLabel;

  /// No description provided for @pickupsVehicleComparedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu phương tiện / biển số'**
  String get pickupsVehicleComparedLabel;

  /// No description provided for @pickupsVehicleInfo.
  ///
  /// In vi, this message translates to:
  /// **'Phương tiện: {info}'**
  String pickupsVehicleInfo(String info);

  /// No description provided for @pickupsRequiredByProfile.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc theo hồ sơ người đón'**
  String get pickupsRequiredByProfile;

  /// No description provided for @pickupsConfirmHandoverButton.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao'**
  String get pickupsConfirmHandoverButton;

  /// No description provided for @pickupsHandoverSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận bàn giao trẻ.'**
  String get pickupsHandoverSuccess;

  /// No description provided for @pickupsAbsentWarningBanner.
  ///
  /// In vi, this message translates to:
  /// **'Bé đang vắng mặt — kiểm tra kỹ trước khi bàn giao.'**
  String get pickupsAbsentWarningBanner;

  /// No description provided for @pickupsAbsentConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh đang điểm danh vắng'**
  String get pickupsAbsentConfirmTitle;

  /// No description provided for @pickupsAbsentConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'{name} đang được điểm danh vắng mặt hôm nay. Bạn có chắc chắn bé có đến lớp và muốn xác nhận bàn giao ngoại lệ không?'**
  String pickupsAbsentConfirmMessage(String name);

  /// No description provided for @pickupsAbsentConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao ngoại lệ'**
  String get pickupsAbsentConfirmAction;

  /// No description provided for @pickupsUndoAction.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get pickupsUndoAction;

  /// No description provided for @pickupsUndoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác bàn giao trẻ?'**
  String get pickupsUndoTitle;

  /// No description provided for @pickupsUndoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cần ghi lý do hoàn tác. Phụ huynh sẽ nhận thông báo đính chính.'**
  String get pickupsUndoMessage;

  /// No description provided for @pickupsUndoReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn tác (bắt buộc)'**
  String get pickupsUndoReasonLabel;

  /// No description provided for @pickupsUndoSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác bàn giao trẻ.'**
  String get pickupsUndoSuccess;

  /// No description provided for @pickupsUnknownOutcomeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả bàn giao do lỗi kết nối. Hãy tải lại danh sách trước khi thao tác lại.'**
  String get pickupsUnknownOutcomeMessage;

  /// No description provided for @pickupsReloadCheck.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại kiểm tra'**
  String get pickupsReloadCheck;

  /// No description provided for @pickupsRosterEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh nào trong mục này.'**
  String get pickupsRosterEmpty;

  /// No description provided for @pickupsNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin bé để xem lịch đón.'**
  String get pickupsNoChildSelected;

  /// No description provided for @pickupsNoClassAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get pickupsNoClassAssigned;

  /// No description provided for @pickupsErrorPickerRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn người được phép đón trẻ.'**
  String get pickupsErrorPickerRequired;

  /// No description provided for @pickupsErrorPastDate.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có thể đăng ký lịch đón từ hôm nay trở đi.'**
  String get pickupsErrorPastDate;

  /// No description provided for @pickupsErrorInvalidTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ dự kiến phải có định dạng HH:mm.'**
  String get pickupsErrorInvalidTime;

  /// No description provided for @pickupsErrorNoteTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú tối đa 500 ký tự.'**
  String get pickupsErrorNoteTooLong;

  /// No description provided for @pickupsErrorIdentityRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng tích xác nhận đã đối chiếu danh tính người đón.'**
  String get pickupsErrorIdentityRequired;

  /// No description provided for @pickupsErrorUndoReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do hoàn tác bàn giao.'**
  String get pickupsErrorUndoReasonRequired;

  /// No description provided for @pickupsPickerPhotoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh người đón đã đăng ký'**
  String get pickupsPickerPhotoLabel;

  /// No description provided for @pickupsPickerNoPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh — đối chiếu CCCD/giấy tờ.'**
  String get pickupsPickerNoPhoto;

  /// No description provided for @pickupsPickerPhotoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải ảnh — đối chiếu CCCD/giấy tờ.'**
  String get pickupsPickerPhotoFailed;

  /// No description provided for @pickupsConflictReloaded.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái đã đổi trên thiết bị khác. Đã tải lại danh sách.'**
  String get pickupsConflictReloaded;

  /// No description provided for @pickupsUpcomingSection.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón sắp tới (hôm nay & ngày mai)'**
  String get pickupsUpcomingSection;

  /// No description provided for @pickupsOtpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón hộ qua mã OTP'**
  String get pickupsOtpTitle;

  /// No description provided for @pickupsOtpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi OTP 6 số cho phụ huynh để xác minh người đón ngoài danh sách.'**
  String get pickupsOtpSubtitle;

  /// No description provided for @pickupsOtpPickerName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón hộ'**
  String get pickupsOtpPickerName;

  /// No description provided for @pickupsOtpPickerPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT người đón hộ'**
  String get pickupsOtpPickerPhone;

  /// No description provided for @pickupsOtpRelationship.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ'**
  String get pickupsOtpRelationship;

  /// No description provided for @pickupsOtpIdLast4.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD'**
  String get pickupsOtpIdLast4;

  /// No description provided for @pickupsOtpSendAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP cho phụ huynh'**
  String get pickupsOtpSendAction;

  /// No description provided for @pickupsOtpSentHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi mã OTP tới phụ huynh (SĐT đuôi {last4}, hiệu lực tới {expiry}). Nhập 6 số phụ huynh cung cấp.'**
  String pickupsOtpSentHint(String last4, String expiry);

  /// No description provided for @pickupsOtpCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP 6 chữ số'**
  String get pickupsOtpCodeLabel;

  /// No description provided for @pickupsOtpVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh OTP'**
  String get pickupsOtpVerifyAction;

  /// No description provided for @pickupsOtpVerifiedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh OTP. Chọn học sinh để hoàn tất bàn giao.'**
  String get pickupsOtpVerifiedSuccess;

  /// No description provided for @pickupsOtpErrorName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ tên người đón hộ hợp lệ.'**
  String get pickupsOtpErrorName;

  /// No description provided for @pickupsOtpErrorPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người đón hộ chưa hợp lệ (8–20 ký tự).'**
  String get pickupsOtpErrorPhone;

  /// No description provided for @pickupsOtpErrorIdLast4.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD phải gồm đúng 4 chữ số.'**
  String get pickupsOtpErrorIdLast4;

  /// No description provided for @pickupsOtpErrorCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP phải gồm đúng 6 chữ số.'**
  String get pickupsOtpErrorCode;

  /// No description provided for @pickupsOtpChangeStudent.
  ///
  /// In vi, this message translates to:
  /// **'Đổi bé'**
  String get pickupsOtpChangeStudent;

  /// No description provided for @pickupsOtpSearchEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp.'**
  String get pickupsOtpSearchEmpty;

  /// No description provided for @pickupsOtpLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm học sinh'**
  String get pickupsOtpLoadMore;

  /// No description provided for @pickupsOtpCountdown.
  ///
  /// In vi, this message translates to:
  /// **'Còn hiệu lực: {remaining}'**
  String pickupsOtpCountdown(String remaining);

  /// No description provided for @pickupsOtpExpired.
  ///
  /// In vi, this message translates to:
  /// **'OTP đã hết hạn. Hãy quay lại để gửi mã mới.'**
  String get pickupsOtpExpired;

  /// No description provided for @pickupsOtpHandoverSeparationNotice.
  ///
  /// In vi, this message translates to:
  /// **'OTP chỉ tạo lịch đón hộ; cần xác nhận bàn giao tại lớp.'**
  String get pickupsOtpHandoverSeparationNotice;

  /// No description provided for @pickupsOtpUnknownOutcome.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả OTP do lỗi kết nối. Hãy hỏi phụ huynh hoặc tải lại danh sách trước khi gửi lại.'**
  String get pickupsOtpUnknownOutcome;

  /// No description provided for @pickupsStatAtSchool.
  ///
  /// In vi, this message translates to:
  /// **'Ở trường'**
  String get pickupsStatAtSchool;

  /// No description provided for @pickupsStatHandedOver.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả'**
  String get pickupsStatHandedOver;

  /// No description provided for @pickupsStatSubstitute.
  ///
  /// In vi, this message translates to:
  /// **'Đón hộ'**
  String get pickupsStatSubstitute;

  /// No description provided for @pickupsSafetyReloadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kiểm tra lại danh sách bàn giao'**
  String get pickupsSafetyReloadTitle;

  /// No description provided for @pickupsSafetyVerifyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu danh tính trước khi bàn giao'**
  String get pickupsSafetyVerifyTitle;

  /// No description provided for @pickupsSafetyVerifyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trực tiếp người đón, ảnh hồ sơ hoặc OTP đón hộ.'**
  String get pickupsSafetyVerifyMessage;

  /// No description provided for @pickupsReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lịch đón'**
  String get pickupsReviewTitle;

  /// No description provided for @pickupsReviewSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đúng bé, người đón và ngày giờ trước khi gửi.'**
  String get pickupsReviewSubtitle;

  /// No description provided for @pickupsReviewStudentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get pickupsReviewStudentLabel;

  /// No description provided for @pickupsReviewPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại'**
  String get pickupsReviewPhoneLabel;

  /// No description provided for @pickupsReviewTimeUnspecified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chỉ định'**
  String get pickupsReviewTimeUnspecified;

  /// No description provided for @rdPickupSchoolVerified.
  ///
  /// In vi, this message translates to:
  /// **'Đã trường xác minh'**
  String get rdPickupSchoolVerified;

  /// No description provided for @rdPickupNewPickerHint.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người đón trong danh sách?'**
  String get rdPickupNewPickerHint;

  /// No description provided for @rdPickupNewPickerBtn.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu thêm người đón'**
  String get rdPickupNewPickerBtn;

  /// No description provided for @rdPickupStudentHeader.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh: {studentName}'**
  String rdPickupStudentHeader(String studentName);

  /// No description provided for @rdPickupVerifyOtpBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh mã OTP đón bé'**
  String get rdPickupVerifyOtpBtn;

  /// No description provided for @rdPickupPastDateReadOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem lịch sử. Chỉ bàn giao hoặc hoàn tác trong hôm nay.'**
  String get rdPickupPastDateReadOnly;

  /// No description provided for @prinClearFilters.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get prinClearFilters;

  /// No description provided for @prinFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get prinFilterAll;

  /// No description provided for @prinViewDetails.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get prinViewDetails;

  /// No description provided for @prinRoleSchoolBoard.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu'**
  String get prinRoleSchoolBoard;

  /// No description provided for @prinSelfCreatedTag.
  ///
  /// In vi, this message translates to:
  /// **'Tự lập'**
  String get prinSelfCreatedTag;

  /// No description provided for @prinApproveRequest.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn'**
  String get prinApproveRequest;

  /// No description provided for @prinResponseNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú phản hồi'**
  String get prinResponseNoteLabel;

  /// No description provided for @prinRespondParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi phụ huynh'**
  String get prinRespondParentTitle;

  /// No description provided for @prinResponseContentMin3.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung phản hồi (tối thiểu 3 ký tự) *'**
  String get prinResponseContentMin3;

  /// No description provided for @prinSendResponse.
  ///
  /// In vi, this message translates to:
  /// **'Gửi phản hồi'**
  String get prinSendResponse;

  /// No description provided for @prinRejectReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối *'**
  String get prinRejectReasonRequired;

  /// No description provided for @prinRejectReasonMin5.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối (tối thiểu 5 ký tự) *'**
  String get prinRejectReasonMin5;

  /// No description provided for @prinRejectNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú từ chối *'**
  String get prinRejectNoteRequired;

  /// No description provided for @prinReturnReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Lý do trả lại *'**
  String get prinReturnReasonRequired;

  /// No description provided for @prinResolutionNoteRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú kết quả xử lý *'**
  String get prinResolutionNoteRequiredLabel;

  /// No description provided for @prinStatusClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get prinStatusClosed;

  /// No description provided for @prinStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get prinStatusInProgress;

  /// No description provided for @prinDaysCount.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String prinDaysCount(Object days);

  /// No description provided for @prinRecordsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hồ sơ'**
  String prinRecordsCount(int count);

  /// No description provided for @prinFieldReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get prinFieldReason;

  /// No description provided for @prinFieldCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày tạo'**
  String get prinFieldCreatedAt;

  /// No description provided for @prinFieldNeededBy.
  ///
  /// In vi, this message translates to:
  /// **'Cần trước ngày'**
  String get prinFieldNeededBy;

  /// No description provided for @prinFieldReviewNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú duyệt'**
  String get prinFieldReviewNote;

  /// No description provided for @prinFieldDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Phòng ban'**
  String get prinFieldDepartment;

  /// No description provided for @prinFieldTotalEstimate.
  ///
  /// In vi, this message translates to:
  /// **'Tổng dự toán'**
  String get prinFieldTotalEstimate;

  /// No description provided for @prinChildInClass.
  ///
  /// In vi, this message translates to:
  /// **'Bé {studentName} ({className})'**
  String prinChildInClass(String studentName, String className);

  /// No description provided for @prinWeekAndClass.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week} · {className}'**
  String prinWeekAndClass(int week, String className);

  /// No description provided for @prinClassPeriodSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{className} · Kỳ {period}'**
  String prinClassPeriodSubtitle(String className, String period);

  /// No description provided for @prinClassParentSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{className} · PH: {parent}'**
  String prinClassParentSubtitle(String className, String parent);

  /// No description provided for @prinCreatedByLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người lập: {name}'**
  String prinCreatedByLabel(String name);

  /// No description provided for @prinVpApprovalsBarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt chuyên môn'**
  String get prinVpApprovalsBarTitle;

  /// No description provided for @prinApprovalsBarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm Phê duyệt'**
  String get prinApprovalsBarTitle;

  /// No description provided for @prinDecisionHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử duyệt'**
  String get prinDecisionHistoryBtn;

  /// No description provided for @prinVpApprovalsEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'PHÓ HIỆU TRƯỞNG · CHUYÊN MÔN'**
  String get prinVpApprovalsEyebrow;

  /// No description provided for @prinApprovalsEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BAN GIÁM ĐỐC · PHÊ DUYỆT'**
  String get prinApprovalsEyebrow;

  /// No description provided for @prinVpApprovalsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt Chuyên môn & Bán trú'**
  String get prinVpApprovalsTitle;

  /// No description provided for @prinApprovalsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt toàn trường'**
  String get prinApprovalsTitle;

  /// No description provided for @prinVpApprovalsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt thực đơn tuần, đơn nghỉ phép và phản hồi hồ sơ phụ huynh.'**
  String get prinVpApprovalsSubtitle;

  /// No description provided for @prinApprovalsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bảng lương, chi vận hành, hoàn học phí, nhân sự và bếp ăn.'**
  String get prinApprovalsSubtitle;

  /// No description provided for @prinTabMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get prinTabMenus;

  /// No description provided for @prinTabLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép'**
  String get prinTabLeaves;

  /// No description provided for @prinTabParentsStudents.
  ///
  /// In vi, this message translates to:
  /// **'PH & HS'**
  String get prinTabParentsStudents;

  /// No description provided for @prinTabFinance.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính'**
  String get prinTabFinance;

  /// No description provided for @prinTabHr.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get prinTabHr;

  /// No description provided for @prinTabKitchenProcurement.
  ///
  /// In vi, this message translates to:
  /// **'Bếp & Mua'**
  String get prinTabKitchenProcurement;

  /// No description provided for @prinApprovalsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên nhân sự, học sinh, lớp hoặc nội dung...'**
  String get prinApprovalsSearchHint;

  /// No description provided for @prinResolveEmergencyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc chế độ khẩn cấp?'**
  String get prinResolveEmergencyTitle;

  /// No description provided for @prinResolveEmergencyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận tình huống tại cổng trường đã an toàn để tắt cảnh báo khẩn cấp.'**
  String get prinResolveEmergencyMessage;

  /// No description provided for @prinResolveEmergencyReasonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xử lý tình huống khẩn cấp'**
  String get prinResolveEmergencyReasonTitle;

  /// No description provided for @prinConfirmEndEmergency.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kết thúc'**
  String get prinConfirmEndEmergency;

  /// No description provided for @prinVpWorkspaceSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian Phó Hiệu trưởng — Chuyên môn & Bán trú'**
  String get prinVpWorkspaceSubtitle;

  /// No description provided for @prinSystemNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo hệ thống'**
  String get prinSystemNotifications;

  /// No description provided for @prinSendInternalDirective.
  ///
  /// In vi, this message translates to:
  /// **'Gửi chỉ đạo nội bộ'**
  String get prinSendInternalDirective;

  /// No description provided for @prinVpHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BAN GIÁM ĐỐC · PHÓ HIỆU TRƯỞNG'**
  String get prinVpHomeEyebrow;

  /// No description provided for @prinHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BAN GIÁM ĐỐC · HIỆU TRƯỞNG'**
  String get prinHomeEyebrow;

  /// No description provided for @prinVpHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên môn & Bán trú'**
  String get prinVpHomeTitle;

  /// No description provided for @prinHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan điều hành'**
  String get prinHomeTitle;

  /// No description provided for @prinHomePartialSummaryError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải đầy đủ số liệu tổng quan'**
  String get prinHomePartialSummaryError;

  /// No description provided for @prinQuickActionsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tác vụ điều hành nhanh'**
  String get prinQuickActionsHeader;

  /// No description provided for @prinApproveStudentLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn nghỉ học sinh?'**
  String get prinApproveStudentLeaveTitle;

  /// No description provided for @prinRejectStudentLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối đơn nghỉ học sinh'**
  String get prinRejectStudentLeaveTitle;

  /// No description provided for @prinApproveProfileChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt sửa hồ sơ học sinh?'**
  String get prinApproveProfileChangeTitle;

  /// No description provided for @prinApplyProfileInfoConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng thông tin mới cho bé {studentName}?'**
  String prinApplyProfileInfoConfirm(String studentName);

  /// No description provided for @prinRejectProfileChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối sửa hồ sơ'**
  String get prinRejectProfileChangeTitle;

  /// No description provided for @prinCloseIncidentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đóng sự cố an ninh'**
  String get prinCloseIncidentTitle;

  /// No description provided for @prinIncidentResolutionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xử lý sự cố *'**
  String get prinIncidentResolutionRequired;

  /// No description provided for @prinConfirmClose.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đóng'**
  String get prinConfirmClose;

  /// No description provided for @prinEndEmergencyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc chế độ khẩn cấp'**
  String get prinEndEmergencyTitle;

  /// No description provided for @prinEndEmergencyBtn.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc khẩn cấp'**
  String get prinEndEmergencyBtn;

  /// No description provided for @prinCreateClassBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lớp'**
  String get prinCreateClassBtn;

  /// No description provided for @prinOpsBarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành nhà trường'**
  String get prinOpsBarTitle;

  /// No description provided for @prinOpsEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BAN GIÁM ĐỐC · VẬN HÀNH'**
  String get prinOpsEyebrow;

  /// No description provided for @prinOpsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học, Phụ huynh & Cổng'**
  String get prinOpsTitle;

  /// No description provided for @prinOpsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý lớp học, chuyển lớp, phản hồi phụ huynh và giám sát an ninh cổng.'**
  String get prinOpsSubtitle;

  /// No description provided for @prinOpsTabClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp & HS'**
  String get prinOpsTabClasses;

  /// No description provided for @prinOpsTabParents.
  ///
  /// In vi, this message translates to:
  /// **'PH & Hồ sơ'**
  String get prinOpsTabParents;

  /// No description provided for @prinOpsTabSecurity.
  ///
  /// In vi, this message translates to:
  /// **'An ninh'**
  String get prinOpsTabSecurity;

  /// No description provided for @prinStatClassrooms.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get prinStatClassrooms;

  /// No description provided for @prinStatStudents.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get prinStatStudents;

  /// No description provided for @prinStatNoHomeroom.
  ///
  /// In vi, this message translates to:
  /// **'Chưa GVCN'**
  String get prinStatNoHomeroom;

  /// No description provided for @prinStatStudentLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ HS'**
  String get prinStatStudentLeaves;

  /// No description provided for @prinStatParentFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý PH'**
  String get prinStatParentFeedback;

  /// No description provided for @prinStatProfileChanges.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hồ sơ'**
  String get prinStatProfileChanges;

  /// No description provided for @prinStatGateArrived.
  ///
  /// In vi, this message translates to:
  /// **'Qua cổng'**
  String get prinStatGateArrived;

  /// No description provided for @prinStatVisitorsInside.
  ///
  /// In vi, this message translates to:
  /// **'Khách vào'**
  String get prinStatVisitorsInside;

  /// No description provided for @prinStatOpenIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố mở'**
  String get prinStatOpenIncidents;

  /// No description provided for @prinReportTabQuality.
  ///
  /// In vi, this message translates to:
  /// **'Chất lượng'**
  String get prinReportTabQuality;

  /// No description provided for @prinReportTabAbsence.
  ///
  /// In vi, this message translates to:
  /// **'Vắng mặt'**
  String get prinReportTabAbsence;

  /// No description provided for @prinReportTabServings.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn'**
  String get prinReportTabServings;

  /// No description provided for @prinReportTabSecurityHr.
  ///
  /// In vi, this message translates to:
  /// **'An ninh & HR'**
  String get prinReportTabSecurityHr;

  /// No description provided for @prinVpReportsBarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo Chuyên môn'**
  String get prinVpReportsBarTitle;

  /// No description provided for @prinReportsBarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo Điều hành'**
  String get prinReportsBarTitle;

  /// No description provided for @prinSavedReportsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo đã lưu'**
  String get prinSavedReportsTooltip;

  /// No description provided for @prinVpReportsEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'PHÓ HIỆU TRƯỞNG · BÁO CÁO'**
  String get prinVpReportsEyebrow;

  /// No description provided for @prinReportsEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'BAN GIÁM ĐỐC · BÁO CÁO'**
  String get prinReportsEyebrow;

  /// No description provided for @prinVpReportsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo Chuyên môn & Suất ăn'**
  String get prinVpReportsTitle;

  /// No description provided for @prinReportsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo Tổng hợp Toàn trường'**
  String get prinReportsTitle;

  /// No description provided for @prinVpReportsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi chất lượng lớp học, tình hình vắng mặt và kế hoạch suất ăn hằng ngày.'**
  String get prinVpReportsSubtitle;

  /// No description provided for @prinReportsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán thu-chi, chất lượng lớp, vắng mặt, suất ăn, an ninh cổng và kiểm toán HR.'**
  String get prinReportsSubtitle;

  /// No description provided for @prinSavedReportsBtn.
  ///
  /// In vi, this message translates to:
  /// **'Bản đã lưu'**
  String get prinSavedReportsBtn;

  /// No description provided for @prinMealDateChip.
  ///
  /// In vi, this message translates to:
  /// **'Ngày suất ăn: {date}'**
  String prinMealDateChip(String date);

  /// No description provided for @prinReportsPartialError.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu báo cáo chưa tải được'**
  String get prinReportsPartialError;

  /// No description provided for @prinConfirmPayrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bảng lương?'**
  String get prinConfirmPayrollTitle;

  /// No description provided for @prinConfirmPayrollMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chốt bảng lương cho {employeeName} tháng {month}/{year}.'**
  String prinConfirmPayrollMessage(String employeeName, int month, int year);

  /// No description provided for @prinConfirmApprove.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận duyệt'**
  String get prinConfirmApprove;

  /// No description provided for @prinReopenPayrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại phiếu lương'**
  String get prinReopenPayrollTitle;

  /// No description provided for @prinReopenReasonMin10.
  ///
  /// In vi, this message translates to:
  /// **'Lý do mở lại (tối thiểu 10 ký tự) *'**
  String get prinReopenReasonMin10;

  /// No description provided for @prinReopenPayslipBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại phiếu'**
  String get prinReopenPayslipBtn;

  /// No description provided for @prinApproveExpenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt đề xuất chi?'**
  String get prinApproveExpenseTitle;

  /// No description provided for @prinApproveExpenseMessage.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt chi cho {payee}?'**
  String prinApproveExpenseMessage(String payee);

  /// No description provided for @prinRejectExpenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối đề xuất chi'**
  String get prinRejectExpenseTitle;

  /// No description provided for @prinApproveRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt hoàn học phí?'**
  String get prinApproveRefundTitle;

  /// No description provided for @prinApproveRefundMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận duyệt hoàn học phí cho bé {studentName}?'**
  String prinApproveRefundMessage(String studentName);

  /// No description provided for @prinRejectRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối hoàn học phí'**
  String get prinRejectRefundTitle;

  /// No description provided for @prinApproveStaffLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn nghỉ phép?'**
  String get prinApproveStaffLeaveTitle;

  /// No description provided for @prinApproveStaffLeaveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn nghỉ {days} ngày của {employeeName}?'**
  String prinApproveStaffLeaveMessage(Object days, String employeeName);

  /// No description provided for @prinRejectStaffLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối đơn nghỉ phép'**
  String get prinRejectStaffLeaveTitle;

  /// No description provided for @prinApproveCorrectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt bổ sung chấm công?'**
  String get prinApproveCorrectionTitle;

  /// No description provided for @prinApproveCorrectionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn của {employeeName} lúc {time}?'**
  String prinApproveCorrectionMessage(String employeeName, String time);

  /// No description provided for @prinRejectCorrectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối bổ sung chấm công'**
  String get prinRejectCorrectionTitle;

  /// No description provided for @prinApproveMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt & công bố thực đơn?'**
  String get prinApproveMenuTitle;

  /// No description provided for @prinApproveMenuMessage.
  ///
  /// In vi, this message translates to:
  /// **'Công bố thực đơn tuần {week} lớp {className}?'**
  String prinApproveMenuMessage(int week, String className);

  /// No description provided for @prinReturnMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại thực đơn chỉnh sửa'**
  String get prinReturnMenuTitle;

  /// No description provided for @prinApproveKitchenReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đề xuất bếp?'**
  String get prinApproveKitchenReqTitle;

  /// No description provided for @prinRejectKitchenReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối đề xuất bếp'**
  String get prinRejectKitchenReqTitle;

  /// No description provided for @prinApproveProcurementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đề xuất mua sắm?'**
  String get prinApproveProcurementTitle;

  /// No description provided for @prinRejectProcurementTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối đề xuất mua sắm'**
  String get prinRejectProcurementTitle;

  /// No description provided for @prinRespondFeedbackDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi góp ý phụ huynh'**
  String get prinRespondFeedbackDialogTitle;

  /// No description provided for @prinApproveChildProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt cập nhật hồ sơ bé?'**
  String get prinApproveChildProfileTitle;

  /// No description provided for @prinApplyChangesForChild.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng thay đổi cho bé {studentName}?'**
  String prinApplyChangesForChild(String studentName);

  /// No description provided for @prinRejectProfileReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối yêu cầu đổi hồ sơ'**
  String get prinRejectProfileReqTitle;

  /// No description provided for @prinClosePeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chốt & khóa kỳ kế toán'**
  String get prinClosePeriodTitle;

  /// No description provided for @prinReopenPeriodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại kỳ kế toán'**
  String get prinReopenPeriodTitle;

  /// No description provided for @prinClosePeriodAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác khóa sổ tài chính'**
  String get prinClosePeriodAlertTitle;

  /// No description provided for @prinReopenPeriodAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác mở lại sổ đã chốt'**
  String get prinReopenPeriodAlertTitle;

  /// No description provided for @prinClosePeriodAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi khóa kỳ, kế toán sẽ không thể ghi nhận thu/chi, điều chỉnh hóa đơn hay đối soát mới trong tháng này.'**
  String get prinClosePeriodAlertMsg;

  /// No description provided for @prinReopenPeriodAlertMsg.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại kỳ cho phép điều chỉnh chứng từ đã khóa và sẽ được ghi nhận vào nhật ký kiểm toán.'**
  String get prinReopenPeriodAlertMsg;

  /// No description provided for @prinPeriodReasonMin10.
  ///
  /// In vi, this message translates to:
  /// **'Căn cứ / lý do (tối thiểu 10 ký tự) *'**
  String get prinPeriodReasonMin10;

  /// No description provided for @prinClosePeriodReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Đã hoàn tất đối soát quỹ và chốt bảng lương tháng'**
  String get prinClosePeriodReasonHint;

  /// No description provided for @prinReopenPeriodReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Mở điều chỉnh hóa đơn sai lệch'**
  String get prinReopenPeriodReasonHint;

  /// No description provided for @prinSlideReadyHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã đủ căn cứ — kéo thanh trượt sang phải để xác nhận gửi máy chủ.'**
  String get prinSlideReadyHint;

  /// No description provided for @prinSlideNeedMoreChars.
  ///
  /// In vi, this message translates to:
  /// **'Nhập thêm {remaining} ký tự để mở khóa thanh trượt xác nhận.'**
  String prinSlideNeedMoreChars(int remaining);

  /// No description provided for @prinSlideToClosePeriod.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để chốt & khóa kỳ'**
  String get prinSlideToClosePeriod;

  /// No description provided for @prinSlideToReopenPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để mở lại kỳ kế toán'**
  String get prinSlideToReopenPeriod;

  /// No description provided for @prinPeriodClosedConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận khóa kỳ'**
  String get prinPeriodClosedConfirmed;

  /// No description provided for @prinPeriodReopenedConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận mở kỳ'**
  String get prinPeriodReopenedConfirmed;

  /// No description provided for @prinExpenseCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Người lập: {requester} · Nhóm: {category}'**
  String prinExpenseCardSubtitle(String requester, String category);

  /// No description provided for @prinNoSelfApproveProposal.
  ///
  /// In vi, this message translates to:
  /// **'Người lập không được tự duyệt đề xuất của mình.'**
  String get prinNoSelfApproveProposal;

  /// No description provided for @prinRefundCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period} · Đề nghị bởi: {requester}'**
  String prinRefundCardSubtitle(String period, String requester);

  /// No description provided for @prinRefundHighlight.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn {amount} — {reason}'**
  String prinRefundHighlight(String amount, String reason);

  /// No description provided for @prinApproveRefundBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt hoàn phí'**
  String get prinApproveRefundBtn;

  /// No description provided for @prinNoSelfApproveRequest.
  ///
  /// In vi, this message translates to:
  /// **'Người lập không được tự duyệt yêu cầu của mình.'**
  String get prinNoSelfApproveRequest;

  /// No description provided for @prinMonthlyPayrollHeader.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương tháng ({count})'**
  String prinMonthlyPayrollHeader(int count);

  /// No description provided for @prinShowSalaryShort.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lương'**
  String get prinShowSalaryShort;

  /// No description provided for @prinHideSalaryShort.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn lương'**
  String get prinHideSalaryShort;

  /// No description provided for @prinEmptyPayrollQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có bảng lương chờ xác nhận hoặc mở lại trong tháng này.'**
  String get prinEmptyPayrollQueue;

  /// No description provided for @prinOperatingExpenseHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất chi vận hành ({count})'**
  String prinOperatingExpenseHeader(int count);

  /// No description provided for @prinEmptyExpenseQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có đề xuất chi vận hành đang chờ duyệt.'**
  String get prinEmptyExpenseQueue;

  /// No description provided for @prinRefundRequestHeader.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu hoàn học phí ({count})'**
  String prinRefundRequestHeader(int count);

  /// No description provided for @prinEmptyRefundQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu hoàn học phí chờ duyệt.'**
  String get prinEmptyRefundQueue;

  /// No description provided for @prinAccountingPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ kế toán {period}'**
  String prinAccountingPeriodLabel(String period);

  /// No description provided for @prinPeriodLastUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật gần nhất: {actor} · Phiên bản {revision}'**
  String prinPeriodLastUpdated(String actor, int revision);

  /// No description provided for @prinPeriodClosedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã khóa kỳ'**
  String get prinPeriodClosedChip;

  /// No description provided for @prinPeriodOpenChip.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở'**
  String get prinPeriodOpenChip;

  /// No description provided for @prinSourceChangedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nguồn thay đổi'**
  String get prinSourceChangedTitle;

  /// No description provided for @prinSourceChangedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện chứng từ cập nhật sau lần chốt kỳ gần nhất. Vui lòng đối chiếu trước khi chốt lại.'**
  String get prinSourceChangedMessage;

  /// No description provided for @prinCloseMonthPeriodBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chốt & khóa kỳ tháng'**
  String get prinCloseMonthPeriodBtn;

  /// No description provided for @prinPayrollWorkdaysSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{department} · Công {actual}/{standard}'**
  String prinPayrollWorkdaysSubtitle(String department, Object actual, int standard);

  /// No description provided for @prinNetSalaryHighlight.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh (Net): {amount}'**
  String prinNetSalaryHighlight(String amount);

  /// No description provided for @prinApprovePayrollBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt lương'**
  String get prinApprovePayrollBtn;

  /// No description provided for @prinNoSelfApprovePayrollShort.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tự duyệt phiếu lương của mình.'**
  String get prinNoSelfApprovePayrollShort;

  /// No description provided for @prinStaffLeaveHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ phép nhân sự ({count})'**
  String prinStaffLeaveHeader(int count);

  /// No description provided for @prinEmptyStaffLeaveQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn nghỉ phép nhân sự chờ duyệt.'**
  String get prinEmptyStaffLeaveQueue;

  /// No description provided for @prinLeaveDateRangeDays.
  ///
  /// In vi, this message translates to:
  /// **'{start} → {end} · {days} ngày'**
  String prinLeaveDateRangeDays(String start, String end, Object days);

  /// No description provided for @prinApproveLeaveBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt nghỉ'**
  String get prinApproveLeaveBtn;

  /// No description provided for @prinCorrectionHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đơn bổ sung chấm công ({count})'**
  String prinCorrectionHeader(int count);

  /// No description provided for @prinEmptyCorrectionQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn bổ sung chấm công chờ duyệt.'**
  String get prinEmptyCorrectionQueue;

  /// No description provided for @prinCorrectionSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{type} · {date} lúc {time}'**
  String prinCorrectionSubtitle(String type, String date, String time);

  /// No description provided for @prinNoSelfApproveOwnSlip.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tự duyệt phiếu của mình.'**
  String get prinNoSelfApproveOwnSlip;

  /// No description provided for @prinPendingMenusHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần chờ duyệt ({count})'**
  String prinPendingMenusHeader(int count);

  /// No description provided for @prinEmptyMenusQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có thực đơn tuần nào chờ phê duyệt.'**
  String get prinEmptyMenusQueue;

  /// No description provided for @prinKitchenRequestsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất nhà bếp ({count})'**
  String prinKitchenRequestsHeader(int count);

  /// No description provided for @prinEmptyKitchenRequestsQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có đề xuất bếp chờ xử lý.'**
  String get prinEmptyKitchenRequestsQueue;

  /// No description provided for @prinKitchenReqSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bếp: {requester} · {count} hạng mục'**
  String prinKitchenReqSubtitle(String requester, int count);

  /// No description provided for @prinEstimatedCostHighlight.
  ///
  /// In vi, this message translates to:
  /// **'Dự toán: {amount}'**
  String prinEstimatedCostHighlight(String amount);

  /// No description provided for @prinApproveProposalBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đề xuất'**
  String get prinApproveProposalBtn;

  /// No description provided for @prinProcurementHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất mua sắm ({count})'**
  String prinProcurementHeader(int count);

  /// No description provided for @prinEmptyProcurementQueue.
  ///
  /// In vi, this message translates to:
  /// **'Không có đề xuất mua sắm chờ phê duyệt.'**
  String get prinEmptyProcurementQueue;

  /// No description provided for @prinDeptItemCountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{department} · {count} hạng mục'**
  String prinDeptItemCountSubtitle(String department, int count);

  /// No description provided for @prinApproveProcurementBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt mua sắm'**
  String get prinApproveProcurementBtn;

  /// No description provided for @prinViewWeeklyMenu.
  ///
  /// In vi, this message translates to:
  /// **'Xem thực đơn tuần'**
  String get prinViewWeeklyMenu;

  /// No description provided for @prinMenuDateCreatorSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{start} → {end} · Lập bởi: {creator}'**
  String prinMenuDateCreatorSubtitle(String start, String end, String creator);

  /// No description provided for @prinMenuAllergyWarningText.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} lưu ý dị ứng cần kiểm tra kỹ trước khi công bố.'**
  String prinMenuAllergyWarningText(int count);

  /// No description provided for @prinMenuReadyPublishText.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn năm học {year} sẵn sàng công bố cho phụ huynh.'**
  String prinMenuReadyPublishText(String year);

  /// No description provided for @prinApproveAndPublish.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt công bố'**
  String get prinApproveAndPublish;

  /// No description provided for @prinReturnForEdit.
  ///
  /// In vi, this message translates to:
  /// **'Trả lại sửa'**
  String get prinReturnForEdit;

  /// No description provided for @prinAllergyCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} dị ứng'**
  String prinAllergyCountChip(int count);

  /// No description provided for @prinReadyChip.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng'**
  String get prinReadyChip;

  /// No description provided for @prinNoSelfApproveMenu.
  ///
  /// In vi, this message translates to:
  /// **'Người lập thực đơn không thể tự phê duyệt.'**
  String get prinNoSelfApproveMenu;

  /// No description provided for @prinStudentLeaveHeader.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ học sinh'**
  String get prinStudentLeaveHeader;

  /// No description provided for @prinEmptyStudentLeaveQueue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn xin nghỉ học sinh cần xử lý.'**
  String get prinEmptyStudentLeaveQueue;

  /// No description provided for @prinStudentLeaveSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{start} → {end} · PH: {parent}'**
  String prinStudentLeaveSubtitle(String start, String end, String parent);

  /// No description provided for @prinParentFeedbackHeader.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý phụ huynh ({count})'**
  String prinParentFeedbackHeader(int count);

  /// No description provided for @prinEmptyParentFeedbackQueue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có góp ý phụ huynh chờ phản hồi.'**
  String get prinEmptyParentFeedbackQueue;

  /// No description provided for @prinFeedbackCardSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bé {student} ({className}) · PH: {parent}'**
  String prinFeedbackCardSubtitle(String student, String className, String parent);

  /// No description provided for @prinSchoolResponsePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi nhà trường: {response}'**
  String prinSchoolResponsePrefix(String response);

  /// No description provided for @prinUpdateResponseBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật phản hồi'**
  String get prinUpdateResponseBtn;

  /// No description provided for @prinProfileChangeHeader.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu sửa hồ sơ học sinh ({count})'**
  String prinProfileChangeHeader(int count);

  /// No description provided for @prinEmptyProfileChangeQueue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu cập nhật hồ sơ học sinh.'**
  String get prinEmptyProfileChangeQueue;

  /// No description provided for @prinParentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh: {parent}'**
  String prinParentLabel(String parent);

  /// No description provided for @prinApproveUpdateBtn.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt cập nhật'**
  String get prinApproveUpdateBtn;

  /// No description provided for @prinRequestedFieldsPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Trường đề nghị sửa: {fields}'**
  String prinRequestedFieldsPrefix(String fields);

  /// No description provided for @prinProfileInfoFallback.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hồ sơ'**
  String get prinProfileInfoFallback;

  /// No description provided for @prinDetailPayrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương · {name}'**
  String prinDetailPayrollTitle(String name);

  /// No description provided for @prinDetailPayrollSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã NV: {code} · Kỳ {month}/{year}'**
  String prinDetailPayrollSubtitle(String code, int month, int year);

  /// No description provided for @prinNoDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân bộ phận'**
  String get prinNoDepartment;

  /// No description provided for @prinFieldPayrollRole.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò tính lương'**
  String get prinFieldPayrollRole;

  /// No description provided for @prinFieldActualWorkdays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công thực tế'**
  String get prinFieldActualWorkdays;

  /// No description provided for @prinWorkdaysRatioValue.
  ///
  /// In vi, this message translates to:
  /// **'{actual}/{standard} công'**
  String prinWorkdaysRatioValue(Object actual, int standard);

  /// No description provided for @prinFieldCurrentStatus.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái hiện tại'**
  String get prinFieldCurrentStatus;

  /// No description provided for @prinNoSelfApproveOwnPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không thể tự duyệt phiếu lương của chính mình.'**
  String get prinNoSelfApproveOwnPayroll;

  /// No description provided for @prinConfirmPayrollApprovalBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận duyệt lương'**
  String get prinConfirmPayrollApprovalBtn;

  /// No description provided for @prinDetailExpenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất chi · {payee}'**
  String prinDetailExpenseTitle(String payee);

  /// No description provided for @prinFieldExpenseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm chi'**
  String get prinFieldExpenseCategory;

  /// No description provided for @prinFieldRequestedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đề nghị'**
  String get prinFieldRequestedAmount;

  /// No description provided for @prinFieldExpenseDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chi'**
  String get prinFieldExpenseDesc;

  /// No description provided for @prinFieldCreatedDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày lập'**
  String get prinFieldCreatedDate;

  /// No description provided for @prinDetailRefundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn học phí · {student}'**
  String prinDetailRefundTitle(String student);

  /// No description provided for @prinFieldRefundAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền hoàn'**
  String get prinFieldRefundAmount;

  /// No description provided for @prinFieldRefundReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn phí'**
  String get prinFieldRefundReason;

  /// No description provided for @prinFieldRequester.
  ///
  /// In vi, this message translates to:
  /// **'Người đề nghị'**
  String get prinFieldRequester;

  /// No description provided for @prinFieldInvoiceCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã hóa đơn'**
  String get prinFieldInvoiceCode;

  /// No description provided for @prinDetailStaffLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ phép · {name}'**
  String prinDetailStaffLeaveTitle(String name);

  /// No description provided for @prinFieldLeaveDuration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian nghỉ'**
  String get prinFieldLeaveDuration;

  /// No description provided for @prinFieldLeaveDays.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày nghỉ'**
  String get prinFieldLeaveDays;

  /// No description provided for @prinDetailCorrectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bổ sung chấm công · {name}'**
  String prinDetailCorrectionTitle(String name);

  /// No description provided for @prinVersionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản v{version}'**
  String prinVersionLabel(int version);

  /// No description provided for @prinFieldWorkDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get prinFieldWorkDate;

  /// No description provided for @prinFieldRequestedTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đề nghị'**
  String get prinFieldRequestedTime;

  /// No description provided for @prinFieldAdjustmentReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do điều chỉnh'**
  String get prinFieldAdjustmentReason;

  /// No description provided for @prinNoSelfApproveOwnCorrection.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tự duyệt phiếu bổ sung chấm công của mình.'**
  String get prinNoSelfApproveOwnCorrection;

  /// No description provided for @prinFieldRequestType.
  ///
  /// In vi, this message translates to:
  /// **'Loại đề xuất'**
  String get prinFieldRequestType;

  /// No description provided for @prinFieldProcurementReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do mua sắm'**
  String get prinFieldProcurementReason;

  /// No description provided for @prinDetailStudentLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ HS · {student}'**
  String prinDetailStudentLeaveTitle(String student);

  /// No description provided for @prinDetailProfileChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ · {student}'**
  String prinDetailProfileChangeTitle(String student);

  /// No description provided for @prinFieldSubmittedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày gửi'**
  String get prinFieldSubmittedAt;

  /// No description provided for @prinRequestedUpdateFallback.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị cập nhật'**
  String get prinRequestedUpdateFallback;

  /// No description provided for @prinFieldGrossSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương gộp (Gross)'**
  String get prinFieldGrossSalary;

  /// No description provided for @prinFieldNetSalary.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh (Net)'**
  String get prinFieldNetSalary;

  /// No description provided for @prinShowSalaryAmount.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mức lương'**
  String get prinShowSalaryAmount;

  /// No description provided for @prinHideSalaryAmount.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mức lương'**
  String get prinHideSalaryAmount;

  /// No description provided for @prinProfileChangesSectionHeader.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đề nghị thay đổi ({count})'**
  String prinProfileChangesSectionHeader(int count);

  /// No description provided for @prinLineItemsSectionHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách hạng mục ({count})'**
  String prinLineItemsSectionHeader(int count);

  /// No description provided for @prinApprovalQueueHeader.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi chờ phê duyệt'**
  String get prinApprovalQueueHeader;

  /// No description provided for @prinApprovalQueueLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải danh sách chờ duyệt'**
  String get prinApprovalQueueLoadError;

  /// No description provided for @prinApprovalQueueEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có hồ sơ tồn đọng cần phê duyệt.'**
  String get prinApprovalQueueEmpty;

  /// No description provided for @prinTodayPriorityAlertsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo ưu tiên hôm nay'**
  String get prinTodayPriorityAlertsHeader;

  /// No description provided for @prinOperationalAlertsLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải cảnh báo điều hành'**
  String get prinOperationalAlertsLoadError;

  /// No description provided for @prinNoOperationalAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận cảnh báo điều hành.'**
  String get prinNoOperationalAlerts;

  /// No description provided for @prinChipMissingTeachers.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu GV: {count}'**
  String prinChipMissingTeachers(int count);

  /// No description provided for @prinChipSecurityIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố an ninh: {count}'**
  String prinChipSecurityIncidents(int count);

  /// No description provided for @prinChipMealDiscrepancies.
  ///
  /// In vi, this message translates to:
  /// **'Lệch suất ăn: {count}'**
  String prinChipMealDiscrepancies(int count);

  /// No description provided for @prinChipWaitingPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đón: {count} bé'**
  String prinChipWaitingPickup(int count);

  /// No description provided for @prinViewAlertDetails.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết cảnh báo'**
  String get prinViewAlertDetails;

  /// No description provided for @prinQueuePayroll.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương chờ duyệt'**
  String get prinQueuePayroll;

  /// No description provided for @prinQueueOperatingExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Chi vận hành chờ duyệt'**
  String get prinQueueOperatingExpenses;

  /// No description provided for @prinQueueRefunds.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn học phí chờ duyệt'**
  String get prinQueueRefunds;

  /// No description provided for @prinQueueStaffLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ phép nhân sự'**
  String get prinQueueStaffLeaves;

  /// No description provided for @prinQueueProfileChanges.
  ///
  /// In vi, this message translates to:
  /// **'Đổi hồ sơ học sinh'**
  String get prinQueueProfileChanges;

  /// No description provided for @prinQueueParentFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý phụ huynh'**
  String get prinQueueParentFeedback;

  /// No description provided for @prinOverdueDaysShort.
  ///
  /// In vi, this message translates to:
  /// **'Trễ {days}n'**
  String prinOverdueDaysShort(int days);

  /// No description provided for @prinNoMatchingRecordsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy hồ sơ phù hợp'**
  String get prinNoMatchingRecordsTitle;

  /// No description provided for @prinNoMatchingRecordsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử nhập từ khóa khác hoặc xóa bộ lọc tìm kiếm hiện tại.'**
  String get prinNoMatchingRecordsMsg;

  /// No description provided for @prinRecoveryConflictTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã thay đổi trên hệ thống'**
  String get prinRecoveryConflictTitle;

  /// No description provided for @prinRecoveryConflictMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu phê duyệt hoặc kỳ kế toán đã được cập nhật từ phiên khác. Hãy tải lại trạng thái mới nhất để đối chiếu.'**
  String get prinRecoveryConflictMessage;

  /// No description provided for @prinReloadStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại trạng thái'**
  String get prinReloadStatus;

  /// No description provided for @prinRecoveryUnknownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả thao tác phê duyệt'**
  String get prinRecoveryUnknownTitle;

  /// No description provided for @prinRecoveryUnknownWithDetail.
  ///
  /// In vi, this message translates to:
  /// **'{detail} Vui lòng tải lại trạng thái trước khi thao tác lại để tránh duyệt trùng.'**
  String prinRecoveryUnknownWithDetail(String detail);

  /// No description provided for @prinRecoveryUnknownMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối bị gián đoạn hoặc hết thời gian chờ. Hệ thống có thể đã xử lý yêu cầu — hãy tải lại trạng thái trước khi thử lại.'**
  String get prinRecoveryUnknownMessage;

  /// No description provided for @prinFilterPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lương'**
  String get prinFilterPayroll;

  /// No description provided for @prinFilterExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chi vận hành'**
  String get prinFilterExpense;

  /// No description provided for @prinFilterRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn phí'**
  String get prinFilterRefund;

  /// No description provided for @prinFilterTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get prinFilterTimekeeping;

  /// No description provided for @prinStatTotalPending.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chờ'**
  String get prinStatTotalPending;

  /// No description provided for @prinFilterKitchenReq.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất bếp'**
  String get prinFilterKitchenReq;

  /// No description provided for @prinFilterProcurement.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get prinFilterProcurement;

  /// No description provided for @prinFilterHasAllergy.
  ///
  /// In vi, this message translates to:
  /// **'Có dị ứng'**
  String get prinFilterHasAllergy;

  /// No description provided for @prinFilterTeachers.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get prinFilterTeachers;

  /// No description provided for @prinFilterFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý'**
  String get prinFilterFeedback;

  /// No description provided for @prinFilterUrgentAllergy.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên / Dị ứng'**
  String get prinFilterUrgentAllergy;

  /// No description provided for @prinBackToSentList.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách đã gửi'**
  String get prinBackToSentList;

  /// No description provided for @prinNoReceiptData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu biên nhận đọc.'**
  String get prinNoReceiptData;

  /// No description provided for @prinReadLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đọc'**
  String get prinReadLabel;

  /// No description provided for @prinReadRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ đọc'**
  String get prinReadRateLabel;

  /// No description provided for @prinRecipientsListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách người nhận ({count})'**
  String prinRecipientsListHeader(int count);

  /// No description provided for @prinNoRecipientsForNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có người nhận cho thông báo này.'**
  String get prinNoRecipientsForNotice;

  /// No description provided for @prinRoleReadAt.
  ///
  /// In vi, this message translates to:
  /// **'{role} · Đọc lúc {time}'**
  String prinRoleReadAt(String role, String time);

  /// No description provided for @prinNoDirectivesSentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chỉ đạo nào được gửi'**
  String get prinNoDirectivesSentTitle;

  /// No description provided for @prinNoDirectivesSentMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các thông báo chỉ đạo toàn trường đã phát hành sẽ hiển thị tại đây.'**
  String get prinNoDirectivesSentMsg;

  /// No description provided for @prinRecipientCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} người nhận'**
  String prinRecipientCount(int count);

  /// No description provided for @prinDirCatDirective.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo'**
  String get prinDirCatDirective;

  /// No description provided for @prinDirCatGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo chung'**
  String get prinDirCatGeneral;

  /// No description provided for @prinDirCatMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Lịch họp'**
  String get prinDirCatMeeting;

  /// No description provided for @prinPriorityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get prinPriorityNormal;

  /// No description provided for @prinPriorityImportant.
  ///
  /// In vi, this message translates to:
  /// **'Quan trọng'**
  String get prinPriorityImportant;

  /// No description provided for @prinPriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get prinPriorityUrgent;

  /// No description provided for @prinRoleKitchen.
  ///
  /// In vi, this message translates to:
  /// **'Bếp / Dinh dưỡng'**
  String get prinRoleKitchen;

  /// No description provided for @prinRoleAccountant.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán'**
  String get prinRoleAccountant;

  /// No description provided for @prinRoleGuard.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ'**
  String get prinRoleGuard;

  /// No description provided for @prinDirErrMissingTitleMsg.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập đầy đủ tiêu đề và nội dung chỉ đạo.'**
  String get prinDirErrMissingTitleMsg;

  /// No description provided for @prinDirErrNoRoles.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ít nhất một bộ phận nhận thông báo.'**
  String get prinDirErrNoRoles;

  /// No description provided for @prinDirErrMissingMeetingTime.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn đầy đủ ngày và giờ họp.'**
  String get prinDirErrMissingMeetingTime;

  /// No description provided for @prinDirErrMeetingPast.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm họp phải ở trong tương lai.'**
  String get prinDirErrMeetingPast;

  /// No description provided for @prinDirConfirmMeetingLine.
  ///
  /// In vi, this message translates to:
  /// **'\nThời gian họp: {time}'**
  String prinDirConfirmMeetingLine(String time);

  /// No description provided for @prinDirConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận phát hành thông báo?'**
  String get prinDirConfirmTitle;

  /// No description provided for @prinDirConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Loại: {category} · Mức độ: {priority}\nPhạm vi gửi ({count} bộ phận): {roles}.{meetingLine}\n\nThông báo sẽ được gửi ngay tới toàn bộ nhân sự thuộc các bộ phận đã chọn.'**
  String prinDirConfirmMessage(String category, String priority, int count, String roles, String meetingLine);

  /// No description provided for @prinConfirmSendBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi'**
  String get prinConfirmSendBtn;

  /// No description provided for @prinDirSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ / Chỉ đạo'**
  String get prinDirSheetTitle;

  /// No description provided for @prinDirTabCompose.
  ///
  /// In vi, this message translates to:
  /// **'Soạn chỉ đạo'**
  String get prinDirTabCompose;

  /// No description provided for @prinDirTabSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi'**
  String get prinDirTabSent;

  /// No description provided for @prinSelectMeetingDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày họp *'**
  String get prinSelectMeetingDate;

  /// No description provided for @prinSelectMeetingTime.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ họp *'**
  String get prinSelectMeetingTime;

  /// No description provided for @prinNoticeTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại thông báo'**
  String get prinNoticeTypeLabel;

  /// No description provided for @prinPriorityLevelLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức độ ưu tiên'**
  String get prinPriorityLevelLabel;

  /// No description provided for @prinRecipientDeptsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận nhận ({count})'**
  String prinRecipientDeptsLabel(int count);

  /// No description provided for @prinMeetingTimeRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian họp bắt buộc'**
  String get prinMeetingTimeRequiredLabel;

  /// No description provided for @prinTitleRequiredLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề *'**
  String get prinTitleRequiredLabel;

  /// No description provided for @prinDirectiveContentRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chỉ đạo *'**
  String get prinDirectiveContentRequired;

  /// No description provided for @prinLocationOptionalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm (tùy chọn)'**
  String get prinLocationOptionalLabel;

  /// No description provided for @prinContinueAndConfirmSend.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục & Xác nhận gửi'**
  String get prinContinueAndConfirmSend;

  /// No description provided for @prinClassListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách lớp học ({count})'**
  String prinClassListHeader(int count);

  /// No description provided for @prinEmptyClassList.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lớp học nào đang hoạt động.'**
  String get prinEmptyClassList;

  /// No description provided for @prinAgeYears.
  ///
  /// In vi, this message translates to:
  /// **'{range} tuổi'**
  String prinAgeYears(String range);

  /// No description provided for @prinClassRowSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{ageGroup} · {schoolYear} · GVCN: {teacher}'**
  String prinClassRowSubtitle(String ageGroup, String schoolYear, String teacher);

  /// No description provided for @prinUnassignedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân công'**
  String get prinUnassignedLabel;

  /// No description provided for @prinRatioChildren.
  ///
  /// In vi, this message translates to:
  /// **'{current}/{max} bé'**
  String prinRatioChildren(int current, int max);

  /// No description provided for @prinAssignHomeroomBtn.
  ///
  /// In vi, this message translates to:
  /// **'Phân công GVCN'**
  String get prinAssignHomeroomBtn;

  /// No description provided for @prinChangeHomeroomBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đổi GVCN'**
  String get prinChangeHomeroomBtn;

  /// No description provided for @prinStudentListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách học sinh ({count})'**
  String prinStudentListHeader(int count);

  /// No description provided for @prinStudentSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo họ tên hoặc mã học sinh...'**
  String get prinStudentSearchHint;

  /// No description provided for @prinAllClassesChip.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lớp'**
  String get prinAllClassesChip;

  /// No description provided for @prinNoMatchingStudentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp'**
  String get prinNoMatchingStudentsTitle;

  /// No description provided for @prinNoMatchingStudentsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử đổi lớp học hoặc xóa từ khóa tìm kiếm để xem lại toàn bộ danh sách.'**
  String get prinNoMatchingStudentsMsg;

  /// No description provided for @prinEmptyStudentList.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có học sinh nào trong danh sách.'**
  String get prinEmptyStudentList;

  /// No description provided for @prinUnassignedClassLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xếp lớp'**
  String get prinUnassignedClassLabel;

  /// No description provided for @prinChangeStatusBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đổi trạng thái'**
  String get prinChangeStatusBtn;

  /// No description provided for @prinTransferClassBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lớp'**
  String get prinTransferClassBtn;

  /// No description provided for @prinStudentStatusEnrolled.
  ///
  /// In vi, this message translates to:
  /// **'Đang học'**
  String get prinStudentStatusEnrolled;

  /// No description provided for @prinStudentStatusTempAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Tạm nghỉ'**
  String get prinStudentStatusTempAbsent;

  /// No description provided for @prinStudentStatusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhập học'**
  String get prinStudentStatusPending;

  /// No description provided for @prinStudentStatusTransferred.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển trường'**
  String get prinStudentStatusTransferred;

  /// No description provided for @prinStudentStatusGraduated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tốt nghiệp'**
  String get prinStudentStatusGraduated;

  /// No description provided for @prinStudentStatusWithdrawn.
  ///
  /// In vi, this message translates to:
  /// **'Thôi học'**
  String get prinStudentStatusWithdrawn;

  /// No description provided for @prinErrClassNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên lớp học.'**
  String get prinErrClassNameRequired;

  /// No description provided for @prinErrMaxSizeRange.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số tối đa phải từ 1 đến 60.'**
  String get prinErrMaxSizeRange;

  /// No description provided for @prinErrSchoolYearFormat.
  ///
  /// In vi, this message translates to:
  /// **'Năm học phải theo dạng YYYY-YYYY (ví dụ 2026-2027).'**
  String get prinErrSchoolYearFormat;

  /// No description provided for @prinCreateClassroomTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lớp học mới'**
  String get prinCreateClassroomTitle;

  /// No description provided for @prinClassNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Tên lớp *'**
  String get prinClassNameRequired;

  /// No description provided for @prinClassNameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Mầm 1, Chồi 2'**
  String get prinClassNameHint;

  /// No description provided for @prinAgeGroupLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tuổi'**
  String get prinAgeGroupLabel;

  /// No description provided for @prinMaxSizeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số tối đa (1–60) *'**
  String get prinMaxSizeRequired;

  /// No description provided for @prinSchoolYearRequired.
  ///
  /// In vi, this message translates to:
  /// **'Năm học (YYYY-YYYY) *'**
  String get prinSchoolYearRequired;

  /// No description provided for @prinCampusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở / Phân hiệu'**
  String get prinCampusLabel;

  /// No description provided for @prinCreateClassroomSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lớp học'**
  String get prinCreateClassroomSubmit;

  /// No description provided for @prinAssignHomeroomTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân công GVCN · {className}'**
  String prinAssignHomeroomTitle(String className);

  /// No description provided for @prinUnassignCurrentHomeroom.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ phân công GVCN hiện tại'**
  String get prinUnassignCurrentHomeroom;

  /// No description provided for @prinNoEligibleTeachers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách giáo viên đủ điều kiện.'**
  String get prinNoEligibleTeachers;

  /// No description provided for @prinCurrentChip.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại'**
  String get prinCurrentChip;

  /// No description provided for @prinTileAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo'**
  String get prinTileAlerts;

  /// No description provided for @prinTileAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get prinTileAttendance;

  /// No description provided for @prinTileKitchenStock.
  ///
  /// In vi, this message translates to:
  /// **'Bếp & Kho'**
  String get prinTileKitchenStock;

  /// No description provided for @prinOpsDrilldownHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu nhanh theo phân hệ (Chỉ đọc)'**
  String get prinOpsDrilldownHeader;

  /// No description provided for @prinOpenIncidentsBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} sự cố an ninh cổng chưa đóng'**
  String prinOpenIncidentsBannerTitle(int count);

  /// No description provided for @prinOpenIncidentsBannerMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào sự cố để xem đầy đủ diễn biến, ghi chỉ đạo quản lý hoặc đóng sự cố.'**
  String get prinOpenIncidentsBannerMsg;

  /// No description provided for @prinLiveGateHeader.
  ///
  /// In vi, this message translates to:
  /// **'Trực cổng trực tiếp ({date})'**
  String prinLiveGateHeader(String date);

  /// No description provided for @prinKpiGateStudents.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh qua cổng'**
  String get prinKpiGateStudents;

  /// No description provided for @prinGateRemainingDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đang trong trường: {remaining} · Đã về: {departed}'**
  String prinGateRemainingDeparted(int remaining, int departed);

  /// No description provided for @prinKpiPickupSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón trả'**
  String get prinKpiPickupSchedule;

  /// No description provided for @prinCompletedCountShort.
  ///
  /// In vi, this message translates to:
  /// **'{count} xong'**
  String prinCompletedCountShort(int count);

  /// No description provided for @prinWaitingPickupCount.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đón: {count}'**
  String prinWaitingPickupCount(int count);

  /// No description provided for @prinKpiVisitorsInside.
  ///
  /// In vi, this message translates to:
  /// **'Khách trong trường'**
  String get prinKpiVisitorsInside;

  /// No description provided for @prinKpiOpenIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố đang mở'**
  String get prinKpiOpenIncidents;

  /// No description provided for @prinGateIncidentsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố an ninh cổng ({count})'**
  String prinGateIncidentsHeader(int count);

  /// No description provided for @prinNoClosedIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự cố an ninh đã đóng trong danh sách.'**
  String get prinNoClosedIncidents;

  /// No description provided for @prinNoOpenIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có sự cố an ninh nào đang mở.'**
  String get prinNoOpenIncidents;

  /// No description provided for @prinReportedByDate.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo bởi: {reporter} · {date}'**
  String prinReportedByDate(String reporter, String date);

  /// No description provided for @prinAcknowledgedByChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiếp nhận bởi {name}'**
  String prinAcknowledgedByChip(String name);

  /// No description provided for @prinDirectivesCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} chỉ đạo'**
  String prinDirectivesCountChip(int count);

  /// No description provided for @prinViewAndInstructBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem & Chỉ đạo'**
  String get prinViewAndInstructBtn;

  /// No description provided for @prinAcknowledgeAlertBtn.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp nhận cảnh báo'**
  String get prinAcknowledgeAlertBtn;

  /// No description provided for @prinCloseIncidentBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đóng sự cố'**
  String get prinCloseIncidentBtn;

  /// No description provided for @prinSeveritySerious.
  ///
  /// In vi, this message translates to:
  /// **'Nghiêm trọng'**
  String get prinSeveritySerious;

  /// No description provided for @prinSeverityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Thông thường'**
  String get prinSeverityNormal;

  /// No description provided for @prinStudentStatusCurrentlyEnrolled.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo học'**
  String get prinStudentStatusCurrentlyEnrolled;

  /// No description provided for @prinChangeStudentStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi trạng thái · {studentName}'**
  String prinChangeStudentStatusTitle(String studentName);

  /// No description provided for @prinChangeReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do thay đổi'**
  String get prinChangeReasonLabel;

  /// No description provided for @prinSaveStatusBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trạng thái'**
  String get prinSaveStatusBtn;

  /// No description provided for @prinErrSelectTargetClass.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn lớp chuyển đến.'**
  String get prinErrSelectTargetClass;

  /// No description provided for @prinErrTransferReason.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do chuyển lớp.'**
  String get prinErrTransferReason;

  /// No description provided for @prinErrTransferFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không thể chuyển lớp học sinh.'**
  String get prinErrTransferFailed;

  /// No description provided for @prinTransferStudentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lớp · {studentName}'**
  String prinTransferStudentTitle(String studentName);

  /// No description provided for @prinCurrentClassLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lớp hiện tại: {className}'**
  String prinCurrentClassLabel(String className);

  /// No description provided for @prinSelectTargetClassLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lớp chuyển đến *'**
  String get prinSelectTargetClassLabel;

  /// No description provided for @prinTransferReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Lý do chuyển lớp *'**
  String get prinTransferReasonRequired;

  /// No description provided for @prinTransferringBtn.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuyển lớp...'**
  String get prinTransferringBtn;

  /// No description provided for @prinConfirmTransferBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận chuyển lớp'**
  String get prinConfirmTransferBtn;

  /// No description provided for @prinAlertsSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo điều hành'**
  String get prinAlertsSheetTitle;

  /// No description provided for @prinDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date}'**
  String prinDateLabel(String date);

  /// No description provided for @prinAlertsLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể tải dữ liệu cảnh báo'**
  String get prinAlertsLoadError;

  /// No description provided for @prinAlertsEmptyToday.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu cảnh báo cho hôm nay.'**
  String get prinAlertsEmptyToday;

  /// No description provided for @prinFilterKitchen.
  ///
  /// In vi, this message translates to:
  /// **'Bếp ăn'**
  String get prinFilterKitchen;

  /// No description provided for @prinFilterPickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get prinFilterPickup;

  /// No description provided for @prinFilterOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get prinFilterOverdue;

  /// No description provided for @prinFilterAllLevels.
  ///
  /// In vi, this message translates to:
  /// **'Mọi mức'**
  String get prinFilterAllLevels;

  /// No description provided for @prinNoMatchingAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo khớp bộ lọc'**
  String get prinNoMatchingAlertsTitle;

  /// No description provided for @prinNoMatchingAlertsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử chuyển bộ lọc về Tất cả để xem toàn bộ cảnh báo hôm nay.'**
  String get prinNoMatchingAlertsMsg;

  /// No description provided for @prinNoAlertsToHandle.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không ghi nhận cảnh báo điều hành nào cần xử lý.'**
  String get prinNoAlertsToHandle;

  /// No description provided for @prinAlertsSecHeader.
  ///
  /// In vi, this message translates to:
  /// **'An ninh cổng ({count})'**
  String prinAlertsSecHeader(int count);

  /// No description provided for @prinStatusOpenShort.
  ///
  /// In vi, this message translates to:
  /// **'Mở'**
  String get prinStatusOpenShort;

  /// No description provided for @prinAlertsHrHeader.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự & Ca trực ({count})'**
  String prinAlertsHrHeader(int count);

  /// No description provided for @prinAlertShortageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu GV: {className}'**
  String prinAlertShortageTitle(String className);

  /// No description provided for @prinAlertShortageSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiện diện {present}/{required} GV (thiếu {missing})'**
  String prinAlertShortageSubtitle(int present, int required, int missing);

  /// No description provided for @prinAlertUncoveredShiftTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực trống: {shiftType}'**
  String prinAlertUncoveredShiftTitle(String shiftType);

  /// No description provided for @prinAlertHeldInspectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm thực bị giữ: {mealType}'**
  String prinAlertHeldInspectionTitle(String mealType);

  /// No description provided for @prinDateAndInspector.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date} · {inspector}'**
  String prinDateAndInspector(String date, String inspector);

  /// No description provided for @prinAlertAllergyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng: {studentName}'**
  String prinAlertAllergyTitle(String studentName);

  /// No description provided for @prinAlertAllergyDish.
  ///
  /// In vi, this message translates to:
  /// **'Món {dish} ({matched})'**
  String prinAlertAllergyDish(String dish, String matched);

  /// No description provided for @prinAlertDiscrepancyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lệch suất ăn: {className}'**
  String prinAlertDiscrepancyTitle(String className);

  /// No description provided for @prinAlertNearExpiryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kho cận/hết hạn: {ingredient}'**
  String prinAlertNearExpiryTitle(String ingredient);

  /// No description provided for @prinQtyUnitExpColon.
  ///
  /// In vi, this message translates to:
  /// **'{qty} {unit} · HSD: {date}'**
  String prinQtyUnitExpColon(Object qty, String unit, String date);

  /// No description provided for @prinAlertPendingKitchenReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất bếp chờ duyệt: {title}'**
  String prinAlertPendingKitchenReqTitle(String title);

  /// No description provided for @prinAlertsKitchenHeader.
  ///
  /// In vi, this message translates to:
  /// **'Bếp ăn & An toàn thực phẩm ({count})'**
  String prinAlertsKitchenHeader(int count);

  /// No description provided for @prinAlertsPickupHeader.
  ///
  /// In vi, this message translates to:
  /// **'Trẻ đang chờ đón tại lớp ({count} lớp)'**
  String prinAlertsPickupHeader(int count);

  /// No description provided for @prinPickupClassSummary.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đón: {waiting} bé · Đã đón: {pickedUp} · Vắng: {absent}'**
  String prinPickupClassSummary(int waiting, int pickedUp, int absent);

  /// No description provided for @prinCountChildren.
  ///
  /// In vi, this message translates to:
  /// **'{count} bé'**
  String prinCountChildren(int count);

  /// No description provided for @prinAlertsOverdueHeader.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt & Nhiệm vụ quá hạn ({count})'**
  String prinAlertsOverdueHeader(int count);

  /// No description provided for @prinDueDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {date}'**
  String prinDueDateLabel(String date);

  /// No description provided for @prinCreatedDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lúc: {date}'**
  String prinCreatedDateLabel(String date);

  /// No description provided for @prinOpenApprovalCenterBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở Trung tâm Phê duyệt'**
  String get prinOpenApprovalCenterBtn;

  /// No description provided for @prinActivatedByLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kích hoạt bởi: {name}'**
  String prinActivatedByLabel(String name);

  /// No description provided for @prinEmergencyBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'KHẨN CẤP: {title}'**
  String prinEmergencyBannerTitle(String title);

  /// No description provided for @prinActivationDetailsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin kích hoạt'**
  String get prinActivationDetailsLabel;

  /// No description provided for @prinTagSecurity.
  ///
  /// In vi, this message translates to:
  /// **'AN NINH'**
  String get prinTagSecurity;

  /// No description provided for @prinRollingSecurityTitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} sự cố an ninh cổng đang mở'**
  String prinRollingSecurityTitle(int count);

  /// No description provided for @prinRollingSecuritySub.
  ///
  /// In vi, this message translates to:
  /// **'Mở tab Điều hành để tiếp nhận và theo dõi xử lý.'**
  String get prinRollingSecuritySub;

  /// No description provided for @prinTagHr.
  ///
  /// In vi, this message translates to:
  /// **'NHÂN SỰ'**
  String get prinTagHr;

  /// No description provided for @prinRollingHrTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {count} giáo viên đứng lớp hôm nay'**
  String prinRollingHrTitle(int count);

  /// No description provided for @prinRollingHrSub.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra phân công lớp học và điều phối nhân sự thay thế.'**
  String get prinRollingHrSub;

  /// No description provided for @prinTagKitchen.
  ///
  /// In vi, this message translates to:
  /// **'BẾP ĂN'**
  String get prinTagKitchen;

  /// No description provided for @prinRollingKitchenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} sai lệch suất ăn bán trú'**
  String prinRollingKitchenTitle(int count);

  /// No description provided for @prinRollingKitchenSub.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu thực đơn và số suất thực nhận tại các lớp.'**
  String get prinRollingKitchenSub;

  /// No description provided for @prinTagOverdue.
  ///
  /// In vi, this message translates to:
  /// **'QUÁ HẠN'**
  String get prinTagOverdue;

  /// No description provided for @prinRollingOverdueSub.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày — cần xử lý ưu tiên.'**
  String prinRollingOverdueSub(int days);

  /// No description provided for @prinQuickAssignTasks.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc'**
  String get prinQuickAssignTasks;

  /// No description provided for @prinQuickClassNotices.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get prinQuickClassNotices;

  /// No description provided for @prinQuickInternalDirective.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo nội bộ'**
  String get prinQuickInternalDirective;

  /// No description provided for @prinQuickNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get prinQuickNotifications;

  /// No description provided for @prinKpiTodayAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số đi học hôm nay'**
  String get prinKpiTodayAttendance;

  /// No description provided for @prinRateAndClasses.
  ///
  /// In vi, this message translates to:
  /// **'{rate}% · {classes} lớp'**
  String prinRateAndClasses(int rate, int classes);

  /// No description provided for @prinKpiCareAndPickup.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc & Đón trả'**
  String get prinKpiCareAndPickup;

  /// No description provided for @prinRatioClasses.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} lớp'**
  String prinRatioClasses(int done, int total);

  /// No description provided for @prinWaitingPickupChildren.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đón: {count} bé'**
  String prinWaitingPickupChildren(int count);

  /// No description provided for @prinKpiBoardingSample.
  ///
  /// In vi, this message translates to:
  /// **'Bán trú & Mẫu 24h'**
  String get prinKpiBoardingSample;

  /// No description provided for @prinRatioServings.
  ///
  /// In vi, this message translates to:
  /// **'{cooked}/{planned} suất'**
  String prinRatioServings(int cooked, int planned);

  /// No description provided for @prinSample24hDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu đủ mẫu 24h'**
  String get prinSample24hDone;

  /// No description provided for @prinSample24hCheck.
  ///
  /// In vi, this message translates to:
  /// **'Cần kiểm tra lưu mẫu 24h'**
  String get prinSample24hCheck;

  /// No description provided for @prinKpiStaffPresent.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự hiện diện'**
  String get prinKpiStaffPresent;

  /// No description provided for @prinMissingTeachersShort.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {count} GV đứng lớp'**
  String prinMissingTeachersShort(int count);

  /// No description provided for @prinFullTeacherCoverage.
  ///
  /// In vi, this message translates to:
  /// **'Đủ giáo viên đứng lớp'**
  String get prinFullTeacherCoverage;

  /// No description provided for @prinKpiMonthlyTuition.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí tháng'**
  String get prinKpiMonthlyTuition;

  /// No description provided for @prinCollectedRateOfBilled.
  ///
  /// In vi, this message translates to:
  /// **'Đạt {rate}% / {billed}'**
  String prinCollectedRateOfBilled(int rate, String billed);

  /// No description provided for @prinKpiOverdueDebt.
  ///
  /// In vi, this message translates to:
  /// **'Công nợ quá hạn'**
  String get prinKpiOverdueDebt;

  /// No description provided for @prinNetCashflowSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Dòng tiền ròng: {amount}'**
  String prinNetCashflowSubtitle(String amount);

  /// No description provided for @prinKpiNetPayrollPool.
  ///
  /// In vi, this message translates to:
  /// **'Quỹ lương thực lĩnh'**
  String get prinKpiNetPayrollPool;

  /// No description provided for @prinPendingSlipsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt: {count} phiếu'**
  String prinPendingSlipsSubtitle(int count);

  /// No description provided for @prinExcusedShort.
  ///
  /// In vi, this message translates to:
  /// **'Có phép'**
  String get prinExcusedShort;

  /// No description provided for @prinAbsentUnmarkedShort.
  ///
  /// In vi, this message translates to:
  /// **'Vắng/Chưa ĐD'**
  String get prinAbsentUnmarkedShort;

  /// No description provided for @prinTodayAttendanceBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ chuyên cần hôm nay'**
  String get prinTodayAttendanceBreakdown;

  /// No description provided for @prinAttendanceMeterSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh xong {done}/{total} lớp · Đã đón {pickedUp} bé'**
  String prinAttendanceMeterSubtitle(int done, int total, int pickedUp);

  /// No description provided for @prinSectionFinancePayroll.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính & Quỹ lương'**
  String get prinSectionFinancePayroll;

  /// No description provided for @prinTuitionCollectionBreakdown.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu thu học phí tháng {period}'**
  String prinTuitionCollectionBreakdown(String period);

  /// No description provided for @prinAchievedPercent.
  ///
  /// In vi, this message translates to:
  /// **'Đạt {rate}%'**
  String prinAchievedPercent(int rate);

  /// No description provided for @prinCollectedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu'**
  String get prinCollectedLabel;

  /// No description provided for @prinRemainingReceivable.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải thu'**
  String get prinRemainingReceivable;

  /// No description provided for @prinSectionAcademicBoarding.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên môn, Chăm sóc & Bán trú'**
  String get prinSectionAcademicBoarding;

  /// No description provided for @prinSectionAttendanceBoardingHr.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số, Bán trú & Nhân sự'**
  String get prinSectionAttendanceBoardingHr;

  /// No description provided for @prinTypePayrollShort.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get prinTypePayrollShort;

  /// No description provided for @prinTypeProfileShort.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get prinTypeProfileShort;

  /// No description provided for @prinDecisionHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử quyết định (Chỉ đọc)'**
  String get prinDecisionHistoryTitle;

  /// No description provided for @prinDecisionHistorySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận 50 quyết định duyệt / từ chối gần nhất'**
  String get prinDecisionHistorySubtitle;

  /// No description provided for @prinDecisionHistoryEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử phê duyệt'**
  String get prinDecisionHistoryEmptyTitle;

  /// No description provided for @prinDecisionHistoryEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các quyết định duyệt hoặc từ chối sẽ được lưu tự động tại đây.'**
  String get prinDecisionHistoryEmptyMsg;

  /// No description provided for @prinRange7Days.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày'**
  String get prinRange7Days;

  /// No description provided for @prinRange30Days.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày'**
  String get prinRange30Days;

  /// No description provided for @prinNoMatchingDecisionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyết định khớp bộ lọc'**
  String get prinNoMatchingDecisionsTitle;

  /// No description provided for @prinNoMatchingDecisionsMsg.
  ///
  /// In vi, this message translates to:
  /// **'Thử mở rộng khoảng thời gian hoặc chọn loại hồ sơ Tất cả.'**
  String get prinNoMatchingDecisionsMsg;

  /// No description provided for @prinShowingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị'**
  String get prinShowingLabel;

  /// No description provided for @prinDecisionsCountRatio.
  ///
  /// In vi, this message translates to:
  /// **'{shown}/{total} quyết định'**
  String prinDecisionsCountRatio(int shown, int total);

  /// No description provided for @prinStatusReopened.
  ///
  /// In vi, this message translates to:
  /// **'Mở lại'**
  String get prinStatusReopened;

  /// No description provided for @prinHeroAttendanceHeadline.
  ///
  /// In vi, this message translates to:
  /// **'{rate}% · {attended}/{total} bé'**
  String prinHeroAttendanceHeadline(int rate, int attended, int total);

  /// No description provided for @prinHeroVpEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'CHUYÊN CẦN & BÁN TRÚ HÔM NAY'**
  String get prinHeroVpEyebrow;

  /// No description provided for @prinHeroExecEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'VẬN HÀNH TOÀN TRƯỜNG HÔM NAY'**
  String get prinHeroExecEyebrow;

  /// No description provided for @prinHeroVpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} lớp điểm danh xong · {menu}'**
  String prinHeroVpSubtitle(int done, int total, String menu);

  /// No description provided for @prinHeroExecSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đón: {waiting} bé · {done}/{total} lớp điểm danh xong'**
  String prinHeroExecSubtitle(int waiting, int done, int total);

  /// No description provided for @prinCountClasses.
  ///
  /// In vi, this message translates to:
  /// **'{count} lớp'**
  String prinCountClasses(int count);

  /// No description provided for @prinStatAttendanceRate.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên cần'**
  String get prinStatAttendanceRate;

  /// No description provided for @prinStatCollected.
  ///
  /// In vi, this message translates to:
  /// **'Thực thu'**
  String get prinStatCollected;

  /// No description provided for @prinPersonalUtilitiesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích cá nhân'**
  String get prinPersonalUtilitiesHeader;

  /// No description provided for @prinMyTimekeepingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công cá nhân'**
  String get prinMyTimekeepingTitle;

  /// No description provided for @prinMyTimekeepingSub.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi lượt chấm công và bù công trong tháng'**
  String get prinMyTimekeepingSub;

  /// No description provided for @prinWeeklyScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phân công tuần'**
  String get prinWeeklyScheduleTitle;

  /// No description provided for @prinWeeklyScheduleSub.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch công tác và ca trực đã phân công'**
  String get prinWeeklyScheduleSub;

  /// No description provided for @prinInternalNoticesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get prinInternalNoticesTitle;

  /// No description provided for @prinInternalNoticesSub.
  ///
  /// In vi, this message translates to:
  /// **'Đọc bản tin và chỉ đạo nội bộ toàn trường'**
  String get prinInternalNoticesSub;

  /// No description provided for @prinPrevMonthTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get prinPrevMonthTooltip;

  /// No description provided for @prinMonthPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {period}'**
  String prinMonthPeriodLabel(String period);

  /// No description provided for @prinNextMonthTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get prinNextMonthTooltip;

  /// No description provided for @prinBackToClassList.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách lớp'**
  String get prinBackToClassList;

  /// No description provided for @prinAttDrilldownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh toàn trường (Chỉ đọc)'**
  String get prinAttDrilldownTitle;

  /// No description provided for @prinUnmarkedShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ĐD'**
  String get prinUnmarkedShort;

  /// No description provided for @prinByAgeGroupHeader.
  ///
  /// In vi, this message translates to:
  /// **'Theo khối độ tuổi'**
  String get prinByAgeGroupHeader;

  /// No description provided for @prinNurseryBlockFallback.
  ///
  /// In vi, this message translates to:
  /// **'Khối Nhà trẻ'**
  String get prinNurseryBlockFallback;

  /// No description provided for @prinAttendedChildrenRatio.
  ///
  /// In vi, this message translates to:
  /// **'{attended}/{enrolled} bé đi học'**
  String prinAttendedChildrenRatio(int attended, int enrolled);

  /// No description provided for @prinKindergartenBlockFallback.
  ///
  /// In vi, this message translates to:
  /// **'Khối Mẫu giáo'**
  String get prinKindergartenBlockFallback;

  /// No description provided for @prinAttendanceByClassHeader.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh từng lớp ({count})'**
  String prinAttendanceByClassHeader(int count);

  /// No description provided for @prinNoClassAttendanceSummary.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng chi tiết điểm danh theo lớp.'**
  String get prinNoClassAttendanceSummary;

  /// No description provided for @prinClassAttSummaryRow.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt {attended}/{enrolled} · Vắng {absent} · Chưa ĐD {unmarked}'**
  String prinClassAttSummaryRow(int attended, int enrolled, int absent, int unmarked);

  /// No description provided for @prinNoClassAttendanceDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu điểm danh lớp.'**
  String get prinNoClassAttendanceDetail;

  /// No description provided for @prinAttendanceExceptionsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ điểm danh ({count})'**
  String prinAttendanceExceptionsHeader(int count);

  /// No description provided for @prinAllStudentsOnTime.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả học sinh lớp này đều đi học đúng giờ.'**
  String get prinAllStudentsOnTime;

  /// No description provided for @prinArrivedAtTime.
  ///
  /// In vi, this message translates to:
  /// **'Đến lúc {time}'**
  String prinArrivedAtTime(String time);

  /// No description provided for @prinFinDrilldownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính tổng hợp (Chỉ đọc)'**
  String get prinFinDrilldownTitle;

  /// No description provided for @prinFinPartialError.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu tài chính chưa tải được'**
  String get prinFinPartialError;

  /// No description provided for @prinCollectedThisPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu kỳ này'**
  String get prinCollectedThisPeriod;

  /// No description provided for @prinTotalBilledSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu: {amount}'**
  String prinTotalBilledSubtitle(String amount);

  /// No description provided for @prinOverdueAmountSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn: {amount}'**
  String prinOverdueAmountSubtitle(String amount);

  /// No description provided for @prinTuitionByClassHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí theo lớp ({count})'**
  String prinTuitionByClassHeader(int count);

  /// No description provided for @prinClassInvoiceCount.
  ///
  /// In vi, this message translates to:
  /// **'{className} ({count} HĐ)'**
  String prinClassInvoiceCount(String className, int count);

  /// No description provided for @prinTuitionDebtsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Công nợ học phí cần theo dõi ({count})'**
  String prinTuitionDebtsHeader(int count);

  /// No description provided for @prinDebtInvoicesStat.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn nợ'**
  String get prinDebtInvoicesStat;

  /// No description provided for @prinTotalDebtStat.
  ///
  /// In vi, this message translates to:
  /// **'Tổng nợ'**
  String get prinTotalDebtStat;

  /// No description provided for @prinNoDebtInvoices.
  ///
  /// In vi, this message translates to:
  /// **'Không có hóa đơn học phí tồn nợ trong kỳ này.'**
  String get prinNoDebtInvoices;

  /// No description provided for @prinPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period}'**
  String prinPeriodLabel(String period);

  /// No description provided for @prinPeriodDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period} · Hạn {dueDate}'**
  String prinPeriodDueDate(String period, String dueDate);

  /// No description provided for @prinHrDrilldownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự toàn trường (Chỉ đọc)'**
  String get prinHrDrilldownTitle;

  /// No description provided for @prinHrPartialError.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu nhân sự chưa tải được'**
  String get prinHrPartialError;

  /// No description provided for @prinStaffTimekeepingTodayHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công nhân sự hôm nay'**
  String get prinStaffTimekeepingTodayHeader;

  /// No description provided for @prinNotCheckedInShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm'**
  String get prinNotCheckedInShort;

  /// No description provided for @prinStaffOnLeaveToday.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự đang nghỉ phép trong ngày'**
  String get prinStaffOnLeaveToday;

  /// No description provided for @prinCountPeople.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String prinCountPeople(int count);

  /// No description provided for @prinShortagesAndDutiesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu giáo viên & Ca trực trống'**
  String get prinShortagesAndDutiesHeader;

  /// No description provided for @prinFullStaffingToday.
  ///
  /// In vi, this message translates to:
  /// **'Đủ giáo viên đứng lớp và ca trực trong ngày.'**
  String get prinFullStaffingToday;

  /// No description provided for @prinPresentTeachersRatio.
  ///
  /// In vi, this message translates to:
  /// **'Hiện có {present}/{required} GV đứng lớp'**
  String prinPresentTeachersRatio(int present, int required);

  /// No description provided for @prinShortageCountChip.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {count}'**
  String prinShortageCountChip(int count);

  /// No description provided for @prinReplacementsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Điều động dạy thay ({count})'**
  String prinReplacementsHeader(int count);

  /// No description provided for @prinReplacementTitle.
  ///
  /// In vi, this message translates to:
  /// **'{replacement} thay {absent}'**
  String prinReplacementTitle(String replacement, String absent);

  /// No description provided for @prinTimekeepingExceptionsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ chấm công nhân sự'**
  String get prinTimekeepingExceptionsHeader;

  /// No description provided for @prinRoleAndShift.
  ///
  /// In vi, this message translates to:
  /// **'{role} · Ca {shiftTime}'**
  String prinRoleAndShift(String role, String shiftTime);

  /// No description provided for @prinMissingClockInChip.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chấm vào'**
  String get prinMissingClockInChip;

  /// No description provided for @prinLateMinutesChip.
  ///
  /// In vi, this message translates to:
  /// **'Muộn {minutes}p'**
  String prinLateMinutesChip(int minutes);

  /// No description provided for @prinAddInstructionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm chỉ đạo quản lý'**
  String get prinAddInstructionTitle;

  /// No description provided for @prinInstructionContentRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chỉ đạo xử lý *'**
  String get prinInstructionContentRequired;

  /// No description provided for @prinInstructionDialogMsg.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo sẽ được lưu vào nhật ký sự cố để tổ bảo vệ và Ban Giám hiệu theo dõi.'**
  String get prinInstructionDialogMsg;

  /// No description provided for @prinSaveInstructionBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu chỉ đạo'**
  String get prinSaveInstructionBtn;

  /// No description provided for @prinIncidentDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết sự cố an ninh'**
  String get prinIncidentDetailTitle;

  /// No description provided for @prinFieldIncidentLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí xảy ra'**
  String get prinFieldIncidentLocation;

  /// No description provided for @prinFieldIncidentTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm xảy ra'**
  String get prinFieldIncidentTime;

  /// No description provided for @prinFieldReportedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người báo cáo'**
  String get prinFieldReportedBy;

  /// No description provided for @prinFieldRelatedStudent.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh liên quan'**
  String get prinFieldRelatedStudent;

  /// No description provided for @prinIncidentDescriptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Diễn biến sự cố'**
  String get prinIncidentDescriptionLabel;

  /// No description provided for @prinInitialGateActionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý ban đầu tại cổng'**
  String get prinInitialGateActionLabel;

  /// No description provided for @prinIncidentResolutionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xử lý khi đóng sự cố'**
  String get prinIncidentResolutionTitle;

  /// No description provided for @prinManagementNotesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo quản lý ({count})'**
  String prinManagementNotesHeader(int count);

  /// No description provided for @prinNoManagementNotes.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chỉ đạo quản lý nào cho sự cố này.'**
  String get prinNoManagementNotes;

  /// No description provided for @prinKitchenDrilldownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dinh dưỡng & Kho bếp (Chỉ đọc)'**
  String get prinKitchenDrilldownTitle;

  /// No description provided for @prinKitchenPartialError.
  ///
  /// In vi, this message translates to:
  /// **'Một phần dữ liệu bếp ăn chưa tải được'**
  String get prinKitchenPartialError;

  /// No description provided for @prinPlannedMealsStat.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch'**
  String get prinPlannedMealsStat;

  /// No description provided for @prinCookedMealsStat.
  ///
  /// In vi, this message translates to:
  /// **'Đã nấu'**
  String get prinCookedMealsStat;

  /// No description provided for @prinReceivedMealsStat.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận'**
  String get prinReceivedMealsStat;

  /// No description provided for @prinKitchenBlockersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý vận hành bếp ({count})'**
  String prinKitchenBlockersTitle(int count);

  /// No description provided for @prinRecommendedServingsStat.
  ///
  /// In vi, this message translates to:
  /// **'Suất đề xuất'**
  String get prinRecommendedServingsStat;

  /// No description provided for @prinCurrentMenuLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn hiện hành'**
  String get prinCurrentMenuLabel;

  /// No description provided for @prinFoodAllergyStudentsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh dị ứng thực phẩm'**
  String get prinFoodAllergyStudentsLabel;

  /// No description provided for @prinSample24hStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái lưu mẫu 24h'**
  String get prinSample24hStatusLabel;

  /// No description provided for @prinSample24hComplete.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu đủ'**
  String get prinSample24hComplete;

  /// No description provided for @prinSample24hIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ mẫu'**
  String get prinSample24hIncomplete;

  /// No description provided for @prinClassMealProgressHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ suất ăn từng lớp ({count})'**
  String prinClassMealProgressHeader(int count);

  /// No description provided for @prinMealProgressSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo: {planned} · Nấu: {cooked} · Giao: {delivered} · Nhận: {received}'**
  String prinMealProgressSubtitle(int planned, String cooked, String delivered, String received);

  /// No description provided for @prinVarianceChip.
  ///
  /// In vi, this message translates to:
  /// **'Có lệch'**
  String get prinVarianceChip;

  /// No description provided for @prinMatchedChip.
  ///
  /// In vi, this message translates to:
  /// **'Khớp'**
  String get prinMatchedChip;

  /// No description provided for @prinMealSafetyHeader.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm thực & Dị ứng theo bữa'**
  String get prinMealSafetyHeader;

  /// No description provided for @prinMealSafetySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{dishes} món · Xung đột dị ứng: {conflicts}'**
  String prinMealSafetySubtitle(int dishes, int conflicts);

  /// No description provided for @prinInspectionPassedChip.
  ///
  /// In vi, this message translates to:
  /// **'Đạt kiểm thực'**
  String get prinInspectionPassedChip;

  /// No description provided for @prinIncompleteChip.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xong'**
  String get prinIncompleteChip;

  /// No description provided for @prinInventoryAlertsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo kho thực phẩm ({count})'**
  String prinInventoryAlertsHeader(int count);

  /// No description provided for @prinInventoryHealthyEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Kho thực phẩm ổn định, chưa có lô cận hạn/tồn thấp.'**
  String get prinInventoryHealthyEmpty;

  /// No description provided for @prinExpiredItemTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn: {name}'**
  String prinExpiredItemTitle(String name);

  /// No description provided for @prinQtyUnitExp.
  ///
  /// In vi, this message translates to:
  /// **'{qty} {unit} · HSD {date}'**
  String prinQtyUnitExp(Object qty, String unit, String date);

  /// No description provided for @prinExpiredChip.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn'**
  String get prinExpiredChip;

  /// No description provided for @prinExpiringItemTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cận hạn: {name}'**
  String prinExpiringItemTitle(String name);

  /// No description provided for @prinExpiringChip.
  ///
  /// In vi, this message translates to:
  /// **'Cận hạn'**
  String get prinExpiringChip;

  /// No description provided for @prinLowStockItemTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tồn kho thấp: {name}'**
  String prinLowStockItemTitle(String name);

  /// No description provided for @prinLowStockSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiện còn {stock} {unit} (ngưỡng {min})'**
  String prinLowStockSubtitle(Object stock, String unit, Object min);

  /// No description provided for @prinLowStockChip.
  ///
  /// In vi, this message translates to:
  /// **'Tồn thấp'**
  String get prinLowStockChip;

  /// No description provided for @prinMenuDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn Tuần {week} · {className}'**
  String prinMenuDetailTitle(int week, String className);

  /// No description provided for @prinFieldSchoolYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm học'**
  String get prinFieldSchoolYear;

  /// No description provided for @prinFieldCreatedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người lập'**
  String get prinFieldCreatedBy;

  /// No description provided for @prinFieldEffectiveRange.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng'**
  String get prinFieldEffectiveRange;

  /// No description provided for @prinFieldAllergensExcluded.
  ///
  /// In vi, this message translates to:
  /// **'Loại trừ dị nguyên'**
  String get prinFieldAllergensExcluded;

  /// No description provided for @prinFieldMedicalNotes.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý y tế'**
  String get prinFieldMedicalNotes;

  /// No description provided for @prinAllergyMedicalWarningsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng / bệnh lý ({count})'**
  String prinAllergyMedicalWarningsTitle(int count);

  /// No description provided for @prinDailyMenuBreakdownHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thực đơn từng ngày ({count})'**
  String prinDailyMenuBreakdownHeader(int count);

  /// No description provided for @prinNoDailyMenuItems.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn chưa có danh sách món theo ngày.'**
  String get prinNoDailyMenuItems;

  /// No description provided for @prinMealBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Bữa sáng'**
  String get prinMealBreakfast;

  /// No description provided for @prinMealMorningSnack.
  ///
  /// In vi, this message translates to:
  /// **'Phụ sáng'**
  String get prinMealMorningSnack;

  /// No description provided for @prinMealLunch.
  ///
  /// In vi, this message translates to:
  /// **'Bữa trưa'**
  String get prinMealLunch;

  /// No description provided for @prinMealAfternoonSnack.
  ///
  /// In vi, this message translates to:
  /// **'Phụ chiều'**
  String get prinMealAfternoonSnack;

  /// No description provided for @prinBackToListTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách'**
  String get prinBackToListTooltip;

  /// No description provided for @prinSavedReportsSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo định kỳ đã lưu (Chỉ đọc)'**
  String get prinSavedReportsSheetTitle;

  /// No description provided for @prinSavedReportsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có báo cáo định kỳ đã lưu'**
  String get prinSavedReportsEmptyTitle;

  /// No description provided for @prinSavedReportsEmptyMsg.
  ///
  /// In vi, this message translates to:
  /// **'Các bản lưu báo cáo từ hệ thống sẽ hiển thị ở đây ở chế độ chỉ đọc.'**
  String get prinSavedReportsEmptyMsg;

  /// No description provided for @prinNoSavedReportsInScope.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản lưu báo cáo trong phạm vi xem.'**
  String get prinNoSavedReportsInScope;

  /// No description provided for @prinGeneratedByPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Lập bởi: {author}'**
  String prinGeneratedByPrefix(String author);

  /// No description provided for @prinStatusPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đã công bố'**
  String get prinStatusPublished;

  /// No description provided for @prinStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get prinStatusDraft;

  /// No description provided for @prinNoSavedReportDetail.
  ///
  /// In vi, this message translates to:
  /// **'Không có nội dung chi tiết cho bản báo cáo này.'**
  String get prinNoSavedReportDetail;

  /// No description provided for @prinFieldReportType.
  ///
  /// In vi, this message translates to:
  /// **'Loại báo cáo'**
  String get prinFieldReportType;

  /// No description provided for @prinFieldReportPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ báo cáo'**
  String get prinFieldReportPeriod;

  /// No description provided for @prinFieldGeneratedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người tạo'**
  String get prinFieldGeneratedBy;

  /// No description provided for @prinFieldSavedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm lưu'**
  String get prinFieldSavedAt;

  /// No description provided for @prinSavedReportMetricsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số trong bản lưu'**
  String get prinSavedReportMetricsHeader;

  /// No description provided for @prinEmptyClassQuality.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chất lượng lớp học trong kỳ.'**
  String get prinEmptyClassQuality;

  /// No description provided for @prinAvgAttendanceCaption.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ lệ đi học TB ({start} – {end})'**
  String prinAvgAttendanceCaption(String start, String end);

  /// No description provided for @prinCareLogSeriesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get prinCareLogSeriesLabel;

  /// No description provided for @prinCareLogCaption.
  ///
  /// In vi, this message translates to:
  /// **'Tổng nhật ký chăm sóc đã ghi nhận'**
  String get prinCareLogCaption;

  /// No description provided for @prinCountFlaggedNotes.
  ///
  /// In vi, this message translates to:
  /// **'{count} lưu ý'**
  String prinCountFlaggedNotes(int count);

  /// No description provided for @prinClassAttendanceChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'So sánh chuyên cần từng lớp'**
  String get prinClassAttendanceChartTitle;

  /// No description provided for @prinClassPrefixStrip.
  ///
  /// In vi, this message translates to:
  /// **'Lớp '**
  String get prinClassPrefixStrip;

  /// No description provided for @prinClassQualityDetailHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết chất lượng theo lớp ({count})'**
  String prinClassQualityDetailHeader(int count);

  /// No description provided for @prinClassQualityRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số: {enrolled} bé · {days} ngày điểm danh'**
  String prinClassQualityRowSub(int enrolled, int days);

  /// No description provided for @prinPresentLateAbsentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt / Đi muộn / Vắng'**
  String get prinPresentLateAbsentLabel;

  /// No description provided for @prinCareReportsRecordedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc đã ghi'**
  String get prinCareReportsRecordedLabel;

  /// No description provided for @prinCareDaysAndFlags.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày ({flags} lưu ý)'**
  String prinCareDaysAndFlags(int days, int flags);

  /// No description provided for @prinFeedbackTotalPending.
  ///
  /// In vi, this message translates to:
  /// **'{total} ({pending} chờ xử lý)'**
  String prinFeedbackTotalPending(int total, int pending);

  /// No description provided for @prinViewClassDetailBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết lớp'**
  String get prinViewClassDetailBtn;

  /// No description provided for @prinClassQualitySheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chất lượng lớp {className}'**
  String prinClassQualitySheetTitle(String className);

  /// No description provided for @prinPeriodDateRange.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {start} – {end}'**
  String prinPeriodDateRange(String start, String end);

  /// No description provided for @prinFieldClassEnrollment.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số lớp'**
  String get prinFieldClassEnrollment;

  /// No description provided for @prinFieldAttendanceDays.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày điểm danh'**
  String get prinFieldAttendanceDays;

  /// No description provided for @prinFieldCareFlags.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý chăm sóc'**
  String get prinFieldCareFlags;

  /// No description provided for @prinCountItems.
  ///
  /// In vi, this message translates to:
  /// **'{count} mục'**
  String prinCountItems(int count);

  /// No description provided for @prinEmptyAbsenceReport.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu báo cáo vắng mặt học sinh.'**
  String get prinEmptyAbsenceReport;

  /// No description provided for @prinAbsenceSummaryHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp vắng mặt & đi muộn'**
  String get prinAbsenceSummaryHeader;

  /// No description provided for @prinUnexcusedShort.
  ///
  /// In vi, this message translates to:
  /// **'Không phép'**
  String get prinUnexcusedShort;

  /// No description provided for @prinFrequentAbsencesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh vắng / muộn nhiều ({count})'**
  String prinFrequentAbsencesHeader(int count);

  /// No description provided for @prinNoStudentAbsences.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh vắng mặt hoặc đi muộn trong kỳ.'**
  String get prinNoStudentAbsences;

  /// No description provided for @prinStudentAbsenceRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Không phép: {absent} · Có phép: {permitted} · Muộn: {late}'**
  String prinStudentAbsenceRowSub(int absent, int permitted, int late);

  /// No description provided for @prinCountOccurrences.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt'**
  String prinCountOccurrences(int count);

  /// No description provided for @prinEmptyDailyServings.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu kế hoạch suất ăn hôm nay.'**
  String get prinEmptyDailyServings;

  /// No description provided for @prinDailyServingsHeader.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn ngày {date}'**
  String prinDailyServingsHeader(String date);

  /// No description provided for @prinDailyServingsBanner.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiển thị số liệu suất ăn ngày hôm nay ({date}) — độc lập với tháng báo cáo đang chọn.'**
  String prinDailyServingsBanner(String date);

  /// No description provided for @prinServingsByClassChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn đề xuất theo lớp'**
  String get prinServingsByClassChartTitle;

  /// No description provided for @prinCountServings.
  ///
  /// In vi, this message translates to:
  /// **'{count} suất'**
  String prinCountServings(int count);

  /// No description provided for @prinServingsBreakdownHeader.
  ///
  /// In vi, this message translates to:
  /// **'Phân bổ suất ăn từng lớp'**
  String get prinServingsBreakdownHeader;

  /// No description provided for @prinClassServingRowSub.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt: {present}/{enrolled} · Suất đề xuất: {servings}'**
  String prinClassServingRowSub(int present, int enrolled, int servings);

  /// No description provided for @prinAttendanceCompleteChip.
  ///
  /// In vi, this message translates to:
  /// **'Đủ điểm danh'**
  String get prinAttendanceCompleteChip;

  /// No description provided for @prinEmptyFinanceReport.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu báo cáo tài chính cho tháng này.'**
  String get prinEmptyFinanceReport;

  /// No description provided for @prinTuitionByClassTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí theo lớp'**
  String get prinTuitionByClassTitle;

  /// No description provided for @prinCashflowChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu thu chi kỳ {period}'**
  String prinCashflowChartTitle(String period);

  /// No description provided for @prinPercentAchievedShort.
  ///
  /// In vi, this message translates to:
  /// **'{pct}% đạt'**
  String prinPercentAchievedShort(int pct);

  /// No description provided for @prinKpiTotalReceivable.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải thu'**
  String get prinKpiTotalReceivable;

  /// No description provided for @prinCountInvoices.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn'**
  String prinCountInvoices(int count);

  /// No description provided for @prinKpiCumulativeCollected.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu lũy kế'**
  String get prinKpiCumulativeCollected;

  /// No description provided for @prinRemainingSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại: {amount}'**
  String prinRemainingSubtitle(String amount);

  /// No description provided for @prinKpiNetCashflow.
  ///
  /// In vi, this message translates to:
  /// **'Dòng tiền ròng'**
  String get prinKpiNetCashflow;

  /// No description provided for @prinIncomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu: {amount}'**
  String prinIncomeSubtitle(String amount);

  /// No description provided for @prinKpiMonthlyPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Quỹ lương tháng'**
  String get prinKpiMonthlyPayroll;

  /// No description provided for @prinCountPayslips.
  ///
  /// In vi, this message translates to:
  /// **'{count} phiếu lương'**
  String prinCountPayslips(int count);

  /// No description provided for @prinCashflowAccordionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu dòng tiền trong kỳ'**
  String get prinCashflowAccordionTitle;

  /// No description provided for @prinCashflowAccordionSub.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period} · Thu-Chi chi tiết'**
  String prinCashflowAccordionSub(String period);

  /// No description provided for @prinRowTuitionIncome.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí'**
  String get prinRowTuitionIncome;

  /// No description provided for @prinRowPayrollOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Chi lương'**
  String get prinRowPayrollOutflow;

  /// No description provided for @prinRowProcurementOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Chi mua sắm'**
  String get prinRowProcurementOutflow;

  /// No description provided for @prinRowRefundOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn học phí'**
  String get prinRowRefundOutflow;

  /// No description provided for @prinInvoiceStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái hóa đơn kỳ {period}'**
  String prinInvoiceStatusTitle(String period);

  /// No description provided for @prinCountTuitionInvoices.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn học phí'**
  String prinCountTuitionInvoices(int count);

  /// No description provided for @prinPaidCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} đủ'**
  String prinPaidCountChip(int count);

  /// No description provided for @prinRowTotalInvoices.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hóa đơn'**
  String get prinRowTotalInvoices;

  /// No description provided for @prinRowPaidFull.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đủ'**
  String get prinRowPaidFull;

  /// No description provided for @prinRowPartialPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đóng một phần'**
  String get prinRowPartialPaid;

  /// No description provided for @prinRowUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đóng'**
  String get prinRowUnpaid;

  /// No description provided for @prinClassTuitionAccordionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết học phí theo lớp'**
  String get prinClassTuitionAccordionTitle;

  /// No description provided for @prinClassesInPeriodSub.
  ///
  /// In vi, this message translates to:
  /// **'{count} lớp trong kỳ'**
  String prinClassesInPeriodSub(int count);

  /// No description provided for @prinRemainingTapDetail.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ · Chạm xem chi tiết'**
  String get prinRemainingTapDetail;

  /// No description provided for @prinClassTuitionSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí lớp {className}'**
  String prinClassTuitionSheetTitle(String className);

  /// No description provided for @prinPeriodInvoiceCount.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period} · {count} hóa đơn'**
  String prinPeriodInvoiceCount(String period, int count);

  /// No description provided for @prinTuitionCollectedCaption.
  ///
  /// In vi, this message translates to:
  /// **'Học phí đã thu · Kỳ {period}'**
  String prinTuitionCollectedCaption(String period);

  /// No description provided for @prinPercentOfPlan.
  ///
  /// In vi, this message translates to:
  /// **'{pct}% kế hoạch'**
  String prinPercentOfPlan(int pct);

  /// No description provided for @prinSeriesTotalOutflow.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi'**
  String get prinSeriesTotalOutflow;

  /// No description provided for @prinOutflowCaption.
  ///
  /// In vi, this message translates to:
  /// **'Lương, vận hành, mua sắm & hoàn phí'**
  String get prinOutflowCaption;

  /// No description provided for @prinSeriesNet.
  ///
  /// In vi, this message translates to:
  /// **'Ròng'**
  String get prinSeriesNet;

  /// No description provided for @prinNetCaption.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch dòng tiền ghi nhận'**
  String get prinNetCaption;

  /// No description provided for @prinPositiveNet.
  ///
  /// In vi, this message translates to:
  /// **'Dương'**
  String get prinPositiveNet;

  /// No description provided for @prinNegativeNet.
  ///
  /// In vi, this message translates to:
  /// **'Âm kỳ'**
  String get prinNegativeNet;

  /// No description provided for @prinBarShortTuition.
  ///
  /// In vi, this message translates to:
  /// **'Thu HP'**
  String get prinBarShortTuition;

  /// No description provided for @prinBarShortOps.
  ///
  /// In vi, this message translates to:
  /// **'V.Hành'**
  String get prinBarShortOps;

  /// No description provided for @prinGateSecurityReportHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp an ninh cổng trường'**
  String get prinGateSecurityReportHeader;

  /// No description provided for @prinEmptyGateSecurityReport.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số liệu báo cáo an ninh cổng trong tháng.'**
  String get prinEmptyGateSecurityReport;

  /// No description provided for @prinKpiGateCrossings.
  ///
  /// In vi, this message translates to:
  /// **'Lượt qua cổng'**
  String get prinKpiGateCrossings;

  /// No description provided for @prinGateInOutValue.
  ///
  /// In vi, this message translates to:
  /// **'{arrivals} vào / {departures} ra'**
  String prinGateInOutValue(int arrivals, int departures);

  /// No description provided for @prinKpiPickupHandovers.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao đón trả'**
  String get prinKpiPickupHandovers;

  /// No description provided for @prinOtpPickupsSub.
  ///
  /// In vi, this message translates to:
  /// **'Qua OTP: {count}'**
  String prinOtpPickupsSub(int count);

  /// No description provided for @prinKpiVisitorsDeliveries.
  ///
  /// In vi, this message translates to:
  /// **'Khách & Giao hàng'**
  String get prinKpiVisitorsDeliveries;

  /// No description provided for @prinVisitorsDeliveriesVal.
  ///
  /// In vi, this message translates to:
  /// **'{visitors} khách · {deliveries} xe'**
  String prinVisitorsDeliveriesVal(int visitors, int deliveries);

  /// No description provided for @prinShiftHandoversSub.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao ca: {count}'**
  String prinShiftHandoversSub(int count);

  /// No description provided for @prinKpiSecurityIncidents.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố an ninh'**
  String get prinKpiSecurityIncidents;

  /// No description provided for @prinEmergencyCountSub.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp: {count}'**
  String prinEmergencyCountSub(int count);

  /// No description provided for @prinHrAuditLogHeader.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký kiểm toán nhân sự ({count})'**
  String prinHrAuditLogHeader(int count);

  /// No description provided for @prinEmptyHrAuditLog.
  ///
  /// In vi, this message translates to:
  /// **'Không có bản ghi nhật ký kiểm toán HR trong khoảng thời gian này.'**
  String get prinEmptyHrAuditLog;

  /// No description provided for @prinFieldAuditSource.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn thao tác'**
  String get prinFieldAuditSource;

  /// No description provided for @prinInsufficientDataShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ dữ liệu'**
  String get prinInsufficientDataShort;

  /// No description provided for @prinClassesIncludedCount.
  ///
  /// In vi, this message translates to:
  /// **'{included}/{total} lớp có dữ liệu'**
  String prinClassesIncludedCount(int included, int total);

  /// No description provided for @prinAvgAttendanceBasisNote.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình cộng trên {included}/{total} lớp có dữ liệu điểm danh ({start} → {end})'**
  String prinAvgAttendanceBasisNote(int included, int total, String start, String end);

  /// No description provided for @prinNoAttendanceRateBars.
  ///
  /// In vi, this message translates to:
  /// **'Các lớp trong kỳ chưa có tỷ lệ chuyên cần được ghi nhận. Xem chi tiết từng lớp bên dưới.'**
  String get prinNoAttendanceRateBars;

  /// No description provided for @prinContinuityBannerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo liên tục giáo viên ({count} lớp)'**
  String prinContinuityBannerTitle(int count);

  /// No description provided for @prinContinuityBannerSub.
  ///
  /// In vi, this message translates to:
  /// **'{critical} lớp khuyết GV · {absent} lớp có GV nghỉ hôm nay'**
  String prinContinuityBannerSub(int critical, int absent);

  /// No description provided for @prinContinuityReconcileAction.
  ///
  /// In vi, this message translates to:
  /// **'Đồng bộ & xử lý thiếu GV'**
  String get prinContinuityReconcileAction;

  /// No description provided for @profileReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get profileReqTitle;

  /// No description provided for @profileReqCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ'**
  String get profileReqCreateTitle;

  /// No description provided for @profileReqNewButton.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu'**
  String get profileReqNewButton;

  /// No description provided for @profileReqEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu'**
  String get profileReqEmptyTitle;

  /// No description provided for @profileReqEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thay đổi hồ sơ để nhà trường xét duyệt.'**
  String get profileReqEmptyMessage;

  /// No description provided for @profileReqChangesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi đề xuất'**
  String get profileReqChangesHeader;

  /// No description provided for @profileReqReviewNote.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi nhà trường'**
  String get profileReqReviewNote;

  /// No description provided for @profileReqPrefillWarning.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hồ sơ hiện tại. Bạn vẫn có thể nhập thay đổi.'**
  String get profileReqPrefillWarning;

  /// No description provided for @profileReqFormIntro.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường chỉ nhận những mục bạn sửa.'**
  String get profileReqFormIntro;

  /// No description provided for @profileReqAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get profileReqAddress;

  /// No description provided for @profileReqBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get profileReqBloodType;

  /// No description provided for @profileReqBloodTypeUnset.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định'**
  String get profileReqBloodTypeUnset;

  /// No description provided for @profileReqAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách dị ứng'**
  String get profileReqAllergies;

  /// No description provided for @profileReqAllergiesHint.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn cách các dị nguyên bằng dấu phẩy'**
  String get profileReqAllergiesHint;

  /// No description provided for @profileReqDisease.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền / lưu ý y tế'**
  String get profileReqDisease;

  /// No description provided for @profileReqEmergencySection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get profileReqEmergencySection;

  /// No description provided for @profileReqEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người liên hệ'**
  String get profileReqEmergencyName;

  /// No description provided for @profileReqEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại khẩn cấp'**
  String get profileReqEmergencyPhone;

  /// No description provided for @profileReqPickersSection.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get profileReqPickersSection;

  /// No description provided for @profileReqAddPicker.
  ///
  /// In vi, this message translates to:
  /// **'Thêm người đón'**
  String get profileReqAddPicker;

  /// No description provided for @profileReqRemovePicker.
  ///
  /// In vi, this message translates to:
  /// **'Xóa người đón'**
  String get profileReqRemovePicker;

  /// No description provided for @profileReqPickerName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón'**
  String get profileReqPickerName;

  /// No description provided for @profileReqPickerPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get profileReqPickerPhone;

  /// No description provided for @profileReqPickerRelation.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ với bé'**
  String get profileReqPickerRelation;

  /// No description provided for @profileReqSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu duyệt'**
  String get profileReqSubmit;

  /// No description provided for @profileReqSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu. Nhà trường duyệt trước khi áp dụng.'**
  String get profileReqSubmitSuccess;

  /// No description provided for @profileReqNoChangesError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi.'**
  String get profileReqNoChangesError;

  /// No description provided for @profileReqInvalidPickerError.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 10 người đón. Mỗi người cần họ tên hợp lệ.'**
  String get profileReqInvalidPickerError;

  /// No description provided for @profileReqFieldFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get profileReqFieldFullName;

  /// No description provided for @profileReqFieldBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get profileReqFieldBirthDate;

  /// No description provided for @profileReqFieldGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get profileReqFieldGender;

  /// No description provided for @profileReqFieldAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get profileReqFieldAddress;

  /// No description provided for @profileReqFieldNationality.
  ///
  /// In vi, this message translates to:
  /// **'Quốc tịch'**
  String get profileReqFieldNationality;

  /// No description provided for @profileReqFieldEthnicity.
  ///
  /// In vi, this message translates to:
  /// **'Dân tộc'**
  String get profileReqFieldEthnicity;

  /// No description provided for @profileReqFieldBirthPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi sinh'**
  String get profileReqFieldBirthPlace;

  /// No description provided for @profileReqFieldHealthInsuranceCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã BHYT'**
  String get profileReqFieldHealthInsuranceCode;

  /// No description provided for @profileReqFieldBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get profileReqFieldBloodType;

  /// No description provided for @profileReqFieldAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get profileReqFieldAllergies;

  /// No description provided for @profileReqFieldDisease.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền'**
  String get profileReqFieldDisease;

  /// No description provided for @profileReqFieldEmergencyContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get profileReqFieldEmergencyContact;

  /// No description provided for @profileReqFieldAuthorizedPickers.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get profileReqFieldAuthorizedPickers;

  /// No description provided for @profileReqPickerVehicleType.
  ///
  /// In vi, this message translates to:
  /// **'Loại phương tiện'**
  String get profileReqPickerVehicleType;

  /// No description provided for @profileReqPickerVehiclePlate.
  ///
  /// In vi, this message translates to:
  /// **'Biển số xe'**
  String get profileReqPickerVehiclePlate;

  /// No description provided for @rdProfReqCompare.
  ///
  /// In vi, this message translates to:
  /// **'{oldVal} → {newVal}'**
  String rdProfReqCompare(String oldVal, String newVal);

  /// No description provided for @rdProfReqCurrentEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get rdProfReqCurrentEmpty;

  /// No description provided for @rdProfReqPreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại thay đổi'**
  String get rdProfReqPreviewTitle;

  /// No description provided for @rdProfReqPreviewSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra các thay đổi trước khi gửi.'**
  String get rdProfReqPreviewSubtitle;

  /// No description provided for @rdProfReqConfirmSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi yêu cầu'**
  String get rdProfReqConfirmSubmit;

  /// No description provided for @rdProfReqFieldFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên bé'**
  String get rdProfReqFieldFullName;

  /// No description provided for @rdProfReqFieldBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get rdProfReqFieldBirthDate;

  /// No description provided for @rdProfReqFieldGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get rdProfReqFieldGender;

  /// No description provided for @rdProfReqFieldNationality.
  ///
  /// In vi, this message translates to:
  /// **'Quốc tịch'**
  String get rdProfReqFieldNationality;

  /// No description provided for @rdProfReqFieldEthnicity.
  ///
  /// In vi, this message translates to:
  /// **'Dân tộc'**
  String get rdProfReqFieldEthnicity;

  /// No description provided for @rdProfReqFieldBirthPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi sinh'**
  String get rdProfReqFieldBirthPlace;

  /// No description provided for @ptUpPersonalNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi nhận riêng cho bé'**
  String get ptUpPersonalNotRecorded;

  /// No description provided for @ptUpClassCareSharedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ lớp'**
  String get ptUpClassCareSharedTitle;

  /// No description provided for @ptUpClassCareSharedBy.
  ///
  /// In vi, this message translates to:
  /// **'{name} gửi lúc {time}'**
  String ptUpClassCareSharedBy(String name, String time);

  /// No description provided for @ptUpPersonalCareLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nhật ký riêng của bé'**
  String get ptUpPersonalCareLoadError;

  /// No description provided for @ptUpClassCareLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được báo cáo chung của lớp'**
  String get ptUpClassCareLoadError;

  /// No description provided for @ptUpHandoverConfirmedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đón về'**
  String get ptUpHandoverConfirmedTitle;

  /// No description provided for @ptUpHandoverConfirmedSub.
  ///
  /// In vi, this message translates to:
  /// **'{picker} đón lúc {time}'**
  String ptUpHandoverConfirmedSub(String picker, String time);

  /// No description provided for @ptUpScheduledPickupSub.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón hôm nay: {picker} ({time})'**
  String ptUpScheduledPickupSub(String picker, String time);

  /// No description provided for @ptUpPickupStatusUnverified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh được trạng thái bàn giao hôm nay'**
  String get ptUpPickupStatusUnverified;

  /// No description provided for @ptUpOpenChildProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ bé'**
  String get ptUpOpenChildProfile;

  /// No description provided for @ptUpCareFilterToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get ptUpCareFilterToday;

  /// No description provided for @ptUpCareFilterYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get ptUpCareFilterYesterday;

  /// No description provided for @ptUpCareFilterPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get ptUpCareFilterPickDate;

  /// No description provided for @ptUpCareFilterHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get ptUpCareFilterHistory;

  /// No description provided for @ptUpCareEmptyTodayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có sổ'**
  String get ptUpCareEmptyTodayTitle;

  /// No description provided for @ptUpCareEmptyTodaySub.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên sẽ cập nhật sau giờ sinh hoạt.'**
  String get ptUpCareEmptyTodaySub;

  /// No description provided for @ptUpCareViewHistoryBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch sử'**
  String get ptUpCareViewHistoryBtn;

  /// No description provided for @ptUpCareProgressDateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận ngày {date}'**
  String ptUpCareProgressDateTitle(String date);

  /// No description provided for @ptUpCarePersonalCountBadge.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng: {count}/4 mục'**
  String ptUpCarePersonalCountBadge(int count);

  /// No description provided for @ptUpCareClassAvailableBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã có sổ lớp'**
  String get ptUpCareClassAvailableBadge;

  /// No description provided for @ptUpCareClassPendingBadge.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sổ lớp'**
  String get ptUpCareClassPendingBadge;

  /// No description provided for @ptUpAttFutureDay.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đến ngày học'**
  String get ptUpAttFutureDay;

  /// No description provided for @ptUpAttWeekendDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ cuối tuần'**
  String get ptUpAttWeekendDay;

  /// No description provided for @ptUpAttOpenSameDayCare.
  ///
  /// In vi, this message translates to:
  /// **'Xem Sổ bé ngày này'**
  String get ptUpAttOpenSameDayCare;

  /// No description provided for @ptUpAttViewLeaveList.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ đã gửi'**
  String get ptUpAttViewLeaveList;

  /// No description provided for @ptUpLeaveContactSchoolToCancel.
  ///
  /// In vi, this message translates to:
  /// **'Cần hủy hoặc đổi ngày nghỉ? Hãy liên hệ giáo viên hoặc nhà trường.'**
  String get ptUpLeaveContactSchoolToCancel;

  /// No description provided for @ptUpLeaveReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra đơn trước khi gửi'**
  String get ptUpLeaveReviewTitle;

  /// No description provided for @ptUpLeaveConfirmSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi đơn'**
  String get ptUpLeaveConfirmSubmit;

  /// No description provided for @ptUpPickupSectionToday.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón và bàn giao'**
  String get ptUpPickupSectionToday;

  /// No description provided for @ptUpPickupSectionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử bàn giao gần đây'**
  String get ptUpPickupSectionHistory;

  /// No description provided for @ptUpPickupVerifiedOtpBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh OTP'**
  String get ptUpPickupVerifiedOtpBadge;

  /// No description provided for @ptUpPickupHandoverNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú bàn giao: {note}'**
  String ptUpPickupHandoverNote(String note);

  /// No description provided for @ptUpMenuAllergyUnverifiedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh được hồ sơ dị ứng của bé'**
  String get ptUpMenuAllergyUnverifiedTitle;

  /// No description provided for @ptUpMenuAllergyUnverifiedBody.
  ///
  /// In vi, this message translates to:
  /// **'Thử tải lại. Nếu chưa xác minh được, hãy hỏi giáo viên trước bữa ăn.'**
  String get ptUpMenuAllergyUnverifiedBody;

  /// No description provided for @ptUpMenuNoAllergyRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ hiện tại chưa ghi nhận dị ứng thực phẩm cho bé.'**
  String get ptUpMenuNoAllergyRecorded;

  /// No description provided for @ptUpHealthTodaySectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhận sức khỏe hôm nay'**
  String get ptUpHealthTodaySectionTitle;

  /// No description provided for @ptUpHealthTodayEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay chưa có lưu ý sức khỏe riêng cho bé.'**
  String get ptUpHealthTodayEmpty;

  /// No description provided for @ptUpHealthTodayLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được ghi nhận sức khỏe trong ngày.'**
  String get ptUpHealthTodayLoadError;

  /// No description provided for @ptUpTuitionAllPeriods.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả các kỳ'**
  String get ptUpTuitionAllPeriods;

  /// No description provided for @ptUpProfileReviewerMeta.
  ///
  /// In vi, this message translates to:
  /// **'Người xử lý: {reviewer} • {time}'**
  String ptUpProfileReviewerMeta(String reviewer, String time);

  /// No description provided for @ptUpMenuParentGroupChild.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ và sức khỏe'**
  String get ptUpMenuParentGroupChild;

  /// No description provided for @ptUpMenuParentGroupDaily.
  ///
  /// In vi, this message translates to:
  /// **'Sinh hoạt lớp'**
  String get ptUpMenuParentGroupDaily;

  /// No description provided for @ptUpMenuParentGroupFinance.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính'**
  String get ptUpMenuParentGroupFinance;

  /// No description provided for @ptUpMenuParentGroupComms.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi và hỗ trợ'**
  String get ptUpMenuParentGroupComms;

  /// No description provided for @ptUpMenuParentGroupAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get ptUpMenuParentGroupAccount;

  /// No description provided for @ptUpMenuTeacherGroupAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get ptUpMenuTeacherGroupAccount;

  /// No description provided for @ptUpTeacherChecklistCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi sổ chăm sóc lớp'**
  String get ptUpTeacherChecklistCareTitle;

  /// No description provided for @ptUpTeacherChecklistCareDoneSub.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi sổ lớp lúc {time} ({count}/4 mục chung)'**
  String ptUpTeacherChecklistCareDoneSub(String time, int count);

  /// No description provided for @ptUpTeacherChecklistCareTodoSub.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi báo cáo chăm sóc chung hôm nay'**
  String get ptUpTeacherChecklistCareTodoSub;

  /// No description provided for @ptUpTeacherChecklistUnverifiedSub.
  ///
  /// In vi, this message translates to:
  /// **'Chưa kiểm tra được — chạm để mở hoặc thử lại'**
  String get ptUpTeacherChecklistUnverifiedSub;

  /// No description provided for @ptUpTeacherTagUnverified.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh'**
  String get ptUpTeacherTagUnverified;

  /// No description provided for @ptUpTeacherTagUnmarked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ĐD {count}'**
  String ptUpTeacherTagUnmarked(int count);

  /// No description provided for @ptUpTeacherTagAllAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Cả lớp nghỉ'**
  String get ptUpTeacherTagAllAbsent;

  /// No description provided for @ptUpTeacherChecklistPartialSummary.
  ///
  /// In vi, this message translates to:
  /// **'Còn {todo} việc • {unverified} mục chưa xác minh'**
  String ptUpTeacherChecklistPartialSummary(int todo, int unverified);

  /// No description provided for @ptUpTeacherHeadcountRecordedOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận {recorded} bé (chưa tải được tổng sĩ số)'**
  String ptUpTeacherHeadcountRecordedOnly(int recorded);

  /// No description provided for @ptUpTeacherDepartedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã đón về: {count}'**
  String ptUpTeacherDepartedBadge(int count);

  /// No description provided for @ptUpTeacherLateIncludedNote.
  ///
  /// In vi, this message translates to:
  /// **'Trong đó {count} bé đi muộn'**
  String ptUpTeacherLateIncludedNote(int count);

  /// No description provided for @ptUpTeacherPendingLeavesCrossCheckTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ học sinh cần đối chiếu'**
  String get ptUpTeacherPendingLeavesCrossCheckTitle;

  /// No description provided for @ptUpTeacherPendingLeavesCrossCheckSub.
  ///
  /// In vi, this message translates to:
  /// **'{count} đơn đang chờ BGH xem xét — đối chiếu sĩ số lớp'**
  String ptUpTeacherPendingLeavesCrossCheckSub(int count);

  /// No description provided for @ptUpTeacherDietaryStaleWarning.
  ///
  /// In vi, this message translates to:
  /// **'Không làm mới được cảnh báo dị ứng — đang hiển thị dữ liệu lần trước. Hãy tải lại trước giờ ăn.'**
  String get ptUpTeacherDietaryStaleWarning;

  /// No description provided for @ptUpRosterDietaryErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được danh sách dị ứng của lớp'**
  String get ptUpRosterDietaryErrorTitle;

  /// No description provided for @ptUpStudentEmergencySection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp & người đón'**
  String get ptUpStudentEmergencySection;

  /// No description provided for @ptUpAttSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên hoặc mã học sinh'**
  String get ptUpAttSearchHint;

  /// No description provided for @ptUpAttFilterUnmarked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh ({count})'**
  String ptUpAttFilterUnmarked(int count);

  /// No description provided for @ptUpAttMarkUnmarkedPresent.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu Có mặt ({count} bé chưa ghi)'**
  String ptUpAttMarkUnmarkedPresent(int count);

  /// No description provided for @ptUpAttUndoBulkDraft.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác chọn nhanh'**
  String get ptUpAttUndoBulkDraft;

  /// No description provided for @ptUpAttEmptyFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh khớp bộ lọc hiện tại.'**
  String get ptUpAttEmptyFilter;

  /// No description provided for @ptUpLeaveAttLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được điểm danh hôm nay để đối chiếu.'**
  String get ptUpLeaveAttLoadFailed;

  /// No description provided for @ptUpLeaveApprovedNeedsSync.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã được BGH duyệt — cần đối chiếu và ghi nhận Nghỉ có phép trên bảng điểm danh.'**
  String get ptUpLeaveApprovedNeedsSync;

  /// No description provided for @ptUpLeaveApprovedMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Đơn đã duyệt nghỉ nhưng điểm danh đang ghi: {status} — cần kiểm tra lại.'**
  String ptUpLeaveApprovedMismatch(String status);

  /// No description provided for @ptUpLeaveOpenClassAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Mở điểm danh lớp'**
  String get ptUpLeaveOpenClassAttendance;

  /// No description provided for @ptUpCareAllergyUnverifiedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nguồn dị ứng tự động — vui lòng đối chiếu hồ sơ sức khỏe của bé trước giờ ăn.'**
  String get ptUpCareAllergyUnverifiedNotice;

  /// No description provided for @ptUpCareNoteActionFor.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho {name}'**
  String ptUpCareNoteActionFor(String name);

  /// No description provided for @ptUpCarePersonalLogActionFor.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký chăm sóc riêng của {name}'**
  String ptUpCarePersonalLogActionFor(String name);

  /// No description provided for @ptUpPickupScheduledPickerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến đón: {name} ({relation})'**
  String ptUpPickupScheduledPickerLabel(String name, String relation);

  /// No description provided for @ptUpMealDailyLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được số liệu suất ăn chi tiết của ngày này.'**
  String get ptUpMealDailyLoadFailed;

  /// No description provided for @ptUpAnnouncementAudienceNote.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh · {className}'**
  String ptUpAnnouncementAudienceNote(String className);

  /// No description provided for @ptUpChatSentConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi'**
  String get ptUpChatSentConfirmed;

  /// No description provided for @ptUpMenuTeacherStaffTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công giáo viên'**
  String get ptUpMenuTeacherStaffTimekeeping;

  /// No description provided for @ptUpMenuTeacherStaffLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ cá nhân'**
  String get ptUpMenuTeacherStaffLeave;

  /// No description provided for @ptUpSectionRefreshFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm mới được mục này — đang hiển thị dữ liệu trước đó.'**
  String get ptUpSectionRefreshFailed;

  /// No description provided for @ptUpRfidCheckInBadge.
  ///
  /// In vi, this message translates to:
  /// **'Quẹt thẻ RFID'**
  String get ptUpRfidCheckInBadge;

  /// No description provided for @ptUpDeviceCheckInBadge.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chấm'**
  String get ptUpDeviceCheckInBadge;

  /// No description provided for @ptUpSkipAfternoonSnackBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đón sớm · Cắt bữa xế'**
  String get ptUpSkipAfternoonSnackBadge;

  /// No description provided for @ptUpIdCardOnFileBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu CCCD'**
  String get ptUpIdCardOnFileBadge;

  /// No description provided for @ptUpQuickAddPickerBtn.
  ///
  /// In vi, this message translates to:
  /// **'Thêm người đón'**
  String get ptUpQuickAddPickerBtn;

  /// No description provided for @ptUpQuickAddPickerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm người đón'**
  String get ptUpQuickAddPickerTitle;

  /// No description provided for @ptUpQuickAddPickerSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường duyệt trước khi đón bé.'**
  String get ptUpQuickAddPickerSubtitle;

  /// No description provided for @ptUpPickerFullNameField.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get ptUpPickerFullNameField;

  /// No description provided for @ptUpPickerRelationField.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ'**
  String get ptUpPickerRelationField;

  /// No description provided for @ptUpPickerPhoneField.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get ptUpPickerPhoneField;

  /// No description provided for @ptUpPickerIdCardField.
  ///
  /// In vi, this message translates to:
  /// **'Số CCCD (4 số cuối hoặc đủ số)'**
  String get ptUpPickerIdCardField;

  /// No description provided for @ptUpPickerVehiclePlateField.
  ///
  /// In vi, this message translates to:
  /// **'Biển số xe'**
  String get ptUpPickerVehiclePlateField;

  /// No description provided for @ptUpPickerSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu & Gửi duyệt người đón'**
  String get ptUpPickerSubmitBtn;

  /// No description provided for @ptUpPickerSavedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi người đón tới nhà trường.'**
  String get ptUpPickerSavedSuccess;

  /// No description provided for @ptUpPickerErrNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập họ tên người đón (tối đa 120 ký tự).'**
  String get ptUpPickerErrNameRequired;

  /// No description provided for @ptUpPickerErrPhoneInvalid.
  ///
  /// In vi, this message translates to:
  /// **'SĐT cần 8–15 chữ số.'**
  String get ptUpPickerErrPhoneInvalid;

  /// No description provided for @ptUpPickerErrIdCardInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập 4 số cuối, 9 hoặc 12 số.'**
  String get ptUpPickerErrIdCardInvalid;

  /// No description provided for @ptUpHandoverSkipSnackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cắt bữa xế'**
  String get ptUpHandoverSkipSnackTitle;

  /// No description provided for @ptUpHandoverSkipSnackSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự báo Bếp giảm suất ăn xế hôm nay.'**
  String get ptUpHandoverSkipSnackSubtitle;

  /// No description provided for @ptUpStudentAttHistoryTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh 30 ngày'**
  String get ptUpStudentAttHistoryTooltip;

  /// No description provided for @ptUpStudentAttHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày gần đây · {name}'**
  String ptUpStudentAttHistoryTitle(String name);

  /// No description provided for @ptUpStudentAttHistorySummary.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt: {present} · Vắng: {absent} · Quẹt thẻ: {rfid}'**
  String ptUpStudentAttHistorySummary(int present, int absent, int rfid);

  /// No description provided for @ptUpMealStandardAndAllergy.
  ///
  /// In vi, this message translates to:
  /// **'Suất thường: {standard} · Khay dị ứng: {allergy}'**
  String ptUpMealStandardAndAllergy(int standard, int allergy);

  /// No description provided for @ptUpMealReportMorningBtn.
  ///
  /// In vi, this message translates to:
  /// **'Chốt báo sĩ số ăn sáng cho Bếp'**
  String get ptUpMealReportMorningBtn;

  /// No description provided for @ptUpMealReportedMorningChip.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt sĩ số với Bếp'**
  String get ptUpMealReportedMorningChip;

  /// No description provided for @ptUpMealReportMorningSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt báo sĩ số suất ăn sáng cho Nhà bếp.'**
  String get ptUpMealReportMorningSuccess;

  /// No description provided for @ptUpMealCancelSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu báo cắt suất ăn lớp'**
  String get ptUpMealCancelSectionTitle;

  /// No description provided for @ptUpMealCancelOpenBtn.
  ///
  /// In vi, this message translates to:
  /// **'Báo cắt suất lớp'**
  String get ptUpMealCancelOpenBtn;

  /// No description provided for @ptUpMealCancelSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cắt suất ăn lớp học'**
  String get ptUpMealCancelSheetTitle;

  /// No description provided for @ptUpMealCancelDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày áp dụng'**
  String get ptUpMealCancelDateLabel;

  /// No description provided for @ptUpMealCancelEventLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện lớp'**
  String get ptUpMealCancelEventLabel;

  /// No description provided for @ptUpMealCancelEventParty.
  ///
  /// In vi, this message translates to:
  /// **'Liên hoan lớp'**
  String get ptUpMealCancelEventParty;

  /// No description provided for @ptUpMealCancelEventBirthday.
  ///
  /// In vi, this message translates to:
  /// **'Sinh nhật tháng'**
  String get ptUpMealCancelEventBirthday;

  /// No description provided for @ptUpMealCancelEventTrip.
  ///
  /// In vi, this message translates to:
  /// **'Dã ngoại / Ngoại khóa'**
  String get ptUpMealCancelEventTrip;

  /// No description provided for @ptUpMealCancelEventSchool.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện toàn trường'**
  String get ptUpMealCancelEventSchool;

  /// No description provided for @ptUpMealCancelMealsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn cần cắt'**
  String get ptUpMealCancelMealsLabel;

  /// No description provided for @ptUpMealCancelBillingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát với Kế toán'**
  String get ptUpMealCancelBillingLabel;

  /// No description provided for @ptUpMealCancelBillingPartyFund.
  ///
  /// In vi, this message translates to:
  /// **'Quỹ liên hoan lớp'**
  String get ptUpMealCancelBillingPartyFund;

  /// No description provided for @ptUpMealCancelBillingRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn / trừ tiền ăn'**
  String get ptUpMealCancelBillingRefund;

  /// No description provided for @ptUpMealCancelReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cho Bếp & BGH'**
  String get ptUpMealCancelReasonLabel;

  /// No description provided for @ptUpMealCancelSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi phiếu báo cắt suất'**
  String get ptUpMealCancelSubmitBtn;

  /// No description provided for @ptUpMealCancelCreatedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi phiếu báo cắt suất ăn lớp.'**
  String get ptUpMealCancelCreatedSuccess;

  /// No description provided for @ptUpMealCancelRevokeBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hủy phiếu'**
  String get ptUpMealCancelRevokeBtn;

  /// No description provided for @ptUpMealCancelRevokedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy phiếu báo cắt suất.'**
  String get ptUpMealCancelRevokedSuccess;

  /// No description provided for @ptUpMealCancelErrSelectMeal.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ít nhất 1 bữa ăn cần cắt.'**
  String get ptUpMealCancelErrSelectMeal;

  /// No description provided for @ptUpGuardLegacyCodeLookupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tra cứu mã phiếu đón dự phòng'**
  String get ptUpGuardLegacyCodeLookupTitle;

  /// No description provided for @ptUpTkLiveDaysSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký quẹt công trong tháng ({count} ngày)'**
  String ptUpTkLiveDaysSection(int count);

  /// No description provided for @ptUpTeacherLeaveAlertCrossCheckMsg.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu phê duyệt đơn nghỉ — giáo viên xem danh sách để đối chiếu điểm danh & suất ăn lớp.'**
  String get ptUpTeacherLeaveAlertCrossCheckMsg;

  /// No description provided for @ptUpTeacherLeaveAlertCrossCheckBtn.
  ///
  /// In vi, this message translates to:
  /// **'Xem & đối chiếu'**
  String get ptUpTeacherLeaveAlertCrossCheckBtn;

  /// No description provided for @ptUpPickerErrContactOrIdRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập SĐT hoặc CCCD để đối chiếu.'**
  String get ptUpPickerErrContactOrIdRequired;

  /// No description provided for @ptUpPickerErrNotVerified.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách người đón ủy quyền chưa được nhà trường xác minh.'**
  String get ptUpPickerErrNotVerified;

  /// No description provided for @ptUpPickerErrLimitExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Đã đạt giới hạn tối đa người đón ủy quyền cho học sinh.'**
  String get ptUpPickerErrLimitExceeded;

  /// No description provided for @ptUpPickerErrDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Người đón này đã tồn tại trong danh sách ủy quyền.'**
  String get ptUpPickerErrDuplicate;

  /// No description provided for @ptUpAttKitchenShortcut.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn & Báo bếp'**
  String get ptUpAttKitchenShortcut;

  /// No description provided for @settingsRoleParent.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh'**
  String get settingsRoleParent;

  /// No description provided for @settingsRoleTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get settingsRoleTeacher;

  /// No description provided for @settingsUsernameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập'**
  String get settingsUsernameLabel;

  /// No description provided for @settingsPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get settingsPhoneLabel;

  /// No description provided for @settingsEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get settingsEmailLabel;

  /// No description provided for @settingsSchoolLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trường'**
  String get settingsSchoolLabel;

  /// No description provided for @settingsSectionParent.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích phụ huynh'**
  String get settingsSectionParent;

  /// No description provided for @settingsSectionTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Công việc giáo viên'**
  String get settingsSectionTeacher;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt ứng dụng'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionSecuritySupport.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật & hỗ trợ'**
  String get settingsSectionSecuritySupport;

  /// No description provided for @settingsPersonalProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get settingsPersonalProfile;

  /// No description provided for @settingsChildProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé'**
  String get settingsChildProfile;

  /// No description provided for @settingsChildHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get settingsChildHealth;

  /// No description provided for @settingsProfileRequests.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get settingsProfileRequests;

  /// No description provided for @settingsFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý nhà trường'**
  String get settingsFeedback;

  /// No description provided for @settingsTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get settingsTuition;

  /// No description provided for @settingsNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsNotifications;

  /// No description provided for @settingsClassAnnouncements.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get settingsClassAnnouncements;

  /// No description provided for @settingsTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get settingsTimekeeping;

  /// No description provided for @settingsSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get settingsSchedule;

  /// No description provided for @settingsTimesheets.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công cần xác nhận'**
  String get settingsTimesheets;

  /// No description provided for @settingsPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get settingsPayroll;

  /// No description provided for @settingsStaffLeave.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ cá nhân'**
  String get settingsStaffLeave;

  /// No description provided for @settingsInternalNotices.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get settingsInternalNotices;

  /// No description provided for @settingsTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVi;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsTextSize.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get settingsTextSize;

  /// No description provided for @settingsTextSizeSmall.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ'**
  String get settingsTextSizeSmall;

  /// No description provided for @settingsTextSizeMedium.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình'**
  String get settingsTextSizeMedium;

  /// No description provided for @settingsTextSizeLarge.
  ///
  /// In vi, this message translates to:
  /// **'To'**
  String get settingsTextSizeLarge;

  /// No description provided for @settingsTextSizePreview.
  ///
  /// In vi, this message translates to:
  /// **'Kindexa đồng hành cùng bé mỗi ngày'**
  String get settingsTextSizePreview;

  /// No description provided for @settingsHaptics.
  ///
  /// In vi, this message translates to:
  /// **'Rung phản hồi'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Rung nhẹ khi xác nhận thao tác'**
  String get settingsHapticsSubtitle;

  /// No description provided for @settingsPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsPrivacy;

  /// No description provided for @settingsSupport.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & liên hệ nhà trường'**
  String get settingsSupport;

  /// No description provided for @settingsSupportMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường là đơn vị trực tiếp cấp tài khoản, quản lý hồ sơ học sinh, bàn giao đón trả và hỗ trợ phụ huynh/nhân sự theo từng cơ sở. Vui lòng liên hệ văn phòng hoặc Ban Giám hiệu nhà trường, hoặc mở Trung tâm hỗ trợ để xem hướng dẫn chi tiết.'**
  String get settingsSupportMessage;

  /// No description provided for @settingsSupportSchool.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị: {name} ({code})'**
  String settingsSupportSchool(String name, String code);

  /// No description provided for @settingsAppVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String settingsAppVersion(String version);

  /// No description provided for @settingsPrivacyIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư và bảo vệ dữ liệu trẻ em dành cho người dùng trưởng thành (18+) sử dụng nền tảng quản lý mầm non Kindexa theo phân quyền của nhà trường.'**
  String get settingsPrivacyIntro;

  /// No description provided for @settingsPrivacyStorageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu lưu trên thiết bị'**
  String get settingsPrivacyStorageTitle;

  /// No description provided for @settingsPrivacyStorageBody.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chỉ lưu mã phiên đăng nhập trong kho bảo mật phần cứng của hệ điều hành (Keychain / Encrypted Storage, không đồng bộ đám mây) và các tùy chọn giao diện không định danh cá nhân (ngôn ngữ, cỡ chữ, rung phản hồi).'**
  String get settingsPrivacyStorageBody;

  /// No description provided for @settingsPrivacyNoCacheTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nhạy cảm không lưu xuống đĩa'**
  String get settingsPrivacyNoCacheTitle;

  /// No description provided for @settingsPrivacyNoCacheBody.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh, thông tin sức khỏe, dị ứng, danh sách đón trả, tin nhắn trao đổi, bảng lương và dữ liệu học phí chỉ xử lý trong bộ nhớ tạm khi mở ứng dụng, được che trên màn hình đa nhiệm và xóa sạch ngay khi đăng xuất.'**
  String get settingsPrivacyNoCacheBody;

  /// No description provided for @settingsPrivacyAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm soát quyền truy cập'**
  String get settingsPrivacyAccessTitle;

  /// No description provided for @settingsPrivacyAccessBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi truy vấn đều truyền qua kết nối mã hóa HTTPS/TLS và được máy chủ nhà trường kiểm chứng theo cơ sở (tenant), vai trò và đúng phạm vi học sinh/lớp được phân công. Ứng dụng không chứa quảng cáo, không theo dõi liên ứng dụng và không bán dữ liệu cá nhân.'**
  String get settingsPrivacyAccessBody;

  /// No description provided for @settingsPrivacyContactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu chỉnh sửa hoặc hỗ trợ'**
  String get settingsPrivacyContactTitle;

  /// No description provided for @settingsPrivacyContactBody.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh có thể gửi đề nghị đính chính hồ sơ của bé ngay trong mục Yêu cầu cập nhật hồ sơ. Khi cần cấp lại mật khẩu, thu hồi phiên từ xa, tạm khóa hoặc yêu cầu xóa tài khoản, vui lòng liên hệ trực tiếp văn phòng nhà trường hoặc qua liên kết chính thức bên dưới.'**
  String get settingsPrivacyContactBody;

  /// No description provided for @settingsPrivacyDeletionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền dữ liệu & xóa tài khoản'**
  String get settingsPrivacyDeletionTitle;

  /// No description provided for @settingsPrivacyDeletionBody.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản người lớn (phụ huynh, giáo viên, nhân sự) hoàn toàn do nhà trường cấp (không có tự đăng ký công khai): (1) Tạm khóa tài khoản đình chỉ ngay quyền đăng nhập trên mọi thiết bị nhưng giữ nguyên dữ liệu để mở lại khi cần; (2) Yêu cầu xóa tài khoản sẽ xóa thông tin tài khoản đăng nhập cá nhân sau bước xác minh danh tính của nhà trường. Hồ sơ học sinh, điểm danh và sức khỏe của trẻ cùng chứng từ kế toán được nhà trường lưu giữ theo nghĩa vụ pháp luật giáo dục và không tự động bị xóa khi khóa hoặc xóa tài khoản phụ huynh.'**
  String get settingsPrivacyDeletionBody;

  /// No description provided for @settingsOfficialLinksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết chính thức của nhà trường'**
  String get settingsOfficialLinksTitle;

  /// No description provided for @settingsOfficialLinksNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Các trang thông tin trực tuyến (Chính sách quyền riêng tư, Điều khoản, Hỗ trợ, Yêu cầu xóa tài khoản) hiện chưa được cấu hình. Vui lòng liên hệ văn phòng nhà trường khi cần văn bản đầy đủ.'**
  String get settingsOfficialLinksNotConfigured;

  /// No description provided for @settingsLinkPrivacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư (Web)'**
  String get settingsLinkPrivacyPolicy;

  /// No description provided for @settingsLinkTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng (Web)'**
  String get settingsLinkTerms;

  /// No description provided for @settingsLinkSupport.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm hỗ trợ (Web)'**
  String get settingsLinkSupport;

  /// No description provided for @settingsLinkAccountDeletion.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu xóa tài khoản (Web)'**
  String get settingsLinkAccountDeletion;

  /// No description provided for @settingsTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng'**
  String get settingsTerms;

  /// No description provided for @settingsTermsIntro.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng, quy tắc an toàn trẻ em và miễn trừ y tế áp dụng cho phụ huynh/người giám hộ hợp pháp và nhân sự nhà trường trên nền tảng Kindexa.'**
  String get settingsTermsIntro;

  /// No description provided for @settingsTermsAccountsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản do nhà trường cấp (Đối tượng 18+)'**
  String get settingsTermsAccountsTitle;

  /// No description provided for @settingsTermsAccountsBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ dành cho người trưởng thành (phụ huynh/người giám hộ hợp pháp và cán bộ, giáo viên, nhân viên được nhà trường cấp tài khoản); trẻ em không trực tiếp đăng nhập sử dụng. Người dùng có trách nhiệm bảo mật mật khẩu, không chia sẻ tài khoản và thông báo ngay cho nhà trường khi mất thiết bị.'**
  String get settingsTermsAccountsBody;

  /// No description provided for @settingsTermsMessagingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn mực trao đổi nội bộ & kiểm duyệt nội dung'**
  String get settingsTermsMessagingTitle;

  /// No description provided for @settingsTermsMessagingBody.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng nhắn tin và góp ý chỉ kết nối phụ huynh đã xác minh với giáo viên chủ nhiệm hoặc Ban Giám hiệu liên quan đến học sinh. Nghiêm cấm nội dung quấy rối, đe dọa, sai sự thật hoặc xâm phạm quyền riêng tư trẻ em; người dùng có thể lưu trữ hội thoại và báo cáo vi phạm trực tiếp cho Ban Giám hiệu để kiểm duyệt, khóa quyền nhắn tin hoặc thu hồi tài khoản vi phạm.'**
  String get settingsTermsMessagingBody;

  /// No description provided for @settingsTermsHealthDisclaimerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Miễn trừ y tế đối với hồ sơ sức khỏe'**
  String get settingsTermsHealthDisclaimerTitle;

  /// No description provided for @settingsTermsHealthDisclaimerBody.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin sức khỏe, dị ứng, thực đơn dinh dưỡng, cân đo và sổ chăm sóc hằng ngày chỉ phục vụ theo dõi sinh hoạt bán trú tại trường, KHÔNG phải thiết bị y tế, chẩn đoán hay tư vấn y khoa. Khi trẻ có dấu hiệu bất thường hoặc tình huống cấp cứu, vui lòng liên hệ ngay bác sĩ hoặc cơ sở y tế có chuyên môn.'**
  String get settingsTermsHealthDisclaimerBody;

  /// No description provided for @settingsTermsSupportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & liên hệ'**
  String get settingsTermsSupportTitle;

  /// No description provided for @settingsTermsSupportBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi yêu cầu hỗ trợ kỹ thuật, đính chính hồ sơ, phản ánh nội dung vi phạm hoặc thực hiện quyền chủ thể dữ liệu được tiếp nhận trực tiếp tại văn phòng nhà trường và Trung tâm hỗ trợ Kindexa.'**
  String get settingsTermsSupportBody;

  /// No description provided for @settingsMenuYourShortcuts.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt của bạn'**
  String get settingsMenuYourShortcuts;

  /// No description provided for @settingsMenuAllShortcuts.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lối tắt'**
  String get settingsMenuAllShortcuts;

  /// No description provided for @settingsMenuSearchResults.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả tìm kiếm ({count})'**
  String settingsMenuSearchResults(int count);

  /// No description provided for @settingsMenuSearchEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy mục phù hợp với \"{query}\".'**
  String settingsMenuSearchEmpty(String query);

  /// No description provided for @settingsMenuSeeMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm ({count})'**
  String settingsMenuSeeMore(int count);

  /// No description provided for @settingsMenuQuickSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt nhanh'**
  String get settingsMenuQuickSettings;

  /// No description provided for @settingsMenuSearchOpen.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong Menu'**
  String get settingsMenuSearchOpen;

  /// No description provided for @settingsMenuSearchClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng tìm kiếm'**
  String get settingsMenuSearchClose;

  /// No description provided for @settingsMenuSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm chức năng'**
  String get settingsMenuSearchHint;

  /// No description provided for @settingsMenuClearQuery.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get settingsMenuClearQuery;

  /// No description provided for @settingsViewPersonalProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ cá nhân'**
  String get settingsViewPersonalProfile;

  /// No description provided for @menuGroupDaily.
  ///
  /// In vi, this message translates to:
  /// **'Hằng ngày'**
  String get menuGroupDaily;

  /// No description provided for @menuGroupAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên cần'**
  String get menuGroupAttendance;

  /// No description provided for @menuGroupNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Dinh dưỡng'**
  String get menuGroupNutrition;

  /// No description provided for @menuGroupMyClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp tôi'**
  String get menuGroupMyClass;

  /// No description provided for @menuGroupClassroom.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get menuGroupClassroom;

  /// No description provided for @menuGroupClassAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng lớp'**
  String get menuGroupClassAllergies;

  /// No description provided for @menuGroupOperations.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành'**
  String get menuGroupOperations;

  /// No description provided for @menuGroupQuickAction.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý nhanh'**
  String get menuGroupQuickAction;

  /// No description provided for @menuGroupSchool.
  ///
  /// In vi, this message translates to:
  /// **'Trường học'**
  String get menuGroupSchool;

  /// No description provided for @menuGroupAnalytics.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get menuGroupAnalytics;

  /// No description provided for @menuGroupAccounting.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán'**
  String get menuGroupAccounting;

  /// No description provided for @menuGroupTuition.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí'**
  String get menuGroupTuition;

  /// No description provided for @menuGroupExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get menuGroupExpenses;

  /// No description provided for @menuGroupReconciliation.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát'**
  String get menuGroupReconciliation;

  /// No description provided for @menuGroupServings.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn'**
  String get menuGroupServings;

  /// No description provided for @menuGroupFoodSamples.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu'**
  String get menuGroupFoodSamples;

  /// No description provided for @menuGroupTasks.
  ///
  /// In vi, this message translates to:
  /// **'Công việc'**
  String get menuGroupTasks;

  /// No description provided for @menuGroupRecords.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get menuGroupRecords;

  /// No description provided for @menuGroupClassShifts.
  ///
  /// In vi, this message translates to:
  /// **'Lớp & Ca'**
  String get menuGroupClassShifts;

  /// No description provided for @menuGroupSchoolWide.
  ///
  /// In vi, this message translates to:
  /// **'Toàn trường'**
  String get menuGroupSchoolWide;

  /// No description provided for @menuGroupInternal.
  ///
  /// In vi, this message translates to:
  /// **'Nội bộ'**
  String get menuGroupInternal;

  /// No description provided for @menuGroupOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get menuGroupOverview;

  /// No description provided for @menuGroupVerification.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực'**
  String get menuGroupVerification;

  /// No description provided for @menuGroupGateLog.
  ///
  /// In vi, this message translates to:
  /// **'Sổ cổng'**
  String get menuGroupGateLog;

  /// No description provided for @menuGroupSecurity.
  ///
  /// In vi, this message translates to:
  /// **'An ninh'**
  String get menuGroupSecurity;

  /// No description provided for @menuGroupChildRecord.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bé'**
  String get menuGroupChildRecord;

  /// No description provided for @menuGroupHealthTracking.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi y tế'**
  String get menuGroupHealthTracking;

  /// No description provided for @menuGroupAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Hành chính'**
  String get menuGroupAdmin;

  /// No description provided for @menuGroupSchoolContact.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi trường'**
  String get menuGroupSchoolContact;

  /// No description provided for @menuGroupFinance.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính'**
  String get menuGroupFinance;

  /// No description provided for @menuGroupUpdates.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mới'**
  String get menuGroupUpdates;

  /// No description provided for @menuGroupClassNews.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin lớp'**
  String get menuGroupClassNews;

  /// No description provided for @menuGroupBoarding.
  ///
  /// In vi, this message translates to:
  /// **'Bán trú'**
  String get menuGroupBoarding;

  /// No description provided for @menuGroupTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công & Bù công'**
  String get menuGroupTimekeeping;

  /// No description provided for @menuGroupSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phân công'**
  String get menuGroupSchedule;

  /// No description provided for @menuGroupTimesheets.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu công'**
  String get menuGroupTimesheets;

  /// No description provided for @menuGroupMyPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Lương của tôi'**
  String get menuGroupMyPayroll;

  /// No description provided for @menuGroupPersonalLeave.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép cá nhân'**
  String get menuGroupPersonalLeave;

  /// No description provided for @menuGroupSchoolNews.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin trường'**
  String get menuGroupSchoolNews;

  /// No description provided for @menuGroupInternalWork.
  ///
  /// In vi, this message translates to:
  /// **'Công việc nội bộ'**
  String get menuGroupInternalWork;

  /// No description provided for @menuGroupClassComms.
  ///
  /// In vi, this message translates to:
  /// **'Truyền thông lớp'**
  String get menuGroupClassComms;

  /// No description provided for @menuGroupInbox.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm tin'**
  String get menuGroupInbox;

  /// No description provided for @menuGroupStudentsClass.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh & Lớp học'**
  String get menuGroupStudentsClass;

  /// No description provided for @menuShortcutStudents.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get menuShortcutStudents;

  /// No description provided for @menuShortcutExpensesPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Chi & Lương'**
  String get menuShortcutExpensesPayroll;

  /// No description provided for @menuShortcutKitchenToday.
  ///
  /// In vi, this message translates to:
  /// **'Bếp hôm nay'**
  String get menuShortcutKitchenToday;

  /// No description provided for @menuShortcutKitchenSafety.
  ///
  /// In vi, this message translates to:
  /// **'Kho & ATTP'**
  String get menuShortcutKitchenSafety;

  /// No description provided for @menuShortcutPayrollNotices.
  ///
  /// In vi, this message translates to:
  /// **'Lương & Tin'**
  String get menuShortcutPayrollNotices;

  /// No description provided for @menuShortcutVisitorsGoods.
  ///
  /// In vi, this message translates to:
  /// **'Khách & Hàng'**
  String get menuShortcutVisitorsGoods;

  /// No description provided for @menuShortcutIncidentsShifts.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố & Ca'**
  String get menuShortcutIncidentsShifts;

  /// No description provided for @menuShortcutMonthlyAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh tháng'**
  String get menuShortcutMonthlyAttendance;

  /// No description provided for @menuShortcutMenuNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn & Dinh dưỡng'**
  String get menuShortcutMenuNutrition;

  /// No description provided for @menuShortcutAssignDeptTasks.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc các bộ phận'**
  String get menuShortcutAssignDeptTasks;

  /// No description provided for @menuShortcutPrincipalTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get menuShortcutPrincipalTasks;

  /// No description provided for @menuShortcutClassAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh lớp'**
  String get menuShortcutClassAttendance;

  /// No description provided for @menuShortcutStudentPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả trẻ'**
  String get menuShortcutStudentPickups;

  /// No description provided for @menuShortcutClassMenuAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn và dị ứng'**
  String get menuShortcutClassMenuAllergies;

  /// No description provided for @menuShortcutStudentLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ học sinh'**
  String get menuShortcutStudentLeaves;

  /// No description provided for @brandKitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ nhận diện Kindexa'**
  String get brandKitTitle;

  /// No description provided for @brandKitTabLogo.
  ///
  /// In vi, this message translates to:
  /// **'Logo'**
  String get brandKitTabLogo;

  /// No description provided for @brandKitTabMascot.
  ///
  /// In vi, this message translates to:
  /// **'Linh vật'**
  String get brandKitTabMascot;

  /// No description provided for @brandKitTabGraphics.
  ///
  /// In vi, this message translates to:
  /// **'Đồ họa'**
  String get brandKitTabGraphics;

  /// No description provided for @brandKitTabBackgrounds.
  ///
  /// In vi, this message translates to:
  /// **'Nền'**
  String get brandKitTabBackgrounds;

  /// No description provided for @brandKitHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trọn bộ 83 tài nguyên PNG, họa tiết nền, linh vật và bảng màu chuẩn thương hiệu.'**
  String get brandKitHeroSubtitle;

  /// No description provided for @brandKitHeroReplayOnboarding.
  ///
  /// In vi, this message translates to:
  /// **'Xem Splash & Onboarding'**
  String get brandKitHeroReplayOnboarding;

  /// No description provided for @brandKitSectionGlass.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa 3D Glass & Lockup (10 PNG)'**
  String get brandKitSectionGlass;

  /// No description provided for @brandKitSectionLogoCore.
  ///
  /// In vi, this message translates to:
  /// **'Bộ Logo & Kích cỡ (19 PNG)'**
  String get brandKitSectionLogoCore;

  /// No description provided for @brandKitSectionMascotPose.
  ///
  /// In vi, this message translates to:
  /// **'Tư thế & Định dạng cốt lõi (8 PNG)'**
  String get brandKitSectionMascotPose;

  /// No description provided for @brandKitSectionMascotExpression.
  ///
  /// In vi, this message translates to:
  /// **'Biểu cảm linh vật (9 PNG)'**
  String get brandKitSectionMascotExpression;

  /// No description provided for @brandKitSectionMascotState.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái & Logo 2D (12 PNG)'**
  String get brandKitSectionMascotState;

  /// No description provided for @brandKitSectionModules.
  ///
  /// In vi, this message translates to:
  /// **'Icon Module ứng dụng (14 PNG)'**
  String get brandKitSectionModules;

  /// No description provided for @brandKitSectionStickers.
  ///
  /// In vi, this message translates to:
  /// **'Sticker đồ họa trang trí (8 PNG)'**
  String get brandKitSectionStickers;

  /// No description provided for @brandKitSectionPatterns.
  ///
  /// In vi, this message translates to:
  /// **'Họa tiết lặp liền mạch (3 PNG)'**
  String get brandKitSectionPatterns;

  /// No description provided for @brandKitSectionBackgrounds.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nền & Màn chào (8 ảnh)'**
  String get brandKitSectionBackgrounds;

  /// No description provided for @brandKitSectionPalette.
  ///
  /// In vi, this message translates to:
  /// **'Bảng màu thương hiệu'**
  String get brandKitSectionPalette;

  /// No description provided for @brandKitSectionPillLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ nhãn & thẻ pill'**
  String get brandKitSectionPillLanguage;

  /// No description provided for @brandKitLogoAppIconRounded.
  ///
  /// In vi, this message translates to:
  /// **'App Icon Bo góc'**
  String get brandKitLogoAppIconRounded;

  /// No description provided for @brandKitLogoAppIconFullBleed.
  ///
  /// In vi, this message translates to:
  /// **'App Icon Đầy khung'**
  String get brandKitLogoAppIconFullBleed;

  /// No description provided for @brandKitLogoGlass3d.
  ///
  /// In vi, this message translates to:
  /// **'Glass 3D'**
  String get brandKitLogoGlass3d;

  /// No description provided for @brandKitLogoFlat2d.
  ///
  /// In vi, this message translates to:
  /// **'Phẳng 2D'**
  String get brandKitLogoFlat2d;

  /// No description provided for @brandKitLogoMonoGreen.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sắc Xanh'**
  String get brandKitLogoMonoGreen;

  /// No description provided for @brandKitLogoMonoWhite.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sắc Trắng'**
  String get brandKitLogoMonoWhite;

  /// No description provided for @brandKitLogoMonoBlack.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sắc Đen'**
  String get brandKitLogoMonoBlack;

  /// No description provided for @brandKitLogoHorizontalLight.
  ///
  /// In vi, this message translates to:
  /// **'Logo Ngang Sáng'**
  String get brandKitLogoHorizontalLight;

  /// No description provided for @brandKitLogoHorizontalDark.
  ///
  /// In vi, this message translates to:
  /// **'Logo Ngang Tối'**
  String get brandKitLogoHorizontalDark;

  /// No description provided for @brandKitLogoHorizontalBlack.
  ///
  /// In vi, this message translates to:
  /// **'Logo Ngang Đen'**
  String get brandKitLogoHorizontalBlack;

  /// No description provided for @brandKitLogoHorizontalWhite.
  ///
  /// In vi, this message translates to:
  /// **'Logo Ngang Trắng'**
  String get brandKitLogoHorizontalWhite;

  /// No description provided for @brandKitLogoVerticalLight.
  ///
  /// In vi, this message translates to:
  /// **'Logo Dọc Sáng'**
  String get brandKitLogoVerticalLight;

  /// No description provided for @brandKitLogoVerticalDark.
  ///
  /// In vi, this message translates to:
  /// **'Logo Dọc Tối'**
  String get brandKitLogoVerticalDark;

  /// No description provided for @brandKitLogoVerticalBlack.
  ///
  /// In vi, this message translates to:
  /// **'Logo Dọc Đen'**
  String get brandKitLogoVerticalBlack;

  /// No description provided for @brandKitLogoVerticalWhite.
  ///
  /// In vi, this message translates to:
  /// **'Logo Dọc Trắng'**
  String get brandKitLogoVerticalWhite;

  /// No description provided for @brandKitLogoWordmarkLight.
  ///
  /// In vi, this message translates to:
  /// **'Chữ Sáng'**
  String get brandKitLogoWordmarkLight;

  /// No description provided for @brandKitLogoWordmarkDark.
  ///
  /// In vi, this message translates to:
  /// **'Chữ Tối'**
  String get brandKitLogoWordmarkDark;

  /// No description provided for @brandKitLogoWordmarkBlack.
  ///
  /// In vi, this message translates to:
  /// **'Chữ Đen'**
  String get brandKitLogoWordmarkBlack;

  /// No description provided for @brandKitLogoWordmarkWhite.
  ///
  /// In vi, this message translates to:
  /// **'Chữ Trắng'**
  String get brandKitLogoWordmarkWhite;

  /// No description provided for @brandKitGlassFullBody.
  ///
  /// In vi, this message translates to:
  /// **'Mầm Non 3D Toàn thân'**
  String get brandKitGlassFullBody;

  /// No description provided for @brandKitGlassBadge.
  ///
  /// In vi, this message translates to:
  /// **'Huy hiệu Kindexa'**
  String get brandKitGlassBadge;

  /// No description provided for @brandKitGlassAppIconTransparent.
  ///
  /// In vi, this message translates to:
  /// **'App Icon 3D Trong suốt'**
  String get brandKitGlassAppIconTransparent;

  /// No description provided for @brandKitGlassAppIconLight.
  ///
  /// In vi, this message translates to:
  /// **'App Icon 3D Nền sáng'**
  String get brandKitGlassAppIconLight;

  /// No description provided for @brandKitGlassHorizontal.
  ///
  /// In vi, this message translates to:
  /// **'Lockup Ngang 3D'**
  String get brandKitGlassHorizontal;

  /// No description provided for @brandKitGlassVertical.
  ///
  /// In vi, this message translates to:
  /// **'Lockup Dọc 3D'**
  String get brandKitGlassVertical;

  /// No description provided for @brandKitRefChubby.
  ///
  /// In vi, this message translates to:
  /// **'Tham chiếu Mập tròn'**
  String get brandKitRefChubby;

  /// No description provided for @brandKitRefFace.
  ///
  /// In vi, this message translates to:
  /// **'Tham chiếu Khuôn mặt'**
  String get brandKitRefFace;

  /// No description provided for @brandKitRefFullBody.
  ///
  /// In vi, this message translates to:
  /// **'Tham chiếu Toàn thân'**
  String get brandKitRefFullBody;

  /// No description provided for @brandKitRefHalfBody.
  ///
  /// In vi, this message translates to:
  /// **'Tham chiếu Nửa thân'**
  String get brandKitRefHalfBody;

  /// No description provided for @brandKitPoseFace.
  ///
  /// In vi, this message translates to:
  /// **'Khuôn mặt'**
  String get brandKitPoseFace;

  /// No description provided for @brandKitPoseHalfBody.
  ///
  /// In vi, this message translates to:
  /// **'Nửa thân'**
  String get brandKitPoseHalfBody;

  /// No description provided for @brandKitPoseFullBody.
  ///
  /// In vi, this message translates to:
  /// **'Toàn thân'**
  String get brandKitPoseFullBody;

  /// No description provided for @brandKitPoseWave.
  ///
  /// In vi, this message translates to:
  /// **'Vẫy chào'**
  String get brandKitPoseWave;

  /// No description provided for @brandKitPoseReading.
  ///
  /// In vi, this message translates to:
  /// **'Đọc sách'**
  String get brandKitPoseReading;

  /// No description provided for @brandKitPoseCelebrate.
  ///
  /// In vi, this message translates to:
  /// **'Ăn mừng'**
  String get brandKitPoseCelebrate;

  /// No description provided for @brandKitPoseHoldingHeart.
  ///
  /// In vi, this message translates to:
  /// **'Ôm trái tim'**
  String get brandKitPoseHoldingHeart;

  /// No description provided for @brandKitPoseSearching.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get brandKitPoseSearching;

  /// No description provided for @brandKitExpHappy.
  ///
  /// In vi, this message translates to:
  /// **'Vui vẻ'**
  String get brandKitExpHappy;

  /// No description provided for @brandKitExpExcited.
  ///
  /// In vi, this message translates to:
  /// **'Phấn khởi'**
  String get brandKitExpExcited;

  /// No description provided for @brandKitExpCurious.
  ///
  /// In vi, this message translates to:
  /// **'Tò mò'**
  String get brandKitExpCurious;

  /// No description provided for @brandKitExpSleep.
  ///
  /// In vi, this message translates to:
  /// **'Buồn ngủ'**
  String get brandKitExpSleep;

  /// No description provided for @brandKitExpProud.
  ///
  /// In vi, this message translates to:
  /// **'Tự hào'**
  String get brandKitExpProud;

  /// No description provided for @brandKitExpShy.
  ///
  /// In vi, this message translates to:
  /// **'Ngại ngùng'**
  String get brandKitExpShy;

  /// No description provided for @brandKitExpLove.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thương'**
  String get brandKitExpLove;

  /// No description provided for @brandKitExpSad.
  ///
  /// In vi, this message translates to:
  /// **'Buồn nhẹ'**
  String get brandKitExpSad;

  /// No description provided for @brandKitExpWink.
  ///
  /// In vi, this message translates to:
  /// **'Nháy mắt'**
  String get brandKitExpWink;

  /// No description provided for @brandKitStateEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Trống dữ liệu'**
  String get brandKitStateEmpty;

  /// No description provided for @brandKitStateError.
  ///
  /// In vi, this message translates to:
  /// **'Báo lỗi'**
  String get brandKitStateError;

  /// No description provided for @brandKitStateLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get brandKitStateLoading;

  /// No description provided for @brandKitStateNoResults.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy'**
  String get brandKitStateNoResults;

  /// No description provided for @brandKitStateOffline.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại tuyến'**
  String get brandKitStateOffline;

  /// No description provided for @brandKitStateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Thành công'**
  String get brandKitStateSuccess;

  /// No description provided for @brandKitLogoSquircle.
  ///
  /// In vi, this message translates to:
  /// **'Logo Squircle'**
  String get brandKitLogoSquircle;

  /// No description provided for @brandKitLogoRoundLight.
  ///
  /// In vi, this message translates to:
  /// **'Logo Tròn Sáng'**
  String get brandKitLogoRoundLight;

  /// No description provided for @brandKitLogoRoundDark.
  ///
  /// In vi, this message translates to:
  /// **'Logo Tròn Tối'**
  String get brandKitLogoRoundDark;

  /// No description provided for @brandKitLogoSquare.
  ///
  /// In vi, this message translates to:
  /// **'Logo Vuông'**
  String get brandKitLogoSquare;

  /// No description provided for @brandKitLogoMonoGreen2d.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sắc Xanh 2D'**
  String get brandKitLogoMonoGreen2d;

  /// No description provided for @brandKitLogoMonoNavy2d.
  ///
  /// In vi, this message translates to:
  /// **'Đơn sắc Navy 2D'**
  String get brandKitLogoMonoNavy2d;

  /// No description provided for @brandKitModAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get brandKitModAttendance;

  /// No description provided for @brandKitModCalendar.
  ///
  /// In vi, this message translates to:
  /// **'Lịch / Xin nghỉ'**
  String get brandKitModCalendar;

  /// No description provided for @brandKitModFees.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get brandKitModFees;

  /// No description provided for @brandKitModGallery.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện ảnh'**
  String get brandKitModGallery;

  /// No description provided for @brandKitModGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Phát triển'**
  String get brandKitModGrowth;

  /// No description provided for @brandKitModHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get brandKitModHealth;

  /// No description provided for @brandKitModHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get brandKitModHome;

  /// No description provided for @brandKitModLearning.
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get brandKitModLearning;

  /// No description provided for @brandKitModMeal.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn'**
  String get brandKitModMeal;

  /// No description provided for @brandKitModMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get brandKitModMessages;

  /// No description provided for @brandKitModNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get brandKitModNotifications;

  /// No description provided for @brandKitModProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get brandKitModProfile;

  /// No description provided for @brandKitModSchool.
  ///
  /// In vi, this message translates to:
  /// **'Ngôi trường'**
  String get brandKitModSchool;

  /// No description provided for @brandKitModSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get brandKitModSettings;

  /// No description provided for @brandKitStickerBook.
  ///
  /// In vi, this message translates to:
  /// **'Sách học'**
  String get brandKitStickerBook;

  /// No description provided for @brandKitStickerCloud.
  ///
  /// In vi, this message translates to:
  /// **'Đám mây'**
  String get brandKitStickerCloud;

  /// No description provided for @brandKitStickerFlower.
  ///
  /// In vi, this message translates to:
  /// **'Hoa cúc'**
  String get brandKitStickerFlower;

  /// No description provided for @brandKitStickerHeart.
  ///
  /// In vi, this message translates to:
  /// **'Trái tim'**
  String get brandKitStickerHeart;

  /// No description provided for @brandKitStickerHills.
  ///
  /// In vi, this message translates to:
  /// **'Đồi cỏ'**
  String get brandKitStickerHills;

  /// No description provided for @brandKitStickerLeafPair.
  ///
  /// In vi, this message translates to:
  /// **'Cặp lá mầm'**
  String get brandKitStickerLeafPair;

  /// No description provided for @brandKitStickerStar.
  ///
  /// In vi, this message translates to:
  /// **'Ngôi sao'**
  String get brandKitStickerStar;

  /// No description provided for @brandKitStickerSun.
  ///
  /// In vi, this message translates to:
  /// **'Mặt trời'**
  String get brandKitStickerSun;

  /// No description provided for @brandKitPatternSprout.
  ///
  /// In vi, this message translates to:
  /// **'Mầm lá'**
  String get brandKitPatternSprout;

  /// No description provided for @brandKitPatternFlower.
  ///
  /// In vi, this message translates to:
  /// **'Hoa xuân'**
  String get brandKitPatternFlower;

  /// No description provided for @brandKitPatternCloud.
  ///
  /// In vi, this message translates to:
  /// **'Mây trời'**
  String get brandKitPatternCloud;

  /// No description provided for @brandKitBgCartoonLight.
  ///
  /// In vi, this message translates to:
  /// **'Cartoon Sáng'**
  String get brandKitBgCartoonLight;

  /// No description provided for @brandKitBgCartoonDark.
  ///
  /// In vi, this message translates to:
  /// **'Cartoon Tối'**
  String get brandKitBgCartoonDark;

  /// No description provided for @brandKitBgMeadowLight.
  ///
  /// In vi, this message translates to:
  /// **'Đồng cỏ Sáng'**
  String get brandKitBgMeadowLight;

  /// No description provided for @brandKitBgStarryDark.
  ///
  /// In vi, this message translates to:
  /// **'Đêm sao Tối'**
  String get brandKitBgStarryDark;

  /// No description provided for @brandKitBgSplashWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Splash Chào mừng'**
  String get brandKitBgSplashWelcome;

  /// No description provided for @brandKitSwatchOwlGreen.
  ///
  /// In vi, this message translates to:
  /// **'Xanh Owl (CTA)'**
  String get brandKitSwatchOwlGreen;

  /// No description provided for @brandKitSwatchEelPrimary.
  ///
  /// In vi, this message translates to:
  /// **'Eel (Chữ chính)'**
  String get brandKitSwatchEelPrimary;

  /// No description provided for @brandKitTagLearning.
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get brandKitTagLearning;

  /// No description provided for @brandKitTagGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Phát triển'**
  String get brandKitTagGrowth;

  /// No description provided for @brandKitTagNurturing.
  ///
  /// In vi, this message translates to:
  /// **'Nuôi dưỡng'**
  String get brandKitTagNurturing;

  /// No description provided for @brandKitTagSafety.
  ///
  /// In vi, this message translates to:
  /// **'An toàn'**
  String get brandKitTagSafety;

  /// No description provided for @brandKitTagPlayful.
  ///
  /// In vi, this message translates to:
  /// **'Vui nhộn'**
  String get brandKitTagPlayful;

  /// No description provided for @rdMenuTeacherGroupClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get rdMenuTeacherGroupClass;

  /// No description provided for @rdMenuTeacherGroupCare.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc & bữa ăn'**
  String get rdMenuTeacherGroupCare;

  /// No description provided for @rdMenuTeacherGroupPersonal.
  ///
  /// In vi, this message translates to:
  /// **'Công việc và hồ sơ'**
  String get rdMenuTeacherGroupPersonal;

  /// No description provided for @rdMenuShortcutCareHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử chăm sóc'**
  String get rdMenuShortcutCareHistory;

  /// No description provided for @rdMenuShortcutCareHistorySub.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại sổ lớp theo ngày'**
  String get rdMenuShortcutCareHistorySub;

  /// No description provided for @settingsCheckForUpdates.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cập nhật'**
  String get settingsCheckForUpdates;

  /// No description provided for @settingsUpdateAvailableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Có phiên bản mới'**
  String get settingsUpdateAvailableTitle;

  /// No description provided for @settingsUpdateAvailableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đã có bản phát hành mới của Kindexa. Bạn có thể xem chi tiết thay đổi qua liên kết chính thức bên dưới.'**
  String get settingsUpdateAvailableMessage;

  /// No description provided for @settingsUpdateCurrentBadge.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại: {version}'**
  String settingsUpdateCurrentBadge(String version);

  /// No description provided for @settingsUpdateNewBadge.
  ///
  /// In vi, this message translates to:
  /// **'Mới nhất: {version}'**
  String settingsUpdateNewBadge(String version);

  /// No description provided for @settingsUpdateReleaseNotesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cập nhật'**
  String get settingsUpdateReleaseNotesLabel;

  /// No description provided for @settingsUpdateNoReleaseNotes.
  ///
  /// In vi, this message translates to:
  /// **'Cải thiện độ ổn định và trải nghiệm sử dụng hằng ngày.'**
  String get settingsUpdateNoReleaseNotes;

  /// No description provided for @settingsUpdateReleaseUrlLabel.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết bản phát hành chính thức (HTTPS)'**
  String get settingsUpdateReleaseUrlLabel;

  /// No description provided for @settingsUpdateRemindLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get settingsUpdateRemindLater;

  /// No description provided for @settingsUpdateNowAction.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ngay'**
  String get settingsUpdateNowAction;

  /// No description provided for @settingsUpdateCancelDownload.
  ///
  /// In vi, this message translates to:
  /// **'Hủy tải'**
  String get settingsUpdateCancelDownload;

  /// No description provided for @settingsUpdateInstallNowAction.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt bản cập nhật'**
  String get settingsUpdateInstallNowAction;

  /// No description provided for @settingsUpdateRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại bản cập nhật'**
  String get settingsUpdateRetryAction;

  /// No description provided for @settingsUpdateDownloadingProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải bản cập nhật {percent}%'**
  String settingsUpdateDownloadingProgress(int percent);

  /// No description provided for @settingsUpdateDownloadingIndeterminate.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải bản cập nhật từ máy chủ chính thức'**
  String get settingsUpdateDownloadingIndeterminate;

  /// No description provided for @settingsUpdateVerifying.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra chữ ký và tính toàn vẹn của bản cập nhật'**
  String get settingsUpdateVerifying;

  /// No description provided for @settingsUpdateCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy tải bản cập nhật.'**
  String get settingsUpdateCancelled;

  /// No description provided for @settingsUpdatePermissionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng bật quyền cho phép cài đặt cập nhật từ Kindexa trong màn hình Cài đặt vừa mở. Trình cài đặt sẽ tự động tiếp tục khi bạn quay lại.'**
  String get settingsUpdatePermissionRequired;

  /// No description provided for @settingsUpdateInstallerLaunched.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở trình cài đặt của thiết bị. Hãy nhấn \"Cập nhật\" trên hộp thoại hệ thống để hoàn tất.'**
  String get settingsUpdateInstallerLaunched;

  /// No description provided for @settingsUpdateDownloadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Tải gói cập nhật chưa thành công. Vui lòng kiểm tra kết nối mạng và thử lại.'**
  String get settingsUpdateDownloadFailed;

  /// No description provided for @settingsUpdateUpToDate.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang sử dụng phiên bản mới nhất ({version}).'**
  String settingsUpdateUpToDate(String version);

  /// No description provided for @settingsUpdateCheckFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể kiểm tra phiên bản mới lúc này. Vui lòng thử lại sau.'**
  String get settingsUpdateCheckFailed;

  /// No description provided for @settingsPushTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đẩy ngoài màn hình'**
  String get settingsPushTitle;

  /// No description provided for @settingsPushStatusGranted.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật cảnh báo trên thiết bị khi mở ứng dụng'**
  String get settingsPushStatusGranted;

  /// No description provided for @settingsPushStatusServerConnected.
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối thông báo từ nhà trường'**
  String get settingsPushStatusServerConnected;

  /// No description provided for @settingsPushStatusDevTransportReady.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật cảnh báo trên thiết bị này'**
  String get settingsPushStatusDevTransportReady;

  /// No description provided for @settingsPushRemoteUnavailableNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo khi đóng ứng dụng sẽ tự động hoạt động ngay khi nhà trường bật dịch vụ thông báo từ xa.'**
  String get settingsPushRemoteUnavailableNote;

  /// No description provided for @settingsPushStatusDisabledApp.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạm tắt trong ứng dụng'**
  String get settingsPushStatusDisabledApp;

  /// No description provided for @settingsPushStatusNotRequested.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cấp quyền thông báo hệ thống'**
  String get settingsPushStatusNotRequested;

  /// No description provided for @settingsPushStatusDeniedOs.
  ///
  /// In vi, this message translates to:
  /// **'Đang bị chặn trong Cài đặt thiết bị — chạm để mở'**
  String get settingsPushStatusDeniedOs;

  /// No description provided for @settingsPushStatusUnsupported.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị hiện tại không hỗ trợ kênh thông báo này'**
  String get settingsPushStatusUnsupported;

  /// No description provided for @settingsPushChatChannel.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn Giáo viên & Phụ huynh'**
  String get settingsPushChatChannel;

  /// No description provided for @settingsPushChatChannelSub.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo trên thiết bị này khi phát hiện tin nhắn mới về bé'**
  String get settingsPushChatChannelSub;

  /// No description provided for @settingsPushSchoolChannel.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo trường học & Đón trả'**
  String get settingsPushSchoolChannel;

  /// No description provided for @settingsPushSchoolChannelSub.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo trên thiết bị này cho cập nhật lớp học và đón trả'**
  String get settingsPushSchoolChannelSub;

  /// No description provided for @settingsPushGrantBtn.
  ///
  /// In vi, this message translates to:
  /// **'Cấp quyền thông báo'**
  String get settingsPushGrantBtn;

  /// No description provided for @settingsPushOpenOsBtn.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt thông báo của máy'**
  String get settingsPushOpenOsBtn;

  /// No description provided for @menuSectionSchoolCoordination.
  ///
  /// In vi, this message translates to:
  /// **'Phối hợp nhà trường'**
  String get menuSectionSchoolCoordination;

  /// No description provided for @menuSectionPrincipalLeadership.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành & truyền thông trường'**
  String get menuSectionPrincipalLeadership;

  /// No description provided for @menuSectionPersonalHr.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công & chế độ cá nhân'**
  String get menuSectionPersonalHr;

  /// No description provided for @settingsSectionAccountSecurity.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản & bảo mật'**
  String get settingsSectionAccountSecurity;

  /// No description provided for @settingsSectionSupportLegal.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & pháp lý'**
  String get settingsSectionSupportLegal;

  /// No description provided for @menuSubParentAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đi học & chuyên cần tháng'**
  String get menuSubParentAttendance;

  /// No description provided for @menuSubParentNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Món ăn theo bữa & dinh dưỡng'**
  String get menuSubParentNutrition;

  /// No description provided for @menuSubParentLeave.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn xin nghỉ cho giáo viên'**
  String get menuSubParentLeave;

  /// No description provided for @menuSubParentClassNews.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động & dặn dò từ cô giáo'**
  String get menuSubParentClassNews;

  /// No description provided for @menuSubChildProfile.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin học sinh & lịch sử lớp'**
  String get menuSubChildProfile;

  /// No description provided for @menuSubChildHealth.
  ///
  /// In vi, this message translates to:
  /// **'Cân đo, thể chất & lưu ý dị ứng'**
  String get menuSubChildHealth;

  /// No description provided for @menuSubProfileRequests.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị chỉnh sửa hồ sơ của bé'**
  String get menuSubProfileRequests;

  /// No description provided for @menuSubTuition.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu, biên lai & lịch sử đóng'**
  String get menuSubTuition;

  /// No description provided for @menuSubNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Tin tức chung & nhắc báo hệ thống'**
  String get menuSubNotifications;

  /// No description provided for @menuSubFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý tới Ban Giám hiệu'**
  String get menuSubFeedback;

  /// No description provided for @menuSubCareBook.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký ăn ngủ & sinh hoạt ngày'**
  String get menuSubCareBook;

  /// No description provided for @menuSubParentPickup.
  ///
  /// In vi, this message translates to:
  /// **'Người đón hộ & mã đón an toàn'**
  String get menuSubParentPickup;

  /// No description provided for @menuSubMessages.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi trực tiếp trên ứng dụng'**
  String get menuSubMessages;

  /// No description provided for @menuSubClassAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số, đến muộn & vắng mặt'**
  String get menuSubClassAttendance;

  /// No description provided for @menuSubTeacherPickups.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực người đón & bàn giao'**
  String get menuSubTeacherPickups;

  /// No description provided for @menuSubStudentLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi đơn phép phụ huynh gửi'**
  String get menuSubStudentLeaves;

  /// No description provided for @menuSubTeacherClassNews.
  ///
  /// In vi, this message translates to:
  /// **'Đăng bản tin & hoạt động lớp'**
  String get menuSubTeacherClassNews;

  /// No description provided for @menuSubClassAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Khẩu phần ngày & cảnh báo dị ứng'**
  String get menuSubClassAllergies;

  /// No description provided for @menuSubAssignedTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc được giao & báo cáo tiến độ'**
  String get menuSubAssignedTasks;

  /// No description provided for @menuSubAssignDeptTasks.
  ///
  /// In vi, this message translates to:
  /// **'Phân công & giám sát các bộ phận'**
  String get menuSubAssignDeptTasks;

  /// No description provided for @menuSubPrincipalClassNews.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi bảng tin các khối lớp'**
  String get menuSubPrincipalClassNews;

  /// No description provided for @menuSubInternalNotices.
  ///
  /// In vi, this message translates to:
  /// **'Văn bản & bản tin nội bộ trường'**
  String get menuSubInternalNotices;

  /// No description provided for @menuSubTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Vào/ra ca & giải trình bù công'**
  String get menuSubTimekeeping;

  /// No description provided for @menuSubSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Ca trực & phân công trong tuần'**
  String get menuSubSchedule;

  /// No description provided for @menuSubTimesheets.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát & xác nhận công tháng'**
  String get menuSubTimesheets;

  /// No description provided for @menuSubStaffLeave.
  ///
  /// In vi, this message translates to:
  /// **'Tạo & theo dõi đơn nghỉ phép'**
  String get menuSubStaffLeave;

  /// No description provided for @menuSubPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết lương & phụ cấp tháng'**
  String get menuSubPayroll;

  /// No description provided for @menuSubTabDestination.
  ///
  /// In vi, this message translates to:
  /// **'Mở nhanh phân hệ chính'**
  String get menuSubTabDestination;

  /// No description provided for @shellBackAgainToExit.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt hoặc bấm Quay lại lần nữa để thoát ứng dụng'**
  String get shellBackAgainToExit;

  /// No description provided for @settingsOpenExternalLink.
  ///
  /// In vi, this message translates to:
  /// **'Mở trang web'**
  String get settingsOpenExternalLink;

  /// No description provided for @settingsExternalLinkOpenFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được trình duyệt ngoài. Đã hỗ trợ sao chép địa chỉ liên kết.'**
  String get settingsExternalLinkOpenFailed;

  /// No description provided for @settingsDataRightsRowTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền dữ liệu, tạm khóa & xóa tài khoản'**
  String get settingsDataRightsRowTitle;

  /// No description provided for @settingsDataRightsRowSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân biệt tạm khóa, xóa dữ liệu cá nhân và thời hạn lưu trữ hồ sơ trường'**
  String get settingsDataRightsRowSubtitle;

  /// No description provided for @settingsPrivacyLockOutcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'1. Tạm khóa / thu hồi quyền đăng nhập'**
  String get settingsPrivacyLockOutcomeTitle;

  /// No description provided for @settingsPrivacyLockOutcomeBody.
  ///
  /// In vi, this message translates to:
  /// **'Đình chỉ ngay lập tức phiên đăng nhập hiện tại trên mọi thiết bị (khi mất máy hoặc tạm ngừng công tác/theo học), có thể khôi phục khi văn phòng nhà trường xác minh.'**
  String get settingsPrivacyLockOutcomeBody;

  /// No description provided for @settingsPrivacyEraseOutcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'2. Xóa tài khoản cá nhân & lưu giữ hồ sơ học vụ'**
  String get settingsPrivacyEraseOutcomeTitle;

  /// No description provided for @settingsPrivacyEraseOutcomeBody.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thông tin tài khoản người dùng sau khi đối chiếu danh tính. Các hồ sơ bắt buộc theo quy định giáo dục và kế toán (học bạ, điểm danh, bàn giao trẻ, chứng từ học phí) được lưu trữ theo thời hạn luật định của nhà trường.'**
  String get settingsPrivacyEraseOutcomeBody;

  /// No description provided for @settingsPrivacySummaryBadge.
  ///
  /// In vi, this message translates to:
  /// **'Không quảng cáo · Không theo dõi liên ứng dụng · Tuân thủ bảo vệ dữ liệu trẻ em'**
  String get settingsPrivacySummaryBadge;

  /// No description provided for @settingsPrivacyCategoriesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục dữ liệu xử lý & mục đích'**
  String get settingsPrivacyCategoriesTitle;

  /// No description provided for @settingsPrivacyCategoriesBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường là Bên kiểm soát dữ liệu học vụ; ứng dụng chỉ truyền và hiển thị dữ liệu phục vụ vận hành trường học (App Functionality): (1) Tài khoản & liên hệ người lớn do trường cấp; (2) Hồ sơ học sinh, điểm danh, đơn nghỉ & người đón ủy quyền/OTP; (3) Sổ chăm sóc, dinh dưỡng, cân đo & cảnh báo dị ứng; (4) Tin nhắn nội bộ & góp ý; (5) Tra cứu học phí và hồ sơ công/lương nhân sự (che mặc định số nhạy cảm); (6) Mã cài đặt thông báo đẩy (FID) chỉ khi bạn bật quyền thông báo.'**
  String get settingsPrivacyCategoriesBody;

  /// No description provided for @settingsPrivacyChildrenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ dữ liệu trẻ em & giới hạn độ tuổi (18+)'**
  String get settingsPrivacyChildrenTitle;

  /// No description provided for @settingsPrivacyChildrenBody.
  ///
  /// In vi, this message translates to:
  /// **'Kindexa dành riêng cho cha mẹ/người giám hộ hợp pháp và nhân sự trưởng thành (18+); trẻ em không tự tạo tài khoản hay trực tiếp sử dụng. Dữ liệu của trẻ không bao giờ dùng cho tiếp thị, phân tích hành vi bên thứ ba hoặc huấn luyện AI ngoài phạm vi trường. Ứng dụng không thu thập sinh trắc học từ điện thoại cá nhân (phân hệ chấm công chỉ đối chiếu mã máy chấm công tại cổng trường).'**
  String get settingsPrivacyChildrenBody;

  /// No description provided for @settingsPrivacyPermissionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập thiết bị tối thiểu'**
  String get settingsPrivacyPermissionsTitle;

  /// No description provided for @settingsPrivacyPermissionsBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ sử dụng kết nối mạng mã hóa HTTPS, quyền thông báo hệ thống tùy chọn (bạn có thể tắt bất kỳ lúc nào trong Cài đặt thiết bị) và rung phản hồi xúc giác. Ứng dụng không yêu cầu quyền truy cập danh bạ, vị trí nền, micro, tin nhắn SMS hay bộ nhớ tệp rộng.'**
  String get settingsPrivacyPermissionsBody;

  /// No description provided for @settingsTermsPickupSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'An toàn bàn giao trẻ & xác thực người đón'**
  String get settingsTermsPickupSafetyTitle;

  /// No description provided for @settingsTermsPickupSafetyBody.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh chịu trách nhiệm bảo mật mã OTP đón trẻ và cập nhật chính xác thông tin người đón được ủy quyền. Để bảo đảm an toàn tuyệt đối cho trẻ mầm non, giáo viên và bảo vệ có quyền kiểm tra giấy tờ tùy thân thực tế và từ chối bàn giao nếu thông tin người đón chưa được xác minh hợp lệ.'**
  String get settingsTermsPickupSafetyBody;

  /// No description provided for @settingsTermsTuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí & dịch vụ giáo dục trực tiếp tại trường'**
  String get settingsTermsTuitionTitle;

  /// No description provided for @settingsTermsTuitionBody.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng được cung cấp miễn phí, không bán gói thuê bao hay nội dung kỹ thuật số trong ứng dụng (không In-App Purchase). Thông tin học phí và biên thu hiển thị cho phụ huynh chỉ ở chế độ tra cứu đối với dịch vụ nuôi dạy trực tiếp tại nhà trường.'**
  String get settingsTermsTuitionBody;

  /// No description provided for @settingsTermsLiabilityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền sở hữu trí tuệ & trách nhiệm dữ liệu'**
  String get settingsTermsLiabilityTitle;

  /// No description provided for @settingsTermsLiabilityBody.
  ///
  /// In vi, this message translates to:
  /// **'Phần mềm, giao diện và bộ nhận diện Kindexa thuộc quyền sở hữu hợp pháp của đơn vị phát triển. Nội dung học vụ, thông báo, thực đơn và chứng từ hiển thị trong từng cơ sở do nhà trường đó quản trị và chịu trách nhiệm về tính chính xác theo quy định pháp luật hiện hành.'**
  String get settingsTermsLiabilityBody;

  /// No description provided for @settingsSupportPageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm hỗ trợ'**
  String get settingsSupportPageTitle;

  /// No description provided for @settingsSupportIntro.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn hỗ trợ tài khoản, an toàn đón trả trẻ, phản ánh nội dung và thực hiện quyền dữ liệu cá nhân trên Kindexa.'**
  String get settingsSupportIntro;

  /// No description provided for @settingsSupportPublicSchoolNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi trường mầm non quản lý độc lập danh sách phụ huynh, học sinh và nhân sự của cơ sở mình. Sau khi đăng nhập, ứng dụng sẽ hiển thị đúng tên và mã cơ sở đang phụ trách tài khoản của bạn.'**
  String get settingsSupportPublicSchoolNotice;

  /// No description provided for @settingsSupportAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản, mật khẩu & thu hồi thiết bị'**
  String get settingsSupportAccountTitle;

  /// No description provided for @settingsSupportAccountBody.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản được văn phòng nhà trường cấp theo vai trò. Bạn có thể tự đổi mật khẩu hoặc chọn \"Đăng xuất khỏi tất cả thiết bị\" trong mục Tài khoản & bảo mật khi đổi hoặc mất điện thoại; nếu quên mật khẩu hoặc cần mở khóa, vui lòng liên hệ quản trị nhà trường.'**
  String get settingsSupportAccountBody;

  /// No description provided for @settingsSupportSafetyPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé, dị ứng & bàn giao đón trả'**
  String get settingsSupportSafetyPickupTitle;

  /// No description provided for @settingsSupportSafetyPickupBody.
  ///
  /// In vi, this message translates to:
  /// **'Khi cần điều chỉnh thông tin sức khỏe, dị ứng thực phẩm hoặc danh sách người đón hộ, phụ huynh gửi đề nghị trong ứng dụng hoặc báo trực tiếp giáo viên chủ nhiệm và văn phòng trường để xác minh trước giờ ăn hoặc giờ tan học.'**
  String get settingsSupportSafetyPickupBody;

  /// No description provided for @settingsSupportUgcTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phản ánh tin nhắn & an toàn cộng đồng'**
  String get settingsSupportUgcTitle;

  /// No description provided for @settingsSupportUgcBody.
  ///
  /// In vi, this message translates to:
  /// **'Nếu phát hiện tin nhắn hoặc nội dung trao đổi không phù hợp, bạn có thể lưu trữ cuộc trò chuyện trong ứng dụng và thông báo ngay cho Ban Giám hiệu nhà trường để kiểm duyệt, khóa quyền nhắn tin vi phạm mà không làm gián đoạn thông báo khẩn cấp.'**
  String get settingsSupportUgcBody;

  /// No description provided for @settingsSupportDataRightsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền dữ liệu, xóa tài khoản & chẩn đoán kỹ thuật'**
  String get settingsSupportDataRightsTitle;

  /// No description provided for @settingsSupportDataRightsBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có quyền tra cứu, đề nghị đính chính, tạm khóa khẩn cấp hoặc gửi yêu cầu xóa tài khoản cá nhân theo quy định bảo vệ dữ liệu cá nhân. Khi gặp sự cố kết nối, bạn có thể mở \"Chẩn đoán kỹ thuật\" trong Menu để lấy mã lỗi ẩn danh (không chứa dữ liệu trẻ) gửi bộ phận kỹ thuật.'**
  String get settingsSupportDataRightsBody;

  /// No description provided for @settingsOpenSupportCenter.
  ///
  /// In vi, this message translates to:
  /// **'Mở Trung tâm hỗ trợ'**
  String get settingsOpenSupportCenter;

  /// No description provided for @settingsLegalCrossLinksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu pháp lý & hỗ trợ liên quan'**
  String get settingsLegalCrossLinksTitle;

  /// No description provided for @settingsHomeWidgetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích màn hình chính'**
  String get settingsHomeWidgetsTitle;

  /// No description provided for @settingsHomeWidgetsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem nhanh điểm danh, lịch đón & sĩ số ngoài màn hình'**
  String get settingsHomeWidgetsSubtitle;

  /// No description provided for @settingsHomeWidgetsSheetIntro.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích tự động đổi nội dung theo tài khoản Phụ huynh hoặc Giáo viên đang đăng nhập, ẩn mã OTP/y tế nhạy cảm và tự xóa sạch khi đăng xuất.'**
  String get settingsHomeWidgetsSheetIntro;

  /// No description provided for @settingsHomeWidgetTodayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ Hôm nay (4×2)'**
  String get settingsHomeWidgetTodayTitle;

  /// No description provided for @settingsHomeWidgetTodayDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hiện trạng thái điểm danh, lịch đón hoặc sĩ số lớp kèm 2 nút mở nhanh.'**
  String get settingsHomeWidgetTodayDesc;

  /// No description provided for @settingsHomeWidgetCompactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ô Gọn nhẹ (2×2)'**
  String get settingsHomeWidgetCompactTitle;

  /// No description provided for @settingsHomeWidgetCompactDesc.
  ///
  /// In vi, this message translates to:
  /// **'Ô vuông nhỏ hiển thị nhanh trạng thái của bé hoặc sĩ số lớp hiện tại.'**
  String get settingsHomeWidgetCompactDesc;

  /// No description provided for @settingsHomeWidgetPinBtn.
  ///
  /// In vi, this message translates to:
  /// **'Ghim ra màn hình'**
  String get settingsHomeWidgetPinBtn;

  /// No description provided for @settingsHomeWidgetPinSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu ghim tiện ích ra màn hình chính.'**
  String get settingsHomeWidgetPinSent;

  /// No description provided for @settingsHomeWidgetManualGuide.
  ///
  /// In vi, this message translates to:
  /// **'Mẹo: Bạn cũng có thể nhấn giữ khoảng trống ngoài màn hình chính điện thoại -> chọn Tiện ích (Widgets) -> tìm Kindexa để thêm.'**
  String get settingsHomeWidgetManualGuide;

  /// No description provided for @homeWidgetCareLine.
  ///
  /// In vi, this message translates to:
  /// **'Ăn/Ngủ: {summary}'**
  String homeWidgetCareLine(String summary);

  /// No description provided for @homeWidgetCarePending.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc: Chưa có cập nhật hôm nay'**
  String get homeWidgetCarePending;

  /// No description provided for @homeWidgetPickupPending.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón: Chưa đăng ký hôm nay'**
  String get homeWidgetPickupPending;

  /// No description provided for @homeWidgetTeacherPresentMetric.
  ///
  /// In vi, this message translates to:
  /// **'{present}/{total} có mặt'**
  String homeWidgetTeacherPresentMetric(int present, int total);

  /// No description provided for @homeWidgetTeacherPickupLine.
  ///
  /// In vi, this message translates to:
  /// **'Chờ đón: {waiting} · Đã về: {departed} · Vắng: {absent}'**
  String homeWidgetTeacherPickupLine(int waiting, int departed, int absent);

  /// No description provided for @homeWidgetTeacherUnmarkedLine.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} bé chưa điểm danh'**
  String homeWidgetTeacherUnmarkedLine(int count);

  /// No description provided for @homeWidgetTeacherCareSent.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc lớp: Đã gửi hôm nay'**
  String get homeWidgetTeacherCareSent;

  /// No description provided for @homeWidgetTeacherCarePending.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc lớp: Chưa gửi'**
  String get homeWidgetTeacherCarePending;

  /// No description provided for @homeWidgetStaffReadyLine.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để mở bàn làm việc {role}'**
  String homeWidgetStaffReadyLine(String role);

  /// No description provided for @homeWidgetUpdatedShort.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật {time}'**
  String homeWidgetUpdatedShort(String time);

  /// No description provided for @homeWidgetPrivacyBadge.
  ///
  /// In vi, this message translates to:
  /// **'Có tin mới'**
  String get homeWidgetPrivacyBadge;

  /// No description provided for @homeWidgetPrivacyOpenToView.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem hôm nay'**
  String get homeWidgetPrivacyOpenToView;

  /// No description provided for @homeWidgetPrivacyProtectedNote.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn thông tin riêng tư'**
  String get homeWidgetPrivacyProtectedNote;

  /// No description provided for @payrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get payrollTitle;

  /// No description provided for @payrollPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String payrollPeriodLabel(int month, int year);

  /// No description provided for @payrollEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu lương'**
  String get payrollEmptyTitle;

  /// No description provided for @payrollEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu lương đã xác nhận cho kỳ này.'**
  String get payrollEmptyMessage;

  /// No description provided for @payrollNetSalary.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh'**
  String get payrollNetSalary;

  /// No description provided for @payrollBaseSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get payrollBaseSalary;

  /// No description provided for @payrollWorkDays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get payrollWorkDays;

  /// No description provided for @payrollWorkDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{actual} / {standard} ngày'**
  String payrollWorkDaysValue(String actual, String standard);

  /// No description provided for @payrollOvertimePay.
  ///
  /// In vi, this message translates to:
  /// **'Tiền làm thêm giờ'**
  String get payrollOvertimePay;

  /// No description provided for @payrollAllowancesSection.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp'**
  String get payrollAllowancesSection;

  /// No description provided for @payrollAllowancePosition.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp chức vụ'**
  String get payrollAllowancePosition;

  /// No description provided for @payrollAllowanceLunch.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa'**
  String get payrollAllowanceLunch;

  /// No description provided for @payrollAllowanceOther.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp khác'**
  String get payrollAllowanceOther;

  /// No description provided for @payrollAllowanceTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phụ cấp'**
  String get payrollAllowanceTotal;

  /// No description provided for @payrollDeductionsSection.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ'**
  String get payrollDeductionsSection;

  /// No description provided for @payrollDeductionInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo hiểm'**
  String get payrollDeductionInsurance;

  /// No description provided for @payrollDeductionAdvance.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ứng'**
  String get payrollDeductionAdvance;

  /// No description provided for @payrollDeductionOther.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ khác'**
  String get payrollDeductionOther;

  /// No description provided for @payrollDeductionTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng khấu trừ'**
  String get payrollDeductionTotal;

  /// No description provided for @payrollDetailsSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chi trả'**
  String get payrollDetailsSection;

  /// No description provided for @payrollPaymentMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức chi trả'**
  String get payrollPaymentMethod;

  /// No description provided for @payrollMethodCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get payrollMethodCash;

  /// No description provided for @payrollMethodBank.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản'**
  String get payrollMethodBank;

  /// No description provided for @payrollPaymentRef.
  ///
  /// In vi, this message translates to:
  /// **'Mã chứng từ'**
  String get payrollPaymentRef;

  /// No description provided for @payrollPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi trả'**
  String get payrollPaidAt;

  /// No description provided for @payrollStatusPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi trả'**
  String get payrollStatusPaid;

  /// No description provided for @payrollStatusConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get payrollStatusConfirmed;

  /// No description provided for @payrollStatusReviewed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối soát'**
  String get payrollStatusReviewed;

  /// No description provided for @payrollStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get payrollStatusDraft;

  /// No description provided for @payrollPrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lương chỉ hiển thị trong phiên và không lưu vào thiết bị.'**
  String get payrollPrivacyNote;

  /// No description provided for @staffLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ phép'**
  String get staffLeaveTitle;

  /// No description provided for @staffLeaveCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn nghỉ phép'**
  String get staffLeaveCreateTitle;

  /// No description provided for @staffLeaveNewButton.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ phép'**
  String get staffLeaveNewButton;

  /// No description provided for @staffLeaveEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn nghỉ phép'**
  String get staffLeaveEmptyTitle;

  /// No description provided for @staffLeaveEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa gửi đơn xin nghỉ phép nào.'**
  String get staffLeaveEmptyMessage;

  /// No description provided for @staffLeaveTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại nghỉ phép'**
  String get staffLeaveTypeLabel;

  /// No description provided for @staffLeaveTypeAnnual.
  ///
  /// In vi, this message translates to:
  /// **'Phép năm'**
  String get staffLeaveTypeAnnual;

  /// No description provided for @staffLeaveTypeSick.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ ốm'**
  String get staffLeaveTypeSick;

  /// No description provided for @staffLeaveTypeMaternity.
  ///
  /// In vi, this message translates to:
  /// **'Thai sản'**
  String get staffLeaveTypeMaternity;

  /// No description provided for @staffLeaveTypePersonal.
  ///
  /// In vi, this message translates to:
  /// **'Việc riêng'**
  String get staffLeaveTypePersonal;

  /// No description provided for @staffLeaveTypeUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ không lương'**
  String get staffLeaveTypeUnpaid;

  /// No description provided for @staffLeaveTypeCompensatory.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ bù'**
  String get staffLeaveTypeCompensatory;

  /// No description provided for @staffLeaveStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get staffLeaveStartDate;

  /// No description provided for @staffLeaveEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get staffLeaveEndDate;

  /// No description provided for @staffLeaveDaysCount.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày công'**
  String staffLeaveDaysCount(String days);

  /// No description provided for @staffLeaveReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do nghỉ phép'**
  String get staffLeaveReason;

  /// No description provided for @staffLeaveReasonLengthError.
  ///
  /// In vi, this message translates to:
  /// **'Lý do phải từ 5 đến 500 ký tự.'**
  String get staffLeaveReasonLengthError;

  /// No description provided for @staffLeaveDateOrderError.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu.'**
  String get staffLeaveDateOrderError;

  /// No description provided for @staffLeaveNoEmployeeError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy hồ sơ. Thử lại hoặc liên hệ nhân sự.'**
  String get staffLeaveNoEmployeeError;

  /// No description provided for @staffLeaveSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn nghỉ phép'**
  String get staffLeaveSubmit;

  /// No description provided for @staffLeaveSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn, chờ duyệt.'**
  String get staffLeaveSubmitSuccess;

  /// No description provided for @staffLeaveRejectionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối'**
  String get staffLeaveRejectionReason;

  /// No description provided for @staffLeaveApprovedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người duyệt'**
  String get staffLeaveApprovedBy;

  /// No description provided for @staffLeaveReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra đơn nghỉ phép'**
  String get staffLeaveReviewTitle;

  /// No description provided for @staffLeaveReviewSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra loại nghỉ, thời gian và lý do.'**
  String get staffLeaveReviewSubtitle;

  /// No description provided for @staffLeaveReviewPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian nghỉ'**
  String get staffLeaveReviewPeriod;

  /// No description provided for @staffLeaveReviewTotalDays.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số ngày'**
  String get staffLeaveReviewTotalDays;

  /// No description provided for @staffLeaveTotalDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String staffLeaveTotalDaysValue(int days);

  /// No description provided for @staffTasksCompleteDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo hoàn tất nhiệm vụ'**
  String get staffTasksCompleteDialogTitle;

  /// No description provided for @staffTasksCompleteResultLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả (tùy chọn)'**
  String get staffTasksCompleteResultLabel;

  /// No description provided for @staffTasksCompleteConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận hoàn tất'**
  String get staffTasksCompleteConfirmAction;

  /// No description provided for @staffTasksReviewDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu bộ phận xem lại'**
  String get staffTasksReviewDialogTitle;

  /// No description provided for @staffTasksReviewNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ý kiến chỉ đạo'**
  String get staffTasksReviewNoteLabel;

  /// No description provided for @staffTasksReviewSendAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu'**
  String get staffTasksReviewSendAction;

  /// No description provided for @staffTasksAssignFab.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc'**
  String get staffTasksAssignFab;

  /// No description provided for @staffTasksExecutiveTopBar.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc các bộ phận'**
  String get staffTasksExecutiveTopBar;

  /// No description provided for @staffTasksStaffTopBar.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get staffTasksStaffTopBar;

  /// No description provided for @staffTasksEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhiệm vụ nào'**
  String get staffTasksEmptyTitle;

  /// No description provided for @staffTasksEmptyExecutiveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn \"Giao việc\" để tạo nhiệm vụ mới cho bộ phận.'**
  String get staffTasksEmptyExecutiveMessage;

  /// No description provided for @staffTasksEmptyStaffMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận chưa có việc mới.'**
  String get staffTasksEmptyStaffMessage;

  /// No description provided for @staffTasksHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'CÔNG VIỆC NỘI BỘ'**
  String get staffTasksHeroEyebrow;

  /// No description provided for @staffTasksHeroExecutiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều phối nhiệm vụ bộ phận'**
  String get staffTasksHeroExecutiveTitle;

  /// No description provided for @staffTasksHeroStaffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ từ Ban Giám hiệu'**
  String get staffTasksHeroStaffTitle;

  /// No description provided for @staffTasksHeroExecutiveSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi tiến độ xử lý, giao việc mới và yêu cầu xem lại khi cần.'**
  String get staffTasksHeroExecutiveSubtitle;

  /// No description provided for @staffTasksHeroStaffSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận việc và báo cáo kết quả'**
  String get staffTasksHeroStaffSubtitle;

  /// No description provided for @staffTasksFilterAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String staffTasksFilterAllCount(int count);

  /// No description provided for @staffTasksFilterTodayCount.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay ({count})'**
  String staffTasksFilterTodayCount(int count);

  /// No description provided for @staffTasksFilterOverdueCount.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn ({count})'**
  String staffTasksFilterOverdueCount(int count);

  /// No description provided for @staffTasksFilterAllStatuses.
  ///
  /// In vi, this message translates to:
  /// **'Mọi trạng thái'**
  String get staffTasksFilterAllStatuses;

  /// No description provided for @staffTasksFilterEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có việc phù hợp'**
  String get staffTasksFilterEmptyTitle;

  /// No description provided for @staffTasksFilterEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử chọn mốc thời gian khác hoặc xóa bộ lọc để xem toàn bộ nhiệm vụ.'**
  String get staffTasksFilterEmptyMessage;

  /// No description provided for @staffTasksDetailListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết công việc ({count})'**
  String staffTasksDetailListHeader(int count);

  /// No description provided for @staffTasksCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao nhiệm vụ cho bộ phận'**
  String get staffTasksCreateTitle;

  /// No description provided for @staffTasksCreateTitleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề công việc *'**
  String get staffTasksCreateTitleLabel;

  /// No description provided for @staffTasksCreateTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Hoàn tất hồ sơ đầu tháng'**
  String get staffTasksCreateTitleHint;

  /// No description provided for @staffTasksCreateDepartmentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận phụ trách'**
  String get staffTasksCreateDepartmentLabel;

  /// No description provided for @staffTasksCreateAssigneeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người phụ trách (tuỳ chọn)'**
  String get staffTasksCreateAssigneeLabel;

  /// No description provided for @staffTasksCreateWholeDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Giao cả bộ phận'**
  String get staffTasksCreateWholeDepartment;

  /// No description provided for @staffTasksCreatePriorityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mức độ ưu tiên'**
  String get staffTasksCreatePriorityLabel;

  /// No description provided for @staffTasksCreatePickDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn hạn xử lý (tuỳ chọn)'**
  String get staffTasksCreatePickDueDate;

  /// No description provided for @staffTasksCreateDueDateValue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn xử lý: {date}'**
  String staffTasksCreateDueDateValue(String date);

  /// No description provided for @staffTasksCreateDescriptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chi tiết'**
  String get staffTasksCreateDescriptionLabel;

  /// No description provided for @staffTasksCreateDescriptionHint.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu, mốc bàn giao hoặc lưu ý...'**
  String get staffTasksCreateDescriptionHint;

  /// No description provided for @staffTasksCreateSubmitAction.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc ngay'**
  String get staffTasksCreateSubmitAction;

  /// No description provided for @staffTasksStatPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ xử lý'**
  String get staffTasksStatPending;

  /// No description provided for @staffTasksStatActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang làm'**
  String get staffTasksStatActive;

  /// No description provided for @staffTasksStatCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get staffTasksStatCompleted;

  /// No description provided for @staffTasksProgressTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ công việc'**
  String get staffTasksProgressTitle;

  /// No description provided for @staffTasksProgressSummary.
  ///
  /// In vi, this message translates to:
  /// **'{done}/{total} xong'**
  String staffTasksProgressSummary(int done, int total);

  /// No description provided for @staffTasksMeterReview.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get staffTasksMeterReview;

  /// No description provided for @staffTasksMeterPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ nhận'**
  String get staffTasksMeterPending;

  /// No description provided for @staffTasksChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc ưu tiên'**
  String get staffTasksChecklistTitle;

  /// No description provided for @staffTasksChecklistDetailSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái từng việc'**
  String get staffTasksChecklistDetailSubtitle;

  /// No description provided for @staffTasksChecklistExecutiveSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi trạng thái hoàn tất của các bộ phận'**
  String get staffTasksChecklistExecutiveSubtitle;

  /// No description provided for @staffTasksChecklistStaffSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Mở công việc để nhận hoặc báo hoàn tất.'**
  String get staffTasksChecklistStaffSubtitle;

  /// No description provided for @staffTasksChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả đầu việc trong danh sách đã hoàn thành'**
  String get staffTasksChecklistAllDone;

  /// No description provided for @staffTasksDueShort.
  ///
  /// In vi, this message translates to:
  /// **'Hạn {date}'**
  String staffTasksDueShort(String date);

  /// No description provided for @staffTasksDepartmentMeta.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận: {department}'**
  String staffTasksDepartmentMeta(String department);

  /// No description provided for @staffTasksAssignedByMeta.
  ///
  /// In vi, this message translates to:
  /// **'Người giao: {name}'**
  String staffTasksAssignedByMeta(String name);

  /// No description provided for @staffTasksDueColon.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {date}'**
  String staffTasksDueColon(String date);

  /// No description provided for @staffTasksResultReportMeta.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả báo cáo: {note}'**
  String staffTasksResultReportMeta(String note);

  /// No description provided for @staffTasksActionAccept.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp nhận'**
  String get staffTasksActionAccept;

  /// No description provided for @staffTasksActionReportComplete.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo hoàn tất'**
  String get staffTasksActionReportComplete;

  /// No description provided for @staffTasksActionRequestReview.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu xem lại'**
  String get staffTasksActionRequestReview;

  /// No description provided for @staffTasksOverdueBadge.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get staffTasksOverdueBadge;

  /// No description provided for @staffTasksFieldDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận'**
  String get staffTasksFieldDepartment;

  /// No description provided for @staffTasksFieldAssignedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người giao'**
  String get staffTasksFieldAssignedBy;

  /// No description provided for @staffTasksFieldAssignee.
  ///
  /// In vi, this message translates to:
  /// **'Người thực hiện'**
  String get staffTasksFieldAssignee;

  /// No description provided for @staffTasksFieldCreatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày tạo'**
  String get staffTasksFieldCreatedAt;

  /// No description provided for @staffTasksFieldDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn hoàn thành'**
  String get staffTasksFieldDueDate;

  /// No description provided for @staffTasksDueDateOverdue.
  ///
  /// In vi, this message translates to:
  /// **'{date} (Quá hạn)'**
  String staffTasksDueDateOverdue(String date);

  /// No description provided for @staffTasksResultReportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả báo cáo'**
  String get staffTasksResultReportTitle;

  /// No description provided for @staffTasksHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử cập nhật'**
  String get staffTasksHistoryTitle;

  /// No description provided for @rdTaskAllPriorities.
  ///
  /// In vi, this message translates to:
  /// **'Mọi mức ưu tiên'**
  String get rdTaskAllPriorities;

  /// No description provided for @rdTaskPriorityNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get rdTaskPriorityNormal;

  /// No description provided for @rdTaskPriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Ưu tiên cao'**
  String get rdTaskPriorityHigh;

  /// No description provided for @rdTaskPriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn cấp'**
  String get rdTaskPriorityUrgent;

  /// No description provided for @rdTaskOpenInternalNotices.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get rdTaskOpenInternalNotices;

  /// No description provided for @timekeepingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get timekeepingTitle;

  /// No description provided for @timekeepingRecordsTab.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử công'**
  String get timekeepingRecordsTab;

  /// No description provided for @timekeepingCorrectionsTab.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh'**
  String get timekeepingCorrectionsTab;

  /// No description provided for @timekeepingEmptyRecords.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chấm công gần đây.'**
  String get timekeepingEmptyRecords;

  /// No description provided for @timekeepingEmptyCorrections.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu điều chỉnh.'**
  String get timekeepingEmptyCorrections;

  /// No description provided for @timekeepingCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào'**
  String get timekeepingCheckIn;

  /// No description provided for @timekeepingCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ra'**
  String get timekeepingCheckOut;

  /// No description provided for @timekeepingWorkdayValue.
  ///
  /// In vi, this message translates to:
  /// **'{days} công'**
  String timekeepingWorkdayValue(String days);

  /// No description provided for @timekeepingFinalized.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt'**
  String get timekeepingFinalized;

  /// No description provided for @timekeepingIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu lượt'**
  String get timekeepingIncomplete;

  /// No description provided for @timekeepingLateMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Muộn {minutes} phút'**
  String timekeepingLateMinutes(int minutes);

  /// No description provided for @timekeepingEarlyMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Về sớm {minutes} phút'**
  String timekeepingEarlyMinutes(int minutes);

  /// No description provided for @timekeepingOvertimeMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca {minutes} phút'**
  String timekeepingOvertimeMinutes(int minutes);

  /// No description provided for @timekeepingAddCorrection.
  ///
  /// In vi, this message translates to:
  /// **'Gửi điều chỉnh công'**
  String get timekeepingAddCorrection;

  /// No description provided for @timekeepingCorrectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị chấm công bù'**
  String get timekeepingCorrectionTitle;

  /// No description provided for @timekeepingCorrectionDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get timekeepingCorrectionDate;

  /// No description provided for @timekeepingCorrectionType.
  ///
  /// In vi, this message translates to:
  /// **'Loại điều chỉnh'**
  String get timekeepingCorrectionType;

  /// No description provided for @timekeepingMissingCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Quên chấm vào'**
  String get timekeepingMissingCheckIn;

  /// No description provided for @timekeepingMissingCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Quên chấm ra'**
  String get timekeepingMissingCheckOut;

  /// No description provided for @timekeepingRequestedTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đề nghị'**
  String get timekeepingRequestedTime;

  /// No description provided for @timekeepingCorrectionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do điều chỉnh'**
  String get timekeepingCorrectionReason;

  /// No description provided for @timekeepingCorrectionSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi phiếu điều chỉnh công chờ phê duyệt.'**
  String get timekeepingCorrectionSubmitted;

  /// No description provided for @timekeepingStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get timekeepingStatusDraft;

  /// No description provided for @timekeepingStatusExpired.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn'**
  String get timekeepingStatusExpired;

  /// No description provided for @timekeepingStatusRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi'**
  String get timekeepingStatusRevoked;

  /// No description provided for @timekeepingScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phân công'**
  String get timekeepingScheduleTitle;

  /// No description provided for @timekeepingScheduleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có phân công nào trong ngày này.'**
  String get timekeepingScheduleEmpty;

  /// No description provided for @timekeepingClassroomsSection.
  ///
  /// In vi, this message translates to:
  /// **'Lớp phụ trách'**
  String get timekeepingClassroomsSection;

  /// No description provided for @timekeepingShiftsSection.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm việc'**
  String get timekeepingShiftsSection;

  /// No description provided for @timekeepingReplacementsSection.
  ///
  /// In vi, this message translates to:
  /// **'Phân công dạy thay / thay ca'**
  String get timekeepingReplacementsSection;

  /// No description provided for @timekeepingDutiesSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ trực'**
  String get timekeepingDutiesSection;

  /// No description provided for @timekeepingCoveringBadge.
  ///
  /// In vi, this message translates to:
  /// **'Dạy thay'**
  String get timekeepingCoveringBadge;

  /// No description provided for @timekeepingDayOffBadge.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ lớp'**
  String get timekeepingDayOffBadge;

  /// No description provided for @timekeepingQuotaSufficient.
  ///
  /// In vi, this message translates to:
  /// **'Đủ nhân sự'**
  String get timekeepingQuotaSufficient;

  /// No description provided for @timekeepingQuotaShortage.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nhân sự'**
  String get timekeepingQuotaShortage;

  /// No description provided for @timekeepingQuotaSurplus.
  ///
  /// In vi, this message translates to:
  /// **'Dư nhân sự'**
  String get timekeepingQuotaSurplus;

  /// No description provided for @timekeepingReplacingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thay cho {name}'**
  String timekeepingReplacingLabel(String name);

  /// No description provided for @timekeepingTimesheetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công tháng'**
  String get timekeepingTimesheetsTitle;

  /// No description provided for @timekeepingTimesheetsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng công nào được gửi xác nhận.'**
  String get timekeepingTimesheetsEmpty;

  /// No description provided for @timekeepingTimesheetPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ công {period}'**
  String timekeepingTimesheetPeriod(String period);

  /// No description provided for @timekeepingTimesheetTotalDays.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng: {days} công'**
  String timekeepingTimesheetTotalDays(String days);

  /// No description provided for @timekeepingTimesheetRevision.
  ///
  /// In vi, this message translates to:
  /// **'Lần gửi #{revision}'**
  String timekeepingTimesheetRevision(int revision);

  /// No description provided for @timekeepingTimesheetDisputed.
  ///
  /// In vi, this message translates to:
  /// **'Có phản hồi'**
  String get timekeepingTimesheetDisputed;

  /// No description provided for @timekeepingTimesheetConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get timekeepingTimesheetConfirmed;

  /// No description provided for @timekeepingTimesheetConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đúng'**
  String get timekeepingTimesheetConfirmAction;

  /// No description provided for @timekeepingTimesheetDisputeAction.
  ///
  /// In vi, this message translates to:
  /// **'Báo sai lệch'**
  String get timekeepingTimesheetDisputeAction;

  /// No description provided for @timekeepingTimesheetConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bảng công?'**
  String get timekeepingTimesheetConfirmTitle;

  /// No description provided for @timekeepingTimesheetConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xác nhận số ngày công kỳ {period} là chính xác?'**
  String timekeepingTimesheetConfirmMessage(String period);

  /// No description provided for @timekeepingTimesheetDisputeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi bảng công'**
  String get timekeepingTimesheetDisputeTitle;

  /// No description provided for @timekeepingTimesheetDisputeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cần kiểm tra'**
  String get timekeepingTimesheetDisputeLabel;

  /// No description provided for @timekeepingTimesheetDisputeConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi phản hồi tới HR?'**
  String get timekeepingTimesheetDisputeConfirmTitle;

  /// No description provided for @timekeepingTimesheetDisputeConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bộ phận nhân sự sẽ rà soát bảng công kỳ {period} theo phản hồi của bạn.'**
  String timekeepingTimesheetDisputeConfirmMessage(String period);

  /// No description provided for @timekeepingTimesheetResponded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận phản hồi bảng công.'**
  String get timekeepingTimesheetResponded;

  /// No description provided for @timekeepingTimesheetShowDays.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết {count} ngày'**
  String timekeepingTimesheetShowDays(int count);

  /// No description provided for @timekeepingTimesheetYourNote.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi của bạn'**
  String get timekeepingTimesheetYourNote;

  /// No description provided for @timekeepingNoticesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get timekeepingNoticesTitle;

  /// No description provided for @timekeepingNoticesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nội bộ nào.'**
  String get timekeepingNoticesEmpty;

  /// No description provided for @timekeepingNoticeCategoryShift.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm'**
  String get timekeepingNoticeCategoryShift;

  /// No description provided for @timekeepingNoticeCategoryMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Họp'**
  String get timekeepingNoticeCategoryMeeting;

  /// No description provided for @timekeepingNoticeCategoryGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get timekeepingNoticeCategoryGeneral;

  /// No description provided for @timekeepingNoticeCategoryDirective.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo'**
  String get timekeepingNoticeCategoryDirective;

  /// No description provided for @timekeepingNoticePriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn'**
  String get timekeepingNoticePriorityUrgent;

  /// No description provided for @timekeepingNoticePriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Quan trọng'**
  String get timekeepingNoticePriorityHigh;

  /// No description provided for @timekeepingNoticeLocation.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get timekeepingNoticeLocation;

  /// No description provided for @timekeepingNoticeEventTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get timekeepingNoticeEventTime;

  /// No description provided for @timekeepingLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get timekeepingLoadMore;

  /// No description provided for @timekeepingRoleAll.
  ///
  /// In vi, this message translates to:
  /// **'Toàn trường'**
  String get timekeepingRoleAll;

  /// No description provided for @timekeepingRoleTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get timekeepingRoleTeacher;

  /// No description provided for @timekeepingRolePrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu'**
  String get timekeepingRolePrincipal;

  /// No description provided for @timekeepingRoleHr.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get timekeepingRoleHr;

  /// No description provided for @timekeepingRoleAccountant.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán'**
  String get timekeepingRoleAccountant;

  /// No description provided for @timekeepingRoleChef.
  ///
  /// In vi, this message translates to:
  /// **'Bếp / Dinh dưỡng'**
  String get timekeepingRoleChef;

  /// No description provided for @timekeepingRoleGuard.
  ///
  /// In vi, this message translates to:
  /// **'Bảo vệ'**
  String get timekeepingRoleGuard;

  /// No description provided for @timekeepingRoleParent.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh'**
  String get timekeepingRoleParent;

  /// No description provided for @timekeepingRoleAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Quản trị'**
  String get timekeepingRoleAdmin;

  /// No description provided for @timekeepingSourceBiometric.
  ///
  /// In vi, this message translates to:
  /// **'Máy chấm công'**
  String get timekeepingSourceBiometric;

  /// No description provided for @timekeepingSourceManual.
  ///
  /// In vi, this message translates to:
  /// **'Thủ công'**
  String get timekeepingSourceManual;

  /// No description provided for @timekeepingSourceCorrection.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh'**
  String get timekeepingSourceCorrection;

  /// No description provided for @timekeepingSourceMerged.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp'**
  String get timekeepingSourceMerged;

  /// No description provided for @rdTkDayDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công {dateLabel}'**
  String rdTkDayDetailTitle(String dateLabel);

  /// No description provided for @rdTkDayNoRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chấm công cho ngày này.'**
  String get rdTkDayNoRecord;

  /// No description provided for @rdTkDayOffOrLeave.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ / Không phát sinh ca trực.'**
  String get rdTkDayOffOrLeave;

  /// No description provided for @rdTkDayIncompleteHint.
  ///
  /// In vi, this message translates to:
  /// **'Phát hiện thiếu giờ vào/ra hoặc sai lệch công — có thể gửi giải trình bù công.'**
  String get rdTkDayIncompleteHint;

  /// No description provided for @rdTkQuickExplainBtn.
  ///
  /// In vi, this message translates to:
  /// **'Giải trình / Bù công ngày này'**
  String get rdTkQuickExplainBtn;

  /// No description provided for @rdTkAdjSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn điều chỉnh / bù công'**
  String get rdTkAdjSectionTitle;

  /// No description provided for @rdTkAdjSaveDraftBtn.
  ///
  /// In vi, this message translates to:
  /// **'Lưu nháp'**
  String get rdTkAdjSaveDraftBtn;

  /// No description provided for @rdTkAdjSubmitBtn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi duyệt'**
  String get rdTkAdjSubmitBtn;

  /// No description provided for @rdTkAdjEditBtn.
  ///
  /// In vi, this message translates to:
  /// **'Sửa đơn'**
  String get rdTkAdjEditBtn;

  /// No description provided for @rdTkAdjCancelBtn.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn'**
  String get rdTkAdjCancelBtn;

  /// No description provided for @rdTkAdjCancelReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hủy đơn'**
  String get rdTkAdjCancelReasonLabel;

  /// No description provided for @rdTkAdjCompare.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ghi nhận cũ: {oldTime} → Đề nghị sửa: {newTime}'**
  String rdTkAdjCompare(String oldTime, String newTime);

  /// No description provided for @rdTkAdjStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get rdTkAdjStatusDraft;

  /// No description provided for @rdTkScheduleWeekPrev.
  ///
  /// In vi, this message translates to:
  /// **'Tuần trước'**
  String get rdTkScheduleWeekPrev;

  /// No description provided for @rdTkScheduleWeekNext.
  ///
  /// In vi, this message translates to:
  /// **'Tuần sau'**
  String get rdTkScheduleWeekNext;

  /// No description provided for @rdTkScheduleMainBadge.
  ///
  /// In vi, this message translates to:
  /// **'Lịch dạy chính'**
  String get rdTkScheduleMainBadge;

  /// No description provided for @rdTkScheduleSubBadge.
  ///
  /// In vi, this message translates to:
  /// **'Lịch dạy thay'**
  String get rdTkScheduleSubBadge;

  /// No description provided for @rdTkScheduleShiftDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết ca làm'**
  String get rdTkScheduleShiftDetailTitle;

  /// No description provided for @rdTkScheduleSchoolNotices.
  ///
  /// In vi, this message translates to:
  /// **'Tin nội bộ'**
  String get rdTkScheduleSchoolNotices;

  /// No description provided for @tkLiveCalendarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp chấm công tháng {month}/{year}'**
  String tkLiveCalendarTitle(int month, int year);

  /// No description provided for @tkLiveCalendarSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tổng công: {totalCong}/{standardDays} · Có mặt {presentDays} ngày · Giờ làm {hours}g'**
  String tkLiveCalendarSummary(String totalCong, int standardDays, int presentDays, String hours);

  /// No description provided for @tkLiveCalendarLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ hưởng lương: {paidLeave} ngày · Không lương: {unpaidLeave} ngày'**
  String tkLiveCalendarLeaves(String paidLeave, String unpaidLeave);

  /// No description provided for @studentsSwitchChild.
  ///
  /// In vi, this message translates to:
  /// **'Chọn bé'**
  String get studentsSwitchChild;

  /// No description provided for @studentsNoChildren.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa liên kết học sinh. Liên hệ nhà trường.'**
  String get studentsNoChildren;

  /// No description provided for @studentsLoadChildrenError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách con'**
  String get studentsLoadChildrenError;

  /// No description provided for @teacherHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get teacherHomeTitle;

  /// No description provided for @teacherHomeNotificationsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get teacherHomeNotificationsTooltip;

  /// No description provided for @teacherHomeNotificationsUnread.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ({count} chưa đọc)'**
  String teacherHomeNotificationsUnread(int count);

  /// No description provided for @teacherHomeQuickActionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy cập nhanh'**
  String get teacherHomeQuickActionsTitle;

  /// No description provided for @teacherHomeQuickAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get teacherHomeQuickAttendance;

  /// No description provided for @teacherHomeQuickCare.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get teacherHomeQuickCare;

  /// No description provided for @teacherHomeQuickPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get teacherHomeQuickPickups;

  /// No description provided for @teacherHomeQuickAnnouncement.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get teacherHomeQuickAnnouncement;

  /// No description provided for @teacherHomeQuickMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get teacherHomeQuickMenu;

  /// No description provided for @teacherHomeQuickTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get teacherHomeQuickTimekeeping;

  /// No description provided for @teacherHomeClassOverviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan lớp'**
  String get teacherHomeClassOverviewTitle;

  /// No description provided for @teacherHomeOpenAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get teacherHomeOpenAttendance;

  /// No description provided for @teacherHomeTotalStudents.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số: {count}'**
  String teacherHomeTotalStudents(int count);

  /// No description provided for @teacherHomeNotRecordedCount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh: {count}'**
  String teacherHomeNotRecordedCount(int count);

  /// No description provided for @teacherHomePickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả hôm nay'**
  String get teacherHomePickupTitle;

  /// No description provided for @teacherHomePickupDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get teacherHomePickupDeparted;

  /// No description provided for @teacherHomePickupWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đón'**
  String get teacherHomePickupWaiting;

  /// No description provided for @teacherHomePickupPresentSummary.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt hôm nay: {present}/{total} học sinh'**
  String teacherHomePickupPresentSummary(int present, int total);

  /// No description provided for @teacherHomePendingLeavesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ chờ duyệt'**
  String get teacherHomePendingLeavesTitle;

  /// No description provided for @teacherHomePendingLeavesCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} đơn chờ duyệt (chỉ xem)'**
  String teacherHomePendingLeavesCount(int count);

  /// No description provided for @teacherHomeNoPendingLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn chờ duyệt.'**
  String get teacherHomeNoPendingLeaves;

  /// No description provided for @teacherHomeDietaryAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng lớp'**
  String get teacherHomeDietaryAlertsTitle;

  /// No description provided for @teacherHomeOpenMenu.
  ///
  /// In vi, this message translates to:
  /// **'Xem thực đơn'**
  String get teacherHomeOpenMenu;

  /// No description provided for @teacherHomeDietaryAlertsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} học sinh cần lưu ý dị ứng / y tế'**
  String teacherHomeDietaryAlertsCount(int count);

  /// No description provided for @teacherHomeNoDietaryAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng trong lớp.'**
  String get teacherHomeNoDietaryAlerts;

  /// No description provided for @teacherHomeTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get teacherHomeTasksTitle;

  /// No description provided for @teacherHomeNoTasks.
  ///
  /// In vi, this message translates to:
  /// **'Không có việc cần nhắc.'**
  String get teacherHomeNoTasks;

  /// No description provided for @teacherHomeRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get teacherHomeRoleLabel;

  /// No description provided for @teacherHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'{date} · Giáo viên'**
  String teacherHomeEyebrow(String date);

  /// No description provided for @teacherHomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số, chăm sóc và đón trả hôm nay'**
  String get teacherHomeSubtitle;

  /// No description provided for @teacherHomeTodayAttendanceEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'SĨ SỐ HÔM NAY'**
  String get teacherHomeTodayAttendanceEyebrow;

  /// No description provided for @teacherHomePresentCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'{present}/{total} bé có mặt'**
  String teacherHomePresentCountLabel(int present, int total);

  /// No description provided for @teacherHomePresentSuffix.
  ///
  /// In vi, this message translates to:
  /// **'bé có mặt'**
  String get teacherHomePresentSuffix;

  /// No description provided for @teacherHomeStudentsFraction.
  ///
  /// In vi, this message translates to:
  /// **'{recorded}/{total} đã điểm danh'**
  String teacherHomeStudentsFraction(int recorded, int total);

  /// No description provided for @teacherHomeStudentsCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} đã điểm danh'**
  String teacherHomeStudentsCountChip(int count);

  /// No description provided for @teacherHomeCompleteBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đủ'**
  String get teacherHomeCompleteBadge;

  /// No description provided for @teacherHomeAttendanceCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất điểm danh hôm nay'**
  String get teacherHomeAttendanceCompleted;

  /// No description provided for @teacherHomeNoStudentsYet.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có danh sách học sinh hôm nay'**
  String get teacherHomeNoStudentsYet;

  /// No description provided for @teacherHomeChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm hôm nay'**
  String get teacherHomeChecklistTitle;

  /// No description provided for @teacherHomeChecklistRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} đầu việc cần xử lý'**
  String teacherHomeChecklistRemaining(int count);

  /// No description provided for @teacherHomeChecklistAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh sáng'**
  String get teacherHomeChecklistAttendanceTitle;

  /// No description provided for @teacherHomeChecklistAttendanceSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{recorded}/{total} bé đã ghi nhận'**
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total);

  /// No description provided for @teacherHomeChecklistAttendanceFallback.
  ///
  /// In vi, this message translates to:
  /// **'Mở bảng điểm danh lớp'**
  String get teacherHomeChecklistAttendanceFallback;

  /// No description provided for @teacherHomeChecklistCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi sổ chăm sóc'**
  String get teacherHomeChecklistCareTitle;

  /// No description provided for @teacherHomeChecklistCareSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi bữa ăn, giấc ngủ và hoạt động'**
  String get teacherHomeChecklistCareSubtitle;

  /// No description provided for @teacherHomeChecklistPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đón trả'**
  String get teacherHomeChecklistPickupTitle;

  /// No description provided for @teacherHomeChecklistPickupFallback.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu người đón, bàn giao an toàn'**
  String get teacherHomeChecklistPickupFallback;

  /// No description provided for @teacherHomeTagDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get teacherHomeTagDone;

  /// No description provided for @teacherHomeTagRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count}'**
  String teacherHomeTagRemaining(int count);

  /// No description provided for @teacherHomeTagTodo.
  ///
  /// In vi, this message translates to:
  /// **'Cần làm'**
  String get teacherHomeTagTodo;

  /// No description provided for @teacherHomeTagOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở'**
  String get teacherHomeTagOpen;

  /// No description provided for @teacherHomeTagWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ {count}'**
  String teacherHomeTagWaiting(int count);

  /// No description provided for @teacherHomeQuickSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác nhanh'**
  String get teacherHomeQuickSectionTitle;

  /// No description provided for @teacherHomeQuickClassMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn lớp'**
  String get teacherHomeQuickClassMenu;

  /// No description provided for @teacherHomeQuickLeaveRequests.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ'**
  String get teacherHomeQuickLeaveRequests;

  /// No description provided for @teacherHomeQuickStudentList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách bé'**
  String get teacherHomeQuickStudentList;

  /// No description provided for @teacherHomeQuickWorkSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get teacherHomeQuickWorkSchedule;

  /// No description provided for @teacherHomePickupVerifyHint.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu danh tính trước khi bàn giao'**
  String get teacherHomePickupVerifyHint;

  /// No description provided for @teacherHomePendingLeavesNotice.
  ///
  /// In vi, this message translates to:
  /// **'Ban giám hiệu duyệt đơn. Giáo viên theo dõi sĩ số.'**
  String get teacherHomePendingLeavesNotice;

  /// No description provided for @teacherHomeDietaryLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được cảnh báo dị ứng · Chạm tải lại'**
  String get teacherHomeDietaryLoadFailed;

  /// No description provided for @teacherHomeDietaryLoadFailedWithError.
  ///
  /// In vi, this message translates to:
  /// **'{error} Cần tải lại trước giờ ăn của bé.'**
  String teacherHomeDietaryLoadFailedWithError(String error);

  /// No description provided for @teacherHomeNoDietaryAlertsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng đang ghi nhận'**
  String get teacherHomeNoDietaryAlertsSubtitle;

  /// No description provided for @teacherHomeDietaryCheckPortions.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kỹ khẩu phần ăn hôm nay.'**
  String get teacherHomeDietaryCheckPortions;

  /// No description provided for @teacherHomeDietaryAvoid.
  ///
  /// In vi, this message translates to:
  /// **'Cần tránh: {allergens}'**
  String teacherHomeDietaryAvoid(String allergens);

  /// No description provided for @teacherHomeDietaryDetailsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách bé dị ứng'**
  String get teacherHomeDietaryDetailsLabel;

  /// No description provided for @teacherHomeOperationalFallbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc vận hành'**
  String get teacherHomeOperationalFallbackTitle;

  /// No description provided for @teacherHomeOperationalFallbackBody.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra tiến độ công việc lớp hôm nay.'**
  String get teacherHomeOperationalFallbackBody;

  /// No description provided for @teacherHomeOperationalOpenAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở xử lý'**
  String get teacherHomeOperationalOpenAction;

  /// No description provided for @teacherHomeDietaryHighDangerCount.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng nặng: {count} học sinh cần lưu ý'**
  String teacherHomeDietaryHighDangerCount(int count);

  /// No description provided for @tuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get tuitionTitle;

  /// No description provided for @tuitionDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết hóa đơn'**
  String get tuitionDetailTitle;

  /// No description provided for @tuitionSummaryDueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải đóng'**
  String get tuitionSummaryDueLabel;

  /// No description provided for @tuitionSummaryAllPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng đủ'**
  String get tuitionSummaryAllPaid;

  /// No description provided for @tuitionSummaryUnpaidCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn chưa đóng đủ'**
  String tuitionSummaryUnpaidCount(int count);

  /// No description provided for @tuitionReadOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ văn phòng để đóng phí. Ứng dụng chỉ hỗ trợ tra cứu.'**
  String get tuitionReadOnlyNotice;

  /// No description provided for @tuitionEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn học phí'**
  String get tuitionEmptyTitle;

  /// No description provided for @tuitionEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn cho bé.'**
  String get tuitionEmptyMessage;

  /// No description provided for @tuitionPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period}'**
  String tuitionPeriod(String period);

  /// No description provided for @tuitionPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ học phí'**
  String get tuitionPeriodLabel;

  /// No description provided for @tuitionTotalAmount.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải đóng'**
  String get tuitionTotalAmount;

  /// No description provided for @tuitionPaidAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get tuitionPaidAmount;

  /// No description provided for @tuitionRemainingAmount.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get tuitionRemainingAmount;

  /// No description provided for @tuitionDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng'**
  String get tuitionDueDate;

  /// No description provided for @tuitionBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết các khoản'**
  String get tuitionBreakdownTitle;

  /// No description provided for @tuitionBaseFee.
  ///
  /// In vi, this message translates to:
  /// **'Học phí cơ bản'**
  String get tuitionBaseFee;

  /// No description provided for @tuitionMealFee.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ăn'**
  String get tuitionMealFee;

  /// No description provided for @tuitionBusFee.
  ///
  /// In vi, this message translates to:
  /// **'Xe đưa đón'**
  String get tuitionBusFee;

  /// No description provided for @tuitionExtraFee.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu'**
  String get tuitionExtraFee;

  /// No description provided for @tuitionDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ'**
  String get tuitionDiscount;

  /// No description provided for @tuitionPaymentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử thanh toán'**
  String get tuitionPaymentsTitle;

  /// No description provided for @tuitionPaymentsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thanh toán'**
  String get tuitionPaymentsEmpty;

  /// No description provided for @tuitionTapToViewReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem biên lai'**
  String get tuitionTapToViewReceipt;

  /// No description provided for @tuitionAdjustmentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh học phí'**
  String get tuitionAdjustmentsTitle;

  /// No description provided for @tuitionAdjustmentsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có điều chỉnh nào cho hóa đơn này.'**
  String get tuitionAdjustmentsEmpty;

  /// No description provided for @tuitionAdjustmentDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ'**
  String get tuitionAdjustmentDiscount;

  /// No description provided for @tuitionAdjustmentSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu'**
  String get tuitionAdjustmentSurcharge;

  /// No description provided for @tuitionAdjustmentRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get tuitionAdjustmentRefund;

  /// No description provided for @tuitionReceiptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Biên lai thu tiền'**
  String get tuitionReceiptTitle;

  /// No description provided for @tuitionReceiptNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số biên lai'**
  String get tuitionReceiptNumber;

  /// No description provided for @tuitionReceiptPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian thu'**
  String get tuitionReceiptPaidAt;

  /// No description provided for @tuitionReceiptMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức'**
  String get tuitionReceiptMethod;

  /// No description provided for @tuitionReceiptTxnRef.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch'**
  String get tuitionReceiptTxnRef;

  /// No description provided for @tuitionReceiptAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đã thu'**
  String get tuitionReceiptAmount;

  /// No description provided for @tuitionReceiptStudent.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get tuitionReceiptStudent;

  /// No description provided for @tuitionReceiptClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp'**
  String get tuitionReceiptClass;

  /// No description provided for @tuitionMethodCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get tuitionMethodCash;

  /// No description provided for @tuitionMethodBankTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản'**
  String get tuitionMethodBankTransfer;

  /// No description provided for @tuitionMethodEwallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử'**
  String get tuitionMethodEwallet;

  /// No description provided for @tuitionMethodOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get tuitionMethodOther;

  /// No description provided for @tuitionStatusOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get tuitionStatusOverdue;

  /// No description provided for @tuitionHeroEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính học đường'**
  String get tuitionHeroEyebrow;

  /// No description provided for @tuitionHeroTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan học phí'**
  String get tuitionHeroTitle;

  /// No description provided for @tuitionHeroSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại theo bộ lọc'**
  String get tuitionHeroSubtitle;

  /// No description provided for @tuitionHeroNeedsReconcile.
  ///
  /// In vi, this message translates to:
  /// **'Học phí cần đối soát'**
  String get tuitionHeroNeedsReconcile;

  /// No description provided for @tuitionHeroSettled.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất học phí'**
  String get tuitionHeroSettled;

  /// No description provided for @tuitionStatTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hóa đơn'**
  String get tuitionStatTotal;

  /// No description provided for @tuitionStatUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đóng đủ'**
  String get tuitionStatUnpaid;

  /// No description provided for @tuitionStatPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất'**
  String get tuitionStatPaid;

  /// No description provided for @tuitionFilterAllCount.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ({count})'**
  String tuitionFilterAllCount(int count);

  /// No description provided for @tuitionFilterUnpaidCount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đóng ({count})'**
  String tuitionFilterUnpaidCount(int count);

  /// No description provided for @tuitionFilterPaidCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng ({count})'**
  String tuitionFilterPaidCount(int count);

  /// No description provided for @tuitionInvoiceListHeader.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách hóa đơn'**
  String get tuitionInvoiceListHeader;

  /// No description provided for @tuitionEmptyFilterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có hóa đơn phù hợp bộ lọc'**
  String get tuitionEmptyFilterTitle;

  /// No description provided for @tuitionEmptyFilterMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn trạng thái khác hoặc xóa bộ lọc.'**
  String get tuitionEmptyFilterMessage;

  /// No description provided for @tuitionGuideSectionHeader.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn & cơ cấu phí'**
  String get tuitionGuideSectionHeader;

  /// No description provided for @tuitionBreakdownAccordionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cơ cấu khoản thu ({period})'**
  String tuitionBreakdownAccordionTitle(String period);

  /// No description provided for @tuitionBreakdownTotalSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng {amount}'**
  String tuitionBreakdownTotalSubtitle(String amount);

  /// No description provided for @tuitionPaymentGuideTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn thanh toán & biên lai'**
  String get tuitionPaymentGuideTitle;

  /// No description provided for @tuitionPaymentGuideSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát trực tiếp với kế toán'**
  String get tuitionPaymentGuideSubtitle;

  /// No description provided for @tuitionDueDateNoteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý hạn đóng & biên lai điện tử'**
  String get tuitionDueDateNoteTitle;

  /// No description provided for @tuitionDueDateNoteSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật khi trường xác nhận thu'**
  String get tuitionDueDateNoteSubtitle;

  /// No description provided for @tuitionDueDateNoteBody.
  ///
  /// In vi, this message translates to:
  /// **'Mở hóa đơn để xem giao dịch, điều chỉnh và biên lai.'**
  String get tuitionDueDateNoteBody;

  /// No description provided for @tuitionCopyReceiptNumber.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép số biên lai'**
  String get tuitionCopyReceiptNumber;

  /// No description provided for @tuitionCopyTxnRef.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã giao dịch'**
  String get tuitionCopyTxnRef;

  /// No description provided for @rdTuitionAllPeriods.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả kỳ'**
  String get rdTuitionAllPeriods;

  /// No description provided for @rdTuitionPaidAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get rdTuitionPaidAmount;

  /// No description provided for @tuitionTransferMemoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung chuyển khoản gợi ý'**
  String get tuitionTransferMemoLabel;

  /// No description provided for @tuitionCopyTransferMemo.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép nội dung CK'**
  String get tuitionCopyTransferMemo;

  /// No description provided for @tuitionCopiedTransferMemo.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép nội dung chuyển khoản: {memo}'**
  String tuitionCopiedTransferMemo(String memo);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
