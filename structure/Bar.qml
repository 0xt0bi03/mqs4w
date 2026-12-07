import QtQuick
import Quickshell
import "../themes"


PanelWindow{
    id: panel
    
    property bool topanchor: true;
    property bool leftanchor: true;
    property bool rightanchor: true;
    anchors{
        top: topanchor; left: leftanchor; right: rightanchor;
    }

    property int imph: 35
    property int impw: 35
    implicitHeight: imph
    implicitWidth: impw

    property color bg: "#ffffff"
    color: bg
    
}