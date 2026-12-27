pragma Singleton
import QtQuick
import Quickshell

Singleton {
    SystemClock {
        id: clock
        precision: secondsUsers > 0 ? SystemClock.Seconds : SystemClock.Minutes
    }
    property int secondsUsers: 0
    readonly property date date: clock.date
    readonly property bool twelveHourClock: {
        const pref = String(Config.desktop.services?.clockFormat ?? "auto").toLowerCase();
        if (pref === "auto" || pref === "0")
            return Qt.locale().timeFormat(Locale.ShortFormat).toLowerCase().includes("a");
        return pref === "twelvehour" || pref === "1";
    }
    function format(pattern) {
        return Qt.formatDateTime(clock.date, pattern);
    }
    readonly property string hourStr: format(twelveHourClock ? "hh A" : "hh").split(" ")[0]
    readonly property string minuteStr: format("mm")
    readonly property string amPmStr: format("AP")
}
