import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../Theme.js" as Theme

Item {
    id: root

    property bool open: false
    property string title: ""
    property string subtitle: ""
    property string icon: ""
    property int cardWidth: 560
    default property alias content: body.data
    signal closed()

    anchors.fill: parent
    visible: opacity > 0.01
    opacity: open ? 1 : 0
    z: 500

    Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        color: "#c902070a"

        MouseArea {
            anchors.fill: parent
            onClicked: root.closed()
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(root.cardWidth, root.width - 56)
        height: Math.min(root.height - 44, layout.implicitHeight + 44)
        radius: 22
        color: Theme.surfaceHigh
        border.width: 1
        border.color: Theme.outline
        scale: root.open ? 1 : 0.965
        clip: true

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        RectangularShadow {
            anchors.fill: parent
            radius: parent.radius
            blur: 48
            color: "#88000000"
            offset.y: 18
            z: -1
        }

        ColumnLayout {
            id: layout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 22
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                visible: root.title.length > 0

                Rectangle {
                    width: 36
                    height: 36
                    radius: 11
                    color: Theme.alpha(Theme.accent, 0.12)
                    border.width: 1
                    border.color: Theme.alpha(Theme.accent, 0.20)

                    Text {
                        anchors.centerIn: parent
                        text: root.icon
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: root.title
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.subtitle
                        color: Theme.textDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        lineHeight: 1.3
                        visible: root.subtitle.length > 0
                    }
                }
            }

            ColumnLayout {
                id: body
                Layout.fillWidth: true
                spacing: 12
            }
        }
    }
}
