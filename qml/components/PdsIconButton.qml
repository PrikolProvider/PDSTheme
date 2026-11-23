import QtQuick
import QtQuick.Layouts
import "../Theme.js" as Theme

Rectangle {
    id: root

    property string icon: ""
    property string tooltip: ""
    property bool active: false
    property bool clickable: true
    property int size: 38
    signal clicked()

    width: size
    height: size
    radius: size / 2
    color: root.active
           ? Theme.alpha(Theme.accent, 0.16)
           : (mouse.containsMouse ? Theme.alpha(Theme.text, 0.07) : "transparent")
    border.width: root.active ? 1 : 0
    border.color: Theme.alpha(Theme.accent, 0.28)
    scale: mouse.pressed ? 0.92 : 1
    opacity: clickable ? 1 : 0.4

    Behavior on color { ColorAnimation { duration: Theme.anim } }
    Behavior on scale { NumberAnimation { duration: 120 } }

    Text {
        anchors.centerIn: parent
        text: root.icon
        font.family: Theme.fontFamily
        font.pixelSize: size * 0.36
        color: root.active ? Theme.accent : Theme.textDim
        Behavior on color { ColorAnimation { duration: Theme.anim } }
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
