import QtQuick
import QtQuick.Layouts
import "../themes"

Rectangle{
    id: root

    property string icon: ""
    property string label: ""

    property color textcolor: Gruvboxd.color13
    property color iconcolor: Gruvboxd.color13
    property color bordercolor: Gruvboxd.color13
    
    property int maxlabelwidth: 400
    // property string fontfam: "Iosevka Nerd Font Mono"
    // property string fontfam: "Iosevka Nerd Font"
    property string fontfam: "Iosevka Nerd Font"

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 35
    radius: 0
    color: "#32302f"

    border.width: 3
    border.color: bordercolor

    RowLayout{
        id: row
        anchors.centerIn: parent
        spacing: 3

        Text{
            id: icontext
            
            font.family: root.fontfam
            font.pixelSize: 18
            
            text: root.icon
            font.bold: true
            
            color: root.iconcolor
        }

        Text {
            id: labeltext

            font.family: root.fontfam
            font.pixelSize: 15
            
            text: root.label
            font.bold: true
            
            color: root.textcolor

            elide: Text.ElideRight
            Layout.maximumWidth: root.maxlabelwidth
            visible: root.label !== ""
        }
    }
}