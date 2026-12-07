import QtQuick
import Quickshell


// PanelWindow{
//     id: bar
//     anchors{
//         top: true;
//         left: true;
//         right: true;
//     }
//     implicitHeight: 35
//     color: "transparent"
//     // color: "red"

//     Clock{
//         id: clockinstance
//     }
//     Battery{
//         id: batteryinstance
//     }
//     Speaker{
//         id:speakerinstance
//     }

//     Row{
//         id: pillcontainer

//         anchors.centerIn: parent
//         spacing: 6


//         Pill {
//             icon: "󰥔"
//             label: clockinstance.time
//             implicitHeight: bar.implicitHeight - 5
//         }
        
//     }

//     Row{
//         anchors{
//             right: parent.right
//             rightMargin: 5
//             verticalCenter: parent.verticalCenter
//         }
//         spacing: 6
        
//         Pill {
//             icon: "󰖩"
//             label: "wifiname"
//             implicitHeight: bar.implicitHeight - 5
//             border.color: Gruvboxd.color27
//             iconcolor: Gruvboxd.color27
//         }
//         Pill {
//             icon: "󰖩"
//             label: "wifiname"
//             implicitHeight: bar.implicitHeight - 5
//             border.color: Gruvboxd.color15
//             iconcolor: Gruvboxd.color15
//         }
//         Pill {
//             icon: "󰖩"
//             label: "wifiname"
//             implicitHeight: bar.implicitHeight - 5
//             border.color: Gruvboxd.color17
//             iconcolor: Gruvboxd.color17
//         }
//         Pill {
//             icon: batteryinstance.icon
//             label: batteryinstance.percentage+"%"
//             implicitHeight: bar.implicitHeight - 5
//             border.color: Gruvboxd.color19
//             iconcolor: Gruvboxd.color19
//         }

//         Pill {
//             icon: speakerinstance.icon
//             label: speakerinstance.percentage + "%"
//             visible: speakerinstance.available
//             implicitHeight: bar.implicitHeight - 5
//             border.color: Gruvboxd.color21
//             iconcolor: Gruvboxd.color21
//         }
//     }

// }

Bar{
    bg: "transparent"
}