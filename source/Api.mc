import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;

// The only place that makes web requests, so none can leave out the User-Agent.
(:background)
module Api {
    const VERSION = "1.1";

    const MODELS = {
        "006-B4565-00" => "fr970",
        "006-B4315-00" => "fr965",
        "006-B4534-00" => "fenix843mm",
        "006-B4536-00" => "fenix847mm",
        "006-B4775-00" => "fenix847mm",
        "006-B4532-00" => "fenix8solar47mm",
        "006-B4533-00" => "fenix8solar51mm",
        "006-B4776-00" => "fenix8solar51mm",
        "006-B4631-00" => "fenix8pro47mm",
        "006-B5133-00" => "fenix943mm",
        "006-B5134-00" => "fenix947mm",
        "006-B4952-00" => "fenix9pro43mm",
        "006-B4953-00" => "fenix9pro47mm",
        "006-B4954-00" => "fenix9pro51mm",
        "006-B4955-00" => "fenix9prosolar47mm",
        "006-B4956-00" => "fenix9prosolar51mm",
        "006-B4260-00" => "venu3",
        "006-B4261-00" => "venu3s"
    };

    function userAgent() as String {
        var part = System.getDeviceSettings().partNumber;
        var model = MODELS[part];
        return "GarminAirQuality/" + VERSION + " (Garmin Connect IQ watch app; " + (model == null ? part : model) + ")";
    }

    function station(locale as String, id as Number, callback as Method) as Void {
        var url = "https://airquality.am/" + locale + "/air-quality-app/v1/station/" + id + ".json";
        Communications.makeWebRequest(url, null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => { "User-Agent" => userAgent() },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback);
    }
}
