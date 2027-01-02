import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Menu rows are drawn by the app so Armenian shows on watches that can't display it natively.
class Row extends WatchUi.CustomMenuItem {
    private var mText as String;

    function initialize(id, text as String) {
        CustomMenuItem.initialize(id, {});
        mText = text;
    }

    function draw(dc as Graphics.Dc) as Void {
        var color = isFocused() ? Graphics.COLOR_WHITE : 0xAAAAAA;
        // 1-bit screens have no grey, so the focused row is inverted there.
        if (Subscreen.window() != null) {
            color = isFocused() ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
            if (isFocused()) {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
                dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());
            }
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var font = Draw.font(mText, Draw.scale(isFocused() ? 36 : 30), isFocused());
        var label = mText;
        if (dc.getTextWidthInPixels(label, font) > dc.getWidth() * 0.8) {
            label = Text.shorten(label);
        }
        while (label.length() > 1 && dc.getTextWidthInPixels(label, font) > dc.getWidth() * 0.8) {
            label = label.substring(0, label.length() - 1);
        }
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, font, label,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

module Menus {
    function menu() as WatchUi.CustomMenu {
        return new WatchUi.CustomMenu(Draw.scale(90), Graphics.COLOR_BLACK, {});
    }

    function pushMain(session) as Void {
        var list = menu();
        list.addItem(new Row("refresh", Text.get(:refresh)));
        list.addItem(new Row("language", Text.get(:language)));
        WatchUi.pushView(list, new MainMenuDelegate(session), WatchUi.SLIDE_UP);
    }

    function pushLanguages(session) as Void {
        var list = menu();
        list.addItem(new Row("auto", Text.get(:auto)));
        list.addItem(new Row("en", "English"));
        list.addItem(new Row("ru", "Русский"));
        list.addItem(new Row("hy", "Հայերեն"));
        WatchUi.pushView(list, new LanguageDelegate(session), WatchUi.SLIDE_LEFT);
    }

    // Button way to pick a station; touch users tap the nearby row instead.
    function pushStations(session) as Void {
        var result = Store.result();
        if (result == null) {
            return;
        }
        var list = menu();
        for (var i = 0; i < result["near"].size(); i++) {
            list.addItem(new Row(i, result["near"][i]["aqi"] + " · " + result["near"][i]["name"]));
        }
        WatchUi.pushView(list, new StationMenuDelegate(session), WatchUi.SLIDE_UP);
    }
}

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var mSession;

    function initialize(session) {
        Menu2InputDelegate.initialize();
        mSession = session;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId().equals("language")) {
            Menus.pushLanguages(mSession);
        } else {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            mSession.refresh();
        }
    }
}

class LanguageDelegate extends WatchUi.Menu2InputDelegate {
    private var mSession;

    function initialize(session) {
        Menu2InputDelegate.initialize();
        mSession = session;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        Store.saveLanguage(item.getId() as String);
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        mSession.reload();
    }
}

class StationMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var mSession;

    function initialize(session) {
        Menu2InputDelegate.initialize();
        mSession = session;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var view = new PagerView(mSession, Store.result()["near"][item.getId() as Number]);
        WatchUi.switchToView(view, new PagerDelegate(view, mSession), WatchUi.SLIDE_LEFT);
    }
}
