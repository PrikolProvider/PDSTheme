import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import "../Theme.js" as Theme

ColumnLayout {
    id: root

    property string label: ""
    property string value: "#000000"
    property string dialogTitle: label
    signal edited(string color)

    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            Layout.fillWidth: true
            text: root.label
            color: Theme.textDim
            font.family: Theme.fontFamily
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        Text {
            text: root.value.toUpperCase()
            color: Theme.textFaint
            font.family: Theme.fontFamily
            font.pixelSize: 10
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 42
        radius: Theme.radiusField
        color: Theme.bgSoft
        border.width: 1
        border.color: hexField.activeFocus ? Theme.accent : Theme.outline

        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 8
            spacing: 10

            Rectangle {
                width: 24
                height: 24
                radius: 8
                color: root.value
                border.width: 1
                border.color: Theme.alpha("#ffffff", 0.18)

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: colorDialog.open()
                }
            }

            TextField {
                id: hexField
                Layout.fillWidth: true
                padding: 0
                text: root.value
                color: Theme.text
                placeholderText: "#rrggbb"
                placeholderTextColor: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 12
                selectionColor: Theme.alpha(Theme.accent, 0.35)
                selectedTextColor: Theme.text
                background: null
                inputMethodHints: Qt.ImhNoAutoUppercase

                Binding {
                    target: hexField
                    property: "text"
                    value: root.value
                    when: !hexField.activeFocus
                    restoreMode: Binding.RestoreNone
                }

                onEditingFinished: {
                    var v = text.trim()
                    if (/^#?[0-9a-fA-F]{6}$/.test(v)) {
                        root.edited(v.charAt(0) === "#" ? v : "#" + v)
                    } else {
                        text = root.value
                    }
                }
            }

            Rectangle {
                width: 26
                height: 26
                radius: 8
                color: pickMouse.containsMouse ? Theme.alpha(Theme.accent, 0.14) : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "\uf53f"
                    color: pickMouse.containsMouse ? Theme.accent : Theme.textDim
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                }

                MouseArea {
                    id: pickMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: colorDialog.open()
                }
            }
        }
    }

    ColorDialog {
        id: colorDialog
        title: root.dialogTitle.length > 0 ? root.dialogTitle : "Color"
        selectedColor: root.value
        onAccepted: root.edited(selectedColor.toString())
    }
}
