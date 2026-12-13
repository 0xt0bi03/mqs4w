import QtQuick
import Quickshell

PanelWindow {
    id: panel

    // Which edges the bar is attached to.
    property bool topanchor: true
    property bool leftanchor: true
    property bool rightanchor: true

    anchors {
        top: panel.topanchor
        left: panel.leftanchor
        right: panel.rightanchor
    }

    // Default bar size. Height is what actually matters for a top bar.
    property int imph: 35
    property int impw: 35
    implicitHeight: panel.imph
    implicitWidth: panel.impw

    property color bg: "#ffffff"
    color: panel.bg
}
