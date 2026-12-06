#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
VENV_PY="$ROOT/.venv-linux/bin/python3"

if [ ! -x "$VENV_PY" ]; then
    python3 -m venv "$ROOT/.venv-linux"
    "$VENV_PY" -m pip install --upgrade pip
    "$VENV_PY" -m pip install -r "$ROOT/requirements.txt" pyinstaller
fi

"$VENV_PY" -m PyInstaller --noconfirm --onedir \
    --name ha-desktop \
    --distpath "$ROOT/dist/linux" \
    --workpath "$ROOT/build/linux" \
    --specpath "$ROOT/build/linux" \
    --paths "$ROOT/ha_desktop" \
    --add-data "$ROOT/ha_desktop/icon.svg:." \
    --add-data "$ROOT/VERSION:." \
    --add-data "$ROOT/browser_extension:browser_extension" \
    "$ROOT/ha_desktop/main.py"

PKG="$ROOT/build/deb/ha-desktop_${VERSION}_amd64"
rm -rf "$ROOT/build/deb"
mkdir -p \
    "$PKG/DEBIAN" \
    "$PKG/opt" \
    "$PKG/usr/bin" \
    "$PKG/usr/share/applications" \
    "$PKG/usr/share/icons/hicolor/scalable/apps" \
    "$PKG/usr/share/gnome-shell/extensions" \
    "$PKG/etc/xdg/autostart"

cp -r "$ROOT/dist/linux/ha-desktop" "$PKG/opt/ha-desktop"
cp "$ROOT/ha_desktop/icon.svg" "$PKG/usr/share/icons/hicolor/scalable/apps/ha-desktop.svg"
cp -r "$ROOT/packaging/linux/ha-desktop-panel@local" "$PKG/usr/share/gnome-shell/extensions/"
ln -s /opt/ha-desktop/ha-desktop "$PKG/usr/bin/ha-desktop"

cat << 'EOF' > "$PKG/usr/share/applications/ha-desktop.desktop"
[Desktop Entry]
Type=Application
Name=Home Assistant Desktop
Comment=Панель Home Assistant, уведомления и медиацентр ПК
Exec=/usr/bin/ha-desktop --toggle
Icon=ha-desktop
Terminal=false
Categories=Utility;Network;
EOF

cat << 'EOF' > "$PKG/etc/xdg/autostart/ha-desktop.desktop"
[Desktop Entry]
Type=Application
Name=Home Assistant Desktop
Exec=/usr/bin/ha-desktop
Icon=ha-desktop
Terminal=false
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=5
EOF

cat << EOF > "$PKG/DEBIAN/control"
Package: ha-desktop
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: Home Assistant User <user@localhost>
Depends: playerctl, libnotify-bin, wireplumber | pulseaudio-utils, pipewire-bin | pulseaudio-utils, libxcb-cursor0, libnss3, libegl1, libxkbcommon0
Description: Cross-platform Home Assistant Desktop Tray, Notifier and Media Center
EOF

cat << 'EOF' > "$PKG/DEBIAN/postinst"
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
EOF
cp "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/postrm"
chmod 0755 "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/postrm"

mkdir -p "$ROOT/release"
dpkg-deb --root-owner-group --build "$PKG" "$ROOT/release/ha-desktop_${VERSION}_amd64.deb"
echo "Готово: $ROOT/release/ha-desktop_${VERSION}_amd64.deb"