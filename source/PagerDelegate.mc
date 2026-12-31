import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class PagerDelegate extends WatchUi.BehaviorDelegate {
    private var mView;
    private var mSession;

    function initialize(view as PagerView, session) {
        BehaviorDelegate.initialize();
        mView = view;
        mSession = session;
    }

    function onNextPage() as Boolean {
        return turn(1);
    }

    function onPreviousPage() as Boolean {
        return turn(mView.pageCount() - 1);
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        if (mView.page == PAGE_NEARBY) {
            Menus.pushStations(mSession);
        } else {
            refresh();
        }
        return true;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        if (mView.page == PAGE_NEARBY) {
            var y = event.getCoordinates()[1] * 454 / System.getDeviceSettings().screenHeight;
            var result = Store.result();
            var row = y < ROW_TOP ? -1 : (y - ROW_TOP) / ROW_HEIGHT;
            if (result != null && row >= 0 && row < result["near"].size()) {
                var view = new PagerView(mSession, result["near"][row]);
                WatchUi.pushView(view, new PagerDelegate(view, mSession), WatchUi.SLIDE_LEFT);
            }
        } else {
            refresh();
        }
        return true;
    }

    function onMenu() as Boolean {
        Menus.pushMain(mSession);
        return true;
    }

    private function refresh() as Void {
        if (mView.page == PAGE_MAIN && mView.station == null) {
            mSession.refresh();
        }
    }

    private function turn(step as Number) as Boolean {
        mView.page = (mView.page + step) % mView.pageCount();
        WatchUi.requestUpdate();
        return true;
    }
}
