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

    signal resetRequested()

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }

    function runEntranceAnim() {
        var cards = [identityCard, presetsCard, projectCard]
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i]
            if (card) {
                card.opacity = 0
                card.transform = [{ type: "Translate", y: 20 }]
            }
        }
        // Stagger the entrance animations
        for (var i = 0; i < cards.length; i++) {
            var card = cards[i]
            if (card) {
                entranceTimers[i].interval = i * 80
                entranceTimers[i].target = card
                entranceTimers[i].restart()
            }
        }
    }

    // Pre-create timers for stagger animation
    property var entranceTimers: [
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page)
    ]

    Component.onCompleted: {
        // Defer to ensure child items are initialized
        var timer = Qt.createQmlObject('import QtQuick; Timer { interval: 0; running: true; repeat: false; onTriggered: page.runEntranceAnim() }', page, "deferTimer")
    }

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            id: identityCard
            Layout.fillWidth: true
            title: page.t("identity.title")
            subtitle: page.t("identity.subtitle")
            icon: "\uf031"
            opacity: 1
            transform: []

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                PdsField {
                    Layout.fillWidth: true
                    label: page.t("identity.name")
                    placeholder: page.t("identity.namePh")
                    text: backend.themeName
                    onTextChanged: backend.themeName = text
                }

                PdsField {
                    Layout.preferredWidth: 130
                    label: page.t("identity.version")
                    placeholder: "1.0.0"
                    text: backend.themeVersion
                    onTextChanged: backend.themeVersion = text
                }
            }

            PdsField {
                Layout.fillWidth: true
                label: page.t("identity.description")
                placeholder: page.t("identity.descriptionPh")
                text: backend.themeDescription
                onTextChanged: backend.themeDescription = text
            }

            PdsField {
                Layout.fillWidth: true
                label: page.t("identity.author")
                placeholder: page.t("identity.authorPh")
                text: backend.themeAuthor
                onTextChanged: backend.themeAuthor = text
            }
        }

        Card {
            id: presetsCard
            Layout.fillWidth: true
            title: page.t("presets.title")
            subtitle: page.t("presets.subtitle")
            icon: "\uf0d0"
            opacity: 1
            transform: []

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                Repeater {
                    model: backend.presets

                    Rectangle {
                        id: tile
                        required property var modelData

                        readonly property bool active: backend.accent.toLowerCase() === String(modelData.accent).toLowerCase()

                        Layout.fillWidth: true
                        Layout.preferredHeight: 86
                        radius: 14
                        border.width: tile.active ? 2 : 1
                        border.color: tile.active ? modelData.accent
                                    : tileMouse.containsMouse ? Theme.alpha(modelData.accent, 0.65)
                                    : Theme.outline
                        gradient: Gradient {
                            GradientStop { position: 0; color: modelData.bgPrimary }
                            GradientStop { position: 1; color: modelData.bgTertiary }
                        }
                        scale: tileMouse.pressed ? 0.985 : 1
                        clip: true

                        Behavior on border.color { ColorAnimation { duration: Theme.anim } }
                        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 12
                            spacing: 8

                            Text {
                                text: page.t("preset." + tile.modelData.key)
                                color: tile.modelData.textColor
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            Row {
                                spacing: 4

                                Repeater {
                                    model: [tile.modelData.accent,
                                            tile.modelData.bgPrimary,
                                            tile.modelData.bgSecondary,
                                            tile.modelData.textColor,
                                            tile.modelData.mutedColor]

                                    Rectangle {
                                        required property var modelData
                                        width: 12
                                        height: 12
                                        radius: 4
                                        color: modelData
                                        border.width: 1
                                        border.color: Theme.alpha("#000000", 0.25)
                                    }
                                }
                            }
                        }

                        Rectangle {
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.top: parent.top
                            anchors.topMargin: 12
                            width: 30
                            height: 18
                            radius: 9
                            color: Theme.alpha("#000000", 0.28)

                            Text {
                                anchors.centerIn: parent
                                text: "Aa"
                                color: tile.modelData.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: 9
                                font.weight: Font.Bold
                            }
                        }

                        MouseArea {
                            id: tileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.applyPreset(tile.modelData.key)
                        }
                    }
                }
            }

            PdsButton {
                Layout.alignment: Qt.AlignLeft
                text: page.t("presets.surprise")
                icon: "\uf074"
                variant: "tonal"
                onClicked: backend.randomize()
            }
        }

        Card {
            id: projectCard
            Layout.fillWidth: true
            title: page.t("project.title")
            subtitle: page.t("project.subtitle")
            icon: "\uf0c7"
            opacity: 1
            transform: []

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                PdsButton {
                    text: page.t("project.save")
                    icon: "\uf0c7"
                    variant: "tonal"
                    onClicked: saveProjectDialog.open()
                }

                PdsButton {
                    text: page.t("project.load")
                    icon: "\uf07c"
                    variant: "outline"
                    onClicked: loadProjectDialog.open()
                }

                Item { Layout.fillWidth: true }

                PdsButton {
                    text: page.t("project.reset")
                    icon: "\uf021"
                    variant: "danger"
                    onClicked: page.resetRequested()
                }
            }
        }

        Item { Layout.preferredHeight: 4 }
    }

    FileDialog {
        id: saveProjectDialog
        title: page.t("project.save")
        fileMode: FileDialog.SaveFile
        nameFilters: ["PDSTheme project (*.pds.json)", "JSON (*.json)"]
        defaultSuffix: "json"

        onAccepted: {
            if (backend.saveProject(selectedFile))
                backend.notify(page.t("toast.saved"))
            else
                backend.notify(page.t("toast.error"))
        }
    }

    FileDialog {
        id: loadProjectDialog
        title: page.t("project.load")
        fileMode: FileDialog.OpenFile
        nameFilters: ["PDSTheme project (*.pds.json)", "JSON (*.json)"]

        onAccepted: {
            if (backend.loadProject(selectedFile))
                backend.notify(page.t("toast.loaded"))
            else
                backend.notify(page.t("toast.error"))
        }
    }
}
