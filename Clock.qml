import Quickshell
import QtQuick

Item{
    implicitHeight: clocktext.implicitHeight
    implicitWidth: clocktext.implicitWidth

    property string time: Qt.formatDateTime(clock.date, "hh:mm:ss AP")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // Text {
    //     id: clocktext
    //     text: Qt.formatDateTime(clock.date, "hh:mm:ss AP")
    // }
}

