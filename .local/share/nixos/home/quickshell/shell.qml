//@ pragma UseQApplication
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Io
import "BatteryLogic.js" as BatteryLogic

ShellRoot {
    id: root

    readonly property bool batteryEnabled: hostConfig.showBattery
    readonly property var batteryDevice: root.batteryEnabled ? UPower.displayDevice : null
    readonly property bool batteryPresent: root.batteryDevice !== null
        && root.batteryDevice.ready
        && root.batteryDevice.isLaptopBattery
        && root.batteryDevice.isPresent
    readonly property real batteryLevel: root.batteryPresent ? root.batteryDevice.percentage : 0
    readonly property int batteryState: root.batteryPresent ? root.batteryDevice.state : -1
    readonly property bool batteryCharging: root.batteryPresent
        && root.batteryState === UPowerDeviceState.Charging
    readonly property bool batteryLow: root.batteryPresent && BatteryLogic.isLow(root.batteryLevel)
    readonly property bool batteryAlertActive: root.batteryLow
        && root.batteryState === UPowerDeviceState.Discharging
    readonly property string batteryGlyph: BatteryLogic.glyph(root.batteryLevel, root.batteryCharging)

    function notifyLowBattery() {
        if (!root.batteryAlertActive) {
            return;
        }
        const percent = BatteryLogic.percentForAlert(root.batteryLevel);
        Quickshell.execDetached([
            "notify-send",
            "--app-name=Quickshell",
            "Battery low (" + percent + "%)",
            "Battery is at " + percent + "% while on battery."
        ]);
    }

    HostConfig {
        id: hostConfig
    }

    Timer {
        id: batteryAlertTimer
        interval: 300000
        repeat: true
        triggeredOnStart: true
        running: root.batteryAlertActive
        onTriggered: root.notifyLowBattery()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel

            property var modelData
            property string netKind: "disconnected"
            property string netIface: ""
            property string netLabel: "disconnected"
            property int volumePercent: 0
            property bool volumeMuted: false
            property bool volumeAvailable: false
            property string keyboardLayoutName: ""
            property int keyboardLayoutCount: 0
            property int keyboardLayoutIndex: 0
            readonly property bool keyboardRussian: keyboardLayoutName.indexOf("Russian") === 0
            readonly property string keyboardBadge: {
                const name = panel.keyboardLayoutName;
                if (panel.keyboardRussian) {
                    return "RU";
                }
                if (name.indexOf("English") === 0) {
                    return "EN";
                }
                return name.length >= 2 ? name.slice(0, 2).toUpperCase() : "--";
            }

            readonly property int workspaceSlots: hostConfig.workspaceSlots
            readonly property int workspaceVisibleSlots: hostConfig.workspaceVisibleSlots
            property var workspaceBlocks: ({})
            readonly property string screenName: panel.modelData && panel.modelData.name ? String(panel.modelData.name) : ""
            readonly property var panelMonitor: {
                const monitors = Hyprland.monitors.values;
                const name = panel.screenName;
                for (let i = 0; i < monitors.length; ++i) {
                    if (String(monitors[i].name) === name) {
                        return monitors[i];
                    }
                }
                return null;
            }
            readonly property int activeWorkspaceId: panel.panelMonitor && panel.panelMonitor.activeWorkspace ? panel.panelMonitor.activeWorkspace.id : -1
            readonly property int panelBlock: {
                var block = panel.workspaceBlocks[panel.screenName];
                if (block !== undefined) {
                    return block;
                }
                return panel.activeWorkspaceId > 0 ? Math.floor((panel.activeWorkspaceId - 1) / panel.workspaceSlots) : 0;
            }
            readonly property var occupiedWorkspaceIds: {
                const occupied = {};
                const firstId = panel.panelBlock * panel.workspaceSlots + 1;
                const lastId = firstId + panel.workspaceSlots - 1;
                const monitorName = panel.screenName;
                const workspaces = Hyprland.workspaces.values;
                for (let i = 0; i < workspaces.length; ++i) {
                    const workspace = workspaces[i];
                    if (!workspace || workspace.id < firstId || workspace.id > lastId) {
                        continue;
                    }
                    if (!workspace.monitor || String(workspace.monitor.name) !== monitorName) {
                        continue;
                    }
                    if (workspace.toplevels.values.length > 0) {
                        occupied[workspace.id] = true;
                    }
                }
                return occupied;
            }

            function readWorkspaceBlocks(text) {
                var raw = String(text || "");
                if (raw.trim().length === 0) {
                    return;
                }
                if (raw.charAt(raw.length - 1) !== "\n") {
                    var lastNewline = raw.lastIndexOf("\n");
                    raw = lastNewline >= 0 ? raw.slice(0, lastNewline + 1) : "";
                }
                var next = {};
                var usedBlocks = {};
                var usedIdentities = {};
                var usedConnectors = {};
                var count = 0;
                var lines = raw.split("\n");
                for (var i = 0; i < lines.length; ++i) {
                    var fields = lines[i].split("\t");
                    if (fields.length !== 3 || !/^[0-9]+$/.test(fields[0]) || fields[2] === "") {
                        continue;
                    }
                    var block = parseInt(fields[0], 10);
                    if (usedBlocks[block] || usedIdentities[fields[2]]
                        || (fields[1] !== "" && usedConnectors[fields[1]])) {
                        continue;
                    }
                    if (fields[1] !== "") {
                        next[fields[1]] = block;
                        usedConnectors[fields[1]] = true;
                    }
                    usedBlocks[block] = true;
                    usedIdentities[fields[2]] = true;
                    count += 1;
                }
                if (count > 0) {
                    panel.workspaceBlocks = next;
                }
            }

            readonly property color cBase: hostConfig.cBase
            readonly property color cMantle: hostConfig.cMantle
            readonly property color cSurface0: hostConfig.cSurface0
            readonly property color cSurface1: hostConfig.cSurface1
            readonly property color cText: hostConfig.cText
            readonly property color cSubtext: hostConfig.cSubtext
            readonly property color cOverlay: hostConfig.cOverlay
            readonly property color cBlue: hostConfig.cBlue
            readonly property color cGreen: hostConfig.cGreen
            readonly property color cRed: hostConfig.cRed
            readonly property color cPeach: hostConfig.cPeach
            readonly property color cMauve: hostConfig.cMauve

            function readNetworkStatus(text) {
                var line = String(text || "").split("\n")[0];
                var fields = line.split("\t");
                if (fields.length !== 3) {
                    panel.resetNetworkStatus();
                    return;
                }
                var kind = fields[0];
                var iface = fields[1];
                var label = fields[2];
                if (kind === "disconnected" && iface.length === 0) {
                    panel.resetNetworkStatus();
                    return;
                }
                if ((kind !== "wired" && kind !== "wifi") || iface.length === 0) {
                    panel.resetNetworkStatus();
                    return;
                }
                panel.netKind = kind;
                panel.netIface = iface;
                panel.netLabel = label.length > 0 ? label : (kind === "wired" ? "wired" : "Wi-Fi");
            }

            function resetNetworkStatus() {
                panel.netKind = "disconnected";
                panel.netIface = "";
                panel.netLabel = "disconnected";
            }

            function readKeyboardLayout(text) {
                try {
                    const devices = JSON.parse(String(text || ""));
                    const keyboards = Array.isArray(devices.keyboards) ? devices.keyboards : [];
                    let active = null;
                    for (let i = 0; i < keyboards.length; ++i) {
                        if (keyboards[i] && keyboards[i].main === true) {
                            active = keyboards[i];
                            break;
                        }
                    }
                    if (!active && keyboards.length > 0) {
                        active = keyboards[0];
                    }
                    panel.keyboardLayoutName = active && typeof active.active_keymap === "string" ? active.active_keymap : "";
                    const layouts = active && typeof active.layout === "string" && active.layout.length > 0 ? active.layout.split(",") : [];
                    panel.keyboardLayoutCount = layouts.length > 0 ? layouts.length : (panel.keyboardLayoutName.length > 0 ? 1 : 0);
                    panel.keyboardLayoutIndex = active && typeof active.active_layout_index === "number" ? active.active_layout_index : 0;
                } catch (error) {
                    panel.keyboardLayoutName = "";
                    panel.keyboardLayoutCount = 0;
                    panel.keyboardLayoutIndex = 0;
                }
            }

            function cycleKeyboardLayout() {
                if (panel.keyboardLayoutCount < 2) {
                    return;
                }
                const next = (panel.keyboardLayoutIndex + 1) % panel.keyboardLayoutCount;
                Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", String(next)]);
                keyboardLayoutRefreshDelay.restart();
            }

            readonly property bool netConnected: netKind === "wired" || netKind === "wifi"
            readonly property string netGlyph: netKind === "wired" ? "\uef09" : "\uf1eb"

            readonly property var btAdapter: Bluetooth.defaultAdapter
            readonly property bool btAvailable: btAdapter !== null && btAdapter !== undefined
            readonly property bool btEnabled: btAvailable ? btAdapter.enabled : false
            readonly property int btConnected: {
                const devices = Bluetooth.devices ? Bluetooth.devices.values : [];
                let count = 0;
                for (let i = 0; i < devices.length; ++i) {
                    if (devices[i].connected) {
                        count += 1;
                    }
                }
                return count;
            }
            readonly property string btLabel: {
                if (!panel.btAvailable) {
                    return "n/a";
                }
                if (!panel.btEnabled) {
                    return "off";
                }
                return panel.btConnected > 0 ? String(panel.btConnected) : "";
            }
            readonly property color btColor: {
                if (!panel.btAvailable) {
                    return panel.cOverlay;
                }
                if (panel.btAdapter.state === BluetoothAdapterState.Blocked) {
                    return panel.cRed;
                }
                if (!panel.btEnabled) {
                    return panel.cOverlay;
                }
                return panel.btConnected > 0 ? panel.cBlue : panel.cText;
            }

            readonly property string activeTitle: Hyprland.activeToplevel && Hyprland.activeToplevel.title ? Hyprland.activeToplevel.title : "Desktop"

            screen: modelData
            Component.onCompleted: {
                keyboardLayoutProcess.running = true;
            }
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 34
            exclusiveZone: 34
            color: panel.cBase
            aboveWindows: true
            focusable: false

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: panel.cSurface0
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    BarButton {
                        glyph: "\uf0c9"
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.cText
                        onActivated: Quickshell.execDetached(["uwsm", "app", "--", "fuzzel"])
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 18
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        Layout.alignment: Qt.AlignVCenter
                        color: panel.cSurface0
                    }

                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2

                        Repeater {
                            model: panel.workspaceSlots

                            Rectangle {
                                id: wsButton
                                required property int index

                                readonly property int slot: wsButton.index + 1
                                readonly property int wsId: panel.panelBlock * panel.workspaceSlots + wsButton.slot
                                readonly property bool focused: panel.activeWorkspaceId === wsButton.wsId
                                readonly property bool occupied: panel.occupiedWorkspaceIds[wsButton.wsId] === true
                                readonly property bool revealed: wsButton.slot <= panel.workspaceVisibleSlots || wsButton.occupied || wsButton.focused
                                readonly property bool hovered: wsArea.containsMouse

                                visible: wsButton.revealed
                                width: 26
                                height: 26
                                radius: 6
                                color: wsButton.focused ? panel.cBlue : (wsButton.hovered ? panel.cSurface0 : "transparent")

                                Behavior on color {
                                    ColorAnimation { duration: 120 }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: wsButton.slot === 10 ? "0" : String(wsButton.slot)
                                    color: wsButton.focused ? panel.cBase : (wsButton.occupied ? panel.cBlue : panel.cOverlay)
                                    font.family: "GeistMono Nerd Font"
                                    font.pixelSize: 12
                                    font.bold: wsButton.focused
                                }

                                MouseArea {
                                    id: wsArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        if (panel.screenName.length > 0) {
                                            Hyprland.dispatch('hl.dsp.focus({ monitor = "' + panel.screenName + '" })');
                                        }
                                        Hyprland.dispatch('hl.dsp.focus({ workspace = "' + wsButton.wsId + '" })');
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 18
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        Layout.alignment: Qt.AlignVCenter
                        color: panel.cSurface0
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.leftMargin: 4
                        Layout.alignment: Qt.AlignVCenter
                        text: panel.activeTitle
                        color: panel.cSubtext
                        font.family: "GeistMono Nerd Font"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    spacing: 4

                    Row {
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2
                        visible: SystemTray.items.values.length > 0

                        Repeater {
                            model: SystemTray.items

                            Item {
                                id: trayButton
                                required property SystemTrayItem modelData

                                readonly property bool hovered: trayMouse.containsMouse

                                width: 26
                                height: 26
                                visible: trayButton.modelData.status !== Status.Passive

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 6
                                    color: trayButton.hovered ? panel.cSurface0 : "transparent"

                                    Behavior on color {
                                        ColorAnimation { duration: 120 }
                                    }
                                }

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: 16
                                    source: trayButton.modelData.icon
                                }

                                MouseArea {
                                    id: trayMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                                    onClicked: (event) => {
                                        const item = trayButton.modelData;
                                        if (event.button === Qt.LeftButton) {
                                            if (item.onlyMenu && item.hasMenu) {
                                                trayMenu.open();
                                            } else {
                                                item.activate();
                                            }
                                        } else if (event.button === Qt.RightButton) {
                                            if (item.hasMenu) {
                                                if (trayMenu.visible) trayMenu.close();
                                                else trayMenu.open();
                                            }
                                        } else if (event.button === Qt.MiddleButton) {
                                            item.secondaryActivate();
                                        }
                                    }

                                    onWheel: (wheel) => {
                                        trayButton.modelData.scroll(wheel.angleDelta.y, false);
                                        wheel.accepted = true;
                                    }
                                }

                                QsMenuAnchor {
                                    id: trayMenu
                                    anchor.item: trayButton
                                    anchor.edges: Edges.Bottom | Edges.Left
                                    anchor.gravity: Edges.Bottom | Edges.Right
                                    anchor.adjustment: PopupAdjustment.FlipX | PopupAdjustment.SlideX
                                    menu: trayButton.modelData.menu
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 18
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        Layout.alignment: Qt.AlignVCenter
                        color: panel.cSurface0
                        visible: SystemTray.items.values.length > 0
                    }

                    BarButton {
                        glyph: panel.netGlyph
                        label: panel.netLabel
                        maxLabelWidth: 130
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.netConnected ? panel.cBlue : panel.cOverlay
                    }

                    BarButton {
                        glyph: "\uf293"
                        label: panel.btLabel
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.btColor
                        onActivated: Quickshell.execDetached(["adw-bluetooth"])
                        onSecondaryActivated: {
                            const adapter = Bluetooth.defaultAdapter;
                            if (adapter) {
                                adapter.enabled = !adapter.enabled;
                            }
                        }
                    }

                    BarButton {
                        visible: root.batteryPresent
                        glyph: root.batteryGlyph
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: root.batteryLow ? panel.cRed : (root.batteryCharging ? panel.cBlue : panel.cText)
                        interactive: false
                        Layout.preferredWidth: 30
                    }

                    BarButton {
                        glyph: panel.volumeMuted ? "\uf026" : (panel.volumePercent < 50 ? "\uf027" : "\uf028")
                        label: panel.volumeAvailable ? (panel.volumeMuted ? "muted" : panel.volumePercent + "%") : "--"
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.volumeMuted ? panel.cRed : panel.cText
                        onActivated: Quickshell.execDetached(["pwvucontrol"])
                        onSecondaryActivated: {
                            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
                            volumeRefreshDelay.restart();
                        }
                        onTertiaryActivated: {
                            Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
                            volumeRefreshDelay.restart();
                        }
                        onWheelScrolled: (delta) => {
                            if (!panel.volumeAvailable) {
                                return;
                            }
                            Quickshell.execDetached([
                                "wpctl",
                                "set-volume",
                                "-l",
                                "1.0",
                                "@DEFAULT_AUDIO_SINK@",
                                delta > 0 ? "5%+" : "5%-"
                            ]);
                            volumeRefreshDelay.restart();
                        }
                    }

                    BarButton {
                        label: panel.keyboardBadge
                        maxLabelWidth: 40
                        visible: panel.keyboardLayoutCount > 1
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.keyboardLayoutName.length === 0 ? panel.cOverlay : (panel.keyboardRussian ? panel.cBlue : panel.cText)
                        onActivated: panel.cycleKeyboardLayout()
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 18
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        Layout.alignment: Qt.AlignVCenter
                        color: panel.cSurface0
                    }

                    SystemClock {
                        id: clock
                        precision: SystemClock.Minutes
                    }

                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: panel.cText
                        font.family: "GeistMono Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Text {
                        Layout.alignment: Qt.AlignVCenter
                        text: Qt.formatDateTime(clock.date, "ddd dd MMM")
                        color: panel.cSubtext
                        font.family: "GeistMono Nerd Font"
                        font.pixelSize: 11
                    }

                    BarButton {
                        glyph: "\uf011"
                        activeColor: panel.cSurface1
                        hoverColor: panel.cSurface0
                        foreground: panel.cPeach
                        onActivated: Quickshell.execDetached(["desktop-power-menu"])
                    }
                }
            }

            Process {
                id: networkProcess
                command: ["desktop-network-status"]

                stdout: StdioCollector {
                    onStreamFinished: {
                        panel.readNetworkStatus(text);
                    }
                }
            }

            Timer {
                id: networkTimer
                interval: 5000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: {
                    if (!networkProcess.running) {
                        networkProcess.running = true;
                    }
                }
            }

            Process {
                id: volumeProcess
                command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

                stdout: StdioCollector {
                    onStreamFinished: {
                        const volumeMatch = text.match(/Volume:\s*([0-9.]+)/);
                        if (volumeMatch) {
                            panel.volumeAvailable = true;
                            panel.volumePercent = Math.round(parseFloat(volumeMatch[1]) * 100);
                            panel.volumeMuted = text.indexOf("[MUTED]") !== -1;
                        } else {
                            panel.volumeAvailable = false;
                            panel.volumePercent = 0;
                            panel.volumeMuted = false;
                        }
                    }
                }
            }

            Timer {
                id: volumeTimer
                interval: 2000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: {
                    if (!volumeProcess.running) {
                        volumeProcess.running = true;
                    }
                }
            }

            Process {
                id: keyboardLayoutProcess
                command: ["hyprctl", "-j", "devices"]

                stdout: StdioCollector {
                    onStreamFinished: {
                        panel.readKeyboardLayout(text);
                    }
                }
            }

            Timer {
                id: keyboardLayoutRefreshDelay
                interval: 150
                repeat: false
                onTriggered: {
                    if (!keyboardLayoutProcess.running) {
                        keyboardLayoutProcess.running = true;
                    }
                }
            }

            Timer {
                id: volumeRefreshDelay
                interval: 150
                repeat: false
                onTriggered: volumeTimer.restart()
            }

            FileView {
                path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/" + hostConfig.workspaceStateDirName + "/" + hostConfig.workspaceStateFileName
                watchChanges: true
                printErrors: false
                onFileChanged: reload()
                onLoaded: panel.readWorkspaceBlocks(text())
            }

            Connections {
                target: Hyprland
                function onRawEvent(event) {
                    var name = event ? String(event.name) : "";
                    if (name === "configreloaded" || name === "workspacev2" || name === "moveworkspacev2" || name === "changeworkspaceid" || name === "monitoradded" || name === "monitorremoved") {
                        Hyprland.refreshMonitors();
                        Hyprland.refreshWorkspaces();
                    }
                    if (name === "activelayout" || name === "configreloaded") {
                        keyboardLayoutRefreshDelay.restart();
                    }
                }
            }
        }
    }
}
