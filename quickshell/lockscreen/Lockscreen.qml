pragma Singleton

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"
import "../structure"
import "../themes"

// Fullscreen lockscreen. The current wallpaper is blurred behind a dark overlay,
// the time is drawn with a five-row block font, and the password field only
// shows the supplied Nerd Font glyphs. Authentication is delegated to `su`, so
// PAM decides whether the typed password is valid.
Singleton {
    id: root

    property string fontfam: "Iosevka Nerd Font"

    // The clock art is 84 half-width cells wide; pick an even size so each
    // cell lands on a whole pixel and the thin shadow lines stay crisp.
    readonly property int clockSize:
        Math.max(8, Math.floor((columnWidth - 40) / 84) * 2)

    // Lock state. `windowVisible` outlives `locked` so the fade-out can finish.
    property bool locked: false
    property bool windowVisible: false
    property bool revealed: false

    property bool authenticating: false
    property string errorText: ""

    // Wallpaper behind the lock screen, resolved from awww when locking.
    property string wallpaperPath: ""

    readonly property string userName:
        Quickshell.env("USER") !== "" ? Quickshell.env("USER")
                                      : Quickshell.env("LOGNAME")

    readonly property string wallpaperUrl: {
        if (root.wallpaperPath === "")
            return ""

        return "file://" + encodeURI(root.wallpaperPath)
            .replace(/#/g, "%23")
            .replace(/\?/g, "%3F")
    }

    // The typed password is replaced by these glyphs, cycling if necessary.
    readonly property var passwordIcons: [
        "\uf0c8", "\uf111", "\uf005", "\ue24f"
    ]

    // Width of one password glyph plus a small gap. The Nerd Font icons are
    // one em wide, so this keeps the row centred without a binding loop.
    readonly property int iconAdvance: 21

    readonly property int columnWidth:
        Math.min(660, Math.max(420, overlay.width - 100))

    function lock() {
        if (locked)
            return

        fadeOutTimer.stop()
        revealTimer.stop()

        if (authProcess.running)
            authProcess.running = false

        authTimeout.stop()
        authenticating = false
        locked = true
        windowVisible = true
        revealed = false
        errorText = ""
        passInput.text = ""

        Popups.closeAll()

        if (!wallpaperReader.running)
            wallpaperReader.running = true

        revealTimer.restart()
        focusTimer.restart()
    }

    function unlock() {
        if (!locked)
            return

        locked = false
        revealed = false
        authenticating = false
        errorText = ""
        passInput.text = ""
        authTimeout.stop()
        fadeOutTimer.restart()
    }

    function submit() {
        if (!locked || authenticating)
            return

        errorText = ""

        if (passInput.text.length === 0) {
            errorText = "no password found"
            passInput.forceActiveFocus()
            return
        }

        authenticating = true
        authProcess.running = true
        authTimeout.restart()
    }

    function poweroff() {
        runAction(["systemctl", "poweroff"])
    }

    function reboot() {
        runAction(["systemctl", "reboot"])
    }

    function runAction(command) {
        if (actionRunner.running)
            return

        actionRunner.command = command
        actionRunner.running = true
    }

    Timer {
        id: revealTimer
        interval: 30
        onTriggered: if (root.locked) root.revealed = true
    }

    // The layer surface gets keyboard focus as soon as it is mapped, but the
    // hidden input needs a few attempts before the scene graph agrees.
    Timer {
        id: focusTimer

        interval: 80
        repeat: true
        onTriggered: {
            if (!root.locked || passInput.activeFocus) {
                stop()
                return
            }

            passInput.forceActiveFocus()
        }
    }

    Timer {
        id: fadeOutTimer
        interval: 280
        onTriggered: if (!root.locked) root.windowVisible = false
    }

    Timer {
        id: authTimeout
        interval: 10000
        onTriggered: {
            if (!root.authenticating)
                return

            if (authProcess.running)
                authProcess.running = false

            root.authenticating = false
            root.errorText = "incorrect password"
            passInput.text = ""
            passInput.forceActiveFocus()
        }
    }

    Process {
        id: wallpaperReader

        command: ["awww", "query"]

        stdout: StdioCollector {
            onStreamFinished: {
                const match = this.text.match(/currently displaying: image: (.+)/)

                if (match)
                    root.wallpaperPath = match[1].trim()
            }
        }
    }

    Process {
        id: authProcess

        command: ["su", "-s", "/bin/sh", root.userName, "-c", "true"]
        stdinEnabled: true

        onStarted: {
            write(passInput.text + "\n")
        }

        onExited: (exitCode, exitStatus) => {
            authTimeout.stop()

            if (!root.authenticating)
                return

            root.authenticating = false

            if (exitCode === 0) {
                root.unlock()
                return
            }

            passInput.text = ""
            root.errorText = "incorrect password"
            passInput.forceActiveFocus()
        }
    }

    Process {
        id: actionRunner

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                root.errorText = "action failed"
        }
    }

    PanelWindow {
        id: overlay

        visible: root.windowVisible
        color: "transparent"
        focusable: true
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "lockscreen"

        Item {
            id: surface

            anchors.fill: parent
            opacity: root.revealed ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 260
                    easing.type: Easing.OutCubic
                }
            }

            // Wallpaper + blur + darkening.
            Rectangle {
                anchors.fill: parent
                color: Gruvboxd.bg0_h
            }

            Image {
                id: wallpaper

                anchors.fill: parent
                source: root.wallpaperUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                smooth: true
            }

            MultiEffect {
                anchors.fill: parent
                source: wallpaper
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 0.8
                blurMax: 80
                saturation: 0.35
                brightness: -0.22
                contrast: 0.05
            }

            Rectangle {
                anchors.fill: parent
                color: Gruvboxd.bg0_h
                // color: "transparent"
                opacity: 0.72
            }

            // Thin frame around the whole screen, as in the reference.
            // Rectangle {
            //     anchors.fill: parent
            //     anchors.margins: 12
            //     color: "transparent"
            //     border.width: 0
            //     border.color: Gruvboxd.fg0
            //     opacity: 0.35
            // }

            // Clicking anywhere outside the password field keeps it focused.
            MouseArea {
                anchors.fill: parent
                onClicked: passInput.forceActiveFocus()
            }

            Column {
                id: center

                anchors.centerIn: parent
                width: root.columnWidth
                height: childrenRect.height
                spacing: 0

                Rectangle {
                    id: timePanel

                    width: root.columnWidth
                    height: 190
                    // color: Gruvboxd.bg0_s
                    color: "transparent"
                    border.width: 0
                    border.color: Gruvboxd.fg0

                    AsciiClock {
                        anchors.centerIn: parent
                        fontfam: root.fontfam
                        pixelSize: root.clockSize
                        color: Gruvboxd.fg0
                    }
                }

                Item {
                    width: 1
                    height: 34
                }

                Item {
                    width: root.columnWidth
                    height: 40

                    Rectangle {
                        id: passwordPanel

                        anchors.centerIn: parent
                        width: 250
                        height: 40
                        // color: Gruvboxd.bg0_s
                        color: "transparent"
                        border.width: 0
                        border.color: Gruvboxd.aquaBright
                        clip: true

                        Row {
                            id: passwordIconsRow

                            anchors.centerIn: parent
                            spacing: 0

                            // A fixed pool keeps existing glyphs alive so only
                            // the newly typed character plays the pop animation.
                            Repeater {
                                model: 32

                                delegate: Text {
                                    id: icon

                                    required property int index

                                    readonly property bool active:
                                        index < passInput.text.length

                                    text: root.passwordIcons[
                                        index % root.passwordIcons.length]
                                    visible: active
                                    width: active ? root.iconAdvance : 0
                                    height: 34
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    color: Gruvboxd.fg0
                                    font.family: root.fontfam
                                    font.pixelSize: 14
                                    font.bold: true
                                    transformOrigin: Item.Center
                                    scale: 0
                                    opacity: 0

                                    onActiveChanged: {
                                        if (!active)
                                            return

                                        scale = 0
                                        opacity = 0
                                        popAnimation.restart()
                                    }

                                    SequentialAnimation {
                                        id: popAnimation

                                        ParallelAnimation {
                                            NumberAnimation {
                                                target: icon
                                                property: "scale"
                                                from: 0.25
                                                to: 1.0
                                                duration: 200
                                                easing.type: Easing.OutBack
                                                easing.overshoot: 2.4
                                            }

                                            NumberAnimation {
                                                target: icon
                                                property: "opacity"
                                                from: 0.0
                                                to: 1.0
                                                duration: 120
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: passInput.text.length === 0
                            text: "|"
                            color: Gruvboxd.fg0
                            font.family: root.fontfam
                            font.pixelSize: 16
                            font.bold: true

                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation {
                                    to: 0.15
                                    duration: 550
                                    easing.type: Easing.InOutQuad
                                }
                                NumberAnimation {
                                    to: 1.0
                                    duration: 550
                                    easing.type: Easing.InOutQuad
                                }
                            }
                        }

                        TextInput {
                            id: passInput

                            anchors.fill: parent
                            opacity: 0
                            echoMode: TextInput.NoEcho
                            readOnly: root.authenticating
                            selectByMouse: false
                            cursorVisible: false
                            inputMethodHints:
                                Qt.ImhSensitiveData | Qt.ImhNoPredictiveText

                            onAccepted: root.submit()
                            onTextChanged: {
                                if (!root.authenticating)
                                    root.errorText = ""
                            }
                        }
                    }
                }

                Item {
                    width: 1
                    height: 8
                }

                Text {
                    width: root.columnWidth
                    height: 22
                    text: root.errorText
                    color: Gruvboxd.redBright
                    font.family: root.fontfam
                    font.pixelSize: 13
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Item {
                    width: 1
                    height: 14
                }

                Item {
                    width: root.columnWidth
                    height: 76

                    Row {
                        anchors.centerIn: parent
                        spacing: 46

                        LockButton {
                            icon: Icons.power
                            label: "poweroff"
                            fontfam: root.fontfam
                            onClicked: root.poweroff()
                        }

                        LockButton {
                            icon: Icons.reboot
                            label: "reboot"
                            fontfam: root.fontfam
                            onClicked: root.reboot()
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "lockscreen"

        function lock(): void { root.lock() }
        function isLocked(): bool { return root.locked }
    }
}
