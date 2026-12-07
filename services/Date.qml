import QtQuick
import Quickshell
import Quickshell.Io

// Process {
//     id: root
//     property string date: ""


//     command: ["date", "+%d-%m-%Y"]
//     running: true

//     stdout: StdioCollector {
//         onStreamFinished: root.date = text.trim()
//     }
// }

Item{
    property string date: Qt.formatDateTime(clock.date, "dd-MM-yyyy")
    SystemClock{
        id: calender
        precision: SystemClock.Minutes
    }
}