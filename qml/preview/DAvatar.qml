import QtQuick
import "../Theme.js" as Theme

Item {
    id: root

    property string name: "?"
    property color tint: Theme.accent
    property int avatarSize: 36
    property bool online: true
    property bool showStatus: false
    property color statusTint: Theme.green

    width: avatarSize
    height: avatarSize

    function initials() {
        var parts = String(name).trim().split(/\s+/)
        if (parts.length > 1)
            return (parts[0].charAt(0) + parts[1].charAt(0)).toUpperCase()
        return String(name).substr(0, 2).toUpperCase()
    }

    Rectangle {
        anchors.fill: parent
        radius: backend.avatarShape === "circle" ? width / 2
              : backend.avatarShape === "squircle" ? width * 0.32
              : width * 0.08
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mix(tint, "#ffffff", 0.18) }
            GradientStop { position: 1.0; color: Theme.mix(tint, "#000000", 0.28) }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.width: 1
            border.color: Theme.alpha("#ffffff", 0.10)
        }

        Text {
            anchors.centerIn: parent
            text: root.initials()
            color: Theme.isLight(tint) ? "#0a1418" : "#ffffff"
            font.family: backend.fontFamily
            font.pixelSize: Math.max(8, root.avatarSize * 0.34)
            font.weight: Font.DemiBold
        }
    }

    Rectangle {
        visible: root.showStatus
        width: Math.max(8, root.avatarSize * 0.30)
        height: width
        radius: width / 2
        x: root.avatarSize - width + 1
        y: root.avatarSize - height + 1
        color: root.online ? root.statusTint : Theme.textFaint
        border.width: Math.max(2, root.avatarSize * 0.06)
        border.color: Theme.alpha(backend.bgSecondary, 0.95)
    }
}
