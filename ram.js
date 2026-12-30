.pragma library

// ── /proc/meminfo & process RSS parsing ────────────────────────────────────

function parseMeminfo(text) {
    var map = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
        var m = /^([A-Za-z_()]+):\s+(\d+)/.exec(lines[i])
        if (m) map[m[1]] = parseInt(m[2], 10)
    }
    var totalKb = map.MemTotal || 0
    var freeKb = map.MemFree || 0
    var buffersKb = map.Buffers || 0
    var cachedKb = (map.Cached || 0) + (map.SReclaimable || 0)
    var shmemKb = map.Shmem || 0
    var availKb = map.MemAvailable !== undefined
        ? map.MemAvailable
        : Math.min(totalKb, freeKb + buffersKb + cachedKb)

    var usedKb = Math.max(0, totalKb - availKb)
    var reclaimableCacheKb = Math.max(0, totalKb - usedKb - freeKb)
    var swapTotalKb = map.SwapTotal || 0
    var swapFreeKb = map.SwapFree || 0
    var swapUsedKb = Math.max(0, swapTotalKb - swapFreeKb)

    return {
        totalKb: totalKb,
        availKb: availKb,
        usedKb: usedKb,
        freeKb: freeKb,
        cacheKb: reclaimableCacheKb,
        shmemKb: shmemKb,
        swapTotalKb: swapTotalKb,
        swapUsedKb: swapUsedKb,
        ratio: totalKb > 0 ? Math.min(1, Math.max(0, usedKb / totalKb)) : 0,
        cacheRatio: totalKb > 0 ? Math.min(1, Math.max(0, reclaimableCacheKb / totalKb)) : 0,
        swapRatio: swapTotalKb > 0 ? Math.min(1, Math.max(0, swapUsedKb / swapTotalKb)) : 0
    }
}

function normalizeStats(mock) {
    if (!mock || !mock.totalKb) return null
    var totalKb = Number(mock.totalKb) || 0
    var availKb = mock.availKb !== undefined
        ? Number(mock.availKb)
        : Math.max(0, totalKb - (Number(mock.usedKb) || 0))
    var usedKb = Math.max(0, totalKb - availKb)
    var freeKb = mock.freeKb !== undefined ? Number(mock.freeKb) : Math.round(availKb * 0.35)
    var cacheKb = mock.cacheKb !== undefined ? Number(mock.cacheKb) : Math.max(0, totalKb - usedKb - freeKb)
    var swapTotalKb = Number(mock.swapTotalKb) || 0
    var swapUsedKb = Number(mock.swapUsedKb) || 0
    return {
        totalKb: totalKb,
        availKb: availKb,
        usedKb: usedKb,
        freeKb: freeKb,
        cacheKb: cacheKb,
        shmemKb: Number(mock.shmemKb) || 0,
        swapTotalKb: swapTotalKb,
        swapUsedKb: swapUsedKb,
        ratio: totalKb > 0 ? Math.min(1, Math.max(0, usedKb / totalKb)) : 0,
        cacheRatio: totalKb > 0 ? Math.min(1, Math.max(0, cacheKb / totalKb)) : 0,
        swapRatio: swapTotalKb > 0 ? Math.min(1, Math.max(0, swapUsedKb / swapTotalKb)) : 0
    }
}

// Aggregates `ps -eo rss=,comm=` by process name and returns the top `limit`.
function parseTopProcesses(text, totalKb, limit) {
    var byName = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
        var m = /^\s*(\d+)\s+(.+?)\s*$/.exec(lines[i])
        if (!m) continue
        var rss = parseInt(m[1], 10)
        var name = m[2]
        if (!rss || rss <= 0 || name === "ps") continue
        byName[name] = (byName[name] || 0) + rss
    }
    var list = []
    var names = Object.keys(byName)
    for (var j = 0; j < names.length; j++) {
        var n = names[j]
        var kb = byName[n]
        list.push({
            name: n,
            kb: kb,
            label: formatReadableSize(kb),
            ratio: totalKb > 0 ? Math.min(1, kb / totalKb) : 0
        })
    }
    list.sort(function(a, b) { return b.kb - a.kb })
    return list.slice(0, limit || 5)
}

// ── Label formatting ───────────────────────────────────────────────────────

// Compact label inside the Diablo II icon: defaults to fat "24Gb" style.
function formatCompactLabel(stats, format) {
    if (!stats || stats.totalKb <= 0) return "--Gb"
    var fmt = format || "gb"
    if (fmt === "pct") {
        return Math.round(stats.ratio * 100) + "%"
    }
    var gib = stats.usedKb / 1048576
    if (fmt === "gb1") {
        if (gib < 1) return Math.max(1, Math.round(stats.usedKb / 1024)) + "Mb"
        return gib.toFixed(1) + "Gb"
    }
    // Default "gb": e.g. "24Gb"
    if (gib < 0.95) {
        return Math.max(1, Math.round(stats.usedKb / 1024)) + "Mb"
    }
    return Math.round(gib) + "Gb"
}

function formatReadableSize(kb) {
    var gib = (kb || 0) / 1048576
    if (gib >= 10) return gib.toFixed(1) + " Gb"
    if (gib >= 1) return gib.toFixed(2) + " Gb"
    var mib = (kb || 0) / 1024
    if (mib >= 10) return Math.round(mib) + " Mb"
    return mib.toFixed(1) + " Mb"
}

function nextLabelFormat(current) {
    var order = ["gb", "gb1", "pct"]
    var idx = order.indexOf(current || "gb")
    return order[(idx + 1) % order.length]
}

// ── WCAG-checked theme color helpers ───────────────────────────────────────

function rgb(color) {
    var s = String(color)
    if (s.length === 9) s = "#" + s.slice(3)
    var m = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(s)
    return m ? [parseInt(m[1], 16), parseInt(m[2], 16), parseInt(m[3], 16)] : [128, 128, 128]
}

function hex(arr) {
    return "#" + [0, 1, 2].map(function(i) {
        var v = Math.max(0, Math.min(255, Math.round(arr[i])))
        return v.toString(16).padStart(2, "0")
    }).join("")
}

function luminance(color) {
    var c = rgb(color).map(function(v) {
        v /= 255
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
    })
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
}

function contrast(a, b) {
    var la = luminance(a), lb = luminance(b)
    return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05)
}

function mix(a, b, t) {
    var x = rgb(a), y = rgb(b)
    return hex([
        x[0] + (y[0] - x[0]) * t,
        x[1] + (y[1] - x[1]) * t,
        x[2] + (y[2] - x[2]) * t
    ])
}

function soft(theme, t) {
    for (var f = t; f > 0; f -= 0.05) {
        var c = mix(theme.foreground, theme.background, f)
        if (contrast(c, theme.background) >= 4.5) return c
    }
    return theme.foreground
}

function readable(theme, names, minContrast) {
    var min = minContrast || 4.5
    for (var i = 0; i < names.length; i++) {
        var c = theme[names[i]]
        if (c && contrast(c, theme.background) >= min) return c
    }
    return theme.foreground
}

// ── Diablo II Alchemical Vessel Palettes ───────────────────────────────────

var PRESETS = {
    mana: {
        liquidDeep:   "#05153d",
        liquidMid:    "#1045b5",
        liquidBright: "#2582f7",
        liquidCore:   "#4aa8ff",
        meniscus:     "#9be6ff"
    },
    amber: {
        liquidDeep:   "#3d1803",
        liquidMid:    "#a64d08",
        liquidBright: "#e38214",
        liquidCore:   "#ffad3b",
        meniscus:     "#ffe299"
    },
    blood: {
        liquidDeep:   "#360409",
        liquidMid:    "#990f1c",
        liquidBright: "#de2333",
        liquidCore:   "#ff4d58",
        meniscus:     "#ff9e96"
    },
    rejuv: {
        liquidDeep:   "#23063d",
        liquidMid:    "#6c17ad",
        liquidBright: "#a93ef5",
        liquidCore:   "#c86bff",
        meniscus:     "#ecbfff"
    },
    emerald: {
        liquidDeep:   "#042e18",
        liquidMid:    "#0d7d43",
        liquidBright: "#1dbf6b",
        liquidCore:   "#4ae896",
        meniscus:     "#a6ffd0"
    }
}

function blendPreset(a, b, t) {
    return {
        liquidDeep:   mix(a.liquidDeep, b.liquidDeep, t),
        liquidMid:    mix(a.liquidMid, b.liquidMid, t),
        liquidBright: mix(a.liquidBright, b.liquidBright, t),
        liquidCore:   mix(a.liquidCore, b.liquidCore, t),
        meniscus:     mix(a.meniscus, b.meniscus, t)
    }
}

function themeLiquid(theme) {
    var base = (theme && theme.accent) ? String(theme.accent) : "#2582f7"
    return {
        liquidDeep:   mix(base, "#05070c", 0.72),
        liquidMid:    mix(base, "#090c14", 0.28),
        liquidBright: mix(base, "#ffffff", 0.10),
        liquidCore:   mix(base, "#ffffff", 0.28),
        meniscus:     mix(base, "#ffffff", 0.62)
    }
}

function vesselPalette(theme, style, ratio, hovered) {
    var r = Math.min(1, Math.max(0, Number(ratio) || 0))
    var s = style || "auto"
    var liq

    if (s === "theme") {
        liq = themeLiquid(theme)
    } else if (PRESETS[s]) {
        liq = PRESETS[s]
    } else {
        // "auto": Mana Sapphire (<70%) → Alchemical Amber (70-85%) → Fiery Blood (85%+)
        if (r < 0.70) {
            liq = PRESETS.mana
        } else if (r < 0.83) {
            liq = PRESETS.amber
        } else if (r < 0.89) {
            liq = blendPreset(PRESETS.amber, PRESETS.blood, (r - 0.83) / 0.06)
        } else {
            liq = PRESETS.blood
        }
    }

    var accent = (theme && theme.accent) ? String(theme.accent) : "#c9a66b"
    // Forged Diablo II antique bronze/gold bezel; warms brighter on hover
    var goldTop = hovered ? mix("#f2d599", accent, 0.22) : "#cfa968"
    var goldMid = hovered ? mix("#b88e4a", accent, 0.18) : "#8a6832"
    var goldBot = "#3d2d15"

    return {
        outerBorder:  "#0a0908",
        rimLight:     goldTop,
        rimMid:       goldMid,
        rimDark:      goldBot,
        innerGroove:  "#06070b",
        voidTop:      "#080a10",
        voidMid:      "#121622",
        voidBot:      "#07090e",
        liquidDeep:   liq.liquidDeep,
        liquidMid:    liq.liquidMid,
        liquidBright: liq.liquidBright,
        liquidCore:   liq.liquidCore,
        meniscus:     liq.meniscus,
        textFill:     "#fff8ea",
        textOutline:  "#05070c"
    }
}
