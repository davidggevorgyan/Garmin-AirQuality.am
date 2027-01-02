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
        return latin(text, size, bold);
    }

    (:vectorFonts)
    function latin(text as String, size as Number, bold as Boolean) {
        var faces = bold ? ["RobotoCondensedBold", "RobotoRegular"] : ["RobotoCondensedRegular", "RobotoRegular"];
        return Graphics.getVectorFont({ :face => faces, :size => size });
    }

    // Without scalable fonts, takes the biggest watch font that isn't taller than asked.
    (:systemFonts)
    function latin(text as String, size as Number, bold as Boolean) {
        var fonts = [Graphics.FONT_XTINY, Graphics.FONT_TINY, Graphics.FONT_SMALL,
            Graphics.FONT_MEDIUM, Graphics.FONT_LARGE];
        var tallest = size * 1.35;
        // The number fonts only have digits and a few signs, and carry more empty space.
        if (size >= scale(80)) {
            fonts = [Graphics.FONT_NUMBER_MILD, Graphics.FONT_NUMBER_MEDIUM,
                Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_THAI_HOT];
            tallest = size * 1.3;
        }
        var chosen = fonts[0];
        for (var i = 1; i < fonts.size(); i++) {
            if (Graphics.getFontHeight(fonts[i]) <= tallest) {
                chosen = fonts[i];
            }
        }
        return chosen;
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
        line(dc, scale(x), scale(y), value, scale(size), scale(size < 20 ? size : 20), bold, justify, scale(maxWidth));
    }

    // Like text, but in screen pixels.
    function line(dc as Graphics.Dc, x, y, value as String, pixels, smallest, bold as Boolean, justify, limit) as Void {
        var chosen = font(value, pixels, bold);
        if (dc.getTextWidthInPixels(value, chosen) > limit) {
            value = Text.shorten(value);
        }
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
        dc.drawText(x, y, chosen, value, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function centered(dc as Graphics.Dc, y, value as String, size, bold as Boolean, maxWidth) as Void {
        text(dc, 227, y, value, size, bold, Graphics.TEXT_JUSTIFY_CENTER, maxWidth);
    }
}
