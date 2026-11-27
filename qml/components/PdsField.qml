import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme.js" as Theme

ColumnLayout {
    id: root

    property string label: ""
    property string placeholder: ""
    property string text: ""
    property bool multiline: false
    property int fieldHeight: multiline ? 96 : 42

    spacing: 6

    Text {
        visible: root.label.length > 0
        text: root.label
        color: Theme.textDim
        font.family: Theme.fontFamily
        font.pixelSize: 11
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: root.fieldHeight
        radius: Theme.radiusField
        color: Theme.surface
        border.width: 1
        border.color: (single.activeFocus || multi.activeFocus) ? Theme.accent : Theme.outlineSoft
        clip: true

        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

        TextField {
            id: single
            visible: !root.multiline
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: 12
            rightPadding: 12
            placeholderText: root.placeholder
            placeholderTextColor: Theme.textFaint
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 12
            selectionColor: Theme.alpha(Theme.accent, 0.3)
            selectedTextColor: Theme.text
            background: null
            onTextEdited: root.text = text

            Binding {
                target: single
                property: "text"
                value: root.text
                when: !single.activeFocus
                restoreMode: Binding.RestoreNone
            }
        }

        TextArea {
            id: multi
            visible: root.multiline
            anchors.fill: parent
            anchors.margins: 10
            padding: 0
            placeholderText: root.placeholder
            placeholderTextColor: Theme.textFaint
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 12
            wrapMode: TextArea.Wrap
            selectionColor: Theme.alpha(Theme.accent, 0.3)
            selectedTextColor: Theme.text
            background: null
            onTextEdited: root.text = text

            Binding {
                target: multi
                property: "text"
                value: root.text
                when: !multi.activeFocus
                restoreMode: Binding.RestoreNone
            }
        }
    }
}
