import QtQuick
import QtQuick.Layouts
import "../Theme.js" as Theme

// One settings row: icon tile + title + description on the left,
// the right control (``right``) top-right, wide controls (default property)
// underneath — like the PDSTheme mockup.
Item {
    id: root

    property string icon: ""
    property string title: ""
    property string description: ""
    property bool divider: true

    default property alias content: slot.data
    property alias right: rightSlot.data

    Layout.fillWidth: true
    implicitHeight: row.implicitHeight + slot.implicitHeight + (slot.children.length > 0 ? 14 : 0) + 20

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 10
        spacing: 14

        // icon tile
        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            radius: 11
            color: Theme.alpha(Theme.accent, 0.10)
            border.width: 1
            border.color: Theme.alpha(Theme.accent, 0.14)

            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: Theme.fontFamily
                font.pixelSize: 14
                color: Theme.accent
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Text {
                Layout.fillWidth: true
                text: root.title
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: root.description.length > 0
                text: root.description
                color: Theme.textDim
                font.family: Theme.fontFamily
                font.pixelSize: 11
                lineHeight: 1.3
                wrapMode: Text.WordWrap
            }
        }

        // right-side controls (toggles, segments, steppers…)
        Row {
            id: rightSlot
            Layout.alignment: Qt.AlignVCenter
            spacing: 10
        }
    }

    // wide controls below the label (sliders, selects, fields…)
    ColumnLayout {
        id: slot
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: row.bottom
        anchors.topMargin: 12
        spacing: 10
    }

    Rectangle {
        visible: root.divider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.alpha(Theme.text, 0.05)
    }
}
