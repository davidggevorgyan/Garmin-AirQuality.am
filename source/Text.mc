import Toybox.Lang;
import Toybox.Time;

// Wording is chosen in the app, not by the watch language, so it lives in code.
module Text {
    const STRINGS = {
        "en" => {
            :oldReading => "OLD READING", :noData => "NO DATA", :checkGps => "Check GPS",
            :checkPhone => "Check phone and GPS", :updating => "Updating…", :nearby => "Nearby",
            :temp => "Temp", :humidity => "Humidity", :pressure => "Pressure", :wind => "Wind",
            :pm25 => "PM2.5", :pm10 => "PM10", :uv => "UV", :ugm3 => "µg/m³", :hpa => "hPa",
            :ms => "m/s", :km => "km", :refresh => "Refresh now", :language => "Language",
            :auto => "Automatic"
        },
        "ru" => {
            :oldReading => "УСТАРЕЛО", :noData => "НЕТ ДАННЫХ", :checkGps => "Проверьте GPS",
            :checkPhone => "Проверьте телефон и GPS", :updating => "Обновление…", :nearby => "Рядом",
            :temp => "Темп.", :humidity => "Влажность", :pressure => "Давление", :wind => "Ветер",
            :pm25 => "PM2.5", :pm10 => "PM10", :uv => "УФ", :ugm3 => "мкг/м³", :hpa => "гПа",
            :ms => "м/с", :km => "км", :refresh => "Обновить", :language => "Язык",
            :auto => "Автоматически"
        },
        "hy" => {
            :oldReading => "ՀԻՆ ՏՎՅԱԼ", :noData => "ՏՎՅԱԼ ՉԿԱ", :checkGps => "Ստուգեք GPS-ը",
            :checkPhone => "Ստուգեք հեռախոսը և GPS-ը", :updating => "Թարմացվում է…", :nearby => "Մոտակայքում",
            :temp => "Ջերմ.", :humidity => "Խոնավություն", :pressure => "Ճնշում", :wind => "Քամի",
            :pm25 => "PM2.5", :pm10 => "PM10", :uv => "ՈՒՄ", :ugm3 => "µg/m³", :hpa => "հՊա",
            :ms => "մ/վ", :km => "կմ", :refresh => "Թարմացնել", :language => "Լեզու",
            :auto => "Ավտոմատ"
        }
    };

    const CATEGORIES = {
        "en" => ["GOOD", "MODERATE", "UNHEALTHY FOR\nSENSITIVE GROUPS", "UNHEALTHY", "VERY UNHEALTHY",
            "HAZARDOUS"],
        "ru" => ["ХОРОШИЙ", "УМЕРЕННЫЙ", "ВРЕДНЫЙ ДЛЯ\nЧУВСТВИТЕЛЬНЫХ", "ВРЕДНЫЙ", "ОЧЕНЬ ВРЕДНЫЙ",
            "ОПАСНЫЙ"],
        "hy" => ["ԼԱՎ", "ՉԱՓԱՎՈՐ", "ԱՆԱՌՈՂՋ ԶԳԱՅՈՒՆ\nՄԱՐԴԿԱՆՑ ՀԱՄԱՐ", "ԱՆԱՌՈՂՋ", "ՇԱՏ ԱՆԱՌՈՂՋ",
            "ՎՏԱՆԳԱՎՈՐ"]
    };

    function get(key as Symbol) as String {
        return STRINGS[Store.locale()][key];
    }

    function category(index as Number) as String {
        return CATEGORIES[Store.locale()][index];
    }

    // "Street" takes too much room on a watch. Only the whole word is shortened.
    function shorten(value as String) as String {
        var words = [["Street", "Str."], ["street", "str."], ["Улица", "Ул."], ["улица", "ул."],
            ["փողոցի", "փ."], ["փողոց", "փ."]];
        for (var i = 0; i < words.size(); i++) {
            var at = value.find(words[i][0]);
            if (at == null) {
                continue;
            }
            var end = at + words[i][0].length();
            var after = end == value.length() ? " " : value.substring(end, end + 1);
            if (after.equals(" ") || after.equals(",")) {
                return value.substring(0, at) + words[i][1] + value.substring(end, value.length());
            }
        }
        return value;
    }

    // The longest category names come with a line break.
    function lines(value as String) as Array {
        var at = value.find("\n");
        return at == null ? [value] : [value.substring(0, at), value.substring(at + 1, value.length())];
    }

    function stations(count as Number) as String {
        var locale = Store.locale();
        if (locale.equals("hy")) {
            return count + " կայան";
        }
        if (locale.equals("ru")) {
            var one = count % 10 == 1 && count % 100 != 11;
            var few = count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 12 || count % 100 > 14);
            return count + (one ? " станция" : (few ? " станции" : " станций"));
        }
        return count + (count == 1 ? " station" : " stations");
    }

    function distance(metres) as String {
        var km = metres / 1000.0;
        if (km < 0.1) {
            km = 0.1;
        }
        var text = km.format("%.1f");
        if (!Store.locale().equals("en")) {
            var dot = text.find(".");
            text = text.substring(0, dot) + "," + text.substring(dot + 1, text.length());
        }
        return text + " " + get(:km);
    }

    function within(metres) as String {
        var prefix = { "en" => "within ", "ru" => "до ", "hy" => "մինչև " };
        return prefix[Store.locale()] + distance(metres);
    }

    function hoursAgo(seconds as Number) as String {
        var suffix = { "en" => " h ago", "ru" => " ч назад", "hy" => " ժ առաջ" };
        return (seconds / 3600) + suffix[Store.locale()];
    }

    function clock(epoch as Number) as String {
        var info = Time.Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        return info.hour.format("%02d") + ":" + info.min.format("%02d");
    }
}
