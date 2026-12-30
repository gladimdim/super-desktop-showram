import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "ram.js" as R

// Settings → Plugins → ShowRam options page.
Item {
    id: root

    readonly property color textSoft: R.soft(sd.theme, 0.3)
    readonly property string potionStyle: sd.values.potionStyle || "auto"
    readonly property string labelFormat: sd.values.labelFormat || "gb"
    readonly property string fillDirection: sd.values.fillDirection || "vertical"

    GridLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 4
        columns: 2
        columnSpacing: 14
        rowSpacing: 12

        // 1. Vial color style
        Text {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 5
            text: "Potion color"
            color: sd.theme.foreground
            font.family: sd.theme.fontFamily
            font.pixelSize: 13
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: [
                    { id: "auto",    label: "Auto (Mana → Blood)" },
                    { id: "mana",    label: "Mana" },
                    { id: "blood",   label: "Blood" },
                    { id: "rejuv",   label: "Rejuv" },
                    { id: "emerald", label: "Emerald" },
                    { id: "theme",   label: "Theme" }
                ]
                delegate: Rectangle {
                    id: pChip
                    required property var modelData
                    readonly property bool active: root.potionStyle === modelData.id
                    width: pLabel.implicitWidth + 16
                    height: 28
                    radius: 7
                    color: active
                        ? sd.theme.accent
                        : (pArea.containsMouse ? Qt.alpha(sd.theme.accent, 0.22) : sd.theme.surface)
                    border.color: active ? sd.theme.accent : sd.theme.muted
                    border.width: 1

                    Text {
                        id: pLabel
                        anchors.centerIn: parent
                        text: pChip.modelData.label
                        color: pChip.active ? sd.theme.background : sd.theme.foreground
                        font.family: sd.theme.fontFamily
                        font.pixelSize: 12
                        font.bold: pChip.active
                    }
                    MouseArea {
                        id: pArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sd.setValue("potionStyle", pChip.modelData.id)
                    }
                }
            }
        }

        // 2. Compact label format
        Text {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 5
            text: "Inside label"
            color: sd.theme.foreground
            font.family: sd.theme.fontFamily
            font.pixelSize: 13
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: [
                    { id: "gb",  label: "24Gb (Rounded)" },
                    { id: "gb1", label: "24.2Gb (Decimal)" },
                    { id: "pct", label: "75% (Percent)" }
                ]
                delegate: Rectangle {
                    id: lChip
                    required property var modelData
                    readonly property bool active: root.labelFormat === modelData.id
                    width: lLabel.implicitWidth + 16
                    height: 28
                    radius: 7
                    color: active
                        ? sd.theme.accent
                        : (lArea.containsMouse ? Qt.alpha(sd.theme.accent, 0.22) : sd.theme.surface)
                    border.color: active ? sd.theme.accent : sd.theme.muted
                    border.width: 1

                    Text {
                        id: lLabel
                        anchors.centerIn: parent
                        text: lChip.modelData.label
                        color: lChip.active ? sd.theme.background : sd.theme.foreground
                        font.family: sd.theme.fontFamily
                        font.pixelSize: 12
                        font.bold: lChip.active
                    }
                    MouseArea {
                        id: lArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sd.setValue("labelFormat", lChip.modelData.id)
                    }
                }
            }
        }

        // 3. Fill direction
        Text {
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 5
            text: "Liquid fill"
            color: sd.theme.foreground
            font.family: sd.theme.fontFamily
            font.pixelSize: 13
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: [
                    { id: "vertical",   label: "Bottom to top (Diablo Orb)" },
                    { id: "horizontal", label: "Left to right (Bar)" }
                ]
                delegate: Rectangle {
                    id: dChip
                    required property var modelData
                    readonly property bool active: root.fillDirection === modelData.id
                    width: dLabel.implicitWidth + 16
                    height: 28
                    radius: 7
                    color: active
                        ? sd.theme.accent
                        : (dArea.containsMouse ? Qt.alpha(sd.theme.accent, 0.22) : sd.theme.surface)
                    border.color: active ? sd.theme.accent : sd.theme.muted
                    border.width: 1

                    Text {
                        id: dLabel
                        anchors.centerIn: parent
                        text: dChip.modelData.label
                        color: dChip.active ? sd.theme.background : sd.theme.foreground
                        font.family: sd.theme.fontFamily
                        font.pixelSize: 12
                        font.bold: dChip.active
                    }
                    MouseArea {
                        id: dArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: sd.setValue("fillDirection", dChip.modelData.id)
                    }
                }
            }
        }

        // 4. Update interval
        Text {
            Layout.alignment: Qt.AlignVCenter
            text: "Refresh (sec)"
            color: sd.theme.foreground
            font.family: sd.theme.fontFamily
            font.pixelSize: 13
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            SpinBox {
                objectName: "pollSpinBox"
                from: 1
                to: 30
                stepSize: 1
                value: Math.max(1, Math.min(30, Number(sd.values.pollSeconds) || 3))
                onValueModified: sd.setValue("pollSeconds", value)
            }

            Text {
                Layout.fillWidth: true
                text: "Polls /proc/meminfo while SUPER DESKTOP is shown."
                color: root.textSoft
                font.family: sd.theme.fontFamily
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }
}
