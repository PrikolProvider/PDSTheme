#!/usr/bin/env bash
# Build the Linux release artefacts from an existing PyInstaller onedir bundle.
#
#   VERSION=1.8.0 packaging/build-linux.sh
#
# Requires: tar, xz, zstd, nfpm, appimagetool (optional) on PATH.
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="${VERSION:-1.8.0}"
DIST="build/dist"
OUT="build/release"
APP="PDSTheme"
BUNDLE="$DIST/$APP"

if [ ! -x "$BUNDLE/$APP" ]; then
  echo "error: $BUNDLE/$APP not found — run PyInstaller first" >&2
  exit 1
fi

mkdir -p "$OUT"

# 1. Portable tarball — works on any x86_64 glibc desktop.
tar -C "$DIST" -cJf "$OUT/${APP}-${VERSION}-linux-x86_64.tar.xz" "$APP"

# 2. Native packages via nfpm.
if command -v nfpm >/dev/null 2>&1; then
  VERSION="$VERSION" nfpm package -f packaging/nfpm.yaml -p deb \
    -t "$OUT/${APP}-${VERSION}-linux-amd64.deb"
  VERSION="$VERSION" nfpm package -f packaging/nfpm.yaml -p rpm \
    -t "$OUT/${APP}-${VERSION}-linux-x86_64.rpm"
  VERSION="$VERSION" nfpm package -f packaging/nfpm.yaml -p archlinux \
    -t "$OUT/${APP}-${VERSION}-linux-x86_64.pkg.tar.zst"
  VERSION="$VERSION" nfpm package -f packaging/nfpm.yaml -p apk \
    -t "$OUT/${APP}-${VERSION}-linux-x86_64.apk"
else
  echo "warning: nfpm not found — skipping deb/rpm/arch/apk" >&2
fi

# 3. AppImage — one file for every distro.
if command -v appimagetool >/dev/null 2>&1; then
  APPDIR="$DIST/AppDir"
  rm -rf "$APPDIR"
  mkdir -p "$APPDIR/usr/bin" \
           "$APPDIR/usr/share/icons/hicolor/512x512/apps"
  cp -a "$BUNDLE" "$APPDIR/usr/bin/$APP"
  cp packaging/icons/hicolor/512x512/apps/pdstheme.png \
     "$APPDIR/usr/share/icons/hicolor/512x512/apps/pdstheme.png"
  cp packaging/icons/hicolor/512x512/apps/pdstheme.png "$APPDIR/pdstheme.png"
  cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/PDSTheme/PDSTheme" "$@"
EOF
  chmod +x "$APPDIR/AppRun"
  cat > "$APPDIR/pdstheme.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=PDSTheme
GenericName=Discord Theme Studio
Comment=Design, preview and export Discord themes
Exec=PDSTheme
Icon=pdstheme
Terminal=false
Categories=Graphics;Utility;
StartupWMClass=PDSTheme
EOF
  ARCH=x86_64 appimagetool --no-appstream "$APPDIR" \
    "$OUT/${APP}-${VERSION}-linux-x86_64.AppImage"
else
  echo "warning: appimagetool not found — skipping AppImage" >&2
fi

ls -lh "$OUT"
