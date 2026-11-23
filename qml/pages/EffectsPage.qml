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

    readonly property var speedModel: [
        { value: "fast", label: t("speed.fast") },
        { value: "normal", label: t("speed.normal") },
        { value: "slow", label: t("speed.slow") }
    ]

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            Layout.fillWidth: true
            title: page.t("effects.glassTitle")
            subtitle: page.t("effects.glassSubtitle")
            icon: "\uf0e7"

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("effects.glass")
                from: 0
                to: 30
                stepSize: 1
                suffix: " px"
                value: backend.glassBlur
                onMoved: backend.glassBlur = Math.round(value)
            }

            Text {
                Layout.fillWidth: true
                text: page.t("effects.glassHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }

        Card {
            Layout.fillWidth: true
            title: page.t("effects.motionTitle")
            subtitle: page.t("effects.motionSubtitle")
            icon: "\uf074"

            PdsCheckRow {
                title: page.t("effects.hover")
                hint: page.t("effects.hoverHint")
                checked: backend.hoverAnimations
                onToggled: backend.hoverAnimations = checked
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.outlineSoft
            }

            PdsSelect {
                Layout.fillWidth: true
                label: page.t("effects.speed")
                model: page.speedModel
                value: backend.animationSpeed
                onSelected: backend.animationSpeed = value
            }

            PdsCheckRow {
                title: page.t("effects.glow")
                hint: page.t("effects.glowHint")
                checked: backend.accentGlow
                onToggled: backend.accentGlow = checked
            }
        }

        Card {
            Layout.fillWidth: true
            title: page.t("effects.cssTitle")
            subtitle: page.t("effects.cssSubtitle")
            icon: "\uf121"

            PdsField {
                Layout.fillWidth: true
                multiline: true
                fieldHeight: 220
                placeholder: page.t("effects.customCssPh")
                text: backend.customCss
                onTextChanged: backend.customCss = text
            }

            Text {
                Layout.fillWidth: true
                text: page.t("effects.cssHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }

        Item { Layout.preferredHeight: 4 }
    }
}
