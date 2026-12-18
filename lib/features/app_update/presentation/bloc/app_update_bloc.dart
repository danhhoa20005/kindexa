import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_release_info.dart';
import '../../domain/repositories/app_update_repository.dart';

part 'app_update_event.dart';
part 'app_update_state.dart';

/// Quản lý kiểm tra phiên bản ứng dụng tự động (giới hạn 6 giờ/lần, im lặng khi lỗi mạng),
/// kiểm tra thủ công từ màn Tài khoản/Menu và tải/cài đặt trực tiếp gói `.apk` đã xác thực trên Android.
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc({required AppUpdateRepository repository, DateTime Function()? now})
    : _repository = repository,
      _now = now ?? DateTime.now,
      super(
        AppUpdateState(
          currentVersion: repository.currentVersion,
          supportsDirectInstall: repository.supportsDirectInstall,
          dismissedVersion: repository.dismissedVersion,
        ),
      ) {
    on<AppUpdateAutoCheckRequested>(_onAutoCheck, transformer: droppable());
    on<AppUpdateManualCheckRequested>(_onManualCheck, transformer: droppable());
    on<AppUpdateDismissed>(_onDismissed, transformer: sequential());
    // Mỗi lượt giữ token/opId riêng. Duplicate được guard trước await mà không hủy emitter
    // của lượt đang tải; Cancel giải phóng ownership ngay để Retry không chờ cleanup socket cũ.
    on<AppUpdateInstallRequested>(_onInstallRequested, transformer: concurrent());
    on<AppUpdateInstallCancelled>(_onInstallCancelled);
    on<AppUpdatePendingInstallCompleted>(_onPendingInstallCompleted);
    _pendingInstallSub = _repository.pendingInstallResults.listen((result) {
      if (!isClosed) add(AppUpdatePendingInstallCompleted(result));
    });
  }

  static const Duration autoCheckThrottle = Duration(hours: 6);

  final AppUpdateRepository _repository;
  final DateTime Function() _now;
  StreamSubscription<Result<ApkInstallOutcome>>? _pendingInstallSub;
  Cancellation? _activeCancellation;
  Cancellation? _downloadCancellation;
  int _installOpSeq = 0;

  Future<void> _onAutoCheck(AppUpdateAutoCheckRequested event, Emitter<AppUpdateState> emit) async {
    // Không bao giờ hủy lượt kiểm tra thủ công hoặc lượt đang tải/xác minh cập nhật của người dùng.
    if (state.isChecking || state.isBusyInstalling) return;

    final checkedAt = _now();
    final lastCheck = _repository.lastAutoCheckAt;
    if (lastCheck != null) {
      final diff = checkedAt.difference(lastCheck);
      if (!diff.isNegative && diff < autoCheckThrottle) {
        return;
      }
    }

    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final result = await _repository.checkLatestRelease(cancellation: cancellation);
    if (cancellation.isCancelled || emit.isDone) return;

    switch (result) {
      case Err<AppReleaseInfo?>(:final failure):
        if (failure is RateLimitedFailure) {
          await _repository.markAutoChecked(checkedAt);
        }
        return;
      case Success<AppReleaseInfo?>(:final value):
        await _repository.markAutoChecked(checkedAt);
        if (cancellation.isCancelled || emit.isDone) return;
        if (value == null || !value.isNewerThan(_repository.currentVersion)) {
          if (state.availableRelease != null ||
              state.installStatus != AppUpdateInstallStatus.idle ||
              state.downloadedApkPath != null ||
              state.installFailure != null) {
            _downloadCancellation?.cancel();
            _downloadCancellation = null;
            _installOpSeq++;
            unawaited(_repository.cancelPendingInstall());
            emit(
              state.copyWith(
                clearAvailableRelease: true,
                installStatus: AppUpdateInstallStatus.idle,
                downloadReceivedBytes: 0,
                downloadTotalBytes: -1,
                clearDownloadedApkPath: true,
                clearInstallFailure: true,
              ),
            );
          }
          return;
        }
        final sameVersion = state.availableRelease?.version == value.version;
        if (!sameVersion) {
          _downloadCancellation?.cancel();
          _downloadCancellation = null;
          _installOpSeq++;
          unawaited(_repository.cancelPendingInstall());
        }
        final dismissed = _repository.dismissedVersion;
        if (dismissed != null &&
            AppReleaseInfo.normalizeVersion(dismissed) == AppReleaseInfo.normalizeVersion(value.version)) {
          if (state.availableRelease != value || state.dismissedVersion != dismissed || !sameVersion) {
            emit(
              state.copyWith(
                availableRelease: value,
                dismissedVersion: dismissed,
                installStatus: sameVersion ? state.installStatus : AppUpdateInstallStatus.idle,
                clearDownloadedApkPath: !sameVersion,
                clearInstallFailure: !sameVersion,
              ),
            );
          }
          return;
        }
        emit(
          state.copyWith(
            availableRelease: value,
            dismissedVersion: dismissed,
            clearDismissedVersion: dismissed == null,
            installStatus: sameVersion ? state.installStatus : AppUpdateInstallStatus.idle,
            clearDownloadedApkPath: !sameVersion,
            clearInstallFailure: !sameVersion,
            autoPromptTick: state.autoPromptTick + 1,
          ),
        );
    }
  }

  Future<void> _onManualCheck(AppUpdateManualCheckRequested event, Emitter<AppUpdateState> emit) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    emit(state.copyWith(isChecking: true, clearManualFailure: true));
    final result = await _repository.checkLatestRelease(cancellation: cancellation);
    if (cancellation.isCancelled || emit.isDone) {
      if (identical(_activeCancellation, cancellation) && !emit.isDone) {
        emit(state.copyWith(isChecking: false));
      }
      return;
    }

    switch (result) {
      case Err<AppReleaseInfo?>(:final failure):
        if (failure is CancelledFailure) {
          if (identical(_activeCancellation, cancellation) && !emit.isDone) {
            emit(state.copyWith(isChecking: false));
          }
          return;
        }
        emit(
          state.copyWith(
            isChecking: false,
            manualStatus: AppUpdateManualStatus.failed,
            manualFailure: failure,
            manualCheckResultTick: state.manualCheckResultTick + 1,
          ),
        );
      case Success<AppReleaseInfo?>(:final value):
        await _repository.markAutoChecked(_now());
        if (cancellation.isCancelled || emit.isDone) return;
        if (value != null && value.isNewerThan(_repository.currentVersion)) {
          final sameVersion = state.availableRelease?.version == value.version;
          if (!sameVersion) {
            _downloadCancellation?.cancel();
            _downloadCancellation = null;
            _installOpSeq++;
            unawaited(_repository.cancelPendingInstall());
          }
          emit(
            state.copyWith(
              isChecking: false,
              availableRelease: value,
              manualStatus: AppUpdateManualStatus.updateAvailable,
              clearManualFailure: true,
              installStatus: sameVersion ? state.installStatus : AppUpdateInstallStatus.idle,
              clearDownloadedApkPath: !sameVersion,
              clearInstallFailure: true,
              manualCheckResultTick: state.manualCheckResultTick + 1,
            ),
          );
          return;
        }
        _downloadCancellation?.cancel();
        _downloadCancellation = null;
        _installOpSeq++;
        unawaited(_repository.cancelPendingInstall());
        emit(
          state.copyWith(
            isChecking: false,
            clearAvailableRelease: true,
            manualStatus: AppUpdateManualStatus.upToDate,
            clearManualFailure: true,
            installStatus: AppUpdateInstallStatus.idle,
            clearDownloadedApkPath: true,
            clearInstallFailure: true,
            manualCheckResultTick: state.manualCheckResultTick + 1,
          ),
        );
    }
  }

  Future<void> _onDismissed(AppUpdateDismissed event, Emitter<AppUpdateState> emit) async {
    final normalized = AppReleaseInfo.normalizeVersion(event.version);
    await _repository.dismissVersion(normalized);
    if (emit.isDone) return;
    emit(state.copyWith(dismissedVersion: normalized));
  }

  Future<void> _onInstallRequested(AppUpdateInstallRequested event, Emitter<AppUpdateState> emit) async {
    if (state.isBusyInstalling && _downloadCancellation != null && !_downloadCancellation!.isCancelled) {
      return;
    }
    final targetRelease = event.release ?? state.availableRelease;
    if (targetRelease == null || !_repository.supportsDirectInstall || !targetRelease.hasVerifiedDirectApk) {
      return;
    }

    _downloadCancellation?.cancel();
    final cancellation = Cancellation();
    _downloadCancellation = cancellation;
    final opId = ++_installOpSeq;

    emit(
      state.copyWith(
        availableRelease: targetRelease,
        installStatus: AppUpdateInstallStatus.downloading,
        downloadReceivedBytes: 0,
        downloadTotalBytes: targetRelease.apkSizeBytes ?? -1,
        clearInstallFailure: true,
      ),
    );

    var lastEmittedPercent = -1;
    final downloadResult = await _repository.downloadReleaseApk(
      targetRelease,
      cancellation: cancellation,
      onProgress: (received, total) {
        if (cancellation.isCancelled || opId != _installOpSeq || emit.isDone) return;
        final percent = total > 0 ? ((received * 100) ~/ total) : -1;
        if (percent != lastEmittedPercent || received == total) {
          lastEmittedPercent = percent;
          emit(
            state.copyWith(
              installStatus: (total > 0 && received >= total)
                  ? AppUpdateInstallStatus.verifying
                  : AppUpdateInstallStatus.downloading,
              downloadReceivedBytes: received,
              downloadTotalBytes: total,
            ),
          );
        }
      },
    );
    if (cancellation.isCancelled || opId != _installOpSeq || emit.isDone) return;

    switch (downloadResult) {
      case Err<String>(:final failure):
        if (identical(_downloadCancellation, cancellation)) {
          _downloadCancellation = null;
        }
        if (failure is CancelledFailure) {
          emit(state.copyWith(installStatus: AppUpdateInstallStatus.cancelled, clearInstallFailure: true));
          return;
        }
        emit(state.copyWith(installStatus: AppUpdateInstallStatus.failed, installFailure: failure));
      case Success<String>(:final value):
        emit(state.copyWith(downloadedApkPath: value, installStatus: AppUpdateInstallStatus.verifying));
        final installResult = await _repository.launchApkInstaller(value, expectedSha256: targetRelease.apkSha256);
        if (identical(_downloadCancellation, cancellation)) {
          _downloadCancellation = null;
        }
        if (cancellation.isCancelled || opId != _installOpSeq || emit.isDone) return;
        installResult.fold(
          (failure) => emit(
            state.copyWith(
              downloadedApkPath: value,
              installStatus: AppUpdateInstallStatus.failed,
              installFailure: failure,
            ),
          ),
          (outcome) => emit(
            state.copyWith(
              downloadedApkPath: value,
              installStatus: outcome == ApkInstallOutcome.permissionRequired
                  ? AppUpdateInstallStatus.permissionRequired
                  : AppUpdateInstallStatus.installerLaunched,
              clearInstallFailure: true,
            ),
          ),
        );
    }
  }

  void _onInstallCancelled(AppUpdateInstallCancelled event, Emitter<AppUpdateState> emit) {
    _installOpSeq++;
    _downloadCancellation?.cancel();
    _downloadCancellation = null;
    unawaited(_repository.cancelPendingInstall());
    if (state.isBusyInstalling || state.installStatus == AppUpdateInstallStatus.permissionRequired) {
      emit(
        state.copyWith(
          installStatus: AppUpdateInstallStatus.cancelled,
          downloadReceivedBytes: 0,
          clearDownloadedApkPath: true,
          clearInstallFailure: true,
        ),
      );
    }
  }

  void _onPendingInstallCompleted(AppUpdatePendingInstallCompleted event, Emitter<AppUpdateState> emit) {
    if (state.installStatus != AppUpdateInstallStatus.permissionRequired) return;
    event.result.fold(
      (failure) => emit(state.copyWith(installStatus: AppUpdateInstallStatus.failed, installFailure: failure)),
      (outcome) => emit(
        state.copyWith(
          installStatus: outcome == ApkInstallOutcome.permissionRequired
              ? AppUpdateInstallStatus.permissionRequired
              : AppUpdateInstallStatus.installerLaunched,
          clearInstallFailure: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _pendingInstallSub?.cancel();
    _activeCancellation?.cancel();
    _downloadCancellation?.cancel();
    unawaited(_repository.cancelPendingInstall());
    return super.close();
  }
}
