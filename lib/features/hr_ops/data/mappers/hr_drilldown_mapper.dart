import '../../../../core/network/api_response.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import 'hr_staffing_mapper.dart';

/// Chuyển đổi JSON cho các màn drill-down HR (`HR10` lịch nhiều ngày & `HR13` chi tiết kiểm toán).
abstract final class HrDrilldownMapper {
  static HrTimetableReport timetableFromJson(JsonMap envelope) {
    final data = envelope.obj('data') ?? envelope;
    final days = data.objList('timetable').map(_timetableDayFromJson).toList(growable: false);
    return HrTimetableReport(
      startDate: data.strOr('startDate'),
      daysCount: data.intOr('daysCount', days.length),
      dates: data.strList('dates'),
      days: days,
    );
  }

  static HrTimetableDay _timetableDayFromJson(JsonMap json) {
    final classrooms = json
        .objList('classrooms')
        .map(HrStaffingMapper.classroomStaffingFromJson)
        .toList(growable: false);
    final duties = json.objList('duties').map(HrStaffingMapper.shiftFromJson).toList(growable: false);
    return HrTimetableDay(
      date: json.strOr('date'),
      weekday: json.intOr('weekday', 1),
      classrooms: classrooms,
      duties: duties,
      shortages: json.intOr('shortages', 0),
    );
  }

  static HrAuditDetail auditDetailFromJson(JsonMap data) {
    final rawChanges = data['changes'];
    final changes = <HrAuditChangeField>[];
    if (rawChanges is List<Object?>) {
      for (final item in rawChanges) {
        if (item is Map<Object?, Object?>) {
          final map = Map<String, Object?>.from(item);
          final fieldName = map.strOr('field');
          changes.add(
            HrAuditChangeField(
              field: fieldName,
              beforeValue: _formatAuditFieldValue(fieldName, map['before']),
              afterValue: _formatAuditFieldValue(fieldName, map['after']),
            ),
          );
        }
      }
    }
    return HrAuditDetail(
      id: data.strOr('_id'),
      source: data.strOr('source'),
      category: data.strOr('category'),
      operation: data.strOr('operation'),
      action: data.strOr('action'),
      actorName: data.strOr('actorName', PureL10n.pHrSystemTask()),
      actorRole: data.strOr('actorRole'),
      targetType: data.strOr('targetType'),
      targetLabel: data.strOr('targetLabel'),
      reason: data.strOr('reason'),
      result: data.strOr('result'),
      occurredAt: data.dateTime('occurredAt'),
      changes: changes,
      beforeEntries: _flattenSnapshot(data.obj('before')),
      afterEntries: _flattenSnapshot(data.obj('after')),
    );
  }

  static Map<String, String> _flattenSnapshot(JsonMap? raw) {
    if (raw == null || raw.isEmpty) return const {};
    final out = <String, String>{};
    for (final entry in raw.entries) {
      if (entry.key == '_id' || entry.key == '__v') continue;
      out[entry.key] = _formatAuditFieldValue(entry.key, entry.value);
    }
    return out;
  }

  static String _formatAuditFieldValue(String fieldName, Object? value) {
    if (value == null) return '—';
    final key = fieldName.trim().toLowerCase();
    if (value is! Map<Object?, Object?> && value is! List<Object?> && value is! bool) {
      final rawText = '$value'.trim();
      if (rawText.isEmpty) return '—';
      if (key.contains('phone') || key.contains('mobile')) {
        return PrivacyMask.phone(rawText, revealed: false);
      }
      if (key.contains('email')) {
        return PrivacyMask.email(rawText, revealed: false);
      }
      if (key.contains('idcard') ||
          key.contains('cccd') ||
          key.contains('bankaccount') ||
          key.contains('accountnumber') ||
          key.contains('taxcode') ||
          key.contains('insurancenumber') ||
          key.contains('bhxh')) {
        return PrivacyMask.code(rawText, revealed: false);
      }
      if (key.contains('salary') ||
          key.contains('allowance') ||
          key.contains('deduction') ||
          key.contains('advancepayment')) {
        final numeric = int.tryParse(rawText.replaceAll(RegExp(r'[^0-9-]'), ''));
        return numeric != null ? PrivacyMask.money(numeric, revealed: false) : '***.***.*** ₫';
      }
    }
    return _formatAuditValue(value);
  }

  static String _formatAuditValue(Object? value) {
    if (value == null) return '—';
    if (value is bool) return value ? PureL10n.pHrBoolYes() : PureL10n.pHrBoolNo();
    if (value is List<Object?>) {
      return value.isEmpty ? PureL10n.pHrAuditValueEmpty() : value.map(_formatAuditValue).join(', ');
    }
    if (value is Map<Object?, Object?>) {
      if (value.isEmpty) return PureL10n.pHrAuditValueEmpty();
      return value.entries.map((e) => '${e.key}: ${_formatAuditFieldValue('${e.key}', e.value)}').join(' · ');
    }
    final text = '$value'.trim();
    return text.isEmpty ? '—' : text;
  }
}
