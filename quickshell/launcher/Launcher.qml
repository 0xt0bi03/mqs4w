import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../services"
import "../themes"

// Floating application launcher / picker.
PanelWindow {
    id: root

    property string fontfam: "Iosevka Nerd Font"

    // All visible desktop entries, sorted alphabetically by name.
    readonly property var apps: {
        const source = DesktopEntries.applications.values
        const result = []

        for (let i = 0; i < source.length; i++) {
            const entry = source[i]

            if (entry.noDisplay || entry.name.length === 0)
                continue

            result.push(entry)
        }

        result.sort(function(a, b) {
            const an = a.name.toLowerCase()
            const bn = b.name.toLowerCase()
            return an < bn ? -1 : (an > bn ? 1 : 0)
        })

        return result
    }

    // Apps matching the current search text.
    readonly property var filteredApps: {
        const query = searchField.text.trim().toLowerCase()

        if (query.length === 0)
            return apps

        return apps.filter(function(entry) {
            return entry.name.toLowerCase().indexOf(query) !== -1
        })
    }

    implicitWidth: 500
    implicitHeight: 300
    visible: Popups.current === "launcher"
    focusable: true
    color: Gruvboxd.bg0_h

    function showLauncher() {
        Popups.open("launcher")
    }

    function hideLauncher() {
        Popups.close("launcher")
    }

    function toggleLauncher() {
        Popups.toggle("launcher")
    }

    function focusSearch() {
        if (root.visible)
            searchField.forceActiveFocus()
    }

    function resetSelection() {
        list.currentIndex = list.count > 0 ? 0 : -1
    }

    function moveSelection(delta) {
        if (!root.visible || list.count === 0)
            return

        let next

        if (list.currentIndex < 0)
            next = delta > 0 ? 0 : list.count - 1
        else {
            next = list.currentIndex + delta

            if (next < 0)
                next = list.count - 1
            else if (next >= list.count)
                next = 0
        }

        list.currentIndex = next
        list.positionViewAtIndex(next, ListView.Contain)
    }

    function launchCurrent() {
        if (!root.visible)
            return

        if (list.currentIndex < 0 || list.currentIndex >= list.count)
            return

        const entry = root.filteredApps[list.currentIndex]

        if (!entry)
            return

        entry.execute()
        root.hideLauncher()
    }

    onVisibleChanged: {
        if (!visible)
            return

        searchField.text = ""
        resetSelection()
        Qt.callLater(root.focusSearch)
        focusTimer.restart()
    }

    Timer {
        id: focusTimer
        interval: 30
        repeat: false
        onTriggered: root.focusSearch()
    }

    // Close when the user clicks anywhere outside the launcher or the bar.
    HyprlandFocusGrab {
        windows: Popups.barWindow ? [root, Popups.barWindow] : [root]
        active: root.visible
        onCleared: root.hideLauncher()
    }

    // Allow SUPER + Return to open/close the launcher through Quickshell IPC.
    IpcHandler {
        target: "launcher"

        function toggle() { root.toggleLauncher() }
        function open() { root.showLauncher() }
        function close() { root.hideLauncher() }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 3
        border.color: Gruvboxd.orangeBright

        // Window-level shortcuts so arrow keys work while the search field
        // keeps text focus (same pattern as the power dropdown).
        Shortcut {
            sequence: "Up"
            enabled: root.visible
            onActivated: root.moveSelection(-1)
        }

        Shortcut {
            sequence: "Down"
            enabled: root.visible
            onActivated: root.moveSelection(1)
        }

        Shortcut {
            sequence: "Return"
            enabled: root.visible
            onActivated: root.launchCurrent()
        }

        Shortcut {
            sequence: "Enter"
            enabled: root.visible
            onActivated: root.launchCurrent()
        }

        Shortcut {
            sequence: "Escape"
            enabled: root.visible
            onActivated: root.hideLauncher()
        }

        TextField {
            id: searchField

            focus: true

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 10
            }
            height: 38

            placeholderText: "Search apps..."
            placeholderTextColor: Gruvboxd.bg2
            color: Gruvboxd.fg
            font.family: root.fontfam
            font.pixelSize: 15
            selectByMouse: true

            background: Rectangle {
                color: Gruvboxd.bg0_h
                border.width: 0
                border.color: Gruvboxd.orangeBright
            }

            Keys.priority: Keys.BeforeItem
            Keys.onUpPressed: root.moveSelection(-1)
            Keys.onDownPressed: root.moveSelection(1)
            Keys.onEscapePressed: root.hideLauncher()
            onAccepted: root.launchCurrent()

            onTextChanged: root.resetSelection()
        }

        ListView {
            id: list

            anchors {
                top: searchField.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                leftMargin: 10
                rightMargin: 10
                topMargin: 8
                bottomMargin: 10
            }

            clip: true
            spacing: 2
            model: root.filteredApps
            boundsBehavior: Flickable.StopAtBounds

            onCountChanged: root.resetSelection()

            ScrollBar.vertical: ScrollBar {
                id: scrollBar
                policy: ScrollBar.AsNeeded

                contentItem: Rectangle {
                    implicitWidth: 4
                    color: Gruvboxd.orangeBright
                    opacity: scrollBar.pressed ? 1 : 0.6
                }

                background: Rectangle {
                    color: "transparent"
                }
            }

            delegate: Rectangle {
                id: entryRow

                required property var modelData
                required property int index

                width: list.width
                height: 32
                color: ListView.isCurrentItem ? Gruvboxd.bg2 : "transparent"

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 8
                        verticalCenter: parent.verticalCenter
                    }

                    width: parent.width - 16
                    text: entryRow.modelData.name
                    color: Gruvboxd.fg
                    font.family: root.fontfam
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        list.currentIndex = entryRow.index
                        root.launchCurrent()
                    }
                }
            }
        }
    }
}
