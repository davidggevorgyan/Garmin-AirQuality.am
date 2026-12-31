import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// All positions and sizes are given for a 454 px screen and scaled to the watch.
module Draw {
    function scale(value) as Number {
        return (value * System.getDeviceSettings().screenWidth / 454.0 + 0.5).toNumber();
    }

    function isArmenian(text as String) as Boolean {
        var chars = text.toCharArray();
        for (var i = 0; i < chars.size(); i++) {
            var code = chars[i].toNumber();
            if (code >= 0x531 && code <= 0x58F) {
                return true;
            }
        }
        return false;
    }

    function font(text as String, size as Number, bold as Boolean) {
        if (isArmenian(text)) {
            return armenian(size, bold);
        }
        var faces = bold ? ["RobotoCondensedBold", "RobotoRegular"] : ["RobotoCondensedRegular", "RobotoRegular"];
        return Graphics.getVectorFont({ :face => faces, :size => size });
    }

    (:vectorArmenian)
    function armenian(size as Number, bold as Boolean) {
        var face = bold ? "NotoSansArmenianBold" : "NotoSansArmenianRegular";
        return Graphics.getVectorFont({ :face => [face], :size => size });
    }

    (:bitmapArmenian)
    function armenian(size as Number, bold as Boolean) {
        if (size >= scale(38)) {
            return WatchUi.loadResource(Rez.Fonts.ArmenianLarge);
        }
        if (size >= scale(27)) {
            return WatchUi.loadResource(Rez.Fonts.ArmenianMedium);
        }
        return WatchUi.loadResource(Rez.Fonts.ArmenianSmall);
    }

    // Draws one line, vertically centred on y, shrunk and then cut to fit maxWidth.
    function text(dc as Graphics.Dc, x, y, value as String, size, bold as Boolean, justify, maxWidth) as Void {
        var pixels = scale(size);
        var smallest = scale(size < 20 ? size : 20);
        var limit = scale(maxWidth);
        var chosen = font(value, pixels, bold);
        while (pixels > smallest && dc.getTextWidthInPixels(value, chosen) > limit) {
            pixels -= 2;
            chosen = font(value, pixels, bold);
        }
        if (dc.getTextWidthInPixels(value, chosen) > limit) {
            while (value.length() > 1 && dc.getTextWidthInPixels(value + "…", chosen) > limit) {
                value = value.substring(0, value.length() - 1);
            }
            value += "…";
        }
        dc.drawText(scale(x), scale(y), chosen, value, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function centered(dc as Graphics.Dc, y, value as String, size, bold as Boolean, maxWidth) as Void {
        text(dc, 227, y, value, size, bold, Graphics.TEXT_JUSTIFY_CENTER, maxWidth);
    }
}
