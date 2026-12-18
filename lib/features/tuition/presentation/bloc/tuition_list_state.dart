part of 'tuition_list_bloc.dart';

final class TuitionListState extends Equatable {
  const TuitionListState({
    this.status = LoadStatus.initial,
    this.studentId,
    this.invoices = const [],
    this.selectedPeriod,
    this.statusFilter = TuitionStatusFilter.all,
    this.failure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String? studentId;
  final List<TuitionInvoice> invoices;
  final String? selectedPeriod;
  final TuitionStatusFilter statusFilter;
  final Failure? failure;
  final DateTime? lastUpdated;

  static final RegExp _mmYyyyPeriodRe = RegExp(r'^(\d{1,2})-(\d{4})$');
  static final RegExp _yyyyMmPeriodRe = RegExp(r'^(\d{4})-(\d{1,2})$');

  /// Quy đổi kỳ học phí `MM-YYYY` (hoặc `YYYY-MM`) thành khóa số `year * 100 + month` để sắp xếp đúng qua năm.
  static int periodSortScore(String rawPeriod) {
    final trimmed = rawPeriod.trim();
    final mmYyyy = _mmYyyyPeriodRe.firstMatch(trimmed);
    if (mmYyyy != null) {
      final month = int.tryParse(mmYyyy.group(1)!);
      final year = int.tryParse(mmYyyy.group(2)!);
      if (year != null && month != null && month >= 1 && month <= 12) return year * 100 + month;
    }
    final yyyyMm = _yyyyMmPeriodRe.firstMatch(trimmed);
    if (yyyyMm != null) {
      final year = int.tryParse(yyyyMm.group(1)!);
      final month = int.tryParse(yyyyMm.group(2)!);
      if (year != null && month != null && month >= 1 && month <= 12) return year * 100 + month;
    }
    return -1;
  }

  /// Sắp xếp hóa đơn giảm dần theo thời gian kỳ học phí `(year, month)` (tie-break `createdAt` giảm dần).
  static List<TuitionInvoice> sortInvoicesChronologically(List<TuitionInvoice> source) {
    if (source.length <= 1) return List<TuitionInvoice>.unmodifiable(source);
    final indexed = <(int, TuitionInvoice)>[for (var i = 0; i < source.length; i++) (i, source[i])];
    indexed.sort((a, b) {
      final scoreCmp = periodSortScore(b.$2.period).compareTo(periodSortScore(a.$2.period));
      if (scoreCmp != 0) return scoreCmp;
      final createdA = a.$2.createdAt?.millisecondsSinceEpoch ?? 0;
      final createdB = b.$2.createdAt?.millisecondsSinceEpoch ?? 0;
      final createdCmp = createdB.compareTo(createdA);
      if (createdCmp != 0) return createdCmp;
      return a.$1.compareTo(b.$1);
    });
    return List<TuitionInvoice>.unmodifiable([for (final item in indexed) item.$2]);
  }

  /// Chọn kỳ mặc định ưu tiên: kỳ quá hạn đầu tiên -> kỳ còn nợ đầu tiên -> kỳ mới nhất trong danh sách.
  static String? resolveDefaultPeriod(List<TuitionInvoice> invoices, [DateTime? now]) {
    final ordered = sortInvoicesChronologically(invoices);
    for (final inv in ordered) {
      final p = inv.period.trim();
      if (p.isNotEmpty && inv.isOverdue(now)) return p;
    }
    for (final inv in ordered) {
      final p = inv.period.trim();
      if (p.isNotEmpty && inv.isOutstanding) return p;
    }
    for (final inv in ordered) {
      final p = inv.period.trim();
      if (p.isNotEmpty) return p;
    }
    return null;
  }

  /// Danh sách các kỳ học phí duy nhất giảm dần theo thời gian `(year, month)`.
  List<String> get availablePeriods {
    final ordered = sortInvoicesChronologically(invoices);
    final seen = <String>{};
    final result = <String>[];
    for (final inv in ordered) {
      final p = inv.period.trim();
      if (p.isNotEmpty && seen.add(p)) {
        result.add(p);
      }
    }
    return List<String>.unmodifiable(result);
  }

  /// Danh sách hóa đơn đã lọc theo [period] (`null` = tất cả kỳ).
  List<TuitionInvoice> periodInvoices(String? period) {
    final ordered = sortInvoicesChronologically(invoices);
    final target = period?.trim();
    if (target == null || target.isEmpty) return ordered;
    return ordered.where((inv) => inv.period.trim() == target).toList(growable: false);
  }

  List<TuitionInvoice> get periodScopedInvoices => periodInvoices(selectedPeriod);

  /// Danh sách hóa đơn kết hợp lọc đồng thời cả [period] lẫn [filter].
  List<TuitionInvoice> filteredInvoicesFor({String? period, TuitionStatusFilter filter = TuitionStatusFilter.all}) {
    final scoped = periodInvoices(period);
    return switch (filter) {
      TuitionStatusFilter.all => scoped,
      TuitionStatusFilter.unpaid => scoped.where((i) => i.isOutstanding).toList(growable: false),
      TuitionStatusFilter.paid => scoped.where((i) => i.status == 'paid').toList(growable: false),
    };
  }

  List<TuitionInvoice> get filteredInvoices => filteredInvoicesFor(period: selectedPeriod, filter: statusFilter);

  int get totalAmount =>
      invoices.where((inv) => inv.status != 'cancelled').fold(0, (sum, inv) => sum + inv.totalAmount);

  int get totalPaid => invoices.where((inv) => inv.status != 'cancelled').fold(0, (sum, inv) => sum + inv.paidAmount);

  int get totalRemaining => invoices.fold(0, (sum, inv) => sum + inv.remainingAmount);

  int get unpaidCount => invoices.where((inv) => inv.isOutstanding).length;

  TuitionListState copyWith({
    LoadStatus? status,
    List<TuitionInvoice>? invoices,
    String? selectedPeriod,
    bool clearSelectedPeriod = false,
    TuitionStatusFilter? statusFilter,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return TuitionListState(
      status: status ?? this.status,
      studentId: studentId,
      invoices: invoices ?? this.invoices,
      selectedPeriod: clearSelectedPeriod ? null : (selectedPeriod ?? this.selectedPeriod),
      statusFilter: statusFilter ?? this.statusFilter,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [status, studentId, invoices, selectedPeriod, statusFilter, failure, lastUpdated];
}
