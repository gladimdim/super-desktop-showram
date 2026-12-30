import QtQuick
import QtQuick.Layouts
import "ram.js" as R

// Memory inspector popup below the top-bar Diablo II RAM vessel:
// round Diablo II crystal orb, RAM/Cache/Swap breakdown, top 5 memory processes,
// and instant potion & label style switches.
Rectangle {
    id: root
    color: sd.theme.background
    radius: 12
    border.color: sd.theme.muted
    border.width: 1

    readonly property color textSoft: R.soft(sd.theme, 0.28)
    readonly property color textHint: R.soft(sd.theme, 0.44)
    readonly property color accentText: R.readable(sd.theme, ["accent", "blue", "cyan"], 4.5)
    readonly property color warnText: R.readable(sd.theme, ["yellow", "orange", "accent"], 4.5)
    readonly property color dangerText: R.readable(sd.theme, ["red", "orange", "magenta"], 4.5)

    property var liveStats: null
    property var liveProcs: []
    readonly property var mockStats: R.normalizeStats(sd.values.mockStats)
    readonly property var stats: root.mockStats || root.liveStats
    readonly property var procs: (sd.values.mockProcesses && sd.values.mockProcesses.length)
        ? sd.values.mockProcesses
        : root.liveProcs

    readonly property string labelFormat: sd.values.labelFormat || "gb"
    readonly property string potionStyle: sd.values.potionStyle || "auto"

    function refresh() {
        if (!root.mockStats) {
            sd.exec(["cat", "/proc/meminfo"], function(r) {
                if (r && r.code === 0 && r.stdout) {
                    var parsed = R.parseMeminfo(r.stdout)
                    root.liveStats = parsed
                    if (!(sd.values.mockProcesses && sd.values.mockProcesses.length)) {
                        refreshProcesses(parsed.totalKb)
                    }
                }
            })
        } else if (!(sd.values.mockProcesses && sd.values.mockProcesses.length)) {
            refreshProcesses(root.mockStats.totalKb)
        }
    }

    function refreshProcesses(totalKb) {
        sd.exec(["ps", "-eo", "rss=,comm="], function(r) {
            if (r && r.code === 0 && r.stdout) {
                root.liveProcs = R.parseTopProcesses(r.stdout, totalKb || 1, 5)
            }
        })
    }

    Component.onCompleted: root.refresh()

    Timer {
        interval: 3000
        running: sd.visible && !root.mockStats
        repeat: true
        onTriggered: root.refresh()
    }

    ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 10

        onImplicitHeightChanged: {
            if (implicitHeight > 0) {
                sd.call("popup.resize", {
                    surface: sd.surfaceId,
                    height: Math.min(520, Math.ceil(implicitHeight + 24))
                })
            }
        }

        // ── Hero Orb + Primary RAM summary ──────────────────────────────────
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            DiabloVessel {
                Layout.preferredWidth: 66
                Layout.preferredHeight: 66
                shape: "orb"
                ready: root.stats !== null
                ratio: root.stats ? root.stats.ratio : 0
                label: R.formatCompactLabel(root.stats, root.labelFormat)
                subLabel: root.stats && root.labelFormat !== "pct"
                    ? (Math.round(root.stats.ratio * 100) + "%")
                    : ""
                potionStyle: root.potionStyle
                fillDirection: "vertical"
                hovered: false
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "System Memory"
                        color: root.textHint
                        font.family: sd.theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        id: refreshPill
                        implicitWidth: refreshLabel.implicitWidth + 14
                        implicitHeight: 22
                        radius: 6
                        color: refreshArea.containsMouse ? sd.theme.accent : sd.theme.surface
                        border.color: sd.theme.muted
                        border.width: 1

                        Text {
                            id: refreshLabel
                            anchors.centerIn: parent
                            text: "Refresh"
                            color: refreshArea.containsMouse ? sd.theme.background : sd.theme.foreground
                            font.family: sd.theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }
                        MouseArea {
                            id: refreshArea
                            objectName: "refreshButton"
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.refresh()
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: root.stats
                        ? (R.formatReadableSize(root.stats.usedKb) + " / " + R.formatReadableSize(root.stats.totalKb))
                        : "Reading memory…"
                    color: sd.theme.foreground
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.stats
                        ? (R.formatReadableSize(root.stats.availKb) + " available · " + Math.round(root.stats.ratio * 100) + "% used")
                        : ""
                    color: root.stats && root.stats.ratio >= 0.88
                        ? root.dangerText
                        : (root.stats && root.stats.ratio >= 0.72 ? root.warnText : root.textSoft)
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: root.stats !== null
                    text: root.stats && root.stats.swapTotalKb > 0
                        ? ("Swap: " + R.formatReadableSize(root.stats.swapUsedKb) + " / " + R.formatReadableSize(root.stats.swapTotalKb)
                           + " (" + Math.round(root.stats.swapRatio * 100) + "%)")
                        : "Swap: none"
                    color: root.textHint
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        // ── Segmented RAM breakdown bar (Used vs Reclaimable Cache vs Free) ─
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            Rectangle {
                id: segTrack
                Layout.fillWidth: true
                Layout.preferredHeight: 8
                radius: 4
                color: sd.theme.surface
                clip: true

                Row {
                    anchors.fill: parent
                    Rectangle {
                        height: parent.height
                        width: root.stats ? Math.round(segTrack.width * root.stats.ratio) : 0
                        color: root.stats && root.stats.ratio >= 0.88
                            ? root.dangerText
                            : (root.stats && root.stats.ratio >= 0.72 ? root.warnText : sd.theme.accent)
                    }
                    Rectangle {
                        height: parent.height
                        width: root.stats
                            ? Math.max(0, Math.min(segTrack.width - Math.round(segTrack.width * root.stats.ratio),
                                                   Math.round(segTrack.width * root.stats.cacheRatio)))
                            : 0
                        color: Qt.alpha(sd.theme.foreground, 0.28)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Text {
                    text: "● Used " + (root.stats ? R.formatReadableSize(root.stats.usedKb) : "--")
                    color: root.accentText
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                }
                Text {
                    text: "● Cache " + (root.stats ? R.formatReadableSize(root.stats.cacheKb) : "--")
                    color: root.textSoft
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Free " + (root.stats ? R.formatReadableSize(root.stats.freeKb) : "--")
                    color: root.textHint
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: sd.theme.muted
        }

        // ── Top Memory Consumers ────────────────────────────────────────────
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Top Processes"
                color: root.textHint
                font.family: sd.theme.fontFamily
                font.pixelSize: 11
                font.bold: true
            }

            Repeater {
                model: root.procs
                delegate: ColumnLayout {
                    id: procRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            Layout.fillWidth: true
                            text: procRow.modelData.name
                            color: sd.theme.foreground
                            font.family: sd.theme.fontFamily
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Text {
                            text: procRow.modelData.label
                            color: root.textSoft
                            font.family: sd.theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 3
                        radius: 1.5
                        color: sd.theme.surface
                        Rectangle {
                            height: parent.height
                            radius: 1.5
                            width: Math.max(4, Math.round(parent.width * Math.min(1, (procRow.modelData.ratio || 0) * 2.2)))
                            color: Qt.alpha(sd.theme.accent, 0.8)
                        }
                    }
                }
            }

            Text {
                visible: root.procs.length === 0
                text: "No process data yet"
                color: root.textSoft
                font.family: sd.theme.fontFamily
                font.pixelSize: 12
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: sd.theme.muted
        }

        // ── Quick Potion Color & Label Switchers ────────────────────────────
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Vial"
                    Layout.preferredWidth: 38
                    color: root.textHint
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Repeater {
                    model: [
                        { id: "auto",  label: "Auto" },
                        { id: "mana",  label: "Mana" },
                        { id: "blood", label: "Blood" },
                        { id: "rejuv", label: "Rejuv" },
                        { id: "theme", label: "Theme" }
                    ]
                    delegate: Rectangle {
                        id: styleChip
                        required property var modelData
                        readonly property bool active: root.potionStyle === modelData.id
                        Layout.fillWidth: true
                        Layout.preferredHeight: 24
                        radius: 6
                        color: active
                            ? sd.theme.accent
                            : (styleChipArea.containsMouse ? Qt.alpha(sd.theme.accent, 0.22) : sd.theme.surface)
                        border.color: active ? sd.theme.accent : sd.theme.muted
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: styleChip.modelData.label
                            color: styleChip.active ? sd.theme.background : sd.theme.foreground
                            font.family: sd.theme.fontFamily
                            font.pixelSize: 11
                            font.bold: styleChip.active
                        }
                        MouseArea {
                            id: styleChipArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sd.setValue("potionStyle", styleChip.modelData.id)
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Label"
                    Layout.preferredWidth: 38
                    color: root.textHint
                    font.family: sd.theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                Repeater {
                    model: [
                        { id: "gb",  label: "24Gb" },
                        { id: "gb1", label: "24.2Gb" },
                        { id: "pct", label: "75%" }
                    ]
                    delegate: Rectangle {
                        id: fmtChip
                        required property var modelData
                        readonly property bool active: root.labelFormat === modelData.id
                        Layout.fillWidth: true
                        Layout.preferredHeight: 24
                        radius: 6
                        color: active
                            ? sd.theme.accent
                            : (fmtChipArea.containsMouse ? Qt.alpha(sd.theme.accent, 0.22) : sd.theme.surface)
                        border.color: active ? sd.theme.accent : sd.theme.muted
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: fmtChip.modelData.label
                            color: fmtChip.active ? sd.theme.background : sd.theme.foreground
                            font.family: sd.theme.fontFamily
                            font.pixelSize: 11
                            font.bold: fmtChip.active
                        }
                        MouseArea {
                            id: fmtChipArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sd.setValue("labelFormat", fmtChip.modelData.id)
                        }
                    }
                }
            }
        }
    }
}
