import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.Weather;

(:background)
module Probe {
    const USER_AGENT = "GarminAirQuality/0.1 (Garmin Connect IQ watch app; fr970)";

    function clock() as String {
        var t = System.getClockTime();
        return t.hour.format("%02d") + ":" + t.min.format("%02d");
    }

    function degrees(location) {
        if (location == null) {
            return null;
        }
        var d = location.toDegrees();
        // Position reports 180,180 when it has never had a fix.
        if (d[0] > 90 || d[0] < -90) {
            return null;
        }
        return d;
    }

    function gps() {
        var info = Position.getInfo();
        return info == null ? null : degrees(info.position);
    }

    function weather() {
        var current = Weather.getCurrentConditions();
        return current == null ? null : degrees(current.observationLocationPosition);
    }

    function text(d) as String {
        return d == null ? "none" : d[0].format("%.4f") + "," + d[1].format("%.4f");
    }

    function get(url as String, callback) as Void {
        Communications.makeWebRequest(url, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => { "User-Agent" => USER_AGENT },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback);
    }

    function echoedAgent(code, data) as String {
        if (code != 200 || !(data instanceof Dictionary) || data["headers"] == null) {
            return "failed " + code;
        }
        var agent = data["headers"]["user-agent"];
        return agent == null ? "missing" : agent;
    }

    function nearest(lat, lon, count) as Array {
        var list = Application.loadResource(Rez.JsonData.Stations) as Array;
        var ids = [];
        var best = [];
        for (var i = 0; i < list.size(); i += 3) {
            var dLat = list[i + 1] - lat;
            var dLon = (list[i + 2] - lon) * 0.77;
            var score = dLat * dLat + dLon * dLon;
            var at = best.size();
            while (at > 0 && best[at - 1] > score) {
                at--;
            }
            if (at < count) {
                best = best.slice(0, at).add(score).addAll(best.slice(at, null));
                ids = ids.slice(0, at).add(list[i]).addAll(ids.slice(at, null));
                if (best.size() > count) {
                    best = best.slice(0, count);
                    ids = ids.slice(0, count);
                }
            }
        }
        return ids;
    }
}
