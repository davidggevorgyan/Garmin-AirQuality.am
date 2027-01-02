import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

const PAGE_MAIN = 0;
const PAGE_DETAILS = 1;
const PAGE_NEARBY = 2;

const ROW_TOP = 78;
const ROW_HEIGHT = 62;

const CATEGORY_COLORS = [0x00E400, 0xFFE000, 0xFF7E00, 0xD32F2F, 0x8F3F97, 0x7E0023];
// Lighter shades of the darker colours, readable as text on black.
const LABEL_COLORS = [0x00E400, 0xFFE000, 0xFF7E00, 0xFF5555, 0xC77DD0, 0xFF5577];

// Degrees counterclockwise from 3 o'clock: the gauge runs clockwise over the top.
const GAUGE_START = 210;
const GAUGE_SEGMENT = 40;

function categoryTextColor(category as Number) as Number {
    return category <= 2 ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
}

// The only 208 px watch, the Forerunner 55, shows 8 colours: no grey, orange or maroon.
function eightColours() as Boolean {
    return System.getDeviceSettings().screenWidth == 208;
}

// Main, details and nearby pages; with a station, only that station's main and details.
class PagerView extends WatchUi.View {
    var page = PAGE_MAIN;
    var station as Dictionary?;
    private var mSession;

    function initialize(session, selected as Dictionary?) {
        View.initialize();
        mSession = session;
        station = selected;
    }

    function pageCount() as Number {
        return station == null ? 3 : 2;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var result = Store.result();
        if (page == PAGE_DETAILS) {
            drawDetails(dc, station != null ? station : (result == null ? null : result["near"][0]));
        } else if (page == PAGE_NEARBY) {
            drawNearby(dc, result == null ? [] : result["near"]);
        } else {
            drawMain(dc, result);
        }
        // The subscreen layout has no room below the credit.
        if (Subscreen.window() == null) {
            drawDots(dc);
        }
    }

    private function drawMain(dc as Graphics.Dc, result as Dictionary?) as Void {
        var now = Time.now().value();
        var color = 0xAAAAAA;
        var live = false;
        var position = null;
        var aqi = "--";
        var title = Text.get(:noData);
        var line1 = "";
        var line2 = "";
        var reading = station != null ? station : result;

        if (reading != null) {
            var time = station != null ? station["time"] : result["oldest"];
            var metres = station != null ? station["dist"] : result["maxDist"];
            var stale = Calculator.isStale(time, now);
            var category = Calculator.category(reading["aqi"]);
            live = !stale;
            color = stale ? 0xAAAAAA : LABEL_COLORS[category];
            position = Calculator.gaugePosition(reading["aqi"]);
            aqi = reading["aqi"].toString();
            title = stale ? Text.get(:oldReading) : Text.category(category);

            var named = station != null ? station["name"] : result["fallback"];
            line1 = named != null ? named : result["district"] + " · " + Text.stations(result["count"]);
            var distance = named != null || stale ? Text.distance(metres) : Text.within(metres);
            line2 = distance + " · " + (stale ? Text.hoursAgo(now - time) : Text.clock(time));
        } else if (!mSession.isUpdating()) {
            line1 = Text.get(Locator.lastKnown() == null ? :checkGps : :checkPhone);
        }

        if (Subscreen.window() != null) {
            Subscreen.main(dc, aqi, title, line1, line2, position, station == null && mSession.isUpdating());
            return;
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        drawGauge(dc, position, live);
        dc.setColor(0xAAAAAA, Graphics.COLOR_TRANSPARENT);
        if (station == null && mSession.isUpdating()) {
            Draw.centered(dc, 92, Text.get(:updating), 24, false, 210);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        Draw.centered(dc, 186, aqi, 160, true, 300);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var lines = Text.lines(title);
        var shift = 0;
        if (lines.size() == 1) {
            Draw.centered(dc, 276, title, 40, true, 360);
        } else {
            shift = 10;
            Draw.centered(dc, 264, lines[0], 32, true, 360);
            Draw.centered(dc, 298, lines[1], 32, true, 360);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        Draw.centered(dc, 324 + shift, line1, 28, false, 320);
        dc.setColor(0xAAAAAA, Graphics.COLOR_TRANSPARENT);
        Draw.centered(dc, 362 + shift, line2, 24, false, 330);
        Draw.centered(dc, 414, "airquality.am", 24, true, 220);
    }

    // One arc segment per category, with a pointer unless there is no value.
    private function drawGauge(dc as Graphics.Dc, position as Float?, live as Boolean) as Void {
        var centre = Draw.scale(227);
        dc.setPenWidth(Draw.scale(22));
        for (var i = 0; i < CATEGORY_COLORS.size(); i++) {
            var from = GAUGE_START - i * GAUGE_SEGMENT - 1;
            var to = from - GAUGE_SEGMENT + 2;
            var color = live ? CATEGORY_COLORS[i] : (eightColours() ? 0xFFFFFF : 0x555555);
            var stripe = null;
            // Orange would look red and maroon black, so stripe them to tell them apart.
            if (live && eightColours() && (i == 2 || i == 5)) {
                color = 0xFF0000;
                stripe = i == 2 ? 0xFFFF00 : 0x000000;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            drawGaugeArc(dc, centre, from, to);
            if (stripe != null) {
                dc.setColor(stripe, Graphics.COLOR_TRANSPARENT);
                for (var start = from - 4; start - 4 > to; start -= 8) {
                    drawGaugeArc(dc, centre, start, start - 4);
                }
            }
        }
        dc.setPenWidth(1);
        if (position == null) {
            return;
        }
        var angle = GAUGE_START - position * GAUGE_SEGMENT;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([gaugePoint(angle, 188), gaugePoint(angle + 5, 160), gaugePoint(angle - 5, 160)]);
    }

    private function drawGaugeArc(dc as Graphics.Dc, centre, from, to) as Void {
        dc.drawArc(centre, centre, Draw.scale(205), Graphics.ARC_CLOCKWISE, (from + 360) % 360, (to + 360) % 360);
    }

    // Shows which page is open.
    private function drawDots(dc as Graphics.Dc) as Void {
        var count = pageCount();
        for (var i = 0; i < count; i++) {
            var x = Draw.scale(227 + (2 * i - count + 1) * 11);
            dc.setColor(i == page || eightColours() ? Graphics.COLOR_WHITE : 0x555555, Graphics.COLOR_TRANSPARENT);
            if (i != page && eightColours()) {
                // There is no grey, so the other pages are outlines.
                dc.drawCircle(x, Draw.scale(440), Draw.scale(6));
            } else {
                dc.fillCircle(x, Draw.scale(440), Draw.scale(i == page ? 7 : 5));
            }
        }
    }

    private function gaugePoint(degrees, radius) as Array {
        var radians = Math.toRadians(degrees);
        return [Draw.scale(227 + radius * Math.cos(radians)), Draw.scale(227 - radius * Math.sin(radians))];
    }

    private function drawDetails(dc as Graphics.Dc, reading as Dictionary?) as Void {
        if (Subscreen.window() != null) {
            if (reading == null) {
                Subscreen.details(dc, "--", "", []);
            } else {
                Subscreen.details(dc, reading["aqi"].toString(), reading["name"], detailRows(reading));
            }
            return;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(0xAAAAAA, Graphics.COLOR_TRANSPARENT);
        Draw.centered(dc, 415, "airquality.am", 22, false, 220);
        if (reading == null) {
            Draw.centered(dc, 227, Text.get(:noData), 36, true, 380);
            return;
        }
        Draw.centered(dc, 58, reading["name"], 28, false, 280);

        var rows = detailRows(reading);
        if (rows.size() == 0) {
            Draw.centered(dc, 227, Text.get(:noData), 36, true, 380);
            return;
        }
        var step = rows.size() > 1 ? 264 / (rows.size() - 1) : 0;
        step = step > 62 ? 62 : step;
        for (var i = 0; i < rows.size(); i++) {
            var y = 108 + i * step;
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            Draw.text(dc, 66, y, rows[i][0], 30, false, Graphics.TEXT_JUSTIFY_LEFT, 160);
            Draw.text(dc, 388, y, rows[i][1], 30, false, Graphics.TEXT_JUSTIFY_RIGHT, 160);
            if (i < rows.size() - 1 && Draw.scale(step) > 20) {
                dc.setColor(0x555555, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(Draw.scale(66), Draw.scale(y + step / 2), Draw.scale(388), Draw.scale(y + step / 2));
            }
        }
    }

    // Values a station doesn't report are left out.
    private function detailRows(reading as Dictionary) as Array {
        var rows = [];
        if (reading["pm25"] != null) {
            rows.add([Text.get(:pm25), whole(reading["pm25"]) + " " + Text.get(:ugm3)]);
        }
        if (reading["pm10"] != null) {
            rows.add([Text.get(:pm10), whole(reading["pm10"]) + " " + Text.get(:ugm3)]);
        }
        if (reading["temp"] != null) {
            rows.add([Text.get(:temp), whole(reading["temp"]) + " °C"]);
        }
        if (reading["hum"] != null) {
            rows.add([Text.get(:humidity), whole(reading["hum"]) + "%"]);
        }
        if (reading["pres"] != null) {
            rows.add([Text.get(:pressure), whole(reading["pres"] / 100.0) + " " + Text.get(:hpa)]);
        }
        if (reading["wind"] != null) {
            var direction = reading["windDir"] == null ? "" : " " + reading["windDir"];
            rows.add([Text.get(:wind), reading["wind"].format("%.1f") + " " + Text.get(:ms) + direction]);
        }
        if (reading["uv"] != null) {
            rows.add([Text.get(:uv), whole(reading["uv"])]);
        }
        return rows;
    }

    private function whole(value) as String {
        return Math.round(value).toNumber().toString();
    }

    private function drawNearby(dc as Graphics.Dc, near as Array) as Void {
        if (Subscreen.window() != null) {
            Subscreen.nearby(dc, near);
            return;
        }
        // The smallest screens only have room for one line per station.
        var oneLine = Draw.scale(27) < 14;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(0xAAAAAA, Graphics.COLOR_TRANSPARENT);
        Draw.centered(dc, 46, Text.get(:nearby), 28, false, 240);
        Draw.centered(dc, 420, "airquality.am", 20, false, 200);
        if (near.size() == 0) {
            Draw.centered(dc, 227, Text.get(:noData), 36, true, 380);
        }
        for (var i = 0; i < near.size(); i++) {
            var top = ROW_TOP + i * ROW_HEIGHT;
            var category = Calculator.category(near[i]["aqi"]);
            dc.setColor(category == 5 && eightColours() ? 0xFF0000 : CATEGORY_COLORS[category], Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(Draw.scale(58), Draw.scale(top + 4), Draw.scale(78), Draw.scale(50), Draw.scale(12));
            dc.setColor(categoryTextColor(category), Graphics.COLOR_TRANSPARENT);
            Draw.text(dc, 97, top + 29, near[i]["aqi"].toString(), 30, true, Graphics.TEXT_JUSTIFY_CENTER, 74);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            Draw.text(dc, 150, top + (oneLine ? 29 : 17), near[i]["name"], 26, false, Graphics.TEXT_JUSTIFY_LEFT, 260);
            if (!oneLine) {
                dc.setColor(0xAAAAAA, Graphics.COLOR_TRANSPARENT);
                Draw.text(dc, 150, top + 44, Text.distance(near[i]["dist"]), 20, false, Graphics.TEXT_JUSTIFY_LEFT, 240);
            }
        }
    }
}
