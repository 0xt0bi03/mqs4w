import QtQuick
import Quickshell
import Quickshell.Io

Process{

    property string powerbutton: "󰐥"

    // command: ["systemctl", "poweroff"]
    running: true
    
    stdout: StdioCollector {
        onStreamFinished: {
            // console.log(this.text.trim())
        }
    }



}