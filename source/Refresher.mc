import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// Downloads the closest stations one at a time until five are usable.
(:background)
class Refresher {
    const MAX_REQUESTS = 8;
    // Background runs on some watches only get 32 KB, too little to save every value.
    const SMALL_MEMORY = 48000;
    const DETAILS = ["pm25", "pm10", "temp", "hum", "pres", "wind", "windDir", "uv"];

    var busy = false;
    private var mIds = [];
    private var mNext = 0;
    private var mReadings = [];
    private var mUsable = 0;
    private var mLat;
    private var mLon;
    private var mLocale = "en";
    private var mDone as Method?;
    private var mStarted = 0;
    private var mBudget;

    // budgetMs stops asking for more stations before a background run is killed.
    function initialize(budgetMs as Number?) {
        mBudget = budgetMs;
    }

    // done gets the computed result, or null if nothing usable was received.
    function start(lat, lon, locale as String, done as Method) as Void {
        busy = true;
        mLat = lat;
        mLon = lon;
        mLocale = locale;
        mDone = done;
        mNext = 0;
        mReadings = [];
        mUsable = 0;
        mStarted = System.getTimer();
        mIds = StationFinder.nearest(Application.loadResource(Rez.JsonData.Stations) as Array, lat, lon, MAX_REQUESTS);
        fetch();
    }

    function onStation(code as Number, data as Dictionary or String or Null) as Void {
        if (code == 200 && data instanceof Dictionary) {
            var reading = parse(data, mIds[mNext - 1][1]);
            var usable = Calculator.isUsable(reading, Time.now().value());
            // Stations come closest first, so the first usable one is on the details page.
            if (System.getSystemStats().totalMemory < SMALL_MEMORY && !(usable && mUsable == 0)) {
                for (var i = 0; i < DETAILS.size(); i++) {
                    reading.remove(DETAILS[i]);
                }
            }
            mReadings.add(reading);
            if (usable) {
                mUsable++;
            }
        }
        data = null;
        fetch();
    }

    static function parse(data as Dictionary, metres) as Dictionary {
        return {
            "name" => data["title"],
            "district" => data["district"] != null ? data["district"] : data["city"],
            "status" => data["status"],
            "aqi" => data["aqi"],
            "time" => IsoTime.toEpoch(data["measurement_time"]),
            "dist" => metres,
            "pm25" => data["pm2.5"],
            "pm10" => data["pm10"],
            "temp" => data["temperature"],
            "hum" => data["humidity"],
            "pres" => data["pressure"],
            "wind" => data["wind_speed"],
            "windDir" => data["wind_direction"],
            "uv" => data["uv"]
        };
    }

    private function fetch() as Void {
        var late = mBudget != null && System.getTimer() - mStarted > mBudget;
        if (mNext < mIds.size() && mUsable < Calculator.MAX_STATIONS && !late) {
            var id = mIds[mNext][0];
            mNext++;
            Api.station(mLocale, id, method(:onStation));
            return;
        }
        busy = false;
        var result = Calculator.compute(mReadings, Time.now().value());
        mReadings = [];
        mIds = [];
        if (result != null) {
            result["lat"] = mLat;
            result["lon"] = mLon;
        }
        mDone.invoke(result);
    }
}
