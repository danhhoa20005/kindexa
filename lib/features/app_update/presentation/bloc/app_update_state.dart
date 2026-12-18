part of 'app_update_bloc.dart';

enum AppUpdateManualStatus { idle, upToDate, updateAvailable, failed }

enum AppUpdateInstallStatus { idle, downloading, verifying, permissionRequired, installerLaunched, cancelled, failed }

final class AppUpdateState extends Equatable {
  const AppUpdateState({
    required this.currentVersion,
    this.isChecking = false,
    this.supportsDirectInstall = false,
    this.availableRelease,
    this.dismissedVersion,
    this.autoPromptTick = 0,
    this.manualCheckResultTick = 0,
    this.manualStatus = AppUpdateManualStatus.idle,
    this.manualFailure,
    this.installStatus = AppUpdateInstallStatus.idle,
    this.downloadReceivedBytes = 0,
    this.downloadTotalBytes = -1,
    this.downloadedApkPath,
    this.installFailure,
  });

  final String currentVersion;
  final bool isChecking;
  final bool supportsDirectInstall;
  final AppReleaseInfo? availableRelease;
  final String? dismissedVersion;
  final int autoPromptTick;
  final int manualCheckResultTick;
  final AppUpdateManualStatus manualStatus;
  final Failure? manualFailure;
  final AppUpdateInstallStatus installStatus;
  final int downloadReceivedBytes;
  final int downloadTotalBytes;
  final String? downloadedApkPath;
  final Failure? installFailure;

  bool get isDownloading => installStatus == AppUpdateInstallStatus.downloading;
  bool get isVerifying => installStatus == AppUpdateInstallStatus.verifying;
  bool get isBusyInstalling => isDownloading || isVerifying;

  double? get downloadProgress {
    if (downloadTotalBytes <= 0) return null;
    final ratio = downloadReceivedBytes / downloadTotalBytes;
    if (ratio < 0) return 0;
    return ratio > 1 ? 1 : ratio;
  }

  int? get downloadPercent {
    final progress = downloadProgress;
    return progress == null ? null : (progress * 100).round();
  }

  AppUpdateState copyWith({
    String? currentVersion,
    bool? isChecking,
    bool? supportsDirectInstall,
    AppReleaseInfo? availableRelease,
    bool clearAvailableRelease = false,
    String? dismissedVersion,
    bool clearDismissedVersion = false,
    int? autoPromptTick,
    int? manualCheckResultTick,
    AppUpdateManualStatus? manualStatus,
    Failure? manualFailure,
    bool clearManualFailure = false,
    AppUpdateInstallStatus? installStatus,
    int? downloadReceivedBytes,
    int? downloadTotalBytes,
    String? downloadedApkPath,
    bool clearDownloadedApkPath = false,
    Failure? installFailure,
    bool clearInstallFailure = false,
  }) {
    return AppUpdateState(
      currentVersion: currentVersion ?? this.currentVersion,
      isChecking: isChecking ?? this.isChecking,
      supportsDirectInstall: supportsDirectInstall ?? this.supportsDirectInstall,
      availableRelease: clearAvailableRelease ? null : (availableRelease ?? this.availableRelease),
      dismissedVersion: clearDismissedVersion ? null : (dismissedVersion ?? this.dismissedVersion),
      autoPromptTick: autoPromptTick ?? this.autoPromptTick,
      manualCheckResultTick: manualCheckResultTick ?? this.manualCheckResultTick,
      manualStatus: manualStatus ?? this.manualStatus,
      manualFailure: clearManualFailure ? null : (manualFailure ?? this.manualFailure),
      installStatus: installStatus ?? this.installStatus,
      downloadReceivedBytes: downloadReceivedBytes ?? this.downloadReceivedBytes,
      downloadTotalBytes: downloadTotalBytes ?? this.downloadTotalBytes,
      downloadedApkPath: clearDownloadedApkPath ? null : (downloadedApkPath ?? this.downloadedApkPath),
      installFailure: clearInstallFailure ? null : (installFailure ?? this.installFailure),
    );
  }

  @override
  List<Object?> get props => [
    currentVersion,
    isChecking,
    supportsDirectInstall,
    availableRelease,
    dismissedVersion,
    autoPromptTick,
    manualCheckResultTick,
    manualStatus,
    manualFailure,
    installStatus,
    downloadReceivedBytes,
    downloadTotalBytes,
    downloadedApkPath,
    installFailure,
  ];
}
