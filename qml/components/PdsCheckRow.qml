import QtQuick
import QtQuick.Layouts
import "../Theme.js" as Theme

RowLayout {
    id: root

    property string title: ""
    property string hint: ""
    property bool checked: false
    signal toggled(bool checked)

    Layout.fillWidth: true
    spacing: 18

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 3

        Text {
            Layout.fillWidth: true
            text: root.title
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            text: root.hint
            color: Theme.textFaint
            font.family: Theme.fontFamily
            font.pixelSize: 10
            wrapMode: Text.WordWrap
            visible: root.hint.length > 0
            lineHeight: 1.25
        }
    }

    PdsSwitch {
        checked: root.checked
        onToggled: root.toggled(checked)
    }
}
