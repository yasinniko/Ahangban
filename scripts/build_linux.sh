#!/usr/bin/env bash
# Ahangban Linux release build + Debian (.deb) package.
#
# 1. Compiles flutter_rust_bridge Rust crate in release (LTO / stripped).
# 2. Builds obfuscated Flutter Linux release with split debug info.
# 3. Packages a .deb optimized for Debian/Ubuntu + XFCE (classic GTK titlebar).
#
# Usage:
#   ./scripts/build_linux.sh
#   SKIP_RUST=1 SKIP_ICONS=1 ./scripts/build_linux.sh
#   BUILD_NAME=1.0.1 BUILD_NUMBER=2 ./scripts/build_linux.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="${REPO_ROOT}/app"
RUST_DIR="${APP_DIR}/rust"
DIST_DIR="${REPO_ROOT}/dist/linux"
SYMBOLS_DIR="${DIST_DIR}/symbols"
DEB_ROOT="${DIST_DIR}/deb"
PKG_NAME="ahangban"
PKG_VERSION="${BUILD_NAME:-1.0.0}"
PKG_RELEASE="${BUILD_NUMBER:-1}"
ARCH="$(dpkg --print-architecture 2>/dev/null || echo amd64)"
SKIP_RUST="${SKIP_RUST:-0}"
SKIP_ICONS="${SKIP_ICONS:-0}"
SKIP_PUB_GET="${SKIP_PUB_GET:-0}"
SKIP_DEB="${SKIP_DEB:-0}"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Required command not found: $1" >&2
    exit 1
  }
}

echo "==> Ahangban Linux release build"
need flutter
need cargo
need rustc
need dpkg-deb

cd "${APP_DIR}"

if [[ "${SKIP_PUB_GET}" != "1" ]]; then
  echo "==> flutter pub get"
  flutter pub get
fi

if [[ "${SKIP_ICONS}" != "1" ]]; then
  echo "==> Generating launcher icons / splash"
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
fi

if [[ "${SKIP_RUST}" != "1" ]]; then
  echo "==> Cargo release build (LTO + strip)"
  (
    cd "${RUST_DIR}"
    export CARGO_TERM_COLOR=always
    cargo build --release --locked
  )
fi

mkdir -p "${DIST_DIR}" "${SYMBOLS_DIR}"

echo "==> Flutter Linux release (obfuscated)"
NATIVE_LIBRARY="${RUST_DIR}/target/release/libmusesync_audio.so"
if [[ ! -f "${NATIVE_LIBRARY}" ]]; then
  echo "Native release library missing: ${NATIVE_LIBRARY}" >&2
  exit 1
fi
AHANGBAN_PREBUILT_NATIVE="${NATIVE_LIBRARY}" flutter build linux \
  --release \
  --obfuscate \
  --split-debug-info="${SYMBOLS_DIR}" \
  --build-name="${PKG_VERSION}" \
  --build-number="${PKG_RELEASE}"

BUNDLE_DIR="${APP_DIR}/build/linux/x64/release/bundle"
if [[ ! -d "${BUNDLE_DIR}" ]]; then
  # Fallback for non-x64 hosts.
  BUNDLE_DIR="$(find "${APP_DIR}/build/linux" -type d -path '*/release/bundle' | head -n 1 || true)"
fi
if [[ -z "${BUNDLE_DIR}" || ! -d "${BUNDLE_DIR}" ]]; then
  echo "Could not locate Flutter Linux release bundle." >&2
  exit 1
fi

STAGE="${DIST_DIR}/Ahangban"
rm -rf "${STAGE}"
cp -a "${BUNDLE_DIR}" "${STAGE}"

echo "Bundle staged at: ${STAGE}"

if [[ "${SKIP_DEB}" == "1" ]]; then
  echo "Skipping .deb packaging (SKIP_DEB=1)."
  exit 0
fi

echo "==> Building Debian package (.deb)"
rm -rf "${DEB_ROOT}"
INSTALL_ROOT="${DEB_ROOT}/opt/${PKG_NAME}"
mkdir -p \
  "${INSTALL_ROOT}" \
  "${DEB_ROOT}/usr/share/applications" \
  "${DEB_ROOT}/usr/share/icons/hicolor/256x256/apps" \
  "${DEB_ROOT}/usr/bin" \
  "${DEB_ROOT}/DEBIAN"

cp -a "${STAGE}/." "${INSTALL_ROOT}/"

# Prefer generated branding icon; fall back to bundle assets if present.
ICON_SRC="${APP_DIR}/assets/branding/app_icon.png"
if [[ -f "${ICON_SRC}" ]]; then
  cp "${ICON_SRC}" "${DEB_ROOT}/usr/share/icons/hicolor/256x256/apps/${PKG_NAME}.png"
fi

# XFCE / lightweight DE desktop entry — StartupWMClass matches GTK APPLICATION_ID.
cat > "${DEB_ROOT}/usr/share/applications/${PKG_NAME}.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Ahangban
GenericName=Music Library Manager
Comment=Offline-first music library manager and metadata repair tool
Exec=/opt/${PKG_NAME}/ahangban
Icon=${PKG_NAME}
Terminal=false
Categories=AudioVideo;Audio;Music;
StartupNotify=true
StartupWMClass=com.musesync.app
Keywords=music;library;metadata;tags;
EOF

cat > "${DEB_ROOT}/usr/bin/${PKG_NAME}" <<EOF
#!/bin/sh
exec /opt/${PKG_NAME}/ahangban "\$@"
EOF
chmod 755 "${DEB_ROOT}/usr/bin/${PKG_NAME}"
chmod 755 "${INSTALL_ROOT}/ahangban"

# Estimate installed size in KiB for Debian control.
INSTALLED_SIZE="$(du -sk "${DEB_ROOT}" | awk '{print $1}')"

cat > "${DEB_ROOT}/DEBIAN/control" <<EOF
Package: ${PKG_NAME}
Version: ${PKG_VERSION}-${PKG_RELEASE}
Section: sound
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Depends: libgtk-3-0, libglib2.0-0, libstdc++6, libc6
Maintainer: Ahangban <contact@ahangban.app>
Homepage: https://github.com/yasinniko/Ahangban
Description: Ahangban offline music library manager
 Ahangban is an offline-first music library manager with metadata repair,
 duplicate detection, and integrity tools. The Linux package uses classic
 GTK window decorations on XFCE and other lightweight desktop environments.
EOF

cat > "${DEB_ROOT}/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q /usr/share/icons/hicolor || true
fi
exit 0
EOF
chmod 755 "${DEB_ROOT}/DEBIAN/postinst"

DEB_FILE="${DIST_DIR}/${PKG_NAME}_${PKG_VERSION}-${PKG_RELEASE}_${ARCH}.deb"
dpkg-deb --root-owner-group --build "${DEB_ROOT}" "${DEB_FILE}"

echo ""
echo "Release ready:"
echo "  Bundle : ${STAGE}"
echo "  Deb    : ${DEB_FILE}"
echo "  Symbols: ${SYMBOLS_DIR}"
echo "  Install: sudo dpkg -i ${DEB_FILE}"
