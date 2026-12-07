
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

QtObject {
    id: root

    // Current default audio output.
    readonly property var sink: Pipewire.defaultAudioSink

    // Track the output device.
    PwObjectTracker {
        objects: [root.sink]
    }

    // Check whether the audio device is ready.
    readonly property bool available:
        sink !== null && sink.ready && sink.audio !== null

    // Read the actual volume without rounding.
    readonly property real rawVolume:
        available ? sink.audio.volume : 0.0

    // Display volume as an integer percentage.
    readonly property int percentage:
        Math.round(rawVolume * 100)

    // Mute state.
    readonly property bool muted:
        available ? sink.audio.muted : true

    // Configure volume increment.
    property real volumeStep: 20

    // Select speaker icon.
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

    // Set volume using a percentage.
    function setVolume(value) {
        if (!available) {
            console.log("Speaker: Audio device unavailable")
            return
        }

        let target = Math.max(0, Math.min(1, value / 100))

        console.log("Requested volume:", target * 100, "%")

        sink.audio.volume = target
        sink.audio.muted = false

        console.log("PipeWire volume now:", sink.audio.volume * 100, "%")
    }

    // Increase using the actual volume, not rounded percentage.
    function increaseVolume() {
        console.log("Increase step:", volumeStep)

        let nextVolume = rawVolume + (volumeStep / 100)
        setVolume(nextVolume * 100)
    }

    // Decrease using the actual volume.
    function decreaseVolume() {
        console.log("Decrease step:", volumeStep)

        let nextVolume = rawVolume - (volumeStep / 100)
        setVolume(nextVolume * 100)
    }

    // Toggle mute.
    function toggleMute() {
        if (!available)
            return

        sink.audio.muted = !sink.audio.muted
    }
}
