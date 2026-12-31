import Toybox.Application;
import Toybox.Background;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class SpikeApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        Background.registerForTemporalEvent(new Time.Duration(5 * 60));
        Complications.updateComplication(0, { :value => 99, :shortLabel => "AQI" });
        var view = new SpikeView();
        return [view, new SpikeDelegate(view)];
    }

    function getServiceDelegate() {
        return [new SpikeService()];
    }
}

class SpikeView extends WatchUi.View {
    var page = 0;
    private var mAgent = "waiting";

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        Probe.get("https://postman-echo.com/headers", method(:onEcho));
    }

    function onEcho(code as Number, data as Dictionary or String or Null) as Void {
        mAgent = Probe.echoedAgent(code, data);
        System.println("APP " + Probe.clock() + " ua=" + mAgent);
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var log = Application.Storage.getValue("log");
        if (log == null) {
            log = [];
        }
        var lines;
        if (page == 0) {
            lines = ["1/4 Now " + Probe.clock(), "GPS " + Probe.text(Probe.gps()),
                "WX " + Probe.text(Probe.weather()), "App request agent:", mAgent];
        } else if (page == 1) {
            lines = ["2/4 Background"];
            if (log.size() == 0) {
                lines.add("no run yet");
            } else {
                var e = log[0];
                lines.addAll([e["t"] + (e["done"] ? " done " : " CUT ") + (e["ms"] / 1000) + " s",
                    "stations " + e["ok"] + "/" + e["tried"] + " " + (e["code"] == null ? "" : e["code"]),
                    "complication " + e["comp"], e["ua"]]);
            }
        } else if (page == 2) {
            lines = ["3/4 Weather history"];
            for (var i = 0; i < log.size() && i < 6; i++) {
                lines.add(log[i]["t"] + " " + log[i]["wx"]);
            }
        } else {
            lines = ["4/4 Armenian", "Օդի որակը", "Անառողջ", "5 կայան · 0,7 կմ", "Բարի Չափավոր"];
        }
        var vector = page == 3 ? Graphics.getVectorFont({ :face => ["NotoSansArmenianRegular"], :size => dc.getHeight() / 12 }) : null;
        if (page == 3) {
            lines.add(vector == null ? "no vector font" : "Վերջը: system");
        }
        var y = dc.getHeight() * 0.18;
        for (var i = 0; i < lines.size(); i++) {
            var font = Graphics.FONT_XTINY;
            if (page == 3) {
                // The last line stays in the system font for comparison.
                font = vector != null && i < lines.size() - 1 ? vector : Graphics.FONT_MEDIUM;
            }
            dc.drawText(dc.getWidth() / 2, y, font, fit(dc, font, lines[i]), Graphics.TEXT_JUSTIFY_CENTER);
            y += dc.getFontHeight(font);
        }
    }

    // Long values such as the User-Agent are cut to the text that fits the round screen.
    private function fit(dc, font, line as String) as String {
        while (dc.getTextWidthInPixels(line, font) > dc.getWidth() * 0.85) {
            line = line.substring(0, line.length() - 1);
        }
        return line;
    }
}

class SpikeDelegate extends WatchUi.BehaviorDelegate {
    private var mView;

    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    function onNextPage() {
        return turn(1);
    }

    function onPreviousPage() {
        return turn(3);
    }

    function onSelect() {
        WatchUi.requestUpdate();
        return true;
    }

    private function turn(step) {
        mView.page = (mView.page + step) % 4;
        WatchUi.requestUpdate();
        return true;
    }
}
