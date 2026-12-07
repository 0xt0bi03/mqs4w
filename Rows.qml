// import QtQuick
// import Quickshell

// Row{
//     id: pillcontainer

//     // property bool ancs: true

//     // anchors.centerIn: ancs
//     spacing: 6
// }
//     // Pill {
//     //     icon: "󰥔"
//     //     label: clockinstance.time
//     //     implicitHeight: bar.implicitHeight - 5
//     // }


import QtQuick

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