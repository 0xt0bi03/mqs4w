import QtQuick
import QtQuick.Layouts
import "themes"

Rectangle{
    id: root

    property string icon: ""
    property string label: ""
    property color textcolor: Gruvboxd.color13
    property color iconcolor: Gruvboxd.color13
    property int maxlabelwidth: 400
    // property string fontfam: "Iosevka Nerd Font Mono"
    // property string fontfam: "Iosevka Nerd Font"
    property string fontfam: "Iosevka Nerd Font"

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 35
    radius: 0
    color: "#32302f"

    border.width: 3
    border.color: iconcolor

    RowLayout{
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text{
            id: icontext
            font.family: root.fontfam
            font.pixelSize: 15
            text: root.icon
            color: root.iconcolor
            font.bold: true
        }

        Text {
            id: labeltext
            font.family: root.fontfam
            font.pixelSize: 15
            text: root.label
            color: root.textcolor
            font.bold: true

            elide: Text.ElideRight
            Layout.maximumWidth: root.maxlabelwidth
            visible: root.label !== ""
        }


    }
}