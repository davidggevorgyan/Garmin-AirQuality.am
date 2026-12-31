# Garmin Air Quality Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** A Connect IQ watch app showing the air quality around you from airquality.am, with an `AQI` watch face complication.

**Architecture:** Pure logic (finder, calculator, time parsing) lives in modules with `(:test)` unit tests. A `Refresher` drives one-at-a-time station requests and is shared by the foreground app and the background service. Views only read the saved result from the store.

**Tech Stack:** Monkey C, Connect IQ SDK 9.x, Python 3 standard library for the station-list script.

**Spec:** `docs/superpowers/specs/2026-12-31-garmin-air-quality-design.md`

## Global Constraints

- Products: `fr970 fr965 fenix843mm fenix847mm fenix8solar47mm fenix8solar51mm fenix8pro47mm fenix943mm fenix947mm fenix9pro43mm fenix9pro47mm fenix9pro51mm fenix9prosolar47mm fenix9prosolar51mm venu3 venu3s`
- Usable station: online, has an AQI, reading at most 2 hours old.
- Up to five closest usable within 2 km, weighted `1 / max(distance, 100 m)`; otherwise the closest usable.
- At most 8 station requests per refresh, one at a time, until 5 are usable.
- Every watch request sends `User-Agent: GarminAirQuality/<version> (Garmin Connect IQ watch app; <model>)`; the script sends `GarminAirQuality-station-list/<version>`. Built in one place each.
- Background refresh every 30 minutes; background never switches GPS on.
- Languages: English, Russian, Armenian; menu Automatic, English, Русский, Հայերեն.
- Every screen credits `airquality.am`.
- Public repo: no developer key, contact details or secrets.

---

## Phase 1: before the checks

### Task 1: Station list script

**Files:** `tools/gen_stations.py`, `tools/test_gen_stations.py`, output `resources/stations.json`

**Produces:** a flat JSON array `[id, lat, lon, id, lat, lon, ...]`. Providers that never report an AQI (`weather_kit`, `open_meteo`, `meteo_am_air`, `meteo_am_weather`, `gmcmap`) are left out, so they don't use up the 8 attempts.

- [ ] Write tests for filtering, flattening, ordering and the User-Agent
- [ ] Run `python3 -m unittest discover -s tools`, expect failure
- [ ] Implement, rerun, expect pass
- [ ] Generate the list from the live API and commit

### Task 2: Throwaway checks app (spec "Unverified, to check first")

**Files:** `spikes/` (deleted after the checks pass)

- [ ] Write one app covering checks 1 to 5
- [ ] Install a JDK and the Connect IQ SDK Manager; user downloads an SDK and device files
- [ ] Generate the developer key outside the repo
- [ ] `monkeyc -d fr970 -f spikes/monkey.jungle -o bin/spikes.prg -y <key>`
- [ ] User sideloads `bin/spikes.prg` and runs the steps in `spikes/README.md`
- [ ] Record results in the spec. **Gate:** if any check fails, revisit the design before Phase 2.

## Phase 2: the app (after the gate)

Code for these tasks is finalised after the gate, because checks 1 to 5 can change the background, complication, font and header design.

### Task 3: Project skeleton and logic

**Files:** `manifest.xml`, `monkey.jungle`, `source/StationFinder.mc`, `source/Calculator.mc`, `source/IsoTime.mc`, `source/test/*.mc`

**Produces:**
- `StationFinder.nearest(list as Array, lat as Float, lon as Float, max as Number) as Array<[id, metres]>`, sorted by distance
- `StationFinder.distanceMetres(lat1, lon1, lat2, lon2) as Float`
- `IsoTime.toEpoch(text as String) as Number?` for `2026-12-31T08:05:38+04:00`
- `Calculator.isUsable(reading as Dictionary, now as Number) as Boolean`
- `Calculator.compute(readings as Array<Dictionary>, now as Number) as Dictionary?` with `:aqi :count :district :maxDistance :oldest :fallbackName`
- `Calculator.category(aqi as Number) as Number` (0 to 5)
- `Calculator.isStale(oldest as Number, now as Number) as Boolean`

Tests: distance sorting; offline, null AQI and 7201 s old are unusable while 7200 s is usable; 100 m floor; weighting; more than five; 2 km fallback; boundaries 50/51, 100/101, 150/151, 200/201, 300/301; offset parsing across midnight.

### Task 4: Fetcher, store and location

**Files:** `source/Api.mc` (URL and User-Agent), `source/Refresher.mc`, `source/Store.mc`, `source/Locator.mc`

**Produces:** `Refresher.start(lat, lon, locale, done as Method)`; `done` receives the result or null (all requests failed, keep the saved one). `Store.saveResult/result/saveLanguage/language`. `Locator.lastKnown()` returns the newer of the last GPS fix and the weather observation location.

### Task 5: Views, input and languages

**Files:** `source/AirQualityApp.mc`, `source/views/{Main,Details,Nearby,Station}View.mc`, `source/LanguageMenu.mc`, `source/Text.mc`, `resources*/`

Screens, colour table, grey "Old reading", black "No data", swipe and Up/Down paging, Start or tap to refresh, hold Up menu with "Refresh now" and language, bundled Noto Sans Armenian for `venu3` and `venu3s`. Layout scales from the 454 px mockups.

### Task 6: Publisher

**Files:** `source/Service.mc`, `source/Publisher.mc`, `resources/complications.xml`, `resources/drawables/aqi.svg`

`AQI` public complication; `--` when the result is over 2 hours old; temporal event every 30 minutes.

### Task 7: Verification and docs

Unit tests, simulator pass over screens, colours, languages and error states on all 16 products, on-watch checks, `README.md` (build, sideload, regenerating the station list, credit), user checks Russian and Armenian wording.
