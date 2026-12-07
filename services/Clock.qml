import Quickshell
import QtQuick

Item{

    property string time: Qt.formatDateTime(clock.date, "hh:mm:ss AP")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}

