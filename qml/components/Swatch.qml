import QtQuick
import "../Theme.js" as Theme

Rectangle {
    id: root

    property string swatchColor: "#ffffff"
    property bool active: false
    signal clicked()

    width: 26
    height: 26
    radius: 8
    color: swatchColor
    border.width: active ? 2 : 1
    border.color: active ? Theme.text : Theme.alpha("#ffffff", 0.18)
    scale: mouse.containsMouse ? 1.14 : 1

    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
