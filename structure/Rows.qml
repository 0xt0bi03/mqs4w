import QtQuick

Row {
    id: pillcontainer

    // left | center | right (any other value falls back to center)
    property string align: "center"
    property int edgeMargin: 5

    spacing: 6

    anchors {
        verticalCenter: parent.verticalCenter

        horizontalCenter: (align === "center" || (align !== "left" && align !== "right"))
            ? parent.horizontalCenter : undefined

        left: align === "left" ? parent.left : undefined
        leftMargin: edgeMargin

        right: align === "right" ? parent.right : undefined
        rightMargin: edgeMargin
    }
}
