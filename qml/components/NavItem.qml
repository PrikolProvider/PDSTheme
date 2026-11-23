import QtQuick
import QtQuick.Effects
import "../Theme.js" as Theme

Item {
    id: root

    property string label: ""
    property string icon: ""
    property bool active: false
    property string hint: ""
    signal clicked()

    implicitHeight: 44
    implicitWidth: 240
    height: 44

    Rectangle {
        id: pill
        anchors.fill: parent
        radius: 13
        color: root.active
               ? Theme.alpha(Theme.accent, 0.14)
               : (mouse.containsMouse ? Theme.alpha(Theme.text, 0.045) : "transparent")
        border.width: root.active ? 1 : 0
        border.color: Theme.alpha(Theme.accent, 0.24)
        scale: mouse.pressed ? 0.985 : 1

        Behavior on color { ColorAnimation { duration: Theme.anim } }
        Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        id: marker
        anchors.left: parent.left
        anchors.leftMargin: 1
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: root.active ? 20 : 6
        radius: 2
        color: Theme.accent
        opacity: root.active ? 1 : 0

        Behavior on height { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 13
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Rectangle {
            width: 26
            height: 26
            radius: 8
            color: root.active ? Theme.alpha(Theme.accent, 0.18) : Theme.alpha(Theme.text, 0.035)

            Behavior on color { ColorAnimation { duration: Theme.anim } }

            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: Theme.fontFamily
                font.pixelSize: 13
                color: root.active ? Theme.accent : (mouse.containsMouse ? Theme.text : Theme.textFaint)

                Behavior on color { ColorAnimation { duration: Theme.anim } }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 50
            text: root.label
            color: root.active ? Theme.text : (mouse.containsMouse ? Theme.text : Theme.textDim)
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.weight: root.active ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight

            Behavior on color { ColorAnimation { duration: Theme.anim } }
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 13
        anchors.verticalCenter: parent.verticalCenter
        text: "\uf054"
        visible: mouse.containsMouse && !root.active
        color: Theme.textFaint
        font.family: Theme.fontFamily
        font.pixelSize: 9
        opacity: mouse.containsMouse ? 0.75 : 0

        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            sfx.play("nav")
            root.clicked()
        }
    }
}
