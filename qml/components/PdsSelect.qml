import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme.js" as Theme

ColumnLayout {
    id: root

    property string label: ""
    property var model: []
    property string value: ""
    signal selected(string value)

    spacing: 6

    function labelOf(item) {
        return (item && typeof item === "object") ? String(item.label) : String(item)
    }

    function valueOf(item) {
        return (item && typeof item === "object") ? String(item.value) : String(item)
    }

    function currentLabel() {
        for (var i = 0; i < root.model.length; i++) {
            if (valueOf(root.model[i]) === root.value)
                return labelOf(root.model[i])
        }
        return root.value
    }

    Text {
        visible: root.label.length > 0
        text: root.label
        color: Theme.textDim
        font.family: Theme.fontFamily
        font.pixelSize: 11
    }

    Rectangle {
        id: field
        Layout.fillWidth: true
        implicitHeight: 42
        radius: Theme.radiusField
        color: Theme.bgSoft
        border.width: 1
        border.color: mouse.containsMouse ? Theme.alpha(Theme.accent, 0.55) : Theme.outline

        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: chevron.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.currentLabel()
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Text {
            id: chevron
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "\uf078"
            color: Theme.textDim
            font.family: Theme.fontFamily
            font.pixelSize: 10
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: popup.visible ? popup.close() : popup.open()
        }

        Popup {
            id: popup
            x: 0
            y: field.height + 6
            width: field.width
            height: Math.min(300, Math.max(44, root.model.length * 36 + 8))
            padding: 0
            modal: false
            focus: true
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            opacity: 0

            enter: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 130 }
            }
            exit: Transition {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100 }
            }

            background: Rectangle {
                radius: 14
                color: Theme.surfaceHigh
                border.width: 1
                border.color: Theme.outline
            }

            contentItem: ListView {
                anchors.fill: parent
                anchors.margins: 4
                clip: true
                model: root.model
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                delegate: Rectangle {
                    id: option
                    required property var modelData
                    width: ListView.view.width
                    height: 34
                    radius: 9
                    color: optMouse.containsMouse ? Theme.alpha(Theme.text, 0.06) : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: check.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.labelOf(option.modelData)
                        color: root.valueOf(option.modelData) === root.value ? Theme.accent : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    Text {
                        id: check
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf00c"
                        visible: root.valueOf(option.modelData) === root.value
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }

                    MouseArea {
                        id: optMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.selected(root.valueOf(option.modelData))
                            popup.close()
                        }
                    }
                }
            }
        }
    }
}
