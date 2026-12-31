import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

(:background)
class Service extends System.ServiceDelegate {
    private var mRefresher;

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var here = Locator.lastKnown();
        if (here == null) {
            finish(null);
            return;
        }
        // Background runs are killed after 30 s.
        mRefresher = new Refresher(20000);
        mRefresher.start(here[0], here[1], Store.locale(), method(:finish));
    }

    function finish(result as Dictionary?) as Void {
        // Some watches without watch face fields (FR645, FR935) can't write storage from
        // the background, so there the app saves the result instead.
        if (!(Toybox has :Complications)) {
            Background.exit(result);
        }
        if (result != null) {
            Store.saveResult(result);
        }
        Publisher.publish();
        Background.exit(null);
    }
}
