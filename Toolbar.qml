import QtQuick
import "ram.js" as R

// Top-bar Diablo II RAM vessel icon.
// Left-click: open/close detailed RAM & process breakdown popup.
// Right-click: cycle compact label format ("24Gb" → "24.2Gb" → "75%").
Item {
    id: root

    property var liveStats: null
    readonly property var mockStats: R.normalizeStats(sd.values.mockStats)
    readonly property var stats: root.mockStats || root.liveStats
    readonly property string labelFormat: sd.values.labelFormat || "gb"
    readonly property string potionStyle: sd.values.potionStyle || "auto"
    readonly property string fillDirection: sd.values.fillDirection || "vertical"
    readonly property int pollMs: Math.max(1, Math.min(30, Number(sd.values.pollSeconds) || 3)) * 1000

    function refresh() {
        if (root.mockStats) return
        sd.exec(["cat", "/proc/meminfo"], function(r) {
            if (r && r.code === 0 && r.stdout) {
                root.liveStats = R.parseMeminfo(r.stdout)
            }
        })
    }

    Component.onCompleted: root.refresh()

    Connections {
        target: sd
        function onVisibleChanged(visible) {
            if (visible) root.refresh()
        }
    }

    Timer {
        interval: root.pollMs
        running: sd.visible && !root.mockStats
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    DiabloVessel {
        anchors.fill: parent
        anchors.topMargin: 1
        anchors.bottomMargin: 1
        shape: "bar"
        ready: root.stats !== null
        ratio: root.stats ? root.stats.ratio : 0
        label: R.formatCompactLabel(root.stats, root.labelFormat)
        potionStyle: root.potionStyle
        fillDirection: root.fillDirection
        hovered: area.containsMouse
    }

    MouseArea {
        id: area
        objectName: "ramToolbarButton"
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                sd.setValue("labelFormat", R.nextLabelFormat(root.labelFormat))
                return
            }
            sd.call("popup.toggle", { surface: "details" })
        }
    }
}
