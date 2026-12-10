import QtQuick
import QtQuick.Layouts
import "../themes"

Rectangle {
    id: root

    property string icon: ""
    property string label: ""

    property color textcolor: Gruvboxd.fg0
    property color iconcolor: Gruvboxd.fg0
    property color bordercolor: Gruvboxd.fg0
    property color basecolor: Gruvboxd.bg0_s

    // Only pills that open something are marked clickable. Hovering one fills
    // it with its border colour and flips the foreground to the palette
    // background so the text stays readable.
    property bool clickable: false

    readonly property bool highlighted: clickable && hoverHandler.hovered

    property int maxlabelwidth: 400
    property string fontfam: "Iosevka Nerd Font"

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 35
    radius: 0
    color: root.highlighted ? root.bordercolor : root.basecolor

    border.width: 3
    border.color: root.bordercolor

    HoverHandler {
        id: hoverHandler
    }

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
            color: root.highlighted ? Gruvboxd.bg : root.iconcolor

            // An empty icon would still add the 3px row spacing.
            visible: root.icon !== ""
        }

        Text {
            id: labeltext

            font.family: root.fontfam
            font.pixelSize: 15
            font.bold: true

            text: root.label
            color: root.highlighted ? Gruvboxd.bg : root.textcolor

            elide: Text.ElideRight
            Layout.maximumWidth: root.maxlabelwidth
            visible: root.label !== ""
        }
    }
}
