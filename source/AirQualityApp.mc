import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class AirQualityApp extends Application.AppBase {
    var session;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        Background.registerForTemporalEvent(new Time.Duration(30 * 60));
        Publisher.publish();
        session = new Session();
        session.refresh();
        var view = new PagerView(session, null);
        return [view, new PagerDelegate(view, session)];
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new Service()];
    }

    function onBackgroundData(data) as Void {
        if (data != null) {
            Store.saveResult(data as Dictionary);
            WatchUi.requestUpdate();
        }
    }

    function onStop(state) as Void {
        if (session != null) {
            session.stop();
        }
    }
}
