# Air quality for Garmin watches

A Connect IQ app showing the air quality near you in Armenia, from [airquality.am](https://airquality.am).

> **This is an unofficial app.** I don't own airquality.am and I'm not affiliated with or endorsed by it.
> The air quality data, the airquality.am name and the logo used in the app icon belong to their owners.

| Main | Main (Armenian) | Details | Nearby stations | Language menu |
|---|---|---|---|---|
| ![Gauge showing AQI 138, in English](docs/images/main-en.png) | ![Gauge showing AQI 138, in Armenian](docs/images/main.png) | ![Pollutant and weather details](docs/images/details.png) | ![List of nearby stations](docs/images/nearby.png) | ![Language menu](docs/images/languages.png) |

Screenshots are from the Forerunner 970 simulator, set to central Yerevan.

- **Main screen:** a gauge with the AQI, weighted by distance over up to five stations within 2 km.
- **Details** and **nearby stations** screens.
- A watch face field (complication), refreshed in the background every 30 minutes, on watches that support it.
- English (default), Russian and Armenian.

## Supported watches

- **Forerunner:** 55, 70, 165, 170, 245, 255, 265, 570, 645, 745, 935, 945, 955, 965, 970
- **fēnix:** 6, 7, E, 8, 8 Pro, 9, 9 Pro
- **Instinct 3:** AMOLED and Solar
- **Venu:** 3, 3S

The exact model ids are in [manifest.xml](manifest.xml). Only the Forerunner 970 has been
tried on a real watch; the others are only built or run in the simulator.

- fēnix 6 and Forerunner 55, 245, 645, 745, 935 and 945 have no watch face field.
- On watches that give background tasks only 32 KB, a background refresh keeps details such as
  PM2.5 and temperature for the closest station only.
- Instinct Solar's details page has room for five values, so wind and UV are left out there.
- "Street" is shortened (str., ул., փ.) when a station name doesn't fit.

The design is in [docs/superpowers/specs](docs/superpowers/specs). What the app sends and
stores is in the [privacy notice](PRIVACY.md).

## Build

You need the Connect IQ SDK with the device files, Java, and a developer key kept outside this repository.

```bash
export PATH=/opt/homebrew/opt/openjdk/bin:$PATH
SDK="$(cat ~/Library/Application\ Support/Garmin/ConnectIQ/current-sdk.cfg)"
KEY=~/.garmin-connectiq/developer_key.der

"${SDK}bin/monkeyc" -d fr970 -f monkey.jungle -o bin/fr970.prg -y "$KEY" -l 1
```

Run it in the simulator:

```bash
open "${SDK}bin/ConnectIQ.app"
"${SDK}bin/monkeydo" bin/fr970.prg fr970
```

Unit tests (`monkeydo` keeps running after the results; stop it with Ctrl+C):

```bash
"${SDK}bin/monkeyc" -t -d fr970 -f monkey.jungle -o bin/test.prg -y "$KEY" -l 1
"${SDK}bin/monkeydo" bin/test.prg fr970 -t
```

To sideload, copy the `.prg` to `GARMIN/Apps` on the watch. The FR970 connects over MTP, so use a tool such as OpenMTP.

## Regenerate data

Station list (`resources/stations.json`):

```bash
python3 tools/gen_stations.py
```

Armenian bitmap fonts for watches with no Armenian watch font (needs Pillow and
[Noto Sans Armenian](https://github.com/google/fonts/tree/main/ofl/notosansarmenian)):

```bash
python3 tools/gen_font.py NotoSansArmenian.ttf
```

App icon (`resources/drawables/icon.svg`), made from the airquality.am logo:

```bash
python3 tools/gen_icon.py
```

Connect IQ Store icon and banner in `store/`, next to the listing text (needs Pillow, macOS):

```bash
python3 tools/gen_store.py
```

## Credits

- Air quality data and the logo in the app icon: [airquality.am](https://airquality.am).
- Noto Sans Armenian, under the SIL Open Font License (`OFL.txt` beside the fonts).
