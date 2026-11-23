import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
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

    readonly property var modeModel: [
        { value: "solid", label: t("bg.solid") },
        { value: "gradient", label: t("bg.gradient") },
        { value: "image", label: t("bg.image") }
    ]

    readonly property var fitModel: [
        { value: "cover", label: t("bg.fitCover") },
        { value: "contain", label: t("bg.fitContain") },
        { value: "stretch", label: t("bg.fitStretch") }
    ]

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            Layout.fillWidth: true
            title: page.t("bg.modeTitle")
            subtitle: page.t("bg.modeSubtitle")
            icon: "\uf03e"

            Segmented {
                Layout.fillWidth: true
                model: page.modeModel
                current: backend.bgType
                onSelected: backend.bgType = value
            }

            Rectangle {
                Layout.fillWidth: true
                height: 148
                radius: 14
                clip: true
                border.width: 1
                border.color: Theme.outline

                ThemeBackground {
                    anchors.fill: parent
                    vignette: false
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 10
                    width: modeLabel.implicitWidth + 18
                    height: 24
                    radius: 8
                    color: Theme.alpha("#000000", 0.42)

                    Text {
                        id: modeLabel
                        anchors.centerIn: parent
                        text: backend.bgType === "solid" ? page.t("bg.solid")
                            : backend.bgType === "gradient" ? page.t("bg.gradient")
                            : page.t("bg.image")
                        color: "#ffffff"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }
            }
        }

        Card {
            Layout.fillWidth: true
            visible: backend.bgType === "solid"
            title: page.t("bg.solidTitle")
            subtitle: page.t("bg.solidSubtitle")
            icon: "\uf1fc"

            ColorField {
                Layout.fillWidth: true
                label: page.t("bg.color")
                value: backend.bgColor
                onEdited: backend.bgColor = color
            }
        }

        Card {
            Layout.fillWidth: true
            visible: backend.bgType === "gradient"
            title: page.t("bg.gradientTitle")
            subtitle: page.t("bg.gradientSubtitle")
            icon: "\uf0d0"

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 12
                rowSpacing: 12

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("bg.color1")
                    value: backend.gradColor1
                    onEdited: backend.gradColor1 = color
                }

                ColorField {
                    Layout.fillWidth: true
                    label: page.t("bg.color2")
                    value: backend.gradColor2
                    onEdited: backend.gradColor2 = color
                }
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("bg.angle")
                from: 0
                to: 360
                stepSize: 1
                suffix: "°"
                value: backend.gradAngle
                onMoved: backend.gradAngle = Math.round(value)
            }
        }

        Card {
            Layout.fillWidth: true
            visible: backend.bgType === "image"
            title: page.t("bg.imageTitle")
            subtitle: page.t("bg.imageSubtitle")
            icon: "\uf03e"

            Rectangle {
                Layout.fillWidth: true
                height: 120
                radius: 14
                color: Theme.bgSoft
                border.width: 1
                border.color: Theme.outline
                clip: true

                Text {
                    anchors.centerIn: parent
                    visible: backend.previewImage.length === 0
                    text: page.t("bg.noImage")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Image {
                    anchors.fill: parent
                    visible: backend.previewImage.length > 0
                    source: backend.previewImage
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                PdsButton {
                    text: page.t("bg.pick")
                    icon: "\uf07c"
                    variant: "tonal"
                    onClicked: imageDialog.open()
                }

                PdsButton {
                    text: page.t("bg.remove")
                    icon: "\uf1f8"
                    variant: "outline"
                    enabled: backend.previewImage.length > 0
                    onClicked: backend.clearImage()
                }
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("bg.blur")
                from: 0
                to: 40
                stepSize: 1
                suffix: " px"
                value: backend.imageBlur
                onMoved: backend.imageBlur = Math.round(value)
            }

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("bg.brightness")
                from: 20
                to: 120
                stepSize: 1
                suffix: "%"
                value: backend.imageBrightness
                onMoved: backend.imageBrightness = Math.round(value)
            }

            PdsSelect {
                Layout.fillWidth: true
                label: page.t("bg.fit")
                model: page.fitModel
                value: backend.imageFit
                onSelected: backend.imageFit = value
            }

            PdsCheckRow {
                title: page.t("bg.embed")
                hint: page.t("bg.embedHint")
                checked: backend.embedImage
                onToggled: backend.embedImage = checked
            }
        }

        Card {
            Layout.fillWidth: true
            title: page.t("background.title")
            icon: "\uf05a"

            Text {
                Layout.fillWidth: true
                text: page.t("bg.hint")
                color: Theme.textDim
                font.family: Theme.fontFamily
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                lineHeight: 1.35
            }
        }

        Item { Layout.preferredHeight: 4 }
    }

    FileDialog {
        id: imageDialog
        title: page.t("bg.pick")
        fileMode: FileDialog.OpenFile
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.bmp)", "All files (*)"]

        onAccepted: backend.setImageFromUrl(selectedFile)
    }
}
