import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Instinct Solar: a 1-bit, 176 px screen with a round window at the top right.
// The window shows the AQI and the pages flow around it. Positions are in pixels.
module Subscreen {
    function window() {
        return WatchUi has :getSubscreen ? WatchUi.getSubscreen() : null;
    }

    function main(dc as Graphics.Dc, aqi as String, title as String, line1 as String, line2 as String,
            position as Float?, updating as Boolean) as Void {
        begin(dc, aqi);
        write(dc, 62, 30, updating ? Text.get(:updating) : "AQI", 92);
        gauge(dc, position);

        var lines = Text.lines(title);
        if (lines.size() == 1) {
            lines = wrap(dc, title, 164);
        }
        if (lines.size() == 1) {
            write(dc, 88, 82, title, 164);
        } else {
            write(dc, 88, 74, lines[0], 164);
            write(dc, 88, 92, lines[1], 164);
        }
        write(dc, 88, 112, line1, 164);
        write(dc, 88, 132, line2, 160);
        write(dc, 88, 156, "airquality.am", 120);
    }

    function details(dc as Graphics.Dc, aqi as String, name as String, rows as Array) as Void {
        begin(dc, aqi);
        // The top corner and the window leave no room up there for the credit.
        write(dc, 88, 161, "airquality.am", 110);
        var lines = wrap(dc, name, 90);
        if (lines.size() == 1) {
            write(dc, 60, 47, name, 90);
        } else {
            write(dc, 60, 39, lines[0], 90);
            write(dc, 60, 56, lines[1], 90);
        }
        if (rows.size() == 0) {
            write(dc, 88, 100, Text.get(:noData), 160);
        }
        // Only five rows fit above the credit; wind and UV come last.
        var count = rows.size() > 5 ? 5 : rows.size();
        var step = count > 1 ? 66 / (count - 1) : 0;
        step = step > 18 ? 18 : step;
        for (var i = 0; i < count; i++) {
            var y = 77 + i * step;
            var value = rows[i][1];
            // The label gets whatever the value leaves free.
            var taken = dc.getTextWidthInPixels(value, Draw.font(value, 16, false));
            left(dc, 14, y, rows[i][0], 142 - taken);
            Draw.line(dc, 162, y, value, 16, 12, false, Graphics.TEXT_JUSTIFY_RIGHT, 100);
        }
    }

    function nearby(dc as Graphics.Dc, near as Array) as Void {
        begin(dc, near.size() == 0 ? "--" : near[0]["aqi"].toString());
        write(dc, 62, 24, Text.get(:nearby), 92);
        write(dc, 55, 46, "airquality.am", 96);
        if (near.size() == 0) {
            write(dc, 88, 100, Text.get(:noData), 160);
        }
        for (var i = 0; i < near.size(); i++) {
            var y = 74 + i * 20;
            left(dc, 14, y, near[i]["aqi"].toString(), 34);
            left(dc, 50, y, near[i]["name"], i < 4 ? 116 : 104);
        }
    }

    function begin(dc as Graphics.Dc, aqi as String) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        // An opaque background would cut off the line above.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var circle = window();
        dc.drawText(circle.x + circle.width / 2, circle.y + circle.height / 2, Graphics.FONT_NUMBER_MILD,
            aqi, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // A bar of six equal categories with a pointer.
    function gauge(dc as Graphics.Dc, position as Float?) as Void {
        for (var i = 0; i < 6; i++) {
            dc.drawRectangle(20 + i * 14, 48, 13, 7);
            if (position != null && i <= position) {
                dc.fillRectangle(20 + i * 14, 48, 13, 7);
            }
        }
        if (position != null) {
            var x = 20 + (position * 14).toNumber();
            dc.fillPolygon([[x, 56], [x - 4, 63], [x + 4, 63]]);
        }
    }

    function write(dc as Graphics.Dc, x, y, value as String, width) as Void {
        Draw.line(dc, x, y, value, 16, 12, false, Graphics.TEXT_JUSTIFY_CENTER, width);
    }

    function left(dc as Graphics.Dc, x, y, value as String, width) as Void {
        Draw.line(dc, x, y, value, 16, 12, false, Graphics.TEXT_JUSTIFY_LEFT, width);
    }

    // Splits a line that is too wide at the space nearest its middle.
    function wrap(dc as Graphics.Dc, value as String, width) as Array {
        if (dc.getTextWidthInPixels(value, Draw.font(value, 16, false)) <= width) {
            return [value];
        }
        value = Text.shorten(value);
        if (dc.getTextWidthInPixels(value, Draw.font(value, 16, false)) <= width) {
            return [value];
        }
        var chars = value.toCharArray();
        var split = -1;
        for (var i = 0; i < chars.size(); i++) {
            if (chars[i] == ' ' && (split < 0 || (i - chars.size() / 2).abs() < (split - chars.size() / 2).abs())) {
                split = i;
            }
        }
        return split < 0 ? [value] : [value.substring(0, split), value.substring(split + 1, value.length())];
    }
}
