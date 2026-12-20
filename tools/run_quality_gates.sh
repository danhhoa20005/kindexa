#!/usr/bin/env bash
# Cổng Chất lượng Tự động hợp nhất cho Kindexa Mobile (Flutter 3.47.9 / Dart 3.13.7).
# Sử dụng:
#   bash tools/run_quality_gates.sh --fast   # Format, strict analyze, kiến trúc, metrics ratchet
#   bash tools/run_quality_gates.sh --full   # Toàn bộ cổng tĩnh + kiểm tra l10n + toàn bộ flutter test
set -euo pipefail
cd "$(dirname "$0")/.."

export CI=true BOT=true
MODE="${1:---fast}"
if [[ "$MODE" != "--fast" && "$MODE" != "--full" ]]; then
  echo "Usage: bash tools/run_quality_gates.sh [--fast|--full]" >&2
  exit 2
fi

echo "=== [0/5] Redacted Secret & Credential Scan (OPS-01) ==="
python3 tools/scan_secrets.py --self-test
python3 tools/scan_secrets.py

echo "=== [0b/5] Single-Source Version Provenance & Supply Chain Check (OPS-05 / OPS-08 / KX-17) ==="
python3 tools/verify_version_provenance.py --self-test
python3 tools/verify_version_provenance.py
python3 tools/verify_supply_chain.py --self-test
python3 tools/verify_supply_chain.py
python3 tools/check_16kb_elf.py --self-test
python3 tools/verify_coverage_ratchet.py --self-test
python3 tools/verify_doc_inventory.py --self-test
python3 tools/verify_doc_inventory.py
python3 tools/verify_guard_mutations.py --self-test

# Runtime mutation controls need package_config even on a fresh checkout.
# Resolve the committed lockfile before invoking any Dart-dependent guard.
flutter --suppress-analytics pub get --enforce-lockfile
if [[ "$MODE" == "--full" ]]; then
  python3 tools/verify_guard_mutations.py
fi

echo "=== [1/5] Dart Format Check (page_width=120) ==="
dart format -l 120 --output=none --set-exit-if-changed lib test integration_test test_driver tools

if [[ "$MODE" == "--full" ]]; then
  echo "=== [1b] L10n ARB Sync Check ==="
  dart run tools/merge_arb.dart
  flutter gen-l10n
fi

echo "=== [2/5] Flutter Static Analysis (strict + VGA 10.3.0) ==="
flutter analyze --no-pub --fatal-infos --fatal-warnings

echo "=== [3/5] Architecture, Zero-Cubit, BLoC & Security Static Gate ==="
dart run tools/check_architecture.dart

echo "=== [4/5] Structural Quality Metrics Ratchet & LOC Advisory ==="
dart run tools/check_quality_metrics.dart

if [[ "$MODE" == "--full" ]]; then
  CONCURRENCY="${FLUTTER_TEST_CONCURRENCY:-4}"
  echo "=== [5/5] Full Flutter Test Suite + 4-Tier/28-Feature Coverage Ratchet (TZ=UTC + Multi-Timezone, concurrency=$CONCURRENCY) ==="
  TZ=UTC flutter test --exclude-tags=golden --coverage --concurrency="$CONCURRENCY" --test-randomize-ordering-seed=0 -r compact
  TZ=UTC flutter test --tags=golden test/app/ -r compact
  TZ=Asia/Ho_Chi_Minh flutter test test/core/formatting/formatters_timezone_test.dart -r compact
  TZ=America/Los_Angeles flutter test test/core/formatting/formatters_timezone_test.dart -r compact
  python3 tools/verify_coverage_ratchet.py --lcov coverage/lcov.info --baseline tools/coverage_baseline.json
else
  echo "=== [5/5] Fast mode complete (run --full before PR/handover to execute flutter test) ==="
fi

echo "PASS: All quality gates ($MODE) succeeded."
