import QtQuick

// Six-row ASCII clock in the shaded box-drawing style of
// /home/tharunn/ascii.txt (figlet "ANSI Shadow"). Each glyph is padded to a
// fixed cell width so the line never jitters as the digits change.
Column {
    id: root

    property string fontfam: "Iosevka Nerd Font"
    property int pixelSize: 14
    property color color: "#fbf1c7"

    // Updated once per second; every text binding below depends on it.
    property var now: new Date()

    readonly property string stamp: {
        const date = root.now
        let hours = date.getHours()
        const suffix = hours >= 12 ? "PM" : "AM"

        hours = hours % 12
        if (hours === 0)
            hours = 12

        return root.pad(hours) + ":" + root.pad(date.getMinutes())
            + ":" + root.pad(date.getSeconds()) + " " + suffix
    }

    // Cells are padded on the right to a common advance so "1" and "0" occupy
    // the same width. Digit cells are 9 columns, ":" is 3, a space is 4, and
    // "A"/"P"/"M" are 9/9/11 columns respectively.
    readonly property var glyphs: ({
        "0": [" ██████╗ ", "██╔═████╗", "██║██╔██║", "████╔╝██║",
              "╚██████╔╝", " ╚═════╝ "],
        "1": [" ██╗     ", "███║     ", "╚██║     ", " ██║     ",
              " ██║     ", " ╚═╝     "],
        "2": ["██████╗  ", "╚════██╗ ", " █████╔╝ ", "██╔═══╝  ",
              "███████╗ ", "╚══════╝ "],
        "3": ["██████╗  ", "╚════██╗ ", " █████╔╝ ", " ╚═══██╗ ",
              "██████╔╝ ", "╚═════╝  "],
        "4": ["██╗  ██╗ ", "██║  ██║ ", "███████║ ", "╚════██║ ",
              "     ██║ ", "     ╚═╝ "],
        "5": ["███████╗ ", "██╔════╝ ", "███████╗ ", "╚════██║ ",
              "███████║ ", "╚══════╝ "],
        "6": [" ██████╗ ", "██╔════╝ ", "███████╗ ", "██╔═══██╗",
              "╚██████╔╝", " ╚═════╝ "],
        "7": ["███████╗ ", "╚════██║ ", "    ██╔╝ ", "   ██╔╝  ",
              "   ██║   ", "   ╚═╝   "],
        "8": [" █████╗  ", "██╔══██╗ ", "╚█████╔╝ ", "██╔══██╗ ",
              "╚█████╔╝ ", " ╚════╝  "],
        "9": [" █████╗  ", "██╔══██╗ ", "╚██████║ ", " ╚═══██║ ",
              " █████╔╝ ", " ╚════╝  "],
        ":": ["   ", "██╗", "╚═╝", "██╗", "╚═╝", "   "],
        " ": ["    ", "    ", "    ", "    ", "    ", "    "],
        "A": [" █████╗  ", "██╔══██╗ ", "███████║ ", "██╔══██║ ",
              "██║  ██║ ", "╚═╝  ╚═╝ "],
        "P": ["██████╗  ", "██╔══██╗ ", "██████╔╝ ", "██╔═══╝  ",
              "██║      ", "╚═╝      "],
        "M": ["███╗   ███╗", "████╗ ████║", "██╔████╔██║",
              "██║╚██╔╝██║", "██║ ╚═╝ ██║", "╚═╝     ╚═╝"]
    })

    width: childrenRect.width
    height: childrenRect.height
    spacing: 0

    function pad(value) {
        return value < 10 ? "0" + value : "" + value
    }

    function lineFor(row) {
        let line = ""

        for (let i = 0; i < root.stamp.length; i++) {
            const glyph = root.glyphs[root.stamp[i]] || root.glyphs[" "]
            line += glyph[row]
        }

        return line
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    Repeater {
        model: 6

        delegate: Text {
            required property int index

            text: root.lineFor(index)
            color: root.color
            font.family: root.fontfam
            font.pixelSize: root.pixelSize
            font.bold: true
            font.letterSpacing: 0
            lineHeight: root.pixelSize
            lineHeightMode: Text.FixedHeight
            renderType: Text.QtRendering
            textFormat: Text.PlainText
        }
    }
}
