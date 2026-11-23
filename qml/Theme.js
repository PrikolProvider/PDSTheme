.pragma library

// ---------------------------------------------------------------------------
// PDSTheme studio design tokens.
//
// The studio chrome is always lavender / near-black, like a calm settings app.
// Theme colours chosen by the user only affect the Discord preview and the
// exported CSS — never the editor itself.
// ---------------------------------------------------------------------------

var bg          = "#08070c"
var bgSoft      = "#0b0a11"
var surface     = "#121018"
var surfaceAlt  = "#18151f"
var surfaceHigh = "#1e1a29"
var outline     = "#2a2438"
var outlineSoft = "#201b2c"

var text        = "#f3eefb"
var textDim     = "#a9a0bd"
var textFaint   = "#716880"

var accent      = "#c9a7ff"
var accentDeep  = "#8b5cf6"
var accentSoft  = "#2a2140"
var accentInk   = "#120b20"

var amber       = "#f5c66b"
var rose        = "#fb7185"
var blue        = "#7cb8ff"
var green       = "#54d6a0"
var danger      = "#ff7a90"

var radiusCard  = 22
var radiusField = 13
var radiusBtn   = 13
var anim        = 190
var animSlow    = 300
var animFast    = 130

var fontFamily  = "JetBrainsMono Nerd Font"

// Standard easing curves (mirror the QML Easing names used across the app).
function easeOut() { return 3 }     // Easing.OutCubic
function easeSpring() { return 2 }  // Easing.OutQuad

function alpha(hex, a) {
    var c = Qt.color(hex)
    return Qt.rgba(c.r, c.g, c.b, a)
}

function mix(hexA, hexB, t) {
    var a = Qt.color(hexA)
    var b = Qt.color(hexB)
    return Qt.rgba(a.r + (b.r - a.r) * t,
                   a.g + (b.g - a.g) * t,
                   a.b + (b.b - a.b) * t, 1)
}

function isLight(hex) {
    var c = Qt.color(hex)
    return (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) > 0.55
}
