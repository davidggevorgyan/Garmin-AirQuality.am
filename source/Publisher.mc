import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

(:background)
module Publisher {
    // The watch face field: the main number, or "--" when the result is over 2 hours old.
    function value(result as Dictionary?, now as Number) {
        if (result == null || Calculator.isStale(result["oldest"], now)) {
            return "--";
        }
        return result["aqi"];
    }

    function publish() as Void {
        if (!(Toybox has :Complications)) {
            return;
        }
        // The watch face field is optional, so failing to update it mustn't close the app.
        try {
            Complications.updateComplication(0, {
                :value => value(Store.result(), Time.now().value()),
                :shortLabel => "AQI"
            });
        } catch (e) {
            System.println(e.getErrorMessage());
        }
    }
}
