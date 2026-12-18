import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_directory_entities.dart';
import 'hr_directory_event.dart';

/// Trạng thái danh bạ nhân sự & tài khoản nội bộ (Tab 1 HR).
class HrDirectoryState extends Equatable {
  const HrDirectoryState({
    this.segment = HrDirectorySegment.employees,
    this.status = LoadStatus.initial,
    this.submitStatus = SubmitStatus.idle,
    this.employees = const [],
    this.departments = const [],
    this.accounts = const [],
    this.searchQuery = '',
    this.accountSearchQuery = '',
    this.statusFilter = 'all',
    this.departmentFilter,
    this.privacyRevealed = false,
    this.historyStatus = LoadStatus.initial,
    this.historyEntries = const [],
    this.failure,
    this.partialFailure,
    this.actionFailure,
    this.actionMessage,
    this.lastUpdated,
  });

  final HrDirectorySegment segment;
  final LoadStatus status;
  final SubmitStatus submitStatus;
  final List<HrEmployee> employees;
  final List<HrDepartment> departments;
  final List<InternalAccount> accounts;
  final String searchQuery;
  final String accountSearchQuery;
  final String statusFilter;
  final String? departmentFilter;
  final bool privacyRevealed;
  final LoadStatus historyStatus;
  final List<EmployeeHistoryEntry> historyEntries;
  final Failure? failure;
  final Failure? partialFailure;
  final Failure? actionFailure;
  final String? actionMessage;
  final DateTime? lastUpdated;

  int get activeCount => employees.where((e) => e.status == 'active').length;
  int get onLeaveCount => employees.where((e) => e.status == 'on_leave').length;
  int get resignedCount => employees.where((e) => e.status == 'resigned').length;

  List<HrEmployee> get filteredEmployees {
    final q = searchQuery.trim().toLowerCase();
    return employees
        .where((e) {
          if (statusFilter != 'all' && e.status != statusFilter) return false;
          if (departmentFilter != null && departmentFilter!.isNotEmpty && e.departmentId != departmentFilter) {
            return false;
          }
          if (q.isEmpty) return true;
          return e.fullName.toLowerCase().contains(q) ||
              e.employeeCode.toLowerCase().contains(q) ||
              e.phone.toLowerCase().contains(q) ||
              e.departmentName.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  List<InternalAccount> get filteredAccounts {
    final q = accountSearchQuery.trim().toLowerCase();
    return accounts
        .where((a) {
          if (q.isEmpty) return true;
          return a.fullName.toLowerCase().contains(q) ||
              a.username.toLowerCase().contains(q) ||
              a.employeeCode.toLowerCase().contains(q) ||
              a.role.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  HrDirectoryState copyWith({
    HrDirectorySegment? segment,
    LoadStatus? status,
    SubmitStatus? submitStatus,
    List<HrEmployee>? employees,
    List<HrDepartment>? departments,
    List<InternalAccount>? accounts,
    String? searchQuery,
    String? accountSearchQuery,
    String? statusFilter,
    String? departmentFilter,
    bool clearDepartmentFilter = false,
    bool? privacyRevealed,
    LoadStatus? historyStatus,
    List<EmployeeHistoryEntry>? historyEntries,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    DateTime? lastUpdated,
  }) => HrDirectoryState(
    segment: segment ?? this.segment,
    status: status ?? this.status,
    submitStatus: submitStatus ?? this.submitStatus,
    employees: employees ?? this.employees,
    departments: departments ?? this.departments,
    accounts: accounts ?? this.accounts,
    searchQuery: searchQuery ?? this.searchQuery,
    accountSearchQuery: accountSearchQuery ?? this.accountSearchQuery,
    statusFilter: statusFilter ?? this.statusFilter,
    departmentFilter: clearDepartmentFilter ? null : (departmentFilter ?? this.departmentFilter),
    privacyRevealed: privacyRevealed ?? this.privacyRevealed,
    historyStatus: historyStatus ?? this.historyStatus,
    historyEntries: historyEntries ?? this.historyEntries,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    segment,
    status,
    submitStatus,
    employees,
    departments,
    accounts,
    searchQuery,
    accountSearchQuery,
    statusFilter,
    departmentFilter,
    privacyRevealed,
    historyStatus,
    historyEntries,
    failure,
    partialFailure,
    actionFailure,
    actionMessage,
    lastUpdated,
  ];
}
