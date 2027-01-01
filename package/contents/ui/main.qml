// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// Computer resources. Pauses when a maximized or full screen window covers the desktop.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.kwindowsystem
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery as Battery
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property int readInterval: 2000  // ms between readings
    readonly property bool live: ready && (KWindowSystem.showingDesktop || covering.covers === 0)

    // At startup the windows are not known yet: wait before reading
    property bool ready: false
    Timer { interval: 3000; running: true; onTriggered: root.ready = true }

    Plasmoid.backgroundHints: PlasmaCore.Types.StandardBackground
    preferredRepresentation: fullRepresentation

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.TasksModel { // visible windows on this desktop
        id: visibleWindows
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterMinimized: true
        filterByVirtualDesktop: true
        virtualDesktop: desktops.currentDesktop
    }
    Instantiator { // the ones that cover the screen: maximized or full screen (videos, games)
        id: covering
        model: visibleWindows
        delegate: QtObject {
            required property var model
            readonly property bool covers: model.IsMaximized === true || model.IsFullScreen === true
        }
        readonly property int covers: {
            let n = 0;
            for (let i = 0; i < count; i++) { const w = objectAt(i); if (w && w.covers) n++; }
            return n;
        }
    }

    component Reading: Sensors.Sensor { enabled: root.live && sensorId !== ""; updateRateLimit: root.readInterval }

    Reading { id: cpu; sensorId: "cpu/all/usage" }
    Reading { id: cpuT; sensorId: "cpu/all/averageTemperature" }
    Reading { id: ram; sensorId: "memory/physical/usedPercent" }
    Reading { id: disk; sensorId: "disk/all/usedPercent"; updateRateLimit: 30000 } // changes slowly

    // NVIDIA only when plugged in: reading it all the time keeps it from powering off and drains the battery
    Battery.BatteryControlModel { id: battery }
    Sensors.Sensor { id: gpu0; sensorId: "gpu/gpu0/name" }
    Sensors.Sensor { id: gpu1; sensorId: "gpu/gpu1/name" }
    readonly property int nvidia: [gpu0, gpu1].findIndex(g => /nvidia|geforce|rtx|gtx/i.test(String(g.value || "")))
    readonly property int other: [gpu0, gpu1].findIndex((g, i) => String(g.value || "") !== "" && i !== nvidia)
    // The names arrive one by one: with only one known, wait (root.ready) before saying that there is no other GPU
    readonly property int gpu: nvidia >= 0 && (battery.pluggedIn || (other < 0 && ready && !String(gpu1.value || ""))) ? nvidia : other
    // One pair for each GPU, turned on and off. A sensor that changes its sensorId keeps the old one subscribed
    component GpuReading: Sensors.Sensor {
        required property int index
        enabled: root.live && root.gpu === index
        updateRateLimit: root.readInterval
    }
    GpuReading { id: usage0; index: 0; sensorId: "gpu/gpu0/usage" }
    GpuReading { id: usage1; index: 1; sensorId: "gpu/gpu1/usage" }
    GpuReading { id: heat0; index: 0; sensorId: "gpu/gpu0/temperature" }
    GpuReading { id: heat1; index: 1; sensorId: "gpu/gpu1/temperature" }
    readonly property var gpuU: gpu === 0 ? usage0 : usage1
    readonly property var gpuT: gpu === 0 ? heat0 : heat1

    P5.DataSource {
        id: runner
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    FontLoader { id: numbers; source: Qt.resolvedUrl("../fonts/Outfit-Medium.ttf") }

    fullRepresentation: MouseArea {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: meters.implicitHeight
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: meters.implicitHeight
        Accessible.role: Accessible.Button
        Accessible.name: i18n("Open System Monitor")
        onClicked: runner.connectSource("plasma-systemmonitor")

        RowLayout {
            id: meters
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: Kirigami.Units.gridUnit
            uniformCellSizes: true
            component Column4: Meter { Layout.fillWidth: true; Layout.preferredWidth: 1; family: numbers.name }
            Column4 { name: i18n("CPU"); value: cpu.value; degrees: cpuT.value }
            Column4 { name: i18n("RAM"); value: ram.value }
            Column4 { name: i18n("GPU"); value: gpuU.value; degrees: gpuT.value }
            Column4 { name: i18n("Disk"); value: disk.value }
        }
    }
}
