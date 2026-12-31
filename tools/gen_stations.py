#!/usr/bin/env python3
"""Regenerate the station list bundled with the watch app."""

import json
import pathlib
import urllib.request

VERSION = "1.0"
URL = "https://airquality.am/en/air-quality-app/v1/stations.json"
# These report weather or radiation only, so they would waste download attempts.
NO_AQI_PROVIDERS = {"weather_kit", "open_meteo", "meteo_am_air", "meteo_am_weather", "gmcmap"}
OUTPUT = pathlib.Path(__file__).resolve().parent.parent / "resources" / "stations.json"


def request():
    return urllib.request.Request(
        URL, headers={"User-Agent": f"GarminAirQuality-station-list/{VERSION}"}
    )


def build_list(stations):
    """Flat [id, lat, lon, ...], which costs the watch much less memory than objects."""
    flat = []
    for s in sorted(stations, key=lambda s: s["id"]):
        if s["provider"] in NO_AQI_PROVIDERS or s["latitude"] is None or s["longitude"] is None:
            continue
        flat += [s["id"], s["latitude"], s["longitude"]]
    return flat


def main():
    with urllib.request.urlopen(request(), timeout=30) as response:
        stations = json.load(response)["stations"]
    flat = build_list(stations)
    if not flat:
        raise SystemExit("No stations returned; keeping the old list.")
    OUTPUT.parent.mkdir(exist_ok=True)
    OUTPUT.write_text(json.dumps(flat, separators=(",", ":")) + "\n")
    print(f"Wrote {len(flat) // 3} stations to {OUTPUT}")


if __name__ == "__main__":
    main()
