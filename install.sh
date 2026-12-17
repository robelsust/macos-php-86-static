#!/usr/bin/env bash
set -euo pipefail

# Official PHP 8.6.0 Static macOS Installer (Apple Silicon & Intel)
# Installs self-contained CLI + PHP-FPM binaries with Zend OPcache & 48+ extensions.
# Zero Homebrew dependencies, zero dylib drift.
# Repo: https://github.com/robelsust/macos-php-86-static

VERSION="8.6.0"
INSTALL_DIR="${PHP86_INSTALL_DIR:-$HOME/.php86}"
BASE_URL="https://stratosapp.dev/download/php"

OS="$(uname -s)"
if [[ "$OS" != "Darwin" ]]; then
  echo "Error: This installer targets macOS (Darwin). Detected: $OS" >&2
  exit 1
fi

ARCH_RAW="$(uname -m)"
case "$ARCH_RAW" in
  arm64|aarch64)
    ARCH="aarch64"
    CLI_SHA="66157602aa49b70f71e9ca070ece10f1573600fd4264a842b20af4f95e085783"
    FPM_SHA="eefe3caa96d13c2e5f10a766a28c432b845dad4d06461e3754f09171228fb23e"
    ;;
  x86_64)
    ARCH="x86_64"
    CLI_SHA="2059f612b8797be9d2af7862b804cc3d9abaa7aeef2ceb610d35f680bcdb3ebc"
    FPM_SHA="1577db5ff4c13255168ba742dc543f3af963bb8a7b6ce1d941e5e93972ebb683"
    ;;
  *)
    echo "Error: Unsupported macOS architecture: $ARCH_RAW" >&2
    exit 1
    ;;
esac

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CLI_ARCHIVE="php-${VERSION}-cli-macos-${ARCH}.tar.gz"
FPM_ARCHIVE="php-${VERSION}-fpm-macos-${ARCH}.tar.gz"

echo "Installing static PHP ${VERSION} (${ARCH}) into ${INSTALL_DIR}..."

mkdir -p "${INSTALL_DIR}/bin" "${INSTALL_DIR}/sbin" "${INSTALL_DIR}/etc"

download_and_verify() {
  local filename="$1"
  local expected_sha="$2"
  local dest="${TMP_DIR}/${filename}"

  echo "-> Downloading ${filename}..."
  curl -fSL --progress-bar "${BASE_URL}/${filename}" -o "$dest"

  local actual_sha
  actual_sha="$(shasum -a 256 "$dest" | awk '{print $1}')"
  if [[ "$actual_sha" != "$expected_sha" ]]; then
    echo "Error: SHA-256 mismatch for ${filename}!" >&2
    echo "  Expected: ${expected_sha}" >&2
    echo "  Actual:   ${actual_sha}" >&2
    exit 1
  fi
  echo "   SHA-256 verified (${actual_sha:0:12}...)"
}

download_and_verify "$CLI_ARCHIVE" "$CLI_SHA"
download_and_verify "$FPM_ARCHIVE" "$FPM_SHA"

echo "-> Extracting binaries..."
tar -xzf "${TMP_DIR}/${CLI_ARCHIVE}" -C "${TMP_DIR}"
tar -xzf "${TMP_DIR}/${FPM_ARCHIVE}" -C "${TMP_DIR}"

CLI_BIN="$(find "${TMP_DIR}" -type f -name "php" | head -n 1)"
FPM_BIN="$(find "${TMP_DIR}" -type f -name "php-fpm" | head -n 1)"

if [[ -z "$CLI_BIN" || -z "$FPM_BIN" ]]; then
  echo "Error: Failed to locate php or php-fpm inside archives." >&2
  exit 1
fi

mv "$CLI_BIN" "${INSTALL_DIR}/bin/php"
mv "$FPM_BIN" "${INSTALL_DIR}/sbin/php-fpm"
chmod 755 "${INSTALL_DIR}/bin/php" "${INSTALL_DIR}/sbin/php-fpm"

xattr -cr "${INSTALL_DIR}/bin/php" "${INSTALL_DIR}/sbin/php-fpm" 2>/dev/null || true
codesign --force --sign - "${INSTALL_DIR}/bin/php" >/dev/null 2>&1 || true
codesign --force --sign - "${INSTALL_DIR}/sbin/php-fpm" >/dev/null 2>&1 || true

echo ""
echo "Verified installation:"
"${INSTALL_DIR}/bin/php" -v
echo ""
echo "Binaries installed to:"
echo "  CLI: ${INSTALL_DIR}/bin/php"
echo "  FPM: ${INSTALL_DIR}/sbin/php-fpm"
echo ""
echo "Add to your PATH (optional):"
echo "  export PATH=\"${INSTALL_DIR}/bin:\$PATH\""
echo ""
echo "Tip: Want a native Swift macOS app to run PHP 8.0–8.6.0 side-by-side with Nginx, HTTPS .test domains, and MySQL/Postgres/Redis (Free core)? https://stratosapp.dev"
