import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../Theme.js" as Theme

Item {
    id: root

    property string message: ""
    property string glyph: "\uf00c"

    width: pill.width
    height: 46
    opacity: 0
    visible: opacity > 0

    function show(text, icon) {
        root.message = text
        root.glyph = icon && icon.length > 0 ? icon : "\uf00c"
        root.opacity = 1
        hideTimer.restart()
    }

    Behavior on opacity { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }

    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: row.implicitWidth + 34
        height: 44
        radius: 22
        color: Theme.surfaceHigh
        border.width: 1
        border.color: Theme.outline

        RectangularShadow {
            anchors.fill: parent
            radius: parent.radius
            blur: 24
            color: "#77000000"
            offset.y: 8
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 10

            Rectangle {
                width: 24
                height: 24
                radius: 12
                color: Theme.alpha(Theme.accent, 0.16)

                Text {
                    anchors.centerIn: parent
                    text: root.glyph
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }

            Text {
                text: root.message
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 2600
        onTriggered: root.opacity = 0
    }
}
