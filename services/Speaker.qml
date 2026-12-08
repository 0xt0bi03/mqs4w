pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../structure"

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
}
