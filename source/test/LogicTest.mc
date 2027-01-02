import Toybox.Lang;
import Toybox.Test;

const NOW = 1798700000;

function reading(aqi, metres, age) as Dictionary {
    return { "status" => "online", "aqi" => aqi, "time" => NOW - age, "dist" => metres,
        "name" => "Station " + metres, "district" => "District " + metres };
}

(:test)
function sortsStationsByDistance(logger as Test.Logger) as Boolean {
    var list = [1, 40.20, 44.50, 2, 40.181, 44.51, 3, 40.19, 44.51];
    var near = StationFinder.nearest(list, 40.18, 44.51, 2);
    return near.size() == 2 && near[0][0] == 2 && near[1][0] == 3
        && near[0][1] > 100 && near[0][1] < 125;
}

(:test)
function rejectsOfflineMissingAndOldReadings(logger as Test.Logger) as Boolean {
    var offline = reading(50, 100, 0);
    offline["status"] = "offline";
    return !Calculator.isUsable(offline, NOW)
        && !Calculator.isUsable(reading(null, 100, 0), NOW)
        && !Calculator.isUsable(reading(50, 100, 7201), NOW)
        && Calculator.isUsable(reading(50, 100, 7200), NOW);
}

(:test)
function weightsByDistanceWithAFloor(logger as Test.Logger) as Boolean {
    // 10 m counts as 100 m: (100*1/100 + 200*1/300) / (1/100 + 1/300) = 125
    var result = Calculator.compute([reading(200, 300, 60), reading(100, 10, 600)], NOW);
    return result["aqi"] == 125 && result["count"] == 2 && result["maxDist"] == 300
        && result["district"].equals("District 10") && result["oldest"] == NOW - 600
        && result["fallback"] == null;
}

(:test)
function usesFiveClosestWithinTwoKilometres(logger as Test.Logger) as Boolean {
    var readings = [];
    for (var i = 1; i <= 6; i++) {
        readings.add(reading(i == 6 ? 500 : 80, i * 100, 0));
    }
    var result = Calculator.compute(readings, NOW);
    var mixed = Calculator.compute([reading(80, 500, 0), reading(300, 2500, 0)], NOW);
    return result["aqi"] == 80 && result["count"] == 5 && result["near"].size() == 5
        && mixed["aqi"] == 80 && mixed["count"] == 1 && mixed["near"].size() == 2;
}

(:test)
function fallsBackToClosestOutsideTwoKilometres(logger as Test.Logger) as Boolean {
    var result = Calculator.compute([reading(90, 5000, 0), reading(70, 3000, 0)], NOW);
    return result["aqi"] == 70 && result["count"] == 1 && result["maxDist"] == 3000
        && result["fallback"].equals("Station 3000")
        && Calculator.compute([reading(null, 100, 0)], NOW) == null;
}

(:test)
function categoryBoundaries(logger as Test.Logger) as Boolean {
    var values = [0, 50, 51, 100, 101, 150, 151, 200, 201, 300, 301];
    var expected = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5];
    for (var i = 0; i < values.size(); i++) {
        if (Calculator.category(values[i]) != expected[i]) {
            return false;
        }
    }
    return true;
}

(:test)
function placesGaugePointerWithinCategory(logger as Test.Logger) as Boolean {
    return Calculator.gaugePosition(0) == 0.0 && Calculator.gaugePosition(75) == 1.5
        && Calculator.gaugePosition(200) == 4.0 && Calculator.gaugePosition(400) == 5.5
        && Calculator.gaugePosition(900) == 6.0;
}

(:test)
function parsesTimeWithOffset(logger as Test.Logger) as Boolean {
    // 00:30 in Yerevan is 20:30 UTC the day before.
    return IsoTime.toEpoch("2027-01-01T00:30:15+04:00") == IsoTime.toEpoch("2026-12-31T20:30:15Z")
        && IsoTime.toEpoch("2026-12-31T20:30:15Z") == 1798749015
        && IsoTime.toEpoch(null) == null;
}

(:test)
function shortensOnlyTheWordStreet(logger as Test.Logger) as Boolean {
    return Text.shorten("Sevak Street").equals("Sevak Str.")
        && Text.shorten("Улица Абовяна 5").equals("Ул. Абовяна 5")
        && Text.shorten("Սևակի փողոց, 5").equals("Սևակի փ., 5")
        && Text.shorten("Սևակի փողոցի մոտ").equals("Սևակի փ. մոտ")
        && Text.shorten("Streetwise").equals("Streetwise");
}

(:test)
function fieldShowsDashesWhenOld(logger as Test.Logger) as Boolean {
    var result = { "aqi" => 42, "oldest" => NOW - 7200 };
    return Publisher.value(result, NOW) == 42
        && Publisher.value(result, NOW + 1).equals("--")
        && Publisher.value(null, NOW).equals("--");
}
