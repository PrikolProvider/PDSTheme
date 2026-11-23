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

    readonly property var weightModel: [
        { value: "300", label: t("typo.weightLight") },
        { value: "400", label: t("typo.weightRegular") },
        { value: "500", label: t("typo.weightMedium") },
        { value: "600", label: t("typo.weightSemiBold") },
        { value: "700", label: t("typo.weightBold") }
    ]

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            Layout.fillWidth: true
            title: page.t("typo.fontTitle")
            subtitle: page.t("typo.fontSubtitle")
            icon: "\uf031"

            PdsSelect {
                Layout.fillWidth: true
                label: page.t("typo.interfaceFont")
                model: backend.fontFamilies
                value: backend.fontFamily
                onSelected: backend.fontFamily = value
            }

            Text {
                Layout.fillWidth: true
                text: page.t("typo.interfaceFontHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            PdsSelect {
                Layout.fillWidth: true
                label: page.t("typo.codeFont")
                model: backend.fontFamilies
                value: backend.codeFont
                onSelected: backend.codeFont = value
            }

            Text {
                Layout.fillWidth: true
                text: page.t("typo.codeFontHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }

        Card {
            Layout.fillWidth: true
            title: page.t("typo.sample")
            icon: "\uf1fc"

            Rectangle {
                Layout.fillWidth: true
                height: 112
                radius: 14
                color: Theme.bgSoft
                border.width: 1
                border.color: Theme.outline

                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 16
                    text: page.t("typo.sampleText")
                    color: backend.textColor
                    font.family: backend.fontFamily
                    font.pixelSize: Math.max(12, backend.baseSize + 3)
                    font.weight: backend.fontWeight
                    font.letterSpacing: backend.letterSpacing
                    wrapMode: Text.WordWrap
                    lineHeight: 1.35
                }

                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 16
                    text: "const theme = createTheme({ accent: \"" + backend.accent + "\" });"
                    color: Theme.accent
                    font.family: backend.codeFont
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }
        }

        Card {
            Layout.fillWidth: true
            title: page.t("typo.sizeTitle")
            subtitle: page.t("typo.sizeSubtitle")
            icon: "\uf034"

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("typo.baseSize")
                from: 12
                to: 20
                stepSize: 1
                suffix: " px"
                value: backend.baseSize
                onMoved: backend.baseSize = Math.round(value)
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("typo.messageSize")
                from: 12
                to: 22
                stepSize: 1
                suffix: " px"
                value: backend.messageSize
                onMoved: backend.messageSize = Math.round(value)
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("typo.letterSpacing")
                from: -0.5
                to: 1.5
                stepSize: 0.1
                decimals: 1
                suffix: " px"
                value: backend.letterSpacing
                onMoved: backend.letterSpacing = Math.round(value * 10) / 10
            }

            PdsSelect {
                Layout.fillWidth: true
                label: page.t("typo.weight")
                model: page.weightModel
                value: String(backend.fontWeight)
                onSelected: backend.fontWeight = parseInt(value)
            }
        }

        Item { Layout.preferredHeight: 4 }
    }
}
