import Toybox.Complications;
import Toybox.Lang;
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
        Complications.updateComplication(0, {
            :value => value(Store.result(), Time.now().value()),
            :shortLabel => "AQI"
        });
    }
}
