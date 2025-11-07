#!/usr/bin/env bash
set -euo pipefail

# Build a Debian package (.deb) for SerialStudioPy using the PyInstaller one-folder build.
# Output: serialstudiopy_<version>_amd64.deb in the repo root.

APP_NAME="SerialStudioPy"
PKG_NAME="serialstudiopy"
ARCH="amd64"

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT="$HERE"
cd "$ROOT"

command -v dpkg-deb >/dev/null 2>&1 || { echo "dpkg-deb 未找到，请在 Debian/Ubuntu 系统上运行或安装 dpkg 工具" >&2; exit 1; }

# Derive version
if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
  VERSION=$(git describe --tags --dirty --always 2>/dev/null || echo "0.1.0")
else
  VERSION="0.1.0"
fi
# Ensure Debian-compliant version: must start with a digit
case "$VERSION" in
  [0-9]*) : ;; # ok
  *) VERSION="0.1.0+${VERSION}" ;;
esac
# Replace any illegal chars except [A-Za-z0-9.+~:-]
VERSION=$(printf '%s' "$VERSION" | sed -E 's/[^A-Za-z0-9.+~:-]+/-/g')

# Ensure PyInstaller build exists
if [ ! -x "dist/$APP_NAME/$APP_NAME" ]; then
  echo "未找到 dist/$APP_NAME/$APP_NAME，先构建 PyInstaller one-folder 包…"
  chmod +x build_linux.sh || true
  ./build_linux.sh
fi

STAGE_DIR="$ROOT/.deb_stage/${PKG_NAME}_${VERSION}"
DEST_APP_DIR="/opt/$PKG_NAME"

rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR/DEBIAN"
mkdir -p "$STAGE_DIR$DEST_APP_DIR"
mkdir -p "$STAGE_DIR/usr/bin"
mkdir -p "$STAGE_DIR/usr/share/applications"
mkdir -p "$STAGE_DIR/usr/share/icons/hicolor/512x512/apps"

# Copy one-folder app
cp -a "dist/$APP_NAME/." "$STAGE_DIR$DEST_APP_DIR/"

# Ensure app_icon.png is available next to the executable for runtime window icon
if [ -f "app_icon.png" ] && [ ! -f "$STAGE_DIR$DEST_APP_DIR/app_icon.png" ]; then
  cp "app_icon.png" "$STAGE_DIR$DEST_APP_DIR/app_icon.png"
fi

# Wrapper to launch app
cat > "$STAGE_DIR/usr/bin/$PKG_NAME" <<'EOS'
#!/usr/bin/env bash
set -euo pipefail
APPDIR="/opt/serialstudiopy"
cd "$APPDIR"
exec "$APPDIR/SerialStudioPy" "$@"
EOS
chmod 0755 "$STAGE_DIR/usr/bin/$PKG_NAME"

# Desktop entry
cat > "$STAGE_DIR/usr/share/applications/$PKG_NAME.desktop" <<'EOS'
[Desktop Entry]
Type=Application
Version=1.0
Name=SerialStudioPy
Name[zh_CN]=串口上位机
GenericName=Serial Data Studio
GenericName[zh_CN]=串口上位机
Comment=PyQt6 串口上位机（波形/解析/发送）
Exec=serialstudiopy
Icon=serialstudiopy
Terminal=false
Categories=Utility;Development;Electronics;
StartupNotify=true
EOS

# Icon (512x512)
if [ -f "app_icon.png" ]; then
  cp "app_icon.png" "$STAGE_DIR/usr/share/icons/hicolor/512x512/apps/$PKG_NAME.png"
else
  echo "警告: 未找到 app_icon.png，桌面图标将缺失" >&2
fi

# Control file
cat > "$STAGE_DIR/DEBIAN/control" <<EOF
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: Unknown <noreply@example.com>
Description: PyQt6 串口上位机 (SerialStudioPy)
  图形化串口工具，支持多通道解析、波形显示与组包发送。
EOF

# Post-install: refresh desktop/icon caches if available
cat > "$STAGE_DIR/DEBIAN/postinst" <<'EOS'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database -q || true; fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -q /usr/share/icons/hicolor || true; fi
exit 0
EOS
chmod 0755 "$STAGE_DIR/DEBIAN/postinst"

OUT_DEB="$ROOT/${PKG_NAME}_${VERSION}_${ARCH}.deb"
dpkg-deb --build "$STAGE_DIR" "$OUT_DEB"

echo
echo "构建完成: $OUT_DEB"
echo "安装: sudo dpkg -i $(basename "$OUT_DEB") && sudo apt -f install -y"
echo "卸载: sudo apt remove -y $PKG_NAME"
