import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../Theme.js" as Theme

Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property string icon: ""
    default property alias content: inner.data
    property alias contentSpacing: inner.spacing

    implicitHeight: column.implicitHeight + 40
    radius: Theme.radiusCard
    color: Theme.alpha(Theme.surface, 0.94)
    border.width: 1
    border.color: Theme.outlineSoft

    RectangularShadow {
        anchors.fill: parent
        radius: root.radius
        blur: 20
        spread: 0
        color: "#44000000"
        offset.y: 8
        z: -1
    }

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 20
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            visible: root.title.length > 0

            Rectangle {
                width: 34
                height: 34
                radius: 10
                color: Theme.alpha(Theme.accent, 0.10)
                border.width: 1
                border.color: Theme.alpha(Theme.accent, 0.16)

                Text {
                    anchors.centerIn: parent
                    text: root.icon
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    color: Theme.accent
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
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.subtitle
                    color: Theme.textDim
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    lineHeight: 1.25
                    wrapMode: Text.WordWrap
                    visible: root.subtitle.length > 0
                }
            }
        }

        ColumnLayout {
            id: inner
            Layout.fillWidth: true
            spacing: 14
        }
    }
}
