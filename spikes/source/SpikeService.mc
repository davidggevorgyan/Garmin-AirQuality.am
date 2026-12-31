import Toybox.Application;
import Toybox.Background;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;

(:background)
class SpikeService extends System.ServiceDelegate {
    private var mEntry = {};
    private var mIds = [];
    private var mNext = 0;
    private var mStarted = 0;

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        mStarted = System.getTimer();
        var gps = Probe.gps();
        var wx = Probe.weather();
        mEntry = {
            "t" => Probe.clock(), "gps" => Probe.text(gps), "wx" => Probe.text(wx),
            "comp" => "no API", "ua" => "?", "ok" => 0, "tried" => 0, "ms" => 0, "done" => false
        };
        if (Toybox has :Complications) {
            Complications.updateComplication(0, { :value => 100 + System.getClockTime().min, :shortLabel => "AQI" });
            mEntry["comp"] = "sent";
        }
        save();
        // A START line without a matching BG line means the run was cut off.
        System.println("START " + mEntry["t"]);

        var here = wx != null ? wx : (gps != null ? gps : [40.1776, 44.5126]);
        mIds = Probe.nearest(here[0], here[1], 8);
        Probe.get("https://postman-echo.com/headers", method(:onEcho));
    }

    function onEcho(code as Number, data as Dictionary or String or Null) as Void {
        mEntry["ua"] = Probe.echoedAgent(code, data);
        fetch();
    }

    function onStation(code as Number, data as Dictionary or String or Null) as Void {
        mEntry["tried"] = mEntry["tried"] + 1;
        if (code == 200) {
            mEntry["ok"] = mEntry["ok"] + 1;
        } else {
            mEntry["code"] = code;
        }
        fetch();
    }

    private function fetch() as Void {
        mEntry["ms"] = System.getTimer() - mStarted;
        if (mNext < mIds.size()) {
            save();
            var id = mIds[mNext];
            mNext++;
            Probe.get("https://airquality.am/en/air-quality-app/v1/station/" + id + ".json", method(:onStation));
        } else {
            mEntry["done"] = true;
            save();
            report();
            Background.exit(null);
        }
    }

    // Sideloaded apps print to GARMIN/Apps/LOGS, which can be read back over USB.
    private function report() as Void {
        System.println("BG " + mEntry["t"] + " ms=" + mEntry["ms"] + " ok=" + mEntry["ok"] + "/" + mEntry["tried"]
            + " code=" + mEntry["code"] + " comp=" + mEntry["comp"] + " wx=" + mEntry["wx"] + " gps=" + mEntry["gps"]
            + " ua=" + mEntry["ua"]);
    }

    // Saved after every step, so a run killed by the time limit still shows how far it got.
    private function save() as Void {
        var log = Application.Storage.getValue("log");
        if (log == null) {
            log = [];
        }
        if (log.size() > 0 && log[0]["t"].equals(mEntry["t"])) {
            log = log.slice(1, null);
        }
        log = [mEntry].addAll(log);
        if (log.size() > 12) {
            log = log.slice(0, 12);
        }
        Application.Storage.setValue("log", log);
    }
}
