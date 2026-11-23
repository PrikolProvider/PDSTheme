import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme.js" as Theme

Rectangle {
    id: root

    property var model: []
    property string current: ""
    property int segmentHeight: 38
    signal selected(string value)

    implicitWidth: 300
    implicitHeight: segmentHeight + 8
    radius: Theme.radiusBtn + 3
    color: Theme.bgSoft
    border.width: 1
    border.color: Theme.outline

    function _index() {
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === current)
                return i
        }
        return 0
    }

    Item {
        id: track
        anchors.fill: parent
        anchors.margins: 4

        Rectangle {
            id: indicator
            width: root.model.length > 0 ? track.width / root.model.length : 0
            height: track.height
            x: root._index() * width
            radius: Theme.radiusBtn
            color: Theme.alpha(Theme.accent, 0.16)
            border.width: 1
            border.color: Theme.alpha(Theme.accent, 0.30)

            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        }

        Row {
            anchors.fill: parent

            Repeater {
                model: root.model

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    width: root.model.length > 0 ? track.width / root.model.length : 0
                    height: track.height

                    readonly property bool active: root.current === modelData.value

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: Theme.radiusBtn - 2
                        color: cellMouse.containsMouse && !cell.active
                               ? Theme.alpha(Theme.text, 0.05) : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: cell.modelData.label
                        color: cell.active ? Theme.accent
                                           : (cellMouse.containsMouse ? Theme.text : Theme.textDim)
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: cell.active ? Font.DemiBold : Font.Normal
                        Behavior on color { ColorAnimation { duration: Theme.anim } }
                    }

                    MouseArea {
                        id: cellMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(cell.modelData.value)
                    }
                }
            }
        }
    }
}
