import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/config/app_build_info.dart';

File _resolveRepoFile(String mobileRelative, String repoRootRelative) {
  final direct = File(mobileRelative);
  if (direct.existsSync()) return direct;
  final parent = File('../$repoRootRelative');
  if (parent.existsSync()) return parent;
  return File(repoRootRelative);
}

void main() {
  test('KX-12 (AT-33..AT-34): Phiên bản dòng ứng dụng mới vn.kindexa.app được nâng lên 1.0.0+13 đồng bộ 100%', () {
    expect(AppBuildInfo.appVersion, '1.0.0');
    expect(AppBuildInfo.buildNumber, 13);
    expect(AppBuildInfo.fullVersion, '1.0.0+13');
    expect(AppBuildInfo.displayVersion, 'v1.0.0');

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: 1.0.0+13'));

    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "vn.kindexa.app"'));
    expect(gradle, contains('SECURITY (KX-10)'));
  });

  test('KX-09, KX-10 & KX-16 (AT-28..AT-31, AT-40): mobile-release.yml tách rõ compile smoke vs signed IPA + FCM fail-closed', () {
    final workflowFile = _resolveRepoFile(
      '.github/workflows/mobile-release.yml',
      '.github/workflows/mobile-release.yml',
    );
    expect(workflowFile.existsSync(), isTrue);
    final wf = workflowFile.readAsStringSync();

    // Tách biệt trung thực job smoke không ký và job archive/export IPA ký phát hành.
    expect(wf, contains('verify-ios-compile-smoke:'));
    expect(wf, contains('--artifact-kind unsigned-ios-bundle'));
    expect(wf, contains('build-signed-ios-ipa:'));
    expect(wf, contains('flutter build ipa --release'));
    expect(wf, contains('--export-options-plist='));
    expect(wf, contains('--artifact-kind ipa'));
    expect(wf, contains('Runner-dSYMs.zip'));

    // Cổng FCM + APNs có điều kiện và fail-closed khi bật enable_remote_push.
    expect(wf, contains('ANDROID_GOOGLE_SERVICES_JSON_BASE64'));
    expect(wf, contains('IOS_GOOGLE_SERVICE_INFO_PLIST_BASE64'));
    expect(wf, contains('--dart-define=FCM_ENABLED='));
    expect(wf, contains('--dart-define=FCM_PROD_APPROVED='));

    // Manifest provenance truyền --require-store-urls để ghi storeUrlsValidated trung thực.
    expect(wf, contains('--artifact-kind aab'));
    expect(wf, contains('--emit-manifest build/app/outputs/bundle/release/release-provenance.json'));
    expect(wf, contains('--emit-manifest build/ios/ipa/ios-signed-ipa-provenance.json'));
  });

  test('KX-16 & KX-17 (AT-40, AT-44): verify_version_provenance.py & check_16kb_elf.py --self-test đạt exit 0', () {
    ProcessResult runPython(List<String> args) {
      for (final bin in Platform.isWindows ? const ['python', 'py', 'python3'] : const ['python3', 'python']) {
        try {
          return Process.runSync(bin, args, runInShell: Platform.isWindows);
        } on ProcessException {
          continue;
        }
      }
      return Process.runSync('python3', args);
    }

    final provRes = runPython(['tools/verify_version_provenance.py', '--self-test']);
    expect(provRes.exitCode, 0, reason: '${provRes.stdout}\n${provRes.stderr}');
    expect(provRes.stdout.toString(), contains('Signed IPA archive gate 1/1 valid & 1/1 unsigned rejected'));

    final elfRes = runPython(['tools/check_16kb_elf.py', '--self-test']);
    expect(elfRes.exitCode, 0, reason: '${elfRes.stdout}\n${elfRes.stderr}');
    expect(elfRes.stdout.toString(), contains('APK 16KB ZIP offset'));
  });

  test(
    'KX-19 (AT-52): MainActivity.kt thực thi xác minh SHA-256 & chữ ký APK trên background executor có hủy phiên',
    () {
      final mainKt = File('android/app/src/main/kotlin/vn/kindexa/app/MainActivity.kt').readAsStringSync();
      expect(mainKt, contains('Executors.newSingleThreadExecutor'));
      expect(mainKt, contains('apkVerifyExecutor.execute'));
      expect(mainKt, contains('installVerificationEpoch++'));
      expect(mainKt, contains('apkVerifyExecutor.shutdownNow()'));
      expect(mainKt, contains('runOnUiThread'));
    },
  );
}
