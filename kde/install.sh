#!/bin/bash
# Installs Live Sky for the current user on KDE Plasma 6. Run again to update; your settings are kept.
set -e
cd "$(dirname "$0")"
ID="io.github.hark3n.livesky"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
UNITS="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

if ! command -v kpackagetool6 >/dev/null; then
  echo "kpackagetool6 is missing. Live Sky needs KDE Plasma 6."
  exit 1
fi
if ! compgen -G "/usr/lib*/qt6/qml/QtWebEngine" >/dev/null && ! compgen -G "/usr/lib/*/qt6/qml/QtWebEngine" >/dev/null; then
  echo "Qt WebEngine is missing. Install it, then run this again:"
  echo "  Manjaro, Arch:   sudo pacman -S --needed qt6-webengine"
  echo "  Fedora:          sudo dnf install qt6-qtwebengine"
  echo "  Ubuntu, Debian:  sudo apt install qml6-module-qtwebengine"
  echo "  openSUSE:        sudo zypper install qt6-webengine-imports"
  echo "  Gentoo:          build dev-qt/qtwebengine:6 with USE=qml"
  exit 1
fi

# The wallpaper plugin
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT
cp -r package "$BUILD/$ID"
mkdir "$BUILD/$ID/contents/sky"
cp -r ../sky.html ../lib ../LICENSE "$BUILD/$ID/contents/sky/"
sed 's/^window\.CITIES/var CITIES/' ../lib/cities.js > "$BUILD/$ID/contents/ui/cities.js"
UPDATE=""
if [ -d "$DATA/plasma/wallpapers/$ID" ]; then
  UPDATE=yes
  kpackagetool6 --type Plasma/Wallpaper --upgrade "$BUILD/$ID"
else
  kpackagetool6 --type Plasma/Wallpaper --install "$BUILD/$ID"
fi

# The sky data: fetch.py skips whatever is still recent, so it can run often
mkdir -p "$DATA/live-sky-plasma" "$UNITS"
cp ../fetch.py "$DATA/live-sky-plasma/"
cat > "$UNITS/live-sky-data.service" <<S
[Unit]
Description=Download sky data for the Live Sky wallpaper

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 "$DATA/live-sky-plasma/fetch.py"
S
cat > "$UNITS/live-sky-data.timer" <<S
[Unit]
Description=Keep the sky data for the Live Sky wallpaper up to date

[Timer]
OnStartupSec=10s
OnUnitInactiveSec=10min

[Install]
WantedBy=timers.target
S
systemctl --user daemon-reload
systemctl --user enable --now live-sky-data.timer

echo
if [ "$UPDATE" ]; then
  echo "Updated. To load the new version, log out and back in, or run:"
  echo "  systemctl --user restart plasma-plasmashell.service"
else
  echo "Installed. Right-click the desktop, choose \"Desktop and Wallpaper\","
  echo "set the wallpaper type to \"Live Sky\", choose your city and click Apply."
fi
echo "The planets and satellites appear once the first download has finished, in a few minutes."
