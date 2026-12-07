import Quickshell
import QtQuick
import "../themes"

Row {
    id: pillcontainer

    // left|center|right
    property string align: "center"
    property int edgeMargin: 5

    spacing: 6

    anchors {
        verticalCenter: parent.verticalCenter

        horizontalCenter: align === "center" ? parent.horizontalCenter : undefined

        left: align === "left" ? parent.left : undefined
        leftMargin: edgeMargin

        right: align === "right" ? parent.right : undefined
        rightMargin: edgeMargin
    }
}