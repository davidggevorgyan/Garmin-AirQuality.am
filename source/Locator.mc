import Toybox.Lang;
import Toybox.Position;
import Toybox.Weather;

(:background)
module Locator {
    function degrees(location) as Array? {
        if (location == null) {
            return null;
        }
        var d = location.toDegrees();
        // Position reports 180,180 when it has never had a fix.
        if (d[0] > 90 || d[0] < -90 || d[1] > 180 || d[1] < -180 || (d[0] == 0 && d[1] == 0)) {
            return null;
        }
        return d;
    }

    // The newer of the last GPS fix and the phone's weather location, without switching GPS on.
    function lastKnown() as Array? {
        var info = Position.getInfo();
        var gps = info == null ? null : degrees(info.position);
        var current = Toybox has :Weather ? Weather.getCurrentConditions() : null;
        var weather = current == null ? null : degrees(current.observationLocationPosition);

        if (gps != null && weather != null) {
            var gpsTime = info.when == null ? 0 : info.when.value();
            var weatherTime = current.observationTime == null ? 0 : current.observationTime.value();
            return weatherTime > gpsTime ? weather : gps;
        }
        if (gps != null) {
            return gps;
        }
        if (weather != null) {
            return weather;
        }
        var saved = Store.result();
        return saved == null ? null : [saved["lat"], saved["lon"]];
    }
}
