import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme.js" as Theme

ColumnLayout {
    id: root

    property string label: ""
    property real value: 0
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string suffix: ""
    property int decimals: 0

    signal moved(real value)

    spacing: 4

    function _fmt(v) {
        return root.decimals > 0 ? Number(v).toFixed(root.decimals) : String(Math.round(v))
    }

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

        Rectangle {
            implicitWidth: valueText.implicitWidth + 16
            implicitHeight: 22
            radius: 7
            color: Theme.alpha(Theme.accent, 0.10)
            border.width: 1
            border.color: Theme.alpha(Theme.accent, 0.16)

            Text {
                id: valueText
                anchors.centerIn: parent
                text: root._fmt(root.value) + root.suffix
                color: Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
        }
    }

    Slider {
        id: slider
        Layout.fillWidth: true
        Layout.preferredHeight: 28
        from: root.from
        to: root.to
        stepSize: root.stepSize
        value: root.value
        onMoved: root.moved(slider.value)

        background: Rectangle {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: slider.availableWidth
            height: 5
            radius: 3
            color: Theme.outlineSoft

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: 3
                color: Theme.accent
            }
        }

        handle: Rectangle {
            id: knob
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 16
            height: 16
            radius: 8
            color: Theme.text
            border.width: 3
            border.color: Theme.accent
            scale: slider.pressed ? 1.22 : (knobHover.hovered ? 1.1 : 1)

            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

            HoverHandler { id: knobHover }
        }
    }
}
