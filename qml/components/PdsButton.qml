import QtQuick
import QtQuick.Layouts
import "../Theme.js" as Theme

Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property string variant: "filled"   // filled | tonal | outline | text | ghost | danger
    property bool small: false
    property bool clickable: true
    property color accentOverride: Theme.accent
    signal clicked()

    implicitHeight: small ? 32 : 42
    implicitWidth: row.implicitWidth + (small ? 24 : 36)
    radius: small ? 9 : Theme.radiusBtn
    color: root._bg()
    border.width: root.variant === "outline" ? 1 : 0
    border.color: root.variant === "outline" ? (mouse.containsMouse ? Theme.accent : Theme.outline) : Theme.outline

    Behavior on border.color { ColorAnimation { duration: Theme.anim } }
    opacity: root.clickable ? 1 : 0.45
    scale: mouse.pressed ? 0.97 : (mouse.containsMouse ? 1.015 : 1)

    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.anim } }

    function _bg() {
        switch (root.variant) {
        case "filled":  return root.accentOverride
        case "tonal":   return Theme.accentSoft
        case "outline": return "transparent"
        case "danger":  return Theme.roseSoft
        case "text":    return mouse.containsMouse ? Theme.surfaceAlt : "transparent"
        case "ghost":   return mouse.containsMouse ? Theme.surfaceAlt : "transparent"
        }
        return Theme.accent
    }

    function _fg() {
        switch (root.variant) {
        case "filled":  return Theme.isLight(root.accentOverride) ? Theme.accentInk : Theme.text
        case "tonal":   return root.accentOverride
        case "outline": return Theme.text
        case "danger":  return Theme.rose
        case "text":
        case "ghost":   return mouse.containsMouse ? Theme.text : Theme.textDim
        }
        return Theme.accentInk
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: root.text.length > 0 && root.icon.length > 0 ? 8 : 0

        Text {
            visible: root.icon.length > 0
            text: root.icon
            font.family: Theme.fontFamily
            font.pixelSize: root.small ? 12 : 14
            color: root._fg()
        }

        Text {
            visible: root.text.length > 0
            text: root.text
            font.family: Theme.fontFamily
            font.pixelSize: root.small ? 11.5 : 12.5
            font.weight: Font.DemiBold
            color: root._fg()
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: root.clickable
        onClicked: root.clicked()
    }
}
