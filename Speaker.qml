
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

QtObject {
    id: root

    // Get the currently selected output device.
    readonly property var sink: Pipewire.defaultAudioSink

    // Check whether the audio device is ready.
    readonly property bool available:
        sink !== null && sink.ready && sink.audio !== null

    // Current volume as a percentage.
    readonly property int percentage:
        available ? Math.round(sink.audio.volume * 100) : 0

    // Check whether the speaker is muted.
    readonly property bool muted:
        available ? sink.audio.muted : true

    // Select an icon based on volume and mute state.
    readonly property string icon: {
        if (muted || percentage === 0)
            return "󰖁"
        else if (percentage <= 33)
            return "󰕿"
        else if (percentage <= 66)
            return "󰖀"
        else
            return "󰕾"
    }

    // Change the volume.
    function setVolume(value) {
        if (!available)
            return

        sink.audio.volume = Math.max(0, Math.min(1, value / 100))
        sink.audio.muted = false
    }

    // Increase volume by 5%.
    function increaseVolume() {
        setVolume(percentage + 5)
    }

    // Decrease volume by 5%.
    function decreaseVolume() {
        setVolume(percentage - 5)
    }

    // Toggle mute on/off.
    function toggleMute() {
        if (!available)
            return

        sink.audio.muted = !sink.audio.muted
    }

    // Track the default output device.
    PwObjectTracker {
        objects: [root.sink]
    }
}
