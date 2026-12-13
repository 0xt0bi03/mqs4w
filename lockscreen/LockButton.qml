import QtQuick
import "../themes"

// Square icon button with a small caption, used for poweroff and reboot.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property color accentColor: Gruvboxd.fg0
    property string fontfam: "Iosevka Nerd Font"

    signal clicked()

    implicitWidth: Math.max(button.width, caption.implicitWidth)
    implicitHeight: button.height + 7 + caption.implicitHeight

    Rectangle {
        id: button

        width: 48
        height: 48
        anchors.horizontalCenter: parent.horizontalCenter
        color: hover.hovered ? root.accentColor : "transparent"
        border.width: 2
        border.color: root.accentColor

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: hover.hovered ? Gruvboxd.bg0_s : root.accentColor
            font.family: root.fontfam
            font.pixelSize: 20
            font.bold: true
        }
    }

    Text {
        id: caption

        anchors {
            top: button.bottom
            topMargin: 7
            horizontalCenter: parent.horizontalCenter
        }

        text: root.label
        color: root.accentColor
        font.family: root.fontfam
        font.pixelSize: 12
        font.bold: true
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
