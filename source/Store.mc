import Toybox.Application;
import Toybox.Lang;
import Toybox.System;

(:background)
module Store {
    function result() as Dictionary? {
        return Application.Storage.getValue("result") as Dictionary?;
    }

    function saveResult(result as Dictionary) as Void {
        Application.Storage.setValue("result", result);
    }

    // "auto", "en", "ru" or "hy"
    function language() as String {
        var value = Application.Storage.getValue("language") as String?;
        return value == null ? "auto" : value;
    }

    function saveLanguage(language as String) as Void {
        Application.Storage.setValue("language", language);
    }

    // The language in use, which is also the API locale.
    function locale() as String {
        var chosen = language();
        if (!chosen.equals("auto")) {
            return chosen;
        }
        return System.getDeviceSettings().systemLanguage == System.LANGUAGE_RUS ? "ru" : "en";
    }
}
