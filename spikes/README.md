# Throwaway checks

Answers the spec's "Unverified, to check first" list. Delete this folder once the checks pass.

## Build

```bash
export PATH=/opt/homebrew/opt/openjdk/bin:$PATH
SDK="$(cat ~/Library/Application\ Support/Garmin/ConnectIQ/current-sdk.cfg)"
"${SDK}bin/monkeyc" -d fr970 -f spikes/monkey.jungle -o bin/spikes.prg \
    -y ~/.garmin-connectiq/developer_key.der -l 0
```

## Install on the watch

1. Quit Garmin Express, then connect the watch with its USB cable.
2. The FR970 connects over MTP, which Finder cannot open. Use OpenMTP (`brew install --cask openmtp`).
3. Copy `bin/spikes.prg` to `GARMIN/Apps` and unplug.

## Run

Keep the phone connected with Garmin Connect running. Open **AQ Spike**, then swipe or use Up/Down to move between its four pages.

| Check | What to do | Pass |
| --- | --- | --- |
| 4. User-Agent | Page 1, after a few seconds | "App request agent" starts `GarminAirQuality/0.1` |
| 3. Armenian | Page 4 | Letters are readable, no boxes or gaps. The last line uses the system font, for comparison |
| 2. Complication | Back to the watch face, put `AQI` from AQ Spike in a Fenix8 V3 App field, wait 10 minutes | The field changes from 99 to a number from 100 to 159, and tapping it opens the app |
| 1. Background | Page 2, after waiting | "done" within 30 s, stations 8/8, agent starts `GarminAirQuality/0.1` |
| 5. Weather location | Drive across town without opening the app or recording an activity. Within 30 minutes of arriving, open page 3 | The newest coordinates are close to where you are |

## Read the results over USB

The app prints to `GARMIN/Apps/LOGS/SPIKES.TXT`, but only if that file already exists. Create it empty once, then copy it back after testing. `START` without a following `BG` line means a background run was cut off.

The background task runs every 5 minutes here (30 in the real app). Opening the app resets the field to 99.
