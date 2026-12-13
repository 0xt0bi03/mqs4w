pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../structure"
import "../themes"

Singleton {
    id: root

    // Current default audio output.
    readonly property var sink: Pipewire.defaultAudioSink

    // PipeWire only fills in node data for objects that are being tracked.
    PwObjectTracker {
        objects: [root.sink]
    }

    // Whether the audio device is ready to be read from / written to.
    readonly property bool available:
        sink !== null && sink.ready && sink.audio !== null

    // Actual volume (0.0 - 1.0), without rounding.
    readonly property real rawVolume:
        available ? sink.audio.volume : 0.0

    // Volume as an integer percentage, for display.
    readonly property int percentage:
        Math.round(rawVolume * 100)

    // Mute state.
    readonly property bool muted:
        available ? sink.audio.muted : true

    // Volume step used by increaseVolume() / decreaseVolume(), in percentage points.
    property real volumeStep: 20

    // Geometry of the slider popup. shell.qml binds these so the panel sits
    // directly underneath the speaker pill.
    property int menuTopMargin: 35
    property int menuLeftMargin: 5
    property int menuWidth: 50

    function openMenu() { Popups.open("speaker") }
    function closeMenu() { Popups.close("speaker") }
    function toggleMenu() { Popups.toggle("speaker") }

    // Pick a speaker icon.
    readonly property string icon: {
        if (muted || percentage === 0)
            return Icons.volumeMuted
        else if (percentage <= 33)
            return Icons.volumeLow
        else if (percentage <= 66)
            return Icons.volumeMedium
        else
            return Icons.volumeHigh
    }

    // Set volume from a percentage (0-100) and unmute.
    function setVolume(value) {
        if (!available)
            return

        sink.audio.volume = Math.max(0, Math.min(1, value / 100))
        sink.audio.muted = false
    }

    // Step from the real volume, not the rounded percentage, so repeated
    // steps don't drift.
    function increaseVolume() {
        setVolume(rawVolume * 100 + volumeStep)
    }

    function decreaseVolume() {
        setVolume(rawVolume * 100 - volumeStep)
    }

    function toggleMute() {
        if (!available)
            return

        sink.audio.muted = !sink.audio.muted
    }

    // Floating vertical volume slider, aligned under the speaker pill.
    SliderPopup {
        id: menu

        visible: Popups.current === "speaker"
        extraWindow: Popups.barWindow
        accentColor: Gruvboxd.yellowBright
        value: root.percentage
        from: 0
        to: 100

        panelWidth: root.menuWidth
        menuTopMargin: root.menuTopMargin
        menuLeftMargin: root.menuLeftMargin

        onMoved: value => root.setVolume(value)
        onDismissed: root.closeMenu()
    }

    IpcHandler {
        target: "speaker"

        function toggle(): void { root.toggleMenu() }
        function open(): void { root.openMenu() }
        function close(): void { root.closeMenu() }
    }
}
