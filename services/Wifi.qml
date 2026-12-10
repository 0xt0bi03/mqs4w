pragma Singleton

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import "../structure"
import "../themes"

// Reports the current throughput of the first wireless interface, using
// /proc/net/wireless to find the interface and /proc/net/dev for the counters.
// Also owns the floating wifi dropdown shown when the pill is clicked.
Singleton {
    id: root

    // Detected wireless interface, e.g. "wlo1".
    property string interfaceName: ""

    // True when a wireless interface exists, so the pill can hide itself.
    property bool available: false

    // Current combined receive + transmit throughput.
    property real bytesPerSecond: 0

    // Wifi icon.
    readonly property string icon: Icons.wifi

    // Human readable speed, e.g. "1.2 Mb/s".
    readonly property string speed: {
        const bits = bytesPerSecond * 8

        if (bits >= 1e9)
            return (bits / 1e9).toFixed(1) + " Gb/s"
        if (bits >= 1e6)
            return (bits / 1e6).toFixed(1) + " Mb/s"
        if (bits >= 1e3)
            return (bits / 1e3).toFixed(1) + " Kb/s"

        return bits.toFixed(1) + " b/s"
    }

    // Previous counters, used to calculate the rate between samples.
    property double lastRx: 0
    property double lastTx: 0
    property double lastSampleTime: 0

    // -- Dropdown -----------------------------------------------------------

    property string fontfam: "Iosevka Nerd Font"

    // Geometry, bound from shell.qml so the panel sits under the wifi pill.
    property int menuTopMargin: 35
    property int menuLeftMargin: 5

    // Network awaiting a password, and whether the password row is showing.
    property var pendingNetwork: null
    property bool passwordPromptVisible: false

    // True while a scan has been requested, used as refresh feedback.
    property bool scanning: false

    readonly property var wifiDevice: {
        const devices = Networking.devices.values

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].type === DeviceType.Wifi)
                return devices[i]
        }

        return null
    }

    readonly property var connectedNetwork: {
        const device = wifiDevice

        if (!device)
            return null

        const networks = device.networks.values
        let best = null

        for (let i = 0; i < networks.length; i++) {
            if (!networks[i].connected)
                continue

            if (!best || networks[i].signalStrength > best.signalStrength)
                best = networks[i]
        }

        return best
    }

    readonly property string connectedSsid: Networking.wifiEnabled
        ? (connectedNetwork ? connectedNetwork.name : "")
        : ""

    // Every other network, strongest first.
    readonly property var otherNetworks: {
        const device = wifiDevice

        if (!device || !Networking.wifiEnabled)
            return []

        const networks = device.networks.values
        const byName = ({})
        const result = []

        for (let i = 0; i < networks.length; i++) {
            const network = networks[i]

            if (network.connected)
                continue
            if (!network.name || network.name.length === 0)
                continue

            const previous = byName[network.name]

            if (!previous || network.signalStrength > previous.signalStrength)
                byName[network.name] = network
        }

        for (const name in byName)
            result.push(byName[name])

        result.sort(function(a, b) {
            return b.signalStrength - a.signalStrength
        })

        return result
    }

    function strengthIcon(strength) {
        if (strength >= 0.75)
            return Icons.wifiStrength4
        if (strength >= 0.5)
            return Icons.wifiStrength3
        if (strength >= 0.25)
            return Icons.wifiStrength2
        if (strength > 0)
            return Icons.wifiStrength1

        return Icons.wifiStrengthOff
    }

    function isSecured(network) {
        if (!network)
            return false

        return network.security !== WifiSecurityType.Open
            && network.security !== WifiSecurityType.Owe
            && network.security !== WifiSecurityType.Unknown
    }

    function isPsk(network) {
        if (!network)
            return false

        return network.security === WifiSecurityType.WpaPsk
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.Sae
    }

    function showMenu() {
        Popups.open("wifi")
    }

    function hideMenu() {
        Popups.close("wifi")
    }

    function toggleMenu() {
        Popups.toggle("wifi")
    }

    function setRadio(enabled) {
        if (Networking.wifiEnabled === enabled)
            return

        Networking.wifiEnabled = enabled

        if (enabled)
            startScan()
        else
            stopScan()
    }

    function startScan() {
        if (!menu.visible || !Networking.wifiEnabled)
            return

        scanning = true
        scanIndicatorTimer.restart()

        if (wifiDevice)
            wifiDevice.scannerEnabled = true
    }

    function stopScan() {
        scanning = false
        scanIndicatorTimer.stop()

        if (wifiDevice)
            wifiDevice.scannerEnabled = false
    }

    function refreshNetworks() {
        if (!Networking.wifiEnabled)
            return

        scanning = true
        scanIndicatorTimer.restart()

        const device = wifiDevice

        if (!device)
            return

        device.scannerEnabled = false
        scanRestartTimer.restart()
    }

    function handleNetworkClick(network) {
        if (!network || network.connected || network.stateChanging)
            return

        // Known and open networks can connect without further input.
        if (network.known
                || network.security === WifiSecurityType.Open
                || network.security === WifiSecurityType.Owe) {
            network.connect()
            return
        }

        // PSK networks get an inline password prompt.
        if (isPsk(network)) {
            pendingNetwork = network
            passwordPromptVisible = true
            passwordField.text = ""
            Qt.callLater(function() { passwordField.forceActiveFocus() })
            return
        }

        network.connect()
    }

    function submitPassword() {
        const network = pendingNetwork

        if (!network)
            return

        const psk = passwordField.text

        if (psk.length === 0)
            return

        pendingNetwork = null
        passwordPromptVisible = false
        network.connectWithPsk(psk)
        Qt.callLater(function() { frame.forceActiveFocus() })
    }

    function cancelPasswordPrompt() {
        pendingNetwork = null
        passwordPromptVisible = false
        Qt.callLater(function() { frame.forceActiveFocus() })
    }

    onWifiDeviceChanged: {
        if (menu.visible && Networking.wifiEnabled && wifiDevice)
            wifiDevice.scannerEnabled = true
    }

    Timer {
        id: scanRestartTimer
        interval: 250
        repeat: false

        onTriggered: {
            if (menu.visible && Networking.wifiEnabled && root.wifiDevice)
                root.wifiDevice.scannerEnabled = true
        }
    }

    Timer {
        id: scanIndicatorTimer
        interval: 1200
        repeat: false

        onTriggered: root.scanning = false
    }

    // Floating wifi panel, aligned under the wifi pill.
    PanelWindow {
        id: menu

        visible: Popups.current === "wifi"
        focusable: true
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: 200
        implicitHeight: 225

        anchors {
            top: true
            left: true
        }

        margins {
            top: root.menuTopMargin
            left: root.menuLeftMargin
        }

        // Close when the user clicks anywhere outside the popup or the bar.
        HyprlandFocusGrab {
            windows: Popups.barWindow ? [menu, Popups.barWindow] : [menu]
            active: menu.visible
            onCleared: root.hideMenu()
        }

        onVisibleChanged: {
            if (!visible) {
                root.passwordPromptVisible = false
                root.pendingNetwork = null
                root.stopScan()
                return
            }

            root.passwordPromptVisible = false
            root.pendingNetwork = null
            root.startScan()
            Qt.callLater(function() { frame.forceActiveFocus() })
        }

        Rectangle {
            id: frame

            anchors.fill: parent
            focus: true
            color: Gruvboxd.bg0_s
            border.width: 3
            border.color: Gruvboxd.purpleBright

            Shortcut {
                sequence: "Escape"
                onActivated: {
                    if (root.passwordPromptVisible)
                        root.cancelPasswordPrompt()
                    else
                        root.hideMenu()
                }
            }

            Item {
                id: content

                anchors.fill: parent
                anchors.margins: 6

                // -- Section 1: title, refresh, on/off ----------------------

                Item {
                    id: header

                    anchors.top: content.top
                    anchors.left: content.left
                    anchors.right: content.right
                    height: 34

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter

                        text: "wifi"
                        color: Gruvboxd.fg0
                        font.family: root.fontfam
                        font.pixelSize: 15
                        font.bold: true
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        Rectangle {
                            width: 22
                            height: 22
                            color: "transparent"
                            border.width: 1
                            border.color: Gruvboxd.purpleBright

                            Text {
                                anchors.centerIn: parent
                                text: Icons.refresh
                                color: root.scanning
                                    ? Gruvboxd.fg0
                                    : Gruvboxd.purpleBright
                                font.family: root.fontfam
                                font.pixelSize: 13
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.refreshNetworks()
                            }
                        }

                        Rectangle {
                            width: 60
                            height: 22
                            color: "transparent"
                            border.width: 1
                            border.color: Gruvboxd.purpleBright

                            Row {
                                anchors.fill: parent
                                anchors.margins: 1
                                spacing: 0

                                Rectangle {
                                    width: parent.width / 2
                                    height: parent.height
                                    color: !Networking.wifiEnabled
                                        ? Gruvboxd.purpleBright
                                        : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "off"
                                        color: !Networking.wifiEnabled
                                            ? Gruvboxd.bg0_s
                                            : Gruvboxd.fg0
                                        font.family: root.fontfam
                                        font.pixelSize: 10
                                        font.bold: true
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.setRadio(false)
                                    }
                                }

                                Rectangle {
                                    width: parent.width / 2
                                    height: parent.height
                                    color: Networking.wifiEnabled
                                        ? Gruvboxd.purpleBright
                                        : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "on"
                                        color: Networking.wifiEnabled
                                            ? Gruvboxd.bg0_s
                                            : Gruvboxd.fg0
                                        font.family: root.fontfam
                                        font.pixelSize: 10
                                        font.bold: true
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.setRadio(true)
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: headerDivider

                    anchors.top: header.bottom
                    anchors.left: content.left
                    anchors.right: content.right
                    height: 1
                    color: Gruvboxd.purpleBright
                }

                // -- Section 2: connected network --------------------------

                Item {
                    id: connectedSection

                    anchors.top: headerDivider.bottom
                    anchors.left: content.left
                    anchors.right: content.right
                    height: 44

                    Text {
                        id: connectedIcon

                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter

                        text: root.connectedNetwork
                            ? root.strengthIcon(root.connectedNetwork.signalStrength)
                            : Icons.wifi
                        color: Gruvboxd.purpleBright
                        font.family: root.fontfam
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Column {
                        anchors.left: connectedIcon.right
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0

                        Text {
                            text: "connected"
                            color: Gruvboxd.gray
                            font.family: root.fontfam
                            font.pixelSize: 9
                        }

                        Text {
                            width: parent.width
                            text: root.connectedSsid.length > 0
                                ? root.connectedSsid
                                : "not connected"
                            color: root.connectedSsid.length > 0
                                ? Gruvboxd.fg0
                                : Gruvboxd.gray
                            font.family: root.fontfam
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    id: connectedDivider

                    anchors.top: connectedSection.bottom
                    anchors.left: content.left
                    anchors.right: content.right
                    height: 1
                    color: Gruvboxd.purpleBright
                }

                // -- Section 3: other networks, strongest first -------------

                Item {
                    id: listArea

                    anchors.top: connectedDivider.bottom
                    anchors.left: content.left
                    anchors.right: content.right
                    anchors.bottom: content.bottom

                    ListView {
                        id: networkList

                        anchors.fill: parent
                        clip: true
                        spacing: 0
                        model: root.otherNetworks

                        delegate: Rectangle {
                            id: networkRow

                            required property var modelData
                            required property int index

                            width: networkList.width
                            height: 28
                            color: networkMouse.containsMouse
                                ? Gruvboxd.bg2
                                : "transparent"

                            Text {
                                id: networkIcon

                                anchors.left: parent.left
                                anchors.leftMargin: 3
                                anchors.verticalCenter: parent.verticalCenter

                                text: root.strengthIcon(networkRow.modelData.signalStrength)
                                color: Gruvboxd.purpleBright
                                font.family: root.fontfam
                                font.pixelSize: 15
                                font.bold: true
                            }

                            Text {
                                anchors.left: networkIcon.right
                                anchors.leftMargin: 5
                                anchors.right: parent.right
                                anchors.rightMargin: root.isSecured(networkRow.modelData)
                                    ? 20
                                    : 5
                                anchors.verticalCenter: parent.verticalCenter

                                text: networkRow.modelData.name
                                color: Gruvboxd.fg0
                                font.family: root.fontfam
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }

                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 5
                                anchors.verticalCenter: parent.verticalCenter

                                visible: root.isSecured(networkRow.modelData)
                                text: Icons.lock
                                color: Gruvboxd.gray
                                font.family: root.fontfam
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: networkMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.handleNetworkClick(networkRow.modelData)
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: networkList.count === 0

                        text: Networking.wifiEnabled ? "no networks" : "wifi is off"
                        color: Gruvboxd.gray
                        font.family: root.fontfam
                        font.pixelSize: 11
                    }
                }

                // -- Password prompt for unknown PSK networks ---------------

                Rectangle {
                    id: passwordOverlay

                    anchors.top: headerDivider.bottom
                    anchors.left: content.left
                    anchors.right: content.right
                    anchors.bottom: content.bottom
                    visible: root.passwordPromptVisible
                    color: Gruvboxd.bg0_s
                    z: 20

                    Column {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 5

                        Text {
                            text: "connect to"
                            color: Gruvboxd.gray
                            font.family: root.fontfam
                            font.pixelSize: 9
                        }

                        Text {
                            width: parent.width
                            text: root.pendingNetwork ? root.pendingNetwork.name : ""
                            color: Gruvboxd.fg0
                            font.family: root.fontfam
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        TextField {
                            id: passwordField

                            width: parent.width
                            height: 26

                            placeholderText: "password"
                            placeholderTextColor: Gruvboxd.gray
                            color: Gruvboxd.fg0
                            font.family: root.fontfam
                            font.pixelSize: 11
                            echoMode: TextInput.Password
                            selectByMouse: true

                            background: Rectangle {
                                color: Gruvboxd.bg0
                                border.width: 1
                                border.color: Gruvboxd.purpleBright
                            }

                            Keys.onReturnPressed: root.submitPassword()
                            Keys.onEnterPressed: root.submitPassword()
                        }

                        Row {
                            id: promptButtons

                            width: parent.width
                            spacing: 6

                            Rectangle {
                                width: (promptButtons.width - promptButtons.spacing) / 2
                                height: 22
                                color: "transparent"
                                border.width: 1
                                border.color: Gruvboxd.purpleBright

                                Text {
                                    anchors.centerIn: parent
                                    text: "cancel"
                                    color: Gruvboxd.fg0
                                    font.family: root.fontfam
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.cancelPasswordPrompt()
                                }
                            }

                            Rectangle {
                                width: (promptButtons.width - promptButtons.spacing) / 2
                                height: 22
                                color: Gruvboxd.purpleBright

                                Text {
                                    anchors.centerIn: parent
                                    text: "connect"
                                    color: Gruvboxd.bg0_s
                                    font.family: root.fontfam
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.submitPassword()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "wifi"

        function toggle(): void { root.toggleMenu() }
        function open(): void { root.showMenu() }
        function close(): void { root.hideMenu() }
        function refresh(): void { root.refreshNetworks() }
    }

    // Find a wireless interface.
    Process {
        id: interfaceReader

        command: ["cat", "/proc/net/wireless"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n")

                for (let i = 0; i < lines.length; i++) {
                    const match = lines[i].match(/^\s*([^:\s]+):/)

                    if (match) {
                        root.interfaceName = match[1]
                        root.available = true

                        if (!reader.running)
                            reader.running = true

                        return
                    }
                }

                root.available = false
            }
        }
    }

    // Read byte counters for the detected interface.
    Process {
        id: reader

        command: ["cat", "/proc/net/dev"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]
                    const colon = line.indexOf(":")

                    if (colon < 0)
                        continue

                    if (line.slice(0, colon).trim() !== root.interfaceName)
                        continue

                    const fields = line.slice(colon + 1).trim().split(/\s+/)

                    if (fields.length < 9)
                        return

                    const rx = parseInt(fields[0], 10)
                    const tx = parseInt(fields[8], 10)

                    if (isNaN(rx) || isNaN(tx))
                        return

                    const now = Date.now()

                    if (root.lastSampleTime > 0) {
                        const seconds = (now - root.lastSampleTime) / 1000
                        const delta = (rx - root.lastRx) + (tx - root.lastTx)

                        root.bytesPerSecond =
                            seconds > 0 && delta >= 0 ? delta / seconds : 0
                    }

                    root.lastRx = rx
                    root.lastTx = tx
                    root.lastSampleTime = now

                    return
                }

                // Interface vanished or the counters could not be read.
                root.bytesPerSecond = 0
            }
        }
    }

    // Sample once per second.
    Timer {
        interval: 1000
        repeat: true
        running: root.available

        onTriggered: {
            if (!reader.running)
                reader.running = true
        }
    }

    // Keep looking if there was no wireless interface at startup.
    Timer {
        interval: 5000
        repeat: true
        running: !root.available

        onTriggered: {
            if (!interfaceReader.running)
                interfaceReader.running = true
        }
    }

    Component.onCompleted: interfaceReader.running = true
}
