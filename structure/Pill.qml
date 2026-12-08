import QtQuick
import QtQuick.Layouts
import "../themes"

Rectangle {
    id: root

    property string icon: ""
    property string label: ""

    property color textcolor: Gruvboxd.color13
    property color iconcolor: Gruvboxd.color13
    property color bordercolor: Gruvboxd.color13

    property int maxlabelwidth: 400
    property string fontfam: "Iosevka Nerd Font"

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 35
    radius: 0
    color: Gruvboxd.color03

    border.width: 3
    border.color: root.bordercolor

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 3

        Text {
            id: icontext

            font.family: root.fontfam
            font.pixelSize: 18
            font.bold: true

            text: root.icon
            color: root.iconcolor

            // An empty icon would still add the 3px row spacing.
            visible: root.icon !== ""
        }

        Text {
            id: labeltext

            font.family: root.fontfam
            font.pixelSize: 15
            font.bold: true

            text: root.label
            color: root.textcolor

            elide: Text.ElideRight
            Layout.maximumWidth: root.maxlabelwidth
            visible: root.label !== ""
        }
    }
}
