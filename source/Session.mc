import Toybox.Lang;
import Toybox.Position;
import Toybox.WatchUi;

// Refreshing while the app is open: last known location first, then a fresh GPS fix.
class Session {
    // A fix closer than this to the location already used doesn't need new downloads.
    const MOVED_METRES = 200;

    private var mRefresher = new Refresher(null);
    private var mUsed as Array?;
    private var mPending as Array?;
    private var mLocale = "";
    private var mAwaitingFix = false;

    // Set when the last refresh got nothing.
    var failed = false;

    function isUpdating() as Boolean {
        return mRefresher.busy || (mAwaitingFix && mUsed == null);
    }

    function refresh() as Void {
        if (mRefresher.busy) {
            return;
        }
        failed = false;
        mUsed = null;
        mAwaitingFix = true;
        Position.enableLocationEvents(Position.LOCATION_ONE_SHOT, method(:onPosition));
        var here = Locator.lastKnown();
        if (here != null) {
            load(here);
        }
        WatchUi.requestUpdate();
    }

    function onPosition(info as Position.Info) as Void {
        var here = Locator.degrees(info.position);
        if (here == null || !mAwaitingFix) {
            return;
        }
        mAwaitingFix = false;
        if (mUsed == null || !mLocale.equals(Store.locale())
                || StationFinder.distanceMetres(mUsed[0], mUsed[1], here[0], here[1]) > MOVED_METRES) {
            load(here);
        }
    }

    // Used after a language change, to get station names in the new language.
    function reload() as Void {
        var here = mUsed != null ? mUsed : Locator.lastKnown();
        if (here == null) {
            refresh();
        } else {
            load(here);
        }
    }

    function stop() as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    private function load(here as Array) as Void {
        if (mRefresher.busy) {
            mPending = here;
            return;
        }
        mUsed = here;
        mLocale = Store.locale();
        mRefresher.start(here[0], here[1], mLocale, method(:onResult));
        WatchUi.requestUpdate();
    }

    function onResult(result as Dictionary?) as Void {
        if (result != null) {
            Store.saveResult(result);
            Publisher.publish();
        }
        failed = result == null;
        var next = mPending;
        mPending = null;
        if (next != null) {
            load(next);
        }
        WatchUi.requestUpdate();
    }
}
