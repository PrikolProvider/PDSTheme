.pragma library

// ---------------------------------------------------------------------------
// PDSTheme studio design tokens — Solarized Dark Modern
//
// Warm dark theme for a native-feeling desktop app. No purple gradients,
// no AI clichés. One amber accent, one rose accent, layered surfaces,
// soft shadows, comfortable radii.
// ---------------------------------------------------------------------------

// Core surfaces (warm charcoal stack)
var bg          = "#18161a"   // window background
var bgSoft      = "#1a181d"   // subtle elevation
var surface     = "#1f1d23"   // cards, panels
var surfaceAlt  = "#25222a"   // hovered/selected cards
var surfaceHigh = "#2d2933"   // active, pressed, focus rings
var outline     = "#3a3542"   // borders, dividers
var outlineSoft = "#302c38"   // subtle borders

// Typography
var text        = "#e8e6e3"   // primary
var textDim     = "#9a9896"   // secondary labels
var textFaint   = "#6d6a6f"   // placeholders, hints

// Accents — amber (primary) + rose (secondary/danger)
var accent      = "#fab387"   // amber — primary actions, focus, selection
var accentDeep  = "#f59e0b"   // pressed/active states
var accentSoft  = "#3d3228"   // 10% amber on surface
var accentInk   = "#1a140a"   // text on amber

var rose        = "#f28fad"   // danger, destructive, secondary accent
var roseDeep    = "#e87979"
var roseSoft    = "#3d282f"
var roseInk     = "#1a0d0f"

var amber       = "#fab387"   // alias for warnings
var blue        = "#89b4fa"   // info, links
var green       = "#8bd5ca"   // success, online
var danger      = "#f28fad"   // alias for destructive

// Radius scale (softer, more native)
var radiusCard  = 14
var radiusField = 10
var radiusBtn   = 10

// Motion
var anim        = 190
var animSlow    = 300
var animFast    = 130

// Font
var fontFamily  = "JetBrainsMono Nerd Font"

// Standard easing curves (mirror QML Easing names)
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