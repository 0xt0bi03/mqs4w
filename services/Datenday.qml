import QtQuick
import Quickshell
import Quickshell.Io

Item{
    property string date: Qt.formatDateTime(calender.date, "dd-MM-yyyy")
    property string day: Qt.formatDateTime(day.date, "ddd")
    SystemClock{
        id: calender
        precision: SystemClock.Minutes
    }
    SystemClock{
        id: day
        precision: SystemClock.Hours

    }
}