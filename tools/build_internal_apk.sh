#!/usr/bin/env bash
# Build APK nội bộ (kênh internal, bật tự cập nhật qua GitHub) với ĐỦ cấu hình bắt buộc.
# Thiếu API_BASE_URL thì bản release sẽ báo "Không thể hoàn tất khởi động" ngay khi mở app.
#
# Dùng: bash tools/build_internal_apk.sh [GIT_SHA]
set -euo pipefail
cd "$(dirname "$0")/.."

API_BASE_URL="${API_BASE_URL:-https://chaosin3d.io.vn/api/v1}"
LEGAL_BASE_URL="${LEGAL_BASE_URL:-https://chaosin3d.io.vn}"
PRIVACY_POLICY_URL="${PRIVACY_POLICY_URL:-$LEGAL_BASE_URL/privacy}"
TERMS_URL="${TERMS_URL:-$LEGAL_BASE_URL/terms}"
SUPPORT_URL="${SUPPORT_URL:-$LEGAL_BASE_URL/support}"
ACCOUNT_DELETION_URL="${ACCOUNT_DELETION_URL:-$LEGAL_BASE_URL/account-deletion}"
GIT_SHA="${1:-$(git rev-parse HEAD 2>/dev/null || echo '')}"

flutter build apk --release \
  --dart-define=APP_ENV=prod \
  --dart-define=APP_CHANNEL=internal \
  --dart-define=ENABLE_GITHUB_SELF_UPDATE=true \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=PRIVACY_POLICY_URL="$PRIVACY_POLICY_URL" \
  --dart-define=TERMS_URL="$TERMS_URL" \
  --dart-define=SUPPORT_URL="$SUPPORT_URL" \
  --dart-define=ACCOUNT_DELETION_URL="$ACCOUNT_DELETION_URL" \
  --dart-define=APP_GIT_SHA="$GIT_SHA"

python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-release.apk
rm -rf build/app/intermediates build/test_cache
ls -lh build/app/outputs/flutter-apk/app-release.apk
