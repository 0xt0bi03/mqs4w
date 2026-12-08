// import Quickshell
// import QtQuick

// Item{

//     property string time: Qt.formatDateTime(clock.date, "hh:mm:ss AP")

//     SystemClock {
//         id: clock
//         precision: SystemClock.Seconds
//     }
// }


pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // Current time, e.g. "03:07:42 PM".
    readonly property string time: Qt.formatDateTime(clock.date, "hh:mm:ss AP")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
