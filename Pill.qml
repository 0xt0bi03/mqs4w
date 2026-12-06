import QtQuick
import QtQuick.Layouts

Rectangle{
    id: root

    property string icon: ""
    property string label: ""
    property color iconcolor: "#fbf1c7"
    property int maxlabelwidth: 400

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 35
    radius: 0
    color: "#32302f"

    border.width: 2
    border.color: iconcolor

    RowLayout{
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text{
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
            text: root.icon
            color: root.iconcolor
        }

        Text {
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
            text: root.label
            color: root.iconcolor

            elide: Text.ElideRight
            Layout.maximumWidth: root.maxlabelwidth
            visible: root.label !== ""
        }


    }
}