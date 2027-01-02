# Garmin air-quality app: design

## Goal

A Garmin watch app that shows the air quality around you, using the
[airquality.am API](https://airquality.am/en/open-data/api). An AQI field on the
Fenix8 V3 watch face opens the app when tapped. For personal use, installed over USB.

## Devices

| Model (build id) | Screen | Armenian text |
| --- | --- | --- |
| Forerunner 970 (`fr970`), 965 (`fr965`) | AMOLED 454 | watch font |
| Fenix 8 AMOLED (`fenix843mm`, `fenix847mm`) | 416, 454 | watch font |
| Fenix 8 Solar (`fenix8solar47mm`, `fenix8solar51mm`) | MIP 260, 280 | watch font |
| Fenix 8 Pro, including MicroLED (`fenix8pro47mm`) | 454 | watch font |
| Fenix 9 (`fenix943mm`, `fenix947mm`) | AMOLED 416, 454 | watch font |
| Fenix 9 Pro (`fenix9pro43mm`, `fenix9pro47mm`, `fenix9pro51mm`) | AMOLED 416, 454, 466 | watch font |
| Fenix 9 Pro Solar (`fenix9prosolar47mm`, `fenix9prosolar51mm`) | MIP 260, 280 | watch font |
| Venu 3, 3S (`venu3`, `venu3s`) | AMOLED 454, 390 | font bundled with the app |
| Forerunner 955, 570, 265, 170, 165, 70 | AMOLED and MIP | watch font |
| Fenix 7 family | MIP 240–280 | font bundled with the app |
| Fenix E (`fenixe`) | AMOLED 416 | watch font |
| Fenix 6 family | MIP 240–280 | font bundled with the app |
| Forerunner 55, 245, 255, 645, 745, 935, 945 | MIP 208–260 | font bundled with the app |
| Instinct 3 AMOLED and Solar | AMOLED 390, 416; 1-bit 176 | font bundled with the app |

The exact build ids are in `manifest.xml`. Layout positions and sizes scale with
the screen. MIP screens show 64 colours, so the AQI colours use the closest
available shades; Instinct 3 Solar is black and white and shows the AQI in its
round subscreen. Watches without touch or Up/Down buttons use whatever buttons or
swipes they have. Watches without scalable fonts use the fixed system fonts.

Fenix 6 and Forerunner 55, 245, 645, 745, 935 and 945 have no watch face field.
Fenix 6, Forerunner 55, 245, 645, 935 and Instinct 3 Solar give background tasks
only 32 KB, so a background refresh there keeps detail values for the closest station only.

The FR970 is the only one you can test on a real watch; the others are checked in
the simulator.

## Main number

A station is **usable** if it is online, has an AQI, and its reading is at most 2 hours old.

1. Take up to five of the closest usable stations within 2 km.
2. Average their AQI, weighting each by `1 / distance`. Distances under 100 m count
   as 100 m, so one very close station cannot take over completely.
3. Round the result. The category and colour come from the rounded number.
4. If no usable station is within 2 km, show the closest usable one with its name and distance.

A faulty sensor close to you can still pull the number noticeably. The nearby list
lets you spot it.

## Screens

Swipe up or press Down to move forward. Every screen credits `airquality.am`.
Dots at the bottom show which page is open (not on Instinct's subscreen layout).

1. **Main:** black background with a gauge like the watch's VO2 max screen: a
   240° arc with one equal segment per category and a pointer at the AQI (500 and
   above sits at the end). Inside it: AQI, category in its colour, the district of
   the closest station used with the station count (for example
   "Kentron · 3 stations"), the farthest distance used, and the time of the oldest
   reading used.
2. **Details:** the closest usable station: name, PM2.5, PM10, temperature and
   humidity. Pressure, wind and UV appear only when reported. Missing values are hidden.
3. **Nearby:** the five closest usable stations with AQI colour, name and distance.
   Selecting one opens its own main and details screens.

The segment colour is also the badge colour in the nearby list, with black text up
to 150 and white above. Category names on the main screen use lighter shades of the
last three so they stay readable on black.

| AQI | Category | Colour | Name on main screen |
| --- | --- | --- | --- |
| 0–50 | Good | `#00E400` | `#00E400` |
| 51–100 | Moderate | `#FFE000` | `#FFE000` |
| 101–150 | Unhealthy for sensitive groups | `#FF7E00` | `#FF7E00` |
| 151–200 | Unhealthy | `#D32F2F` | `#FF5555` |
| 201–300 | Very unhealthy | `#8F3F97` | `#C77DD0` |
| 301+ | Hazardous | `#7E0023` | `#FF5577` |
| Saved result over 2 hours old | Old reading | grey arc, with pointer | grey |
| Nothing to show | No data | grey arc, no pointer | grey |

## Watch face field

The app publishes the main number as a public complication labelled `AQI`. Fenix8 V3
(PRO) shows it in an App field and opens the app on tap. The watch face controls its
colour. When the result is over 2 hours old, the field shows `--`.

## Languages

English, Russian and Armenian, chosen in an in-app menu (hold Up):
Automatic, English, Русский, Հայերեն. English is the default until the user picks
one. Automatic follows the watch and falls back to English. Armenian is not a watch
language, so it is drawn with the watch's Armenian font, or with a bundled
open-licence Noto Sans Armenian font on watches that have none.
Station names are requested from the matching API locale.

## Data flow

- The app carries a list of station ids and coordinates, generated from
  `stations.json` by a script. The full response (192 KB) is too large to download
  on the watch. **New stations appear only after regenerating the list and reinstalling.**
  Providers that never report an AQI (weather or radiation only) are left out, so they
  don't use up download attempts.
- **Location on open or manual refresh:** the app asks for a fresh GPS fix. Until it
  arrives, or if there is none (for example indoors), it uses the last known location.
- **Location in the background:** the app does not switch GPS on. It takes the newer
  of the watch's last GPS location and the location of the weather data synced from
  the phone, so a drive without a recorded activity can still be picked up. How
  precise and how current the weather location is must be tested (see check 5).
  If it isn't good enough, the watch face field keeps the old place until you open
  the app or record an activity.
- The watch sorts the list by distance from that location, then downloads
  `station/{id}.json` (about 600 bytes) one at a time, until it has five usable
  stations or has tried eight.
- A background task refreshes every 30 minutes. Opening the app also refreshes.
  Watches without watch face fields include some that can't save from the
  background (Forerunner 645 and 935), so on all of them the background task hands
  its result to the app to save.
- **Manual refresh:** press Start or tap on the main screen, or choose "Refresh now"
  in the menu. It gets a new location, fetches the readings again and updates the
  watch face field. "Updating…" shows meanwhile, the old result stays visible, and
  further presses are ignored until it finishes.
- The last successful result is saved and shown when offline.

## Identifying the app to the API

The API asks:

> Please send a meaningful `User-Agent` header (your app, script, or project name,
> optionally with a contact) instead of leaving it empty or relying on a generic
> browser string or the default `curl` user agent — this helps us understand usage
> and plan capacity.

- Every request from the watch, foreground and background, sends
  `User-Agent: GarminAirQuality/<version> (Garmin Connect IQ watch app; <model>)`,
  for example `GarminAirQuality/1.0 (Garmin Connect IQ watch app; fr970)`.
- The station-list script sends
  `User-Agent: GarminAirQuality-station-list/<version>`.
- The header is built in one place, so no request can leave it out.
- No contact is included unless you give one to publish.

## Errors

| Situation | Behaviour |
| --- | --- |
| No location yet | Use the last known location; if none, "No data: check GPS" |
| Phone not connected | Show the saved result with its time; grey after 2 hours |
| One station request fails | Skip it and try the next |
| All requests fail | Keep the saved result |

## Code units

- **Station finder:** location and bundled list in, sorted nearby ids out.
- **Fetcher:** ids in, station readings out.
- **Calculator:** readings in, main number, category and staleness out.
- **Store:** saves the last result and language choice.
- **Views:** main, details, nearby, language menu.
- **Publisher:** background task and complication update.

## Testing

- Unit tests for distance sorting, usable-station rules, weighting, the 2 km
  fallback, category boundaries and staleness.
- Garmin simulator for screens, all colours, all languages and error states.
- On the watch: background location, background refresh, the watch face field
  and tap-to-open, and Armenian text.

## Unverified, to check first

Build a small throwaway test before the full app:

1. A background task can read the location and fetch several stations in its time limit.
2. A USB-installed app's complication appears in Fenix8 V3 and updates from the background.
3. Armenian renders correctly.
4. Our `User-Agent` actually reaches the server. Watch requests go through the
   phone, which may replace the header. Test on the watch against an endpoint that
   echoes request headers. If it is replaced, we decide on another way to identify
   the app, such as asking airquality.am what they would accept.
5. The phone's weather location follows you: drive somewhere without opening the
   app and compare it with where you actually are. It must be close enough to pick
   the right stations.

If any fails, the design gets revisited.

## Out of scope

History graphs, alerts, publishing to the Connect IQ Store, and watch models not
listed under Devices.

## Needed from you

Garmin's Connect IQ SDK on your Mac, the watch and a USB cable, Fenix8 V3 PRO,
and a check of the Russian and Armenian wording.
