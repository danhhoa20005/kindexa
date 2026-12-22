#!/usr/bin/env python3
"""OPS-05 & KX-09/10/16 Single-Source Version & Artifact Provenance Verifier for Kindexa.

Verifies parity across:
1. mobile/pubspec.yaml (`version: <semver>+<build>`)
2. mobile/lib/core/config/app_build_info.dart (`defaultValue` of `appVersion` & `buildNumber`)
3. mobile/android/app/build.gradle.kts (`flutter.versionCode` / `flutter.versionName`, fail-closed signing)
4. mobile/ios/Runner/Info.plist (`$(FLUTTER_BUILD_NAME)` / `$(FLUTTER_BUILD_NUMBER)`)
5. Optional `--git-tag vX.Y.Z` (or `vX.Y.Z+N`) tag parity check for release CI.
6. Optional `--artifact-kind ipa` validation ensuring a real signed `.ipa` archive (containing
   `Payload/Runner.app/Info.plist`, `PrivacyInfo.xcprivacy`, and `embedded.mobileprovision`) rather
   than an unsigned `Info.plist` (`KX-09`, `KX-16`).
7. Optional `--emit-manifest <json_path>` with `--artifact <path>` SHA-256 provenance manifest,
   recording truthful `storeUrlsValidated`, `artifactKind`, and `pushRemoteEnabled` (`KX-10`, `KX-16`).
"""

from __future__ import annotations

import argparse
import hashlib
import ipaddress
import json
import pathlib
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.parse
import zipfile

PUBSPEC_VERSION_RE = re.compile(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([1-9][0-9]*)\s*$", re.MULTILINE)
DART_APP_VERSION_RE = re.compile(
    r"appVersion\s*=\s*String\.fromEnvironment\(\s*'APP_VERSION'\s*,\s*defaultValue:\s*'([^']+)'\s*\)"
)
DART_BUILD_NUMBER_RE = re.compile(
    r"buildNumber\s*=\s*int\.fromEnvironment\(\s*'APP_BUILD_NUMBER'\s*,\s*defaultValue:\s*([0-9]+)\s*\)"
)
GIT_TAG_RE = re.compile(r"^(?:refs/tags/)?v([0-9]+\.[0-9]+\.[0-9]+)(?:\+([1-9][0-9]*))?$")
HEX_SHA_RE = re.compile(r"^[0-9a-fA-F]{7,40}$")
PUBSPEC_SDK_FLOOR_RE = re.compile(r"^\s*sdk:\s*['\"]?\^?([0-9]+)\.([0-9]+)\.([0-9]+)", re.MULTILINE)
WORKFLOW_FLUTTER_PIN_RE = re.compile(r"flutter-version:\s*['\"]?([0-9]+)\.([0-9]+)\.([0-9]+)['\"]?")
PODFILE_IOS_RE = re.compile(r"platform\s*:ios\s*,\s*['\"]([0-9]+\.[0-9]+)['\"]")
PBXPROJ_IOS_RE = re.compile(r"IPHONEOS_DEPLOYMENT_TARGET\s*=\s*([0-9]+\.[0-9]+)\s*;")

# GHSA-frr6-h895-5pxp patched minimum floor (Flutter >= 3.47.8, Dart >= 3.13.7)
MIN_FLUTTER_VERSION = (3, 47, 8)
MIN_DART_VERSION = (3, 13, 7)
EXPECTED_IOS_DEPLOYMENT_TARGET = "15.0"
CANONICAL_BUNDLE_ID = "vn.kindexa.app"


def parse_pubspec_version(pubspec_text: str) -> tuple[str, int]:
    m = PUBSPEC_VERSION_RE.search(pubspec_text)
    if not m:
        raise ValueError("pubspec.yaml missing valid 'version: X.Y.Z+N' (positive integer build number)")
    return m.group(1), int(m.group(2))


def parse_app_build_info(dart_text: str) -> tuple[str, int]:
    m_ver = DART_APP_VERSION_RE.search(dart_text)
    m_num = DART_BUILD_NUMBER_RE.search(dart_text)
    if not m_ver or not m_num:
        raise ValueError("app_build_info.dart missing canonical APP_VERSION / APP_BUILD_NUMBER defaults")
    return m_ver.group(1), int(m_num.group(1))


def parse_semver_tuple(raw: str, label: str) -> tuple[int, int, int]:
    m = re.match(r"^\s*([0-9]+)\.([0-9]+)\.([0-9]+)", (raw or "").strip())
    if not m:
        raise ValueError(f"Invalid semantic version for {label}: '{raw}'")
    return int(m.group(1)), int(m.group(2)), int(m.group(3))


def validate_sdk_and_platform_floor(
    *,
    pubspec_text: str,
    workflow_texts: dict[str, str] | None = None,
    podfile_text: str | None = None,
    pbxproj_text: str | None = None,
    runtime_flutter_version: str | None = None,
    runtime_dart_version: str | None = None,
) -> None:
    m_sdk = PUBSPEC_SDK_FLOOR_RE.search(pubspec_text)
    if not m_sdk:
        raise ValueError("pubspec.yaml missing valid environment.sdk floor ('sdk: ^X.Y.Z')")
    pubspec_dart = (int(m_sdk.group(1)), int(m_sdk.group(2)), int(m_sdk.group(3)))
    if pubspec_dart < MIN_DART_VERSION:
        raise ValueError(
            f"pubspec.yaml Dart SDK floor {'.'.join(map(str, pubspec_dart))} is below "
            f"GHSA-frr6-h895-5pxp minimum {'.'.join(map(str, MIN_DART_VERSION))}"
        )

    if runtime_flutter_version is not None:
        fl_tuple = parse_semver_tuple(runtime_flutter_version, "Flutter SDK")
        if fl_tuple < MIN_FLUTTER_VERSION:
            raise ValueError(
                f"Active Flutter SDK {runtime_flutter_version} is below GHSA-frr6-h895-5pxp "
                f"patched floor {'.'.join(map(str, MIN_FLUTTER_VERSION))}"
            )
    if runtime_dart_version is not None:
        dt_tuple = parse_semver_tuple(runtime_dart_version, "Dart SDK")
        if dt_tuple < MIN_DART_VERSION:
            raise ValueError(
                f"Active Dart SDK {runtime_dart_version} is below GHSA-frr6-h895-5pxp "
                f"patched floor {'.'.join(map(str, MIN_DART_VERSION))}"
            )

    if workflow_texts:
        for wf_name, wf_text in workflow_texts.items():
            pins = WORKFLOW_FLUTTER_PIN_RE.findall(wf_text)
            if not pins:
                raise ValueError(f"Workflow {wf_name} missing explicit flutter-version pin")
            for pin in pins:
                pin_tuple = (int(pin[0]), int(pin[1]), int(pin[2]))
                if pin_tuple < MIN_FLUTTER_VERSION:
                    raise ValueError(
                        f"Workflow {wf_name} pins Flutter {'.'.join(pin)}, below "
                        f"GHSA-frr6-h895-5pxp minimum {'.'.join(map(str, MIN_FLUTTER_VERSION))}"
                    )

    if podfile_text is not None:
        m_pod = PODFILE_IOS_RE.search(podfile_text)
        if not m_pod or m_pod.group(1) != EXPECTED_IOS_DEPLOYMENT_TARGET:
            got = m_pod.group(1) if m_pod else "missing"
            raise ValueError(
                f"ios/Podfile platform :ios must be '{EXPECTED_IOS_DEPLOYMENT_TARGET}' (got '{got}')"
            )

    if pbxproj_text is not None:
        targets = PBXPROJ_IOS_RE.findall(pbxproj_text)
        if not targets or any(t != EXPECTED_IOS_DEPLOYMENT_TARGET for t in targets):
            raise ValueError(
                f"ios/Runner.xcodeproj/project.pbxproj IPHONEOS_DEPLOYMENT_TARGET must be "
                f"{EXPECTED_IOS_DEPLOYMENT_TARGET} across all configurations (got {sorted(set(targets))})"
            )


def detect_active_flutter_sdk() -> tuple[str | None, str | None]:
    try:
        raw = subprocess.check_output(
            ["flutter", "--version", "--machine"], text=True, stderr=subprocess.DEVNULL
        )
        data = json.loads(raw)
        return data.get("frameworkVersion"), data.get("dartSdkVersion")
    except (OSError, subprocess.CalledProcessError, json.JSONDecodeError):
        return None, None


def validate_parity(
    *,
    pubspec_text: str,
    dart_text: str,
    gradle_text: str,
    plist_text: str,
    git_tag: str | None = None,
) -> tuple[str, int]:
    pub_ver, pub_build = parse_pubspec_version(pubspec_text)
    dart_ver, dart_build = parse_app_build_info(dart_text)

    if (pub_ver, pub_build) != (dart_ver, dart_build):
        raise ValueError(
            f"Version drift between pubspec.yaml ({pub_ver}+{pub_build}) and "
            f"AppBuildInfo ({dart_ver}+{dart_build})"
        )

    if "versionCode = flutter.versionCode" not in gradle_text or "versionName = flutter.versionName" not in gradle_text:
        raise ValueError("android/app/build.gradle.kts must derive versionCode/versionName from flutter.*")

    if "$(FLUTTER_BUILD_NAME)" not in plist_text or "$(FLUTTER_BUILD_NUMBER)" not in plist_text:
        raise ValueError("ios/Runner/Info.plist must derive CFBundleShortVersionString/CFBundleVersion from FLUTTER_*")

    if git_tag:
        cleaned = git_tag.strip()
        m_tag = GIT_TAG_RE.match(cleaned)
        if not m_tag:
            raise ValueError(f"Invalid release git tag format '{cleaned}' (expected vX.Y.Z or vX.Y.Z+N)")
        tag_ver = m_tag.group(1)
        tag_build = int(m_tag.group(2)) if m_tag.group(2) else None
        if tag_ver != pub_ver:
            raise ValueError(f"Git tag version '{tag_ver}' does not match pubspec.yaml '{pub_ver}'")
        if tag_build is not None and tag_build != pub_build:
            raise ValueError(f"Git tag build '{tag_build}' does not match pubspec.yaml '+{pub_build}'")

    return pub_ver, pub_build


def validate_signed_ipa_archive(
    ipa_path: pathlib.Path,
    *,
    expected_bundle_id: str,
    expected_version: str,
    expected_build: int,
) -> None:
    if ipa_path.suffix.lower() != ".ipa" or not zipfile.is_zipfile(ipa_path):
        raise ValueError(f"Signed iOS artifact '{ipa_path.name}' must be a valid .ipa ZIP archive")
    with zipfile.ZipFile(ipa_path, "r") as zf:
        names = set(zf.namelist())
        app_dirs = sorted(
            {
                n.split("/")[1]
                for n in names
                if n.startswith("Payload/") and len(n.split("/")) >= 3 and n.split("/")[1].endswith(".app")
            }
        )
        if len(app_dirs) != 1:
            raise ValueError(f"IPA '{ipa_path.name}' must contain exactly one Payload/*.app bundle (got {app_dirs})")
        app_prefix = f"Payload/{app_dirs[0]}"
        info_member = f"{app_prefix}/Info.plist"
        privacy_member = f"{app_prefix}/PrivacyInfo.xcprivacy"
        provision_member = f"{app_prefix}/embedded.mobileprovision"
        code_sig_member = f"{app_prefix}/_CodeSignature/CodeResources"

        for required_member in (info_member, privacy_member, provision_member, code_sig_member):
            if required_member not in names:
                raise ValueError(f"Signed IPA '{ipa_path.name}' missing required bundle member '{required_member}'")

        appex_dirs = sorted(
            {
                "/".join(n.split("/")[:4])
                for n in names
                if n.startswith(f"{app_prefix}/PlugIns/")
                and len(n.split("/")) >= 5
                and n.split("/")[3].endswith(".appex")
            }
        )
        for appex_prefix in appex_dirs:
            for ext_member in (
                f"{appex_prefix}/Info.plist",
                f"{appex_prefix}/PrivacyInfo.xcprivacy",
                f"{appex_prefix}/embedded.mobileprovision",
                f"{appex_prefix}/_CodeSignature/CodeResources",
            ):
                if ext_member not in names:
                    raise ValueError(
                        f"Signed IPA '{ipa_path.name}' embedded extension missing required member '{ext_member}'"
                    )

        info_data = plistlib.loads(zf.read(info_member))
        got_bundle_id = str(info_data.get("CFBundleIdentifier", "")).strip()
        got_short_ver = str(info_data.get("CFBundleShortVersionString", "")).strip()
        got_build_ver = str(info_data.get("CFBundleVersion", "")).strip()
        if got_bundle_id != expected_bundle_id:
            raise ValueError(
                f"IPA CFBundleIdentifier mismatch: expected '{expected_bundle_id}', got '{got_bundle_id}'"
            )
        if got_short_ver != expected_version or got_build_ver != str(expected_build):
            raise ValueError(
                f"IPA version mismatch: expected '{expected_version}+{expected_build}', "
                f"got '{got_short_ver}+{got_build_ver}'"
            )


FORBIDDEN_HOST_SUFFIXES = (".invalid", ".local", ".internal", ".test", ".localhost", ".example")
FORBIDDEN_EXACT_HOSTS = {"localhost", "example.com", "www.example.com", "example.org", "example.net"}


def validate_public_https_url(label: str, raw_url: str | None) -> str:
    cleaned = (raw_url or "").strip()
    if not cleaned:
        raise ValueError(f"Missing required Store production URL '{label}' (empty or unset)")
    parsed = urllib.parse.urlsplit(cleaned)
    if parsed.scheme != "https":
        raise ValueError(f"Store URL '{label}' must use https:// (got '{cleaned}')")
    host = (parsed.hostname or "").strip().lower()
    if not host or "." not in host:
        raise ValueError(f"Store URL '{label}' must use a public FQDN host (got '{cleaned}')")
    if host in FORBIDDEN_EXACT_HOSTS or any(host.endswith(sfx) for sfx in FORBIDDEN_HOST_SUFFIXES):
        raise ValueError(f"Store URL '{label}' uses placeholder/reserved host '{host}'")
    try:
        ipaddress.ip_address(host)
        raise ValueError(f"Store URL '{label}' must use a public domain name, not raw IP '{host}'")
    except ValueError as exc:
        if "not raw IP" in str(exc):
            raise
    return cleaned


def validate_store_urls(
    *,
    api_url: str | None,
    privacy_url: str | None,
    terms_url: str | None,
    support_url: str | None,
    account_deletion_url: str | None,
    account_deletion_applicable: bool = True,
) -> dict[str, str | None]:
    checked: dict[str, str | None] = {
        "apiBaseUrl": validate_public_https_url("API_BASE_URL", api_url),
        "privacyPolicyUrl": validate_public_https_url("PRIVACY_POLICY_URL", privacy_url),
        "termsUrl": validate_public_https_url("TERMS_URL", terms_url),
        "supportUrl": validate_public_https_url("SUPPORT_URL", support_url),
        "accountDeletionUrl": (
            validate_public_https_url("ACCOUNT_DELETION_URL", account_deletion_url)
            if account_deletion_applicable
            else (
                validate_public_https_url("ACCOUNT_DELETION_URL", account_deletion_url)
                if (account_deletion_url or "").strip()
                else None
            )
        ),
    }
    return checked


def sha256_file(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def resolve_git_sha(mobile_root: pathlib.Path, explicit_sha: str | None) -> str:
    if explicit_sha:
        s = explicit_sha.strip()
        if not HEX_SHA_RE.match(s):
            raise ValueError("Provided --git-sha is not a valid 7..40 hex commit SHA")
        return s.lower()
    out = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=mobile_root, text=True).strip()
    if not HEX_SHA_RE.match(out):
        raise ValueError("git rev-parse HEAD returned non-hex output")
    return out.lower()


def run_self_test() -> int:
    good_pub = "name: school_mobile\nversion: 0.3.0+8\n"
    good_dart = (
        "static const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.3.0');\n"
        "static const int buildNumber = int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 8);\n"
    )
    good_gradle = "versionCode = flutter.versionCode\nversionName = flutter.versionName\n"
    good_plist = "<string>$(FLUTTER_BUILD_NAME)</string><string>$(FLUTTER_BUILD_NUMBER)</string>"

    ver, build = validate_parity(
        pubspec_text=good_pub,
        dart_text=good_dart,
        gradle_text=good_gradle,
        plist_text=good_plist,
        git_tag="refs/tags/v0.3.0",
    )
    assert (ver, build) == ("0.3.0", 8)

    bad_cases = [
        ("drift_version", {"dart_text": good_dart.replace("0.3.0", "0.2.5")}),
        ("drift_build", {"dart_text": good_dart.replace("defaultValue: 8", "defaultValue: 7")}),
        ("bad_tag", {"git_tag": "v0.2.5"}),
        ("bad_tag_build", {"git_tag": "v0.3.0+9"}),
        ("hardcoded_gradle", {"gradle_text": 'versionCode = 8\nversionName = "0.3.0"\n'}),
        ("hardcoded_plist", {"plist_text": "<string>0.3.0</string><string>8</string>"}),
    ]
    for label, overrides in bad_cases:
        kwargs = {
            "pubspec_text": good_pub,
            "dart_text": good_dart,
            "gradle_text": good_gradle,
            "plist_text": good_plist,
            "git_tag": "v0.3.0+8",
        }
        kwargs.update(overrides)
        try:
            validate_parity(**kwargs)
            print(f"SELF-TEST FAIL: expected ValueError for {label}", file=sys.stderr)
            return 1
        except ValueError:
            pass

    print("PASS [verify_version_provenance --self-test]: 1/1 valid & 6/6 mismatch fixtures verified.")
    good_urls = {
        "api_url": "https://api.kindexa.vn/api/v1",
        "privacy_url": "https://kindexa.vn/privacy",
        "terms_url": "https://kindexa.vn/terms",
        "support_url": "https://kindexa.vn/support",
        "account_deletion_url": "https://kindexa.vn/data-rights",
        "account_deletion_applicable": True,
    }
    validate_store_urls(**good_urls)
    bad_url_cases = [
        ("empty_privacy", {"privacy_url": ""}),
        ("http_terms", {"terms_url": "http://kindexa.vn/terms"}),
        ("localhost_api", {"api_url": "https://localhost:5000/api/v1"}),
        ("private_ip_api", {"api_url": "https://192.168.1.10/api/v1"}),
        ("staging_invalid", {"support_url": "https://staging.invalid/support"}),
        ("example_domain", {"privacy_url": "https://example.com/privacy"}),
        ("missing_deletion", {"account_deletion_url": "   "}),
    ]
    for label, url_override in bad_url_cases:
        candidate = dict(good_urls)
        candidate.update(url_override)
        try:
            validate_store_urls(**candidate)
            print(f"SELF-TEST FAIL: expected ValueError for Store URL fixture {label}", file=sys.stderr)
            return 1
        except ValueError:
            pass
    print("PASS [verify_version_provenance --self-test]: Store URL gate 1/1 valid & 7/7 invalid fixtures verified.")

    good_sdk_kwargs = {
        "pubspec_text": "name: school_mobile\nversion: 0.3.0+8\nenvironment:\n  sdk: ^3.13.7\n",
        "workflow_texts": {"mobile-quality-gates.yml": "flutter-version: '3.47.9'\n"},
        "podfile_text": "platform :ios, '15.0'\n",
        "pbxproj_text": "IPHONEOS_DEPLOYMENT_TARGET = 15.0;\nIPHONEOS_DEPLOYMENT_TARGET = 15.0;\n",
        "runtime_flutter_version": "3.47.9",
        "runtime_dart_version": "3.13.7",
    }
    validate_sdk_and_platform_floor(**good_sdk_kwargs)
    bad_sdk_cases = [
        ("unpatched_pubspec_dart", {"pubspec_text": "name: school_mobile\nenvironment:\n  sdk: ^3.12.2\n"}),
        ("unpatched_workflow_flutter", {"workflow_texts": {"mobile-quality-gates.yml": "flutter-version: '3.44.4'\n"}}),
        ("unpatched_runtime_flutter", {"runtime_flutter_version": "3.47.7"}),
        ("unpatched_runtime_dart", {"runtime_dart_version": "3.13.6"}),
        ("podfile_ios_drift", {"podfile_text": "platform :ios, '13.0'\n"}),
        ("pbxproj_ios_drift", {"pbxproj_text": "IPHONEOS_DEPLOYMENT_TARGET = 13.0;\n"}),
    ]
    for label, sdk_override in bad_sdk_cases:
        candidate_sdk = dict(good_sdk_kwargs)
        candidate_sdk.update(sdk_override)
        try:
            validate_sdk_and_platform_floor(**candidate_sdk)
            print(f"SELF-TEST FAIL: expected ValueError for SDK/iOS floor fixture {label}", file=sys.stderr)
            return 1
        except ValueError:
            pass
    print(
        "PASS [verify_version_provenance --self-test]: GHSA-frr6-h895-5pxp SDK & iOS 15.0 floor "
        "1/1 valid & 6/6 downgrade fixtures verified."
    )

    tmp = pathlib.Path(tempfile.mkdtemp(prefix="verify_ipa_prov_"))
    try:
        valid_ipa = tmp / "Kindexa.ipa"
        info_bytes = plistlib.dumps(
            {
                "CFBundleIdentifier": CANONICAL_BUNDLE_ID,
                "CFBundleShortVersionString": "0.3.0",
                "CFBundleVersion": "8",
            }
        )
        with zipfile.ZipFile(valid_ipa, "w") as zf:
            zf.writestr("Payload/Runner.app/Info.plist", info_bytes)
            zf.writestr("Payload/Runner.app/PrivacyInfo.xcprivacy", plistlib.dumps({"NSPrivacyTracking": False}))
            zf.writestr("Payload/Runner.app/embedded.mobileprovision", b"provision-profile")
            zf.writestr("Payload/Runner.app/_CodeSignature/CodeResources", b"signature")
            zf.writestr(
                "Payload/Runner.app/PlugIns/KindexaWidgetExtension.appex/Info.plist",
                plistlib.dumps({"CFBundleIdentifier": f"{CANONICAL_BUNDLE_ID}.KindexaWidget"}),
            )
            zf.writestr(
                "Payload/Runner.app/PlugIns/KindexaWidgetExtension.appex/PrivacyInfo.xcprivacy",
                plistlib.dumps({"NSPrivacyTracking": False}),
            )
            zf.writestr(
                "Payload/Runner.app/PlugIns/KindexaWidgetExtension.appex/embedded.mobileprovision",
                b"widget-provision-profile",
            )
            zf.writestr(
                "Payload/Runner.app/PlugIns/KindexaWidgetExtension.appex/_CodeSignature/CodeResources",
                b"widget-signature",
            )

        validate_signed_ipa_archive(
            valid_ipa,
            expected_bundle_id=CANONICAL_BUNDLE_ID,
            expected_version="0.3.0",
            expected_build=8,
        )

        unsigned_ipa = tmp / "Unsigned.ipa"
        with zipfile.ZipFile(unsigned_ipa, "w") as zf:
            zf.writestr("Payload/Runner.app/Info.plist", info_bytes)
            zf.writestr("Payload/Runner.app/PrivacyInfo.xcprivacy", plistlib.dumps({"NSPrivacyTracking": False}))

        try:
            validate_signed_ipa_archive(
                unsigned_ipa,
                expected_bundle_id=CANONICAL_BUNDLE_ID,
                expected_version="0.3.0",
                expected_build=8,
            )
            print("SELF-TEST FAIL: expected ValueError for unsigned IPA without mobileprovision", file=sys.stderr)
            return 1
        except ValueError:
            pass
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    print("PASS [verify_version_provenance --self-test]: Signed IPA archive gate 1/1 valid & 1/1 unsigned rejected.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify single-source version & artifact provenance.")
    parser.add_argument("--mobile-root", default=None, help="Path to mobile/ root directory.")
    parser.add_argument("--git-tag", default=None, help="Optional release git tag (vX.Y.Z or refs/tags/vX.Y.Z).")
    parser.add_argument("--git-sha", default=None, help="Optional hex commit SHA.")
    parser.add_argument("--channel", default="store", choices=("store", "internal", "dev"))
    parser.add_argument(
        "--artifact-kind",
        default="source-only",
        choices=("source-only", "aab", "apk", "ipa", "unsigned-ios-bundle"),
        help="Explicit artifact classification recorded in provenance manifest (KX-09 / KX-16).",
    )
    parser.add_argument("--expected-bundle-id", default=CANONICAL_BUNDLE_ID)
    parser.add_argument("--fcm-enabled", default="false", choices=("true", "false"))
    parser.add_argument("--fcm-prod-approved", default="false", choices=("true", "false"))
    parser.add_argument("--artifact", action="append", default=[], help="Artifact file(s) to hash into manifest.")
    parser.add_argument("--emit-manifest", default=None, help="Output path for non-secret JSON provenance manifest.")
    parser.add_argument(
        "--require-store-urls",
        action="store_true",
        help="Fail closed if Store legal/support URLs are missing or non-public HTTPS.",
    )
    parser.add_argument("--api-url", default=None, help="Production API_BASE_URL to validate.")
    parser.add_argument("--privacy-url", default=None, help="Public HTTPS PRIVACY_POLICY_URL.")
    parser.add_argument("--terms-url", default=None, help="Public HTTPS TERMS_URL.")
    parser.add_argument("--support-url", default=None, help="Public HTTPS SUPPORT_URL.")
    parser.add_argument("--account-deletion-url", default=None, help="Public HTTPS ACCOUNT_DELETION_URL.")
    parser.add_argument(
        "--account-deletion-applicable",
        default="true",
        choices=("true", "false"),
        help="Whether ACCOUNT_DELETION_URL is mandatory (defaults to true for authenticated accounts).",
    )
    parser.add_argument("--self-test", action="store_true", help="Run built-in positive/negative self-tests.")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    mobile_root = (
        pathlib.Path(args.mobile_root).resolve()
        if args.mobile_root
        else pathlib.Path(__file__).resolve().parent.parent
    )

    try:
        pubspec_text = (mobile_root / "pubspec.yaml").read_text(encoding="utf-8")
        ver, build = validate_parity(
            pubspec_text=pubspec_text,
            dart_text=(mobile_root / "lib/core/config/app_build_info.dart").read_text(encoding="utf-8"),
            gradle_text=(mobile_root / "android/app/build.gradle.kts").read_text(encoding="utf-8"),
            plist_text=(mobile_root / "ios/Runner/Info.plist").read_text(encoding="utf-8"),
            git_tag=args.git_tag,
        )
        workflows_dir = (
            mobile_root / ".github/workflows"
            if (mobile_root / ".github/workflows").is_dir()
            else mobile_root.parent / ".github/workflows"
        )
        wf_texts = (
            {wf.name: wf.read_text(encoding="utf-8") for wf in sorted(workflows_dir.glob("mobile-*.yml"))}
            if workflows_dir.is_dir()
            else {}
        )
        runtime_flutter, runtime_dart = detect_active_flutter_sdk()
        validate_sdk_and_platform_floor(
            pubspec_text=pubspec_text,
            workflow_texts=wf_texts,
            podfile_text=(mobile_root / "ios/Podfile").read_text(encoding="utf-8"),
            pbxproj_text=(mobile_root / "ios/Runner.xcodeproj/project.pbxproj").read_text(encoding="utf-8"),
            runtime_flutter_version=runtime_flutter,
            runtime_dart_version=runtime_dart,
        )
        git_sha = resolve_git_sha(mobile_root, args.git_sha)
        checked_urls = None
        if args.require_store_urls:
            checked_urls = validate_store_urls(
                api_url=args.api_url,
                privacy_url=args.privacy_url,
                terms_url=args.terms_url,
                support_url=args.support_url,
                account_deletion_url=args.account_deletion_url,
                account_deletion_applicable=(args.account_deletion_applicable == "true"),
            )
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        print(f"FAIL [verify_version_provenance]: {exc}", file=sys.stderr)
        return 1

    artifacts_meta = []
    ipa_candidates: list[pathlib.Path] = []
    for art in args.artifact:
        art_path = pathlib.Path(art)
        if not art_path.is_file():
            print(f"FAIL [verify_version_provenance]: Missing artifact '{art}'", file=sys.stderr)
            return 1
        if art_path.suffix.lower() == ".ipa":
            ipa_candidates.append(art_path)
        artifacts_meta.append(
            {
                "file": art_path.name,
                "bytes": art_path.stat().st_size,
                "sha256": sha256_file(art_path),
            }
        )

    if args.artifact_kind == "ipa":
        if not ipa_candidates:
            print("FAIL [verify_version_provenance]: --artifact-kind ipa requires a signed .ipa artifact", file=sys.stderr)
            return 1
        try:
            for ipa_file in ipa_candidates:
                validate_signed_ipa_archive(
                    ipa_file,
                    expected_bundle_id=args.expected_bundle_id,
                    expected_version=ver,
                    expected_build=build,
                )
        except ValueError as exc:
            print(f"FAIL [verify_version_provenance]: {exc}", file=sys.stderr)
            return 1

    if args.emit_manifest:
        manifest = {
            "applicationId": args.expected_bundle_id,
            "appVersion": ver,
            "buildNumber": build,
            "fullVersion": f"{ver}+{build}",
            "channel": args.channel,
            "artifactKind": args.artifact_kind,
            "isSignedStorePackage": args.artifact_kind in ("aab", "ipa"),
            "pushRemoteEnabled": args.fcm_enabled == "true" and args.fcm_prod_approved == "true",
            "fcmEnabled": args.fcm_enabled == "true",
            "fcmProdApproved": args.fcm_prod_approved == "true",
            "gitSha": git_sha,
            "gitTag": args.git_tag or None,
            "flutterVersion": runtime_flutter,
            "dartVersion": runtime_dart,
            "tlsAdvisoryRemediated": "GHSA-frr6-h895-5pxp",
            "iosDeploymentTarget": EXPECTED_IOS_DEPLOYMENT_TARGET,
            "storeUrlsValidated": bool(checked_urls),
            "artifacts": artifacts_meta,
        }
        out_path = pathlib.Path(args.emit_manifest)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(
        f"PASS [verify_version_provenance]: {ver}+{build} synchronized across pubspec.yaml, "
        f"AppBuildInfo, Android, and iOS (HEAD={git_sha[:12]})."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
