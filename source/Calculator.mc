import Toybox.Lang;

(:background)
module Calculator {
    const MAX_AGE = 7200;
    const RADIUS = 2000;
    const MIN_DISTANCE = 100.0;
    const MAX_STATIONS = 5;

    // A reading: "status", "aqi", "time" (epoch), "dist" (metres), "name", "district".
    function isUsable(reading as Dictionary, now as Number) as Boolean {
        var status = reading["status"];
        return status != null && status.equals("online") && reading["aqi"] != null
            && reading["time"] != null && !isStale(reading["time"], now);
    }

    function isStale(time as Number, now as Number) as Boolean {
        return now - time > MAX_AGE;
    }

    // 0 good ... 5 hazardous
    function category(aqi as Number) as Number {
        var limits = [50, 100, 150, 200, 300];
        for (var i = 0; i < limits.size(); i++) {
            if (aqi <= limits[i]) {
                return i;
            }
        }
        return limits.size();
    }

    // 0.0 ... 6.0: each category takes an equal part of the gauge; 500 is its end.
    function gaugePosition(aqi as Number) as Float {
        var limits = [0, 50, 100, 150, 200, 300, 500];
        var i = category(aqi);
        var part = (aqi - limits[i]).toFloat() / (limits[i + 1] - limits[i]);
        return i + (part > 1.0 ? 1.0 : part);
    }

    function compute(readings as Array, now as Number) as Dictionary? {
        var usable = [] as Array;
        for (var i = 0; i < readings.size(); i++) {
            var r = readings[i];
            if (isUsable(r, now)) {
                var at = usable.size();
                while (at > 0 && usable[at - 1]["dist"] > r["dist"]) {
                    at--;
                }
                usable = usable.slice(0, at).add(r).addAll(usable.slice(at, null));
            }
        }
        if (usable.size() == 0) {
            return null;
        }
        if (usable.size() > MAX_STATIONS) {
            usable = usable.slice(0, MAX_STATIONS);
        }

        var used = [] as Array;
        for (var i = 0; i < usable.size(); i++) {
            if (usable[i]["dist"] <= RADIUS) {
                used.add(usable[i]);
            }
        }
        var fallback = used.size() == 0;
        if (fallback) {
            used = [usable[0]];
        }

        var sum = 0.0;
        var weights = 0.0;
        var oldest = used[0]["time"];
        for (var i = 0; i < used.size(); i++) {
            var distance = used[i]["dist"] < MIN_DISTANCE ? MIN_DISTANCE : used[i]["dist"];
            var weight = 1.0 / distance;
            sum += used[i]["aqi"] * weight;
            weights += weight;
            if (used[i]["time"] < oldest) {
                oldest = used[i]["time"];
            }
        }

        return {
            "aqi" => (sum / weights + 0.5).toNumber(),
            "count" => used.size(),
            "district" => used[0]["district"],
            "maxDist" => used[used.size() - 1]["dist"],
            "oldest" => oldest,
            "fallback" => fallback ? used[0]["name"] : null,
            "near" => usable
        };
    }
}
