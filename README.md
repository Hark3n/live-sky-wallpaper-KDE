# Live Sky for KDE Plasma

An animated wallpaper that shows the real sky over your location, day and night. This is a fork of [Arthur Dollinger's Live Sky](https://github.com/Arthur-Dollinger/live-sky-wallpaper) rebuilt as a native wallpaper for KDE Plasma 6.

![The ISS crossing the sky over Paris](images/iss-over-paris.gif)

*The ISS crossing Paris before dawn, sped up about 60 times.*

## What it shows

- About 5,000 stars, the constellations, the Milky Way, the Moon with its phase, and the planets
- The ISS, Tiangong, Hubble and about 150 bright satellites, moving in real time
- Spacecraft such as Voyager 1 and 2, James Webb and Juno
- Asteroids passing close to Earth this week
- Which spacecraft NASA's Deep Space Network is talking to right now
- What you could see at this moment, and the smallest equipment you would need: eye, 30 mm, 50 mm or 70 mm
- Cloud cover now, and the clearest dark hour in the next 24 hours, for planning astrophotography

The circle is the sky above you, with north at the top and east on the left, as if you were lying on your back. Outside the circle is the sky below your horizon, as if the Earth were glass. In daytime the Sun is dimmed so the stars stay visible.

**Sydney, evening:** the ISS, Saturn, Neptune, Uranus and Voyager 2

![The evening sky over Sydney](images/sydney.jpg)

**Marrakesh, daytime:** the dimmed Sun, Venus, the Tiangong space station and the cloud forecast

![The daytime sky over Marrakesh](images/marrakesh.jpg)

**Paris, before dawn:** the ISS, the Moon, Venus, Mars, Jupiter and seven space missions

![The sky over Paris before dawn](images/paris.jpg)

The pictures show the calculated sky for 25 December 2026. The cloud section is hidden in Paris and Sydney.

## Set up

You need Plasma 6 with Qt 6.8 or later, and a system that uses systemd. To see your versions, open **System Settings > About this System**.

1. Install what it needs, with the command for your distribution:

   **Arch, Manjaro, EndeavourOS, CachyOS**

   ```bash
   sudo pacman -S --needed git python qt6-webengine
   ```

   On Arch and its relatives, update the whole system first (`sudo pacman -Syu`), so that all Qt packages have matching versions.

   **Fedora KDE**

   ```bash
   sudo dnf install git python3 qt6-qtwebengine
   ```

   **Fedora Kinoite** (restart the computer afterwards)

   ```bash
   sudo rpm-ostree install qt6-qtwebengine
   ```

   **Kubuntu 25.10 or later, Debian 13 or later**

   ```bash
   sudo apt install git python3 kpackagetool6 qml6-module-qtwebengine
   ```

   Kubuntu 24.04 has Plasma 5, which is not supported.

   **openSUSE Tumbleweed**

   ```bash
   sudo zypper install git python3 kf6-kpackage qt6-webengine-imports
   ```

   **Gentoo** (with systemd)

   ```bash
   echo "dev-qt/qtwebengine qml" | sudo tee -a /etc/portage/package.use/live-sky
   sudo emerge --ask --noreplace dev-vcs/git
   sudo emerge --ask --changed-use dev-qt/qtwebengine:6
   ```

   **Another distribution:** install Git, Python 3, `kpackagetool6` (part of KDE's KPackage) and the QML module of Qt 6 WebEngine. The installer tells you if KPackage or Qt WebEngine is missing. NixOS is not supported, because it keeps these files in other places.

2. Download and install Live Sky:

   ```bash
   git clone https://github.com/Hark3n/live-sky-wallpaper-KDE.git
   cd live-sky-wallpaper-KDE
   ./kde/install.sh
   ```

3. Right-click the desktop, choose **Desktop and Wallpaper**, and set **Wallpaper type** to **Live Sky**.
4. Search for your city, or type a place, latitude and longitude, and click **Apply**.

The stars appear at once. The planets, satellites and spacecraft follow when the first download has finished, in a few minutes.

With several screens, each has its own wallpaper settings, so choose Live Sky on each one. The text boxes move out of the way of your panels.

**To update:** run `git pull` and then `./kde/install.sh` in the same folder. Then log out and back in, or run `systemctl --user restart plasma-plasmashell.service`.

**To change your location:** use the same **Desktop and Wallpaper** window. Changes show immediately.

**To remove:** choose another wallpaper type, and then run `./kde/uninstall.sh`.

A small background job (`live-sky-data.timer`) keeps the sky data up to date. If the planets never appear, `journalctl --user -u live-sky-data` shows why. If the wallpaper stays blank, look in `journalctl --user -u plasma-plasmashell -b`.

Tested on Manjaro with Plasma 6.8, and on an Ubuntu 26.04 test system with Plasma 6.6. The commands for the other distributions use their package names but have not been tried yet. Finding a real location has not been tested yet either. Please open an issue if something is off.

### Finding your latitude and longitude

In Google Maps, right-click your place: the first number is the latitude and the second is the longitude.

## Languages

English, Portuguese, Spanish, French, German and Italian. Live Sky follows your system language. To choose another, use the wallpaper settings.

The translations were written by Claude and have not all been checked by native speakers. Corrections are welcome in [lib/languages.js](lib/languages.js).

## Good to know

- **Never point binoculars or a telescope at the Sun** without a proper solar filter on the front. In daytime, nothing within 15° of the Sun is suggested.
- The equipment suggestions are estimates for a clear sky, and they ignore moonlight. When it is overcast, the list says so and the labels turn grey.

## Your location

- If you allow it, the wallpaper asks your device for its location **once, when it starts**. Once it has found you, it doesn't ask again until the next start. If your device can't find a position, the panel says so, and it tries again every couple of minutes.
- You can type a location instead and never share your device's location.
- Your position in the sky is calculated on your computer. Nothing about your location goes to NASA, CelesTrak or this project.
- The city name in the panel is the nearest city in a list that comes with the wallpaper, so it is looked up on your computer. Without GPS or known Wi-Fi networks, your device may only know your position to within 25 km or so, and a neighbouring city can appear. Type your location if that happens.
- For a place you type, the clock shows that city's time. The time zone comes with the cloud data, so with clouds turned off or no internet it shows your computer's time. If Live Sky uses your device's location, it always shows your computer's time.
- For cloud cover, the location is rounded to about 10 km and sent to [Open-Meteo](https://open-meteo.com/) every half hour. Turn this off in the wallpaper settings.

## Thank you

A big thank you to [Arthur Dollinger](https://github.com/Arthur-Dollinger), who designed and created the original [Live Sky wallpaper](https://github.com/Arthur-Dollinger/live-sky-wallpaper). This fork only brings his work to KDE Plasma. If you like it, please give the original project a star.

## Data and credits

- Positions and close approaches: [NASA/JPL Horizons](https://ssd.jpl.nasa.gov/horizons/) and [CNEOS](https://cneos.jpl.nasa.gov/)
- Antenna activity: [NASA Deep Space Network Now](https://eyes.nasa.gov/apps/dsn-now/)
- Satellite orbits: [CelesTrak](https://celestrak.org/)
- Cloud cover: [Open-Meteo](https://open-meteo.com/) (CC BY 4.0, free for non-commercial use)
- City names: [GeoNames](https://www.geonames.org/) (CC BY 4.0)
- Star, constellation and Milky Way data: [d3-celestial](https://github.com/ofrohn/d3-celestial) by Olaf Frohn (BSD 3-Clause)
- Satellite calculations: [satellite.js](https://github.com/shashwatak/satellite-js) (MIT)

This project is not affiliated with or endorsed by NASA. Licensed under [MIT](LICENSE).

## How it was made

The original Live Sky was designed and directed by Arthur Dollinger, with the code written by Claude Opus 5.6. This KDE Plasma version was also written by Claude Opus 5.6.
