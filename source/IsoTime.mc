import Toybox.Lang;
import Toybox.Time;

(:background)
module IsoTime {
    // Epoch seconds for "2026-12-31T08:05:38+04:00" (or "...Z"), null if it isn't one.
    function toEpoch(text) as Number? {
        if (!(text instanceof String) || text.length() < 20) {
            return null;
        }
        var year = number(text, 0, 4);
        var month = number(text, 5, 7);
        var day = number(text, 8, 10);
        var hour = number(text, 11, 13);
        var minute = number(text, 14, 16);
        var second = number(text, 17, 19);
        if (year == null || month == null || day == null || hour == null || minute == null || second == null) {
            return null;
        }
        var offset = 0;
        var zone = text.substring(text.length() - 6, text.length());
        var sign = zone.substring(0, 1);
        if (sign.equals("+") || sign.equals("-")) {
            var h = number(zone, 1, 3);
            var m = number(zone, 4, 6);
            if (h == null || m == null) {
                return null;
            }
            offset = (h * 3600 + m * 60) * (sign.equals("+") ? 1 : -1);
        }
        var utc = Time.Gregorian.moment({
            :year => year, :month => month, :day => day,
            :hour => hour, :minute => minute, :second => second
        });
        return utc.value() - offset;
    }

    function number(text as String, from as Number, to as Number) as Number? {
        return text.substring(from, to).toNumber();
    }
}
