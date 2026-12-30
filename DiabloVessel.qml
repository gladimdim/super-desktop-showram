import QtQuick
import "ram.js" as R

// Diablo II-inspired forged glass vessel (compact top-bar capsule or circular orb)
// filled with glowing alchemical liquid and a fat crisp outlined label inside.
Item {
    id: root

    property real ratio: 0.0
    property string label: "--Gb"
    property string subLabel: ""
    property string shape: "bar"              // "bar" | "orb"
    property string potionStyle: "auto"       // "auto" | "mana" | "blood" | "rejuv" | "emerald" | "theme"
    property string fillDirection: "vertical" // "vertical" (Orb style) | "horizontal"
    property bool hovered: false
    property bool ready: false

    // Snap immediately on first real/mock reading so snapshots capture the exact level,
    // then animate smoothly when RAM changes live.
    property real displayRatio: 0.0
    property bool initialized: false

    function syncRatio() {
        if (!root.ready) return
        var clamped = Math.min(1, Math.max(0, root.ratio))
        if (!root.initialized) {
            root.initialized = true
            ratioAnim.enabled = false
            root.displayRatio = clamped
            ratioAnim.enabled = true
        } else {
            root.displayRatio = clamped
        }
    }

    onRatioChanged: syncRatio()
    onReadyChanged: syncRatio()
    Component.onCompleted: syncRatio()

    Behavior on displayRatio {
        id: ratioAnim
        enabled: false
        NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
    }

    readonly property var pal: R.vesselPalette(sd.theme, root.potionStyle, root.displayRatio, root.hovered)

    // Subtle wave motion only while hovered and overlay is visible (zero idle CPU).
    property real wavePhase: 0.6
    NumberAnimation on wavePhase {
        from: 0; to: Math.PI * 2
        duration: 1800
        loops: Animation.Infinite
        running: root.hovered && sd.visible
    }

    onDisplayRatioChanged: glass.requestPaint()
    onWavePhaseChanged: glass.requestPaint()
    onPalChanged: glass.requestPaint()
    onFillDirectionChanged: glass.requestPaint()
    onShapeChanged: glass.requestPaint()
    onWidthChanged: glass.requestPaint()
    onHeightChanged: glass.requestPaint()

    Canvas {
        id: glass
        anchors.fill: parent
        renderStrategy: Canvas.Immediate

        function roundedPath(ctx, x, y, w, h, r) {
            var rad = Math.max(0, Math.min(r, w / 2, h / 2))
            ctx.beginPath()
            ctx.moveTo(x + rad, y)
            ctx.arcTo(x + w, y, x + w, y + h, rad)
            ctx.arcTo(x + w, y + h, x, y + h, rad)
            ctx.arcTo(x, y + h, x, y, rad)
            ctx.arcTo(x, y, x + w, y, rad)
            ctx.closePath()
        }

        onPaint: {
            var ctx = getContext("2d")
            var w = width
            var h = height
            ctx.clearRect(0, 0, w, h)
            if (w < 10 || h < 10) return

            var p = root.pal
            var isOrb = root.shape === "orb"
            var pad = 1.0

            var vx, vy, vw, vh, vr
            if (isOrb) {
                var d = Math.min(w, h) - pad * 2
                vx = (w - d) / 2
                vy = (h - d) / 2
                vw = d
                vh = d
                vr = d / 2
            } else {
                vx = pad
                vy = pad
                vw = w - pad * 2
                vh = h - pad * 2
                vr = vh / 2
            }

            // 1. Outer forged dark iron border
            roundedPath(ctx, vx, vy, vw, vh, vr)
            ctx.fillStyle = p.outerBorder
            ctx.fill()

            // 2. Forged antique gold/bronze metallic bezel
            var rimInset = 1.0
            var rimGrad = ctx.createLinearGradient(0, vy, 0, vy + vh)
            rimGrad.addColorStop(0.0, p.rimLight)
            rimGrad.addColorStop(0.45, p.rimMid)
            rimGrad.addColorStop(0.85, p.rimDark)
            rimGrad.addColorStop(1.0, p.rimMid)
            roundedPath(ctx, vx + rimInset, vy + rimInset, vw - rimInset * 2, vh - rimInset * 2, vr - rimInset)
            ctx.fillStyle = rimGrad
            ctx.fill()

            // 3. Inner shadow groove separating metal bezel from blown glass
            var bezel = Math.max(2.2, Math.min(3.6, vh * 0.085))
            var gx = vx + bezel
            var gy = vy + bezel
            var gw = vw - bezel * 2
            var gh = vh - bezel * 2
            var gr = Math.max(3, vr - bezel)
            if (gw <= 4 || gh <= 4) return

            roundedPath(ctx, gx - 0.7, gy - 0.7, gw + 1.4, gh + 1.4, gr + 0.7)
            ctx.fillStyle = p.innerGroove
            ctx.fill()

            // 4. Blown dark obsidian glass interior (clipped)
            ctx.save()
            roundedPath(ctx, gx, gy, gw, gh, gr)
            ctx.clip()

            var voidGrad = ctx.createLinearGradient(0, gy, 0, gy + gh)
            voidGrad.addColorStop(0.0, p.voidTop)
            voidGrad.addColorStop(0.55, p.voidMid)
            voidGrad.addColorStop(1.0, p.voidBot)
            ctx.fillStyle = voidGrad
            ctx.fillRect(gx, gy, gw, gh)

            // 5. Glowing Diablo II liquid fill
            var lvl = Math.min(1, Math.max(0, root.displayRatio))
            if (lvl > 0.005) {
                if (root.fillDirection === "horizontal") {
                    var fw = gw * lvl
                    var hGrad = ctx.createLinearGradient(gx, gy, gx, gy + gh)
                    hGrad.addColorStop(0.0, p.liquidBright)
                    hGrad.addColorStop(0.45, p.liquidCore)
                    hGrad.addColorStop(0.85, p.liquidMid)
                    hGrad.addColorStop(1.0, p.liquidDeep)
                    ctx.fillStyle = hGrad
                    ctx.fillRect(gx, gy, fw, gh)

                    if (lvl < 0.985) {
                        ctx.beginPath()
                        ctx.moveTo(gx + fw, gy)
                        ctx.lineTo(gx + fw, gy + gh)
                        ctx.strokeStyle = p.meniscus
                        ctx.lineWidth = 1.6
                        ctx.stroke()
                    }
                } else {
                    // Authentic Diablo II bottom-to-top liquid vessel
                    var fh = gh * lvl
                    var topY = gy + gh - fh
                    var amp = (lvl > 0.03 && lvl < 0.97) ? Math.min(1.6, gh * 0.045) : 0.0
                    var steps = 20

                    ctx.beginPath()
                    ctx.moveTo(gx - 1, gy + gh + 2)
                    ctx.lineTo(gx - 1, topY)
                    for (var i = 0; i <= steps; i++) {
                        var t = i / steps
                        var wx = gx + t * gw
                        var wy = topY + Math.sin(t * Math.PI * 2.2 + root.wavePhase) * amp
                        ctx.lineTo(wx, wy)
                    }
                    ctx.lineTo(gx + gw + 1, gy + gh + 2)
                    ctx.closePath()

                    var vGrad = ctx.createLinearGradient(0, topY, 0, gy + gh)
                    vGrad.addColorStop(0.0, p.liquidBright)
                    vGrad.addColorStop(0.32, p.liquidMid)
                    vGrad.addColorStop(1.0, p.liquidDeep)
                    ctx.fillStyle = vGrad
                    ctx.fill()

                    // Inner radiant alchemical core glow
                    var coreY = Math.min(gy + gh - 3, topY + fh * 0.38)
                    var coreR = Math.max(gw * 0.45, gh * 0.55)
                    var radGrad = ctx.createRadialGradient(gx + gw * 0.5, coreY, 1, gx + gw * 0.5, coreY, coreR)
                    radGrad.addColorStop(0.0, Qt.alpha(p.liquidCore, 0.62))
                    radGrad.addColorStop(0.65, Qt.alpha(p.liquidBright, 0.16))
                    radGrad.addColorStop(1.0, "rgba(0,0,0,0)")
                    ctx.fillStyle = radGrad
                    ctx.fill()

                    // Subtle potion micro-bubbles inside the liquid
                    if (fh > 8) {
                        var bubbles = [
                            { x: 0.24, y: 0.68, r: 1.1 },
                            { x: 0.47, y: 0.82, r: 0.9 },
                            { x: 0.71, y: 0.58, r: 1.2 },
                            { x: 0.60, y: 0.34, r: 0.8 }
                        ]
                        ctx.fillStyle = Qt.alpha(p.meniscus, 0.30)
                        for (var b = 0; b < bubbles.length; b++) {
                            var bx = gx + gw * bubbles[b].x
                            var by = topY + fh * bubbles[b].y
                            if (by > topY + 2.5 && by < gy + gh - 2) {
                                ctx.beginPath()
                                ctx.arc(bx, by, bubbles[b].r, 0, Math.PI * 2)
                                ctx.fill()
                            }
                        }
                    }

                    // Luminous meniscus crest wave at the liquid surface
                    if (lvl > 0.025 && lvl < 0.985) {
                        ctx.beginPath()
                        for (var m = 0; m <= steps; m++) {
                            var mt = m / steps
                            var mx = gx + mt * gw
                            var my = topY + Math.sin(mt * Math.PI * 2.2 + root.wavePhase) * amp
                            if (m === 0) ctx.moveTo(mx, my)
                            else ctx.lineTo(mx, my)
                        }
                        ctx.strokeStyle = p.meniscus
                        ctx.lineWidth = Math.max(1.3, gh * 0.045)
                        ctx.stroke()
                    }
                }
            }

            // 6. Etched glass graduation ticks (25%, 50%, 75%)
            ctx.strokeStyle = "rgba(255, 255, 255, 0.17)"
            ctx.lineWidth = 1.0
            for (var q = 1; q <= 3; q++) {
                var ty = Math.round(gy + gh * (1 - q * 0.25)) + 0.5
                var tickLen = q === 2 ? Math.min(5, gw * 0.09) : Math.min(3.5, gw * 0.06)
                ctx.beginPath()
                ctx.moveTo(gx + 2, ty)
                ctx.lineTo(gx + 2 + tickLen, ty)
                ctx.moveTo(gx + gw - 2 - tickLen, ty)
                ctx.lineTo(gx + gw - 2, ty)
                ctx.stroke()
            }

            // 7. Curved blown-glass upper specular highlight
            var specH = gh * 0.44
            var specGrad = ctx.createLinearGradient(0, gy, 0, gy + specH)
            specGrad.addColorStop(0.0, "rgba(255, 255, 255, 0.30)")
            specGrad.addColorStop(0.55, "rgba(255, 255, 255, 0.08)")
            specGrad.addColorStop(1.0, "rgba(255, 255, 255, 0.0)")
            roundedPath(ctx, gx + 2, gy + 1.2, gw - 4, specH, Math.max(2, gr - 1.5))
            ctx.fillStyle = specGrad
            ctx.fill()

            // 8. Soft center contrast halo behind label so even a bright meniscus never hurts readability
            var cx = gx + gw * 0.5
            var cy = gy + gh * 0.5
            var haloR = Math.min(gw * 0.46, gh * 0.56)
            var haloGrad = ctx.createRadialGradient(cx, cy, 1, cx, cy, haloR)
            haloGrad.addColorStop(0.0, "rgba(5, 7, 12, 0.44)")
            haloGrad.addColorStop(0.75, "rgba(5, 7, 12, 0.18)")
            haloGrad.addColorStop(1.0, "rgba(5, 7, 12, 0.0)")
            ctx.fillStyle = haloGrad
            ctx.fillRect(gx, gy, gw, gh)

            // 9. Inner dark rim vignette where blown glass meets forged metal
            roundedPath(ctx, gx, gy, gw, gh, gr)
            ctx.strokeStyle = "rgba(0, 0, 0, 0.58)"
            ctx.lineWidth = 1.4
            ctx.stroke()

            ctx.restore()

            // 10. Forged gothic Diablo II collar arcs & rivets on left/right poles
            ctx.strokeStyle = p.outerBorder
            ctx.lineWidth = 0.9
            if (isOrb) {
                var studs = [
                    [vx + vw * 0.5, vy + bezel * 0.52],
                    [vx + vw * 0.5, vy + vh - bezel * 0.52],
                    [vx + bezel * 0.52, vy + vh * 0.5],
                    [vx + vw - bezel * 0.52, vy + vh * 0.5]
                ]
                ctx.fillStyle = p.rimLight
                for (var s = 0; s < studs.length; s++) {
                    ctx.beginPath()
                    ctx.arc(studs[s][0], studs[s][1], Math.max(1.3, bezel * 0.36), 0, Math.PI * 2)
                    ctx.fill()
                    ctx.stroke()
                }
            } else {
                // Left & right pole rivets on the forged bezel
                var poleStuds = [
                    [vx + bezel * 0.55, vy + vh * 0.5],
                    [vx + vw - bezel * 0.55, vy + vh * 0.5]
                ]
                ctx.fillStyle = p.rimLight
                for (var ps = 0; ps < poleStuds.length; ps++) {
                    ctx.beginPath()
                    ctx.arc(poleStuds[ps][0], poleStuds[ps][1], Math.max(1.2, bezel * 0.34), 0, Math.PI * 2)
                    ctx.fill()
                    ctx.stroke()
                }
            }
        }
    }

    // Fat outlined Diablo-style label centered inside the glass vessel
    Column {
        anchors.centerIn: parent
        spacing: -1

        Text {
            id: mainText
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            color: root.pal.textFill
            style: Text.Outline
            styleColor: root.pal.textOutline
            font.family: sd.theme.fontFamily
            font.weight: Font.Black
            font.bold: true
            font.letterSpacing: -0.3
            font.pixelSize: {
                var lenScale = root.label.length > 4 ? (4.35 / root.label.length) : 1.0
                if (root.shape === "orb") {
                    return Math.max(10, Math.round(Math.min(root.width, root.height) * 0.245 * lenScale))
                }
                var base = Math.min(root.height * 0.46, root.width * 0.255)
                return Math.max(10, Math.min(22, Math.round(base * lenScale)))
            }
        }

        Text {
            visible: root.subLabel.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.subLabel
            color: root.pal.textFill
            opacity: 0.9
            style: Text.Outline
            styleColor: root.pal.textOutline
            font.family: sd.theme.fontFamily
            font.weight: Font.Bold
            font.pixelSize: Math.max(9, Math.round(mainText.font.pixelSize * 0.65))
        }
    }
}
