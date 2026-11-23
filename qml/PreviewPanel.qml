import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import "Theme.js" as Theme
import "preview"
import "components"

Rectangle {
    id: root

    property bool compact: false
    clip: true
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Theme.alpha(Theme.surface, 0.92)
        border.width: 1
        border.color: Theme.outlineSoft
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 23
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.text, 0.025)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 11

        RowLayout {
            Layout.preferredHeight: 38
            spacing: 9

            Rectangle {
                width: 26
                height: 26
                radius: 9
                color: Theme.alpha(Theme.accent, 0.12)

                Rectangle {
                    anchors.centerIn: parent
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.accent

                    SequentialAnimation on opacity {
                        running: true
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.35; to: 1.0; duration: 780; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 1.0; to: 0.35; duration: 780; easing.type: Easing.InOutSine }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: root.t("preview.live")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                Text {
                    text: stage.scaleFactor > 0
                          ? Math.round(stage.scaleFactor * 100) + "% · 960 × 620"
                          : ""
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }
            }

            Segmented {
                Layout.preferredWidth: 168
                model: [
                    { value: "full", label: root.t("preview.full") },
                    { value: "compact", label: root.t("preview.compact") }
                ]
                current: root.compact ? "compact" : "full"
                segmentHeight: 28
                onSelected: {
                    sfx.play("tick")
                    root.compact = (value === "compact")
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 18
            color: "#07060a"
            border.width: 1
            border.color: Theme.alpha(Theme.text, 0.05)
            clip: true

            // A faint grid gives the empty space a studio feel.
            Repeater {
                model: 14

                Rectangle {
                    required property int index
                    x: 0
                    y: index * 56
                    width: parent.width
                    height: 1
                    color: Theme.alpha(Theme.text, 0.018)
                }
            }

            Item {
                id: stage
                anchors.fill: parent
                anchors.margins: 12
                clip: true

                readonly property real scaleFactor: Math.max(0.1, Math.min((stage.width - 2) / 960, (stage.height - 2) / 620))

                Item {
                    id: holder
                    anchors.centerIn: stage
                    width: 960 * stage.scaleFactor
                    height: 620 * stage.scaleFactor

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -1
                        radius: 15
                        color: "#050408"
                        border.width: 1
                        border.color: Theme.alpha("#ffffff", 0.08)
                    }

                    DiscordPreview {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        width: 960
                        height: 620
                        transformOrigin: Item.TopLeft
                        scale: stage.scaleFactor
                        compact: root.compact
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: root.t("preview.note")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 9
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: root.t("preview.dragHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 9
            }
        }
    }

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }
}
