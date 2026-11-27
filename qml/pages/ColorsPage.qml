import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Theme.js" as Theme
import "../components"

ScrollView {
    id: page

    clip: true
    contentWidth: availableWidth
    ScrollBar.vertical.policy: ScrollBar.AsNeeded

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }

    function runEntranceAnim() {
        var cards = [accentCard, surfaceCard]
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i]
            if (card) {
                card.opacity = 0
                card.transform = [{ type: "Translate", y: 20 }]
            }
        }
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i]
            if (card) {
                entranceTimers[i].interval = i * 80
                entranceTimers[i].target = card
                entranceTimers[i].restart()
            }
        }
    }

    property var entranceTimers: [
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page)
    ]

    Component.onCompleted: {
        var timer = Qt.createQmlObject('import QtQuick; Timer { interval: 0; running: true; repeat: false; onTriggered: page.runEntranceAnim() }', page, "deferTimer")
    }

    readonly property var swatches: [
        "#2dd4bf", "#22d3ee", "#60a5fa", "#34d399",
        "#a3e635", "#fbbf24", "#fb7185", "#f87171",
        "#e5e7eb"
    ]

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            id: accentCard
            Layout.fillWidth: true
            title: page.t("colors.accentTitle")
            subtitle: page.t("colors.accentSubtitle")
            icon: "\uf53f"
            opacity: 1
            transform: []

            ColorField {
                Layout.fillWidth: true
                label: page.t("colors.accent")
                value: backend.accent
                onEdited: backend.accent = color
            }

            Row {
                Layout.fillWidth: true
                spacing: 9

                Repeater {
                    model: page.swatches

                    Swatch {
                        required property var modelData
                        swatchColor: modelData
                        active: backend.accent.toLowerCase() === String(modelData).toLowerCase()
                        onClicked: backend.accent = modelData
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 92
                radius: 14
                color: Theme.surface
                border.width: 1
                border.color: Theme.outline

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 16

                    Rectangle {
                        width: 116
                        height: 38
                        radius: backend.radius
                        color: backend.accent

                        Text {
                            anchors.centerIn: parent
                            text: "Primary"
                            color: Theme.isLight(backend.accent) ? "#071014" : "#ffffff"
                            font.family: backend.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }

                    Rectangle {
                        width: 116
                        height: 38
                        radius: backend.radius
                        color: Theme.alpha(backend.accent, 0.16)
                        border.width: 1
                        border.color: Theme.alpha(backend.accent, 0.32)

                        Text {
                            anchors.centerIn: parent
                            text: "Secondary"
                            color: backend.accent
                            font.family: backend.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: 176
                    height: 56
                    radius: 10
                    color: Theme.alpha(backend.accent, 0.08)
                    border.width: 1
                    border.color: Theme.alpha(backend.accent, 0.14)

                    Column {
                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            text: "Hey <font color=\"" + backend.accent + "\">@Nova</font>, nice theme!"
                            textFormat: Text.StyledText
                            color: backend.textColor
                            font.family: backend.fontFamily
                            font.pixelSize: 10
                        }

                        Text {
                            text: "\uf0c1  design.example/themes"
                            color: backend.accent
                            font.family: backend.fontFamily
                            font.pixelSize: 9
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: page.t("colors.accentHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }

        Card {
            id: surfaceCard
            Layout.fillWidth: true
            title: page.t("colors.surfaceTitle")
            subtitle: page.t("colors.surfaceSubtitle")
            icon: "\uf1fc"
            opacity: 1
            transform: []

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 12
                rowSpacing: 12

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("colors.bgPrimary")
                    value: backend.bgPrimary
                    onEdited: backend.bgPrimary = color
                }

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("colors.bgSecondary")
                    value: backend.bgSecondary
                    onEdited: backend.bgSecondary = color
                }

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("colors.bgTertiary")
                    value: backend.bgTertiary
                    onEdited: backend.bgTertiary = color
                }

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("colors.textNormal")
                    value: backend.textColor
                    onEdited: backend.textColor = color
                }

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("colors.textMuted")
                    value: backend.mutedColor
                    onEdited: backend.mutedColor = color
                }
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("colors.opacity")
                from: 35
                to: 100
                stepSize: 1
                suffix: "%"
                value: backend.surfaceOpacity
                onMoved: backend.surfaceOpacity = Math.round(value)
            }

            Text {
                Layout.fillWidth: true
                text: page.t("colors.opacityHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }

        Item { Layout.preferredHeight: 4 }
    }
}
