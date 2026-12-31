import Toybox.Lang;
import Toybox.Math;

(:background)
module StationFinder {
    const METRES_PER_DEGREE = 111195.0;

    function distanceMetres(lat1, lon1, lat2, lon2) as Float {
        var y = (lat2 - lat1) * METRES_PER_DEGREE;
        var x = (lon2 - lon1) * METRES_PER_DEGREE * Math.cos(Math.toRadians((lat1 + lat2) / 2.0));
        return Math.sqrt(x * x + y * y).toFloat();
    }

    // list is flat [id, lat, lon, ...]; returns up to max [id, metres] pairs, closest first.
    function nearest(list as Array, lat, lon, max as Number) as Array {
        var best = [];
        for (var i = 0; i + 2 < list.size(); i += 3) {
            var metres = distanceMetres(lat, lon, list[i + 1], list[i + 2]);
            var at = best.size();
            while (at > 0 && best[at - 1][1] > metres) {
                at--;
            }
            if (at < max) {
                best = best.slice(0, at).add([list[i], metres]).addAll(best.slice(at, null));
                if (best.size() > max) {
                    best = best.slice(0, max);
                }
            }
        }
        return best;
    }
}
