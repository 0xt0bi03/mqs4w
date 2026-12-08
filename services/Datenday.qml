// import QtQuick
// import Quickshell
// import Quickshell.Io

// Item{
//     property string date: Qt.formatDateTime(calender.date, "dd-MM-yyyy")
//     property string day: Qt.formatDateTime(day.date, "ddd")
//     SystemClock{
//         id: calender
//         precision: SystemClock.Minutes
//     }
//     SystemClock{
//         id: day
//         precision: SystemClock.Hours
//     }
// }

pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Current date, e.g. "08-12-2026".
    readonly property string date: Qt.formatDateTime(clock.date, "dd-MM-yyyy")

    // Short weekday name, e.g. "Tue".
    readonly property string day: Qt.formatDateTime(clock.date, "ddd")

    // One clock is enough: the date and weekday both roll over at midnight,
    // which is always a minute boundary.
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
