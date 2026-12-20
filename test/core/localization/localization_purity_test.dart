import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/navigation/role_nav_registry.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/constants/preschool_enums.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/features/accounting_ops/presentation/widgets/accounting_status_helpers.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';
import 'package:school_mobile/features/hr_ops/presentation/widgets/hr_shared_widgets.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/principal_ops/presentation/widgets/principal_approval_labels.dart';
import 'package:school_mobile/features/settings/presentation/pages/brand_kit_page.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:school_mobile/l10n/gen/app_localizations_en.dart';

final _viDiacriticRe = RegExp(
  r'[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ'
  r'ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ]',
);
final _viAcronymRe = RegExp(r'\b(?:ATTP|VSATTP|GVCN|BGH|BHXH|CCCD|SĐT|PCCC|ĐVT|HSD|NCC|VNĐ|Kho\s+FEFO|Kho\s*&)\b');
final _placeholderRe = RegExp(r'\{([a-zA-Z][a-zA-Z0-9_]*)\}');
final _dartTokenRe = RegExp(
  r"//[^\n]*|/\*[\s\S]*?\*/|r?'''[\s\S]*?'''|"
  r'r?"""[\s\S]*?"""|'
  r"r?'(?:\\.|[^'\\\n])*'|"
  r'r?"(?:\\.|[^"\\\n])*"',
);

/// Ngoại lệ tối thiểu phi giao diện / tên riêng được duyệt trong `lib/`.
const _allowedLibDiacriticPaths = <String, Set<String>>{
  'core/constants/preschool_enums.dart': {
    "'Tày'",
    "'Thái'",
    "'Mường'",
    "'Nùng'",
    r"'H\'Mông'",
    "'Ê Đê'",
    "'Xơ Đăng'",
    "'Sán Chay'",
    "'Cơ Ho'",
    "'Chăm'",
    "'Sán Dìu'",
    "'Hrê'",
  },
  'core/formatting/formatters.dart': {"'bé'", "'cô'"},
  'features/chat/data/mappers/chat_mapper.dart': {
    "'phụ lớp'",
    "'bảo mẫu'",
    "'chuyên biệt'",
    "'dạy thay'",
    "'trợ giảng'",
    "'phụ tá'",
  },
  'features/classrooms/presentation/widgets/student_detail_sections.dart': {"'nữ'"},
  'features/health/presentation/pages/student_profile_page.dart': {"'nữ'", "'khác'"},
  'features/pickups/presentation/bloc/teacher_pickup_bloc.dart': {"'vắng'", "'nghỉ có phép'", "'điểm danh'"},
  'features/students/data/mappers/student_mapper.dart': {"'nữ'", "'khác'"},
};

const _allowedEnArbDiacriticKeys = <String>{'settingsLanguageVi'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  tearDown(() {
    AppLocale.setLanguageCode('vi');
  });

  group('Cổng kiểm soát thuần khiết bản địa hóa VI/EN (chống rò rỉ tiếng Việt)', () {
    test('Không tồn tại chuỗi tiếng Việt hardcode hoặc viết tắt Việt trong lib/ ngoài lib/l10n/', () {
      final libDir = Directory('lib');
      expect(libDir.existsSync(), isTrue);

      final violations = <String>[];
      final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).where((
        f,
      ) {
        final norm = f.path.replaceAll(r'\', '/');
        return !norm.startsWith('lib/l10n/') && !norm.endsWith('.g.dart') && !norm.endsWith('.freezed.dart');
      }).toList()..sort((a, b) => a.path.compareTo(b.path));

      for (final file in files) {
        final rel = file.path.replaceAll(r'\', '/').replaceFirst('lib/', '');
        final content = file.readAsStringSync();
        final allowed = _allowedLibDiacriticPaths[rel] ?? const <String>{};
        for (final match in _dartTokenRe.allMatches(content)) {
          final tok = match.group(0)!;
          if (tok.startsWith('//') || tok.startsWith('/*')) continue;
          if (_viDiacriticRe.hasMatch(tok) && !allowed.contains(tok)) {
            violations.add('VI_DIACRITIC $rel: $tok');
          }
          if (_viAcronymRe.hasMatch(tok) && !rel.endsWith('facebook_menu_all_shortcuts.dart')) {
            violations.add('VI_ACRONYM   $rel: $tok');
          }
        }
      }

      expect(violations, isEmpty, reason: violations.take(25).join('\n'));
    });

    test('Toàn bộ file ARB (UI và Pure) khớp 100% khóa + placeholder và EN không rò rỉ tiếng Việt', () {
      final arbDir = Directory('lib/l10n/arb');
      final viFiles =
          arbDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('_vi.arb')).toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      expect(viFiles, isNotEmpty);
      final violations = <String>[];

      for (final viFile in viFiles) {
        final enPath = viFile.path.replaceFirst(RegExp(r'_vi\.arb$'), '_en.arb');
        final enFile = File(enPath);
        if (!enFile.existsSync()) {
          violations.add('MISSING_EN_FILE: $enPath');
          continue;
        }
        final viMap = jsonDecode(viFile.readAsStringSync()) as Map<String, Object?>;
        final enMap = jsonDecode(enFile.readAsStringSync()) as Map<String, Object?>;
        final viKeys = viMap.keys.where((k) => !k.startsWith('@')).toSet();
        final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();

        for (final missing in viKeys.difference(enKeys)) {
          violations.add('MISSING_EN_KEY ${enFile.path}: $missing');
        }
        for (final extra in enKeys.difference(viKeys)) {
          violations.add('EXTRA_EN_KEY ${enFile.path}: $extra');
        }

        for (final key in viKeys.intersection(enKeys)) {
          final viVal = viMap[key];
          final enVal = enMap[key];
          if (viVal is! String || enVal is! String) continue;

          final viPh = _placeholderRe.allMatches(viVal).map((m) => m.group(1)!).toSet();
          final enPh = _placeholderRe.allMatches(enVal).map((m) => m.group(1)!).toSet();
          if (viPh.length != enPh.length || !viPh.containsAll(enPh)) {
            violations.add('PLACEHOLDER_MISMATCH ${enFile.path}::$key vi=$viPh en=$enPh');
          }
          if (_viDiacriticRe.hasMatch(enVal) && !_allowedEnArbDiacriticKeys.contains(key)) {
            violations.add('EN_HAS_VI_DIACRITIC ${enFile.path}::$key = $enVal');
          }
          if (_viAcronymRe.hasMatch(enVal)) {
            violations.add('EN_HAS_VI_ACRONYM ${enFile.path}::$key = $enVal');
          }
        }
      }

      expect(violations, isEmpty, reason: violations.take(25).join('\n'));
    });

    test('Khi chuyển sang tiếng Anh, toàn bộ helper thuần Dart, enum, formatter và 7 vai trò đều thuần Anh', () {
      AppLocale.setLanguageCode('en');

      // 1. Formatters theo locale mặc định 'en'
      expect(Formatters.weekdayDate(DateTime(2026, 12, 4)), 'Friday, 04/12');
      expect(Formatters.money(4300000), contains('4,300,000'));

      // 2. Chặn rò rỉ thông điệp tiếng Việt từ server ở chế độ EN
      expect(
        AppLocale.serverMessageOr('Đã lưu dữ liệu thành công từ máy chủ', 'Saved successfully'),
        'Saved successfully',
      );
      expect(
        AppLocale.serverMessageOr('Đã lưu dữ liệu thành công từ máy chủ', 'Saved successfully', locale: 'vi'),
        'Đã lưu dữ liệu thành công từ máy chủ',
      );

      // 3. Toàn bộ nhãn enum & role
      final enSamples = <String>[
        for (final r in UserRole.values) r.defaultRoleLabel,
        for (final k in PreschoolEnums.staffPositionLabels.keys) PreschoolEnums.positionLabel(k),
        for (final k in PreschoolEnums.familyRelationLabels.keys) PreschoolEnums.familyRelationLabel(k),
        for (final k in PreschoolEnums.maritalStatusLabels.keys) PreschoolEnums.maritalStatusLabel(k),
        for (final k in PreschoolEnums.degreeLabels.keys) PreschoolEnums.degreeLabel(k),
        for (final k in PreschoolEnums.idCardIssuePlaceLabels.keys) PreschoolEnums.idCardIssuePlaceLabel(k),
        for (final k in PreschoolEnums.contractTypeLabels.keys) PreschoolEnums.contractTypeLabel(k),
        for (final v in PreschoolEnums.pickerRelations) PreschoolEnums.pickerRelationLabel(v),
        for (final v in PreschoolEnums.vehicleTypes) PreschoolEnums.vehicleTypeLabel(v),
        PreschoolEnums.ethnicityLabel('Khác'),
        // 4. Các nhãn 5 phân hệ ops & staff_tasks
        PrincipalApprovalLabels.staffLeaveType('annual'),
        PrincipalApprovalLabels.operatingExpenseCategory('utilities'),
        PrincipalApprovalLabels.securityIncidentStatus('open').$1,
        AccountingStatusHelpers.payrollStatus('pending').$1,
        AccountingStatusHelpers.paymentMethodLabel('bank_transfer'),
        HrStatusDisplay.employeeStatus('active').$1,
        HrStatusDisplay.leaveStatus('pending').$1,
        HrStatusDisplay.weekdayShortLabel(1),
        for (final lv in GuardEmergencyLevel.values) lv.label,
        for (final sh in GuardShiftName.values) sh.label,
        for (final slot in KitchenMealSlot.values) slot.label,
        for (final st in PrincipalTaskStatus.values) st.label,
        for (final pr in PrincipalTaskPriority.values) pr.label,
        // 5. Toàn bộ tab điều hướng cho cả 7 vai trò
        for (final role in UserRole.values)
          for (final dest in RoleNavRegistry.destinationsFor(role)) dest.labelBuilder(AppLocalizationsEn()),
      ];

      final leaked = enSamples.where((s) => _viDiacriticRe.hasMatch(s) || _viAcronymRe.hasMatch(s)).toList();
      expect(leaked, isEmpty, reason: 'Rò rỉ tiếng Việt trong chế độ EN: $leaked');
    });

    testWidgets('BrandKitPage dựng dưới Locale(en) không rò rỉ bất kỳ ký tự tiếng Việt nào trên cả 4 tab', (
      tester,
    ) async {
      AppLocale.setLanguageCode('en');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BrandKitPage(),
        ),
      );
      await tester.pumpAndSettle();

      final leaked = <String>[];
      void collectVisibleText() {
        for (final widget in tester.widgetList<Text>(find.byType(Text))) {
          final text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
          if (text.isEmpty) continue;
          final sanitized = text.replaceAll('Kindexa', '');
          if (_viDiacriticRe.hasMatch(sanitized) || _viAcronymRe.hasMatch(sanitized)) {
            leaked.add(text);
          }
        }
      }

      collectVisibleText();
      final tabs = find.byType(Tab);
      final tabCount = tester.widgetList(tabs).length;
      for (var i = 1; i < tabCount; i++) {
        await tester.tap(tabs.at(i));
        await tester.pumpAndSettle();
        collectVisibleText();
      }

      expect(leaked, isEmpty, reason: 'Rò rỉ tiếng Việt trên BrandKitPage (EN): $leaked');
    });
  });
}
