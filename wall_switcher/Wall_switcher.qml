pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../services"
import "../structure"
import "../themes"

// Wallpaper picker backed by awww. Shows every image in the selected directory
// in a three column grid and applies the chosen image with a random transition.
Singleton {
    id: root

    property string fontfam: "Iosevka Nerd Font"

    // Directory currently shown in the grid.
    property string wallpaperDir: root.defaultDirectory

    // Image awww is currently displaying, when it can be detected.
    property string currentWallpaper: ""

    // Set when the user picks or types a directory so later queries don't
    // replace their choice.
    property bool userSelectedDirectory: false

    // True while the native folder dialog is open; the focus grab is disabled
    // during that time so the dialog can receive input.
    property bool browsing: false

    // Latest image requested while an awww command is still running.
    property string pendingWallpaper: ""

    readonly property var imageFilters: [
        "*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.bmp", "*.avif"
    ]

    readonly property string defaultDirectory: {
        const home = Quickshell.env("HOME")

        return home ? home + "/Pictures/Wallpapers" : ""
    }

    function openMenu() {
        currentReader.running = true
        Popups.open("wall_switcher")
    }

    function closeMenu() {
        Popups.close("wall_switcher")
    }

    function toggleMenu() {
        Popups.toggle("wall_switcher")
    }

    function browse() {
        if (folderPicker.running)
            return

        // A Qt FolderDialog cannot be parented to a Quickshell panel window,
        // so a small GTK helper provides the native directory chooser.
        folderPicker.command = [
            "python3", Quickshell.shellPath("wall_switcher/folder_picker.py")
        ]

        if (wallpaperDir !== "")
            folderPicker.command.push(wallpaperDir)

        browsing = true
        folderPicker.running = true
    }

    function directoryUrl(path) {
        if (path === "")
            return ""

        if (path.indexOf("file://") === 0)
            return path

        return "file://" + path
    }

    function pathFromUrl(url) {
        let path = url.toString()

        if (path.indexOf("file://") === 0)
            path = path.substring(7)

        try {
            return decodeURIComponent(path)
        } catch (error) {
            return path
        }
    }

    function parentDirectory(path) {
        const slash = path.lastIndexOf("/")

        return slash > 0 ? path.substring(0, slash) : path
    }

    function setDirectory(path, manual) {
        const clean = root.pathFromUrl(path.trim())

        if (clean === "")
            return

        wallpaperDir = clean

        if (manual === true)
            userSelectedDirectory = true

        pathInput.text = clean
        grid.currentIndex = -1
        Qt.callLater(root.syncSelection)

        if (menu.visible)
            Qt.callLater(function() { grid.forceActiveFocus() })
    }

    // Pick the current wallpaper out of the model, or fall back to the first
    // image when it isn't inside the shown directory.
    function syncSelection() {
        if (root.currentWallpaper !== "") {
            for (let i = 0; i < folderModel.count; ++i) {
                if (folderModel.get(i, "filePath") === root.currentWallpaper) {
                    grid.currentIndex = i
                    return
                }
            }
        }

        if (grid.currentIndex < 0 && folderModel.count > 0)
            grid.currentIndex = 0
    }

    function applyCurrent() {
        if (grid.currentIndex < 0 || grid.currentIndex >= folderModel.count)
            return

        const path = folderModel.get(grid.currentIndex, "filePath")

        if (path)
            root.applyWallpaper(path)
    }

    function applyWallpaper(path) {
        if (!path)
            return

        currentWallpaper = path

        // Never run two awww commands at once. Keep only the newest request.
        if (wallpaperSetter.running) {
            pendingWallpaper = path
            return
        }

        wallpaperSetter.command = [
            "awww", "img", path,
            "--transition-type", "random"
        ]
        wallpaperSetter.running = true
    }

    // Read the current wallpaper so the picker opens in its directory and
    // highlights it when possible.
    Process {
        id: currentReader

        command: ["awww", "query"]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/currently displaying: image: (.+)/)

                if (!match)
                    return

                root.currentWallpaper = match[1].trim()

                if (!root.userSelectedDirectory)
                    root.setDirectory(root.parentDirectory(root.currentWallpaper))
                else
                    root.syncSelection()
            }
        }
    }

    Process {
        id: wallpaperSetter

        onExited: (exitCode, exitStatus) => {
            if (root.pendingWallpaper !== "") {
                const next = root.pendingWallpaper
                root.pendingWallpaper = ""
                root.applyWallpaper(next)
            }
        }
    }

    // Floating wallpaper picker, centred on the screen.
    PanelWindow {
        id: menu

        visible: Popups.current === "wall_switcher"
        focusable: true
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: 600
        implicitHeight: 450

        anchors {
            top: true
            left: true
        }

        margins {
            top: Math.max(0, Math.round((menu.screen.height - 450) / 2))
            left: Math.max(0, Math.round((menu.screen.width - 600) / 2))
        }

        // Close when the user clicks anywhere outside the popup or the bar.
        HyprlandFocusGrab {
            windows: Popups.barWindow ? [menu, Popups.barWindow] : [menu]
            active: menu.visible && !root.browsing
            onCleared: {
                if (!root.browsing)
                    root.closeMenu()
            }
        }

        onVisibleChanged: {
            if (!visible) {
                browsing = false
                folderPicker.running = false
                return
            }

            pathInput.text = root.wallpaperDir
            Qt.callLater(function() { grid.forceActiveFocus() })
        }

        Rectangle {
            id: frame

            anchors.fill: parent
            color: Gruvboxd.bg0_s
            border.width: 3
            border.color: Gruvboxd.greenBright
            focus: true

            Rectangle {
                id: pathField

                x: 16
                y: 16
                width: 562 - searchButton.width - 10
                height: 44

                color: Gruvboxd.bg0_s
                border.width: 2
                border.color: Gruvboxd.greenBright

                TextInput {
                    id: pathInput

                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10

                    verticalAlignment: TextInput.AlignVCenter
                    color: Gruvboxd.fg0
                    selectionColor: Gruvboxd.greenBright
                    selectedTextColor: Gruvboxd.bg
                    font.family: root.fontfam
                    font.pixelSize: 15
                    clip: true
                    selectByMouse: true

                    onAccepted: root.setDirectory(text, true)
                }

                Text {
                    anchors.fill: pathInput
                    verticalAlignment: Text.AlignVCenter
                    text: "enter the directory path"
                    color: Gruvboxd.gray
                    font.family: root.fontfam
                    font.pixelSize: 15
                    visible: pathInput.text.length === 0 && !pathInput.activeFocus
                }
            }

            Rectangle {
                id: searchButton

                x: pathField.x + pathField.width + 10
                y: pathField.y
                width: 56
                height: pathField.height

                color: searchHover.hovered ? Gruvboxd.greenBright : Gruvboxd.bg0_s
                border.width: 3
                border.color: Gruvboxd.greenBright

                HoverHandler {
                    id: searchHover
                }

                Text {
                    anchors.centerIn: parent
                    text: Icons.search
                    font.family: root.fontfam
                    font.pixelSize: 20
                    font.bold: true
                    color: searchHover.hovered ? Gruvboxd.bg : Gruvboxd.fg0
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.browse()
                }
            }

            Rectangle {
                id: separator

                x: 16
                y: 72
                width: 562
                height: 1
                color: Gruvboxd.greenBright
                opacity: 0.5
            }

            GridView {
                id: grid

                x: 16
                y: 85
                width: 562
                height: 343

                clip: true
                focus: true
                cellWidth: Math.floor(width / 3)
                cellHeight: 108
                keyNavigationWraps: true
                currentIndex: -1

                model: FolderListModel {
                    id: folderModel

                    folder: root.wallpaperDir === "" ? "" : root.directoryUrl(root.wallpaperDir)
                    nameFilters: root.imageFilters
                    showDirs: false
                    showFiles: true
                    showHidden: false
                    sortField: FolderListModel.Name

                    onCountChanged: root.syncSelection()
                }

                Keys.onReturnPressed: root.applyCurrent()
                Keys.onEnterPressed: root.applyCurrent()
                Keys.onSpacePressed: root.applyCurrent()

                delegate: Item {
                    id: cell

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        id: card

                        anchors.fill: parent
                        anchors.margins: 4

                        color: Gruvboxd.bg0_s
                        border.width: (GridView.isCurrentItem || cellHover.hovered) ? 3 : 0
                        border.color: Gruvboxd.greenBright

                        Image {
                            anchors.fill: parent
                            anchors.margins: card.border.width + 1
                            source: root.directoryUrl(model.filePath)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize.width: 360
                            sourceSize.height: 200
                        }

                        HoverHandler {
                            id: cellHover
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            grid.currentIndex = index
                            grid.forceActiveFocus()
                            root.applyWallpaper(model.filePath)
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: grid
                width: grid.width - 40
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.wallpaperDir === ""
                    ? "choose a wallpaper directory"
                    : "no images in this directory"
                color: Gruvboxd.gray
                font.family: root.fontfam
                font.pixelSize: 15
                visible: grid.count === 0
            }

            Shortcut {
                sequence: "Escape"
                enabled: !root.browsing
                onActivated: root.closeMenu()
            }
        }
    }

    // Native directory chooser (see folder_picker.py). Prints the picked
    // directory on stdout; prints nothing when cancelled.
    Process {
        id: folderPicker

        stdout: StdioCollector {
            onStreamFinished: {
                const chosen = this.text.trim()

                root.browsing = false

                if (chosen !== "") {
                    root.setDirectory(chosen, true)
                    root.syncSelection()
                }

                if (menu.visible)
                    Qt.callLater(function() { grid.forceActiveFocus() })
            }
        }

        onExited: (exitCode, exitStatus) => {
            root.browsing = false

            if (menu.visible)
                Qt.callLater(function() { grid.forceActiveFocus() })
        }
    }

    IpcHandler {
        target: "wall_switcher"

        function toggle(): void { root.toggleMenu() }
        function open(): void { root.openMenu() }
        function close(): void { root.closeMenu() }
        function browse(): void { root.browse() }
    }

    Component.onCompleted: currentReader.running = true
}
