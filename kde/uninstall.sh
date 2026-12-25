#!/bin/bash
# Removes Live Sky from KDE Plasma. Choose another wallpaper first, or the desktop stays empty until you do.
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
UNITS="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
systemctl --user disable --now live-sky-data.timer
systemctl --user stop live-sky-data.service
rm -f "$UNITS/live-sky-data.service" "$UNITS/live-sky-data.timer"
systemctl --user daemon-reload
kpackagetool6 --type Plasma/Wallpaper --remove io.github.hark3n.livesky
rm -rf "${DATA:?}/live-sky-plasma"
echo "Live Sky removed."
