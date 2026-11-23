import QtQuick
import QtQuick.Layouts
import "../Theme.js" as Theme

Item {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    implicitWidth: 48
    implicitHeight: 28

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.alpha(Theme.accent, 0.85) : Theme.outlineSoft
        border.width: 1
        border.color: root.checked ? Theme.alpha(Theme.accent, 0.5) : Theme.outline

        Behavior on color { ColorAnimation { duration: Theme.anim } }
        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

        Rectangle {
            id: thumb
            width: 20
            height: 20
            radius: 10
            y: 3.5
            x: root.checked ? parent.width - width - 3.5 : 3.5
            color: root.checked ? "#071014" : Theme.textDim

            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.anim } }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
