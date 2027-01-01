// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// One reading: name, percentage in dots, a thin bar, and the temperature if there is one.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

ColumnLayout {
    id: meter
    required property string name
    required property string family // font of the number
    property var value
    property var degrees

    readonly property bool hasValue: value !== undefined && value !== null && !isNaN(value)
    readonly property bool hasDegrees: degrees !== undefined && degrees !== null && degrees > 0
    readonly property bool danger: (hasValue && value >= 95) || (hasDegrees && degrees >= 92)
    readonly property bool warm: (hasValue && value >= 80) || (hasDegrees && degrees >= 80)
    readonly property color tone: danger ? Kirigami.Theme.negativeTextColor : warm ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor

    // What is drawn; moves smoothly toward the real value
    property real fill: hasValue ? Math.max(0, Math.min(100, value)) : 0
    Behavior on fill { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }

    spacing: 0
    Accessible.role: Accessible.StaticText
    Accessible.name: name + " " + (hasValue ? Math.round(value) + "%" : "–")

    PC.Label {
        Layout.fillWidth: true
        text: meter.name
        font: Kirigami.Theme.smallFont
        opacity: 0.7
        elide: Text.ElideRight
    }
    Row {
        Layout.fillWidth: true
        Layout.preferredHeight: number.height
        spacing: 2
        Text {
            id: number
            height: Math.round(font.pixelSize * 1.1)
            verticalAlignment: Text.AlignVCenter
            text: meter.hasValue ? Math.round(meter.value) : "–"
            // Three digits have to fit too
            font { family: meter.family; pixelSize: Math.max(20, Math.round(Math.min(32, (meter.width - sign.width - 4) / (text.length > 2 ? 1.75 : 1.4)))); letterSpacing: 0 }
            color: Kirigami.Theme.textColor
        }
        PC.Label {
            id: sign
            visible: meter.hasValue
            anchors.baseline: number.baseline
            text: "%"
            opacity: 0.6
        }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: 3
        implicitHeight: 5
        radius: 2.5
        color: Qt.alpha(Kirigami.Theme.textColor, 0.14)
        Rectangle {
            width: meter.hasValue ? Math.max(height, parent.width * meter.fill / 100) : 0
            height: parent.height
            radius: parent.radius
            color: meter.tone
        }
    }
    PC.Label {
        Layout.topMargin: 5
        text: meter.hasDegrees ? Math.round(meter.degrees) + "°" : " " // the space keeps the four columns as tall
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }
}
