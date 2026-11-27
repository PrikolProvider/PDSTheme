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
        var cards = [radiusCard, buttonsCard, avatarCard, messagesCard, scrollCard]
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
                entranceTimers[i].interval = i * 70
                entranceTimers[i].target = card
                entranceTimers[i].restart()
            }
        }
    }

    property var entranceTimers: [
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page),
        Qt.createQmlObject('import QtQuick; Timer { property Item target; repeat: false; onTriggered: { target.opacity = 1; target.transform = [{ type: "Translate", y: 0 }] } }', page)
    ]

    Component.onCompleted: {
        var timer = Qt.createQmlObject('import QtQuick; Timer { interval: 0; running: true; repeat: false; onTriggered: page.runEntranceAnim() }', page, "deferTimer")
    }

    function avatarRadius(shape, size) {
        if (shape === "circle") return size / 2
        if (shape === "squircle") return size * 0.32
        return size * 0.08
    }

    function styleBg(style) {
        if (style === "filled") return backend.accent
        if (style === "soft") return Theme.alpha(backend.accent, 0.18)
        if (style === "outline") return "transparent"
        return Theme.alpha(backend.textColor, 0.10)
    }

    function styleFg(style) {
        if (style === "filled") return Theme.isLight(backend.accent) ? "#071014" : "#ffffff"
        if (style === "soft") return backend.accent
        if (style === "outline") return backend.textColor
        return backend.textColor
    }

    readonly property var buttonModel: [
        { value: "filled", label: t("shape.filled") },
        { value: "soft", label: t("shape.soft") },
        { value: "outline", label: t("shape.outline") },
        { value: "glass", label: t("shape.glass") }
    ]

    readonly property var messageModel: [
        { value: "flat", label: t("shape.flat") },
        { value: "bubble", label: t("shape.bubble") }
    ]

    readonly property var scrollModel: [
        { value: "accent", label: t("shape.scrollAccent") },
        { value: "minimal", label: t("shape.scrollMinimal") },
        { value: "hidden", label: t("shape.scrollHidden") }
    ]

    ColumnLayout {
        width: page.availableWidth
        spacing: 16

        Card {
            id: radiusCard
            Layout.fillWidth: true
            title: page.t("shape.radiusTitle")
            subtitle: page.t("shape.radiusSubtitle")
            icon: "\uf1fc"
            opacity: 1
            transform: []

            PdsSlider {
                Layout.fillWidth: true
                label: page.t("shape.radius")
                from: 0
                to: 28
                stepSize: 1
                suffix: " px"
                value: backend.radius
                onMoved: backend.radius = Math.round(value)
            }

            Rectangle {
                Layout.fillWidth: true
                height: 100
                radius: 14
                color: Theme.surface
                border.width: 1
                border.color: Theme.outline

                Row {
                    anchors.centerIn: parent
                    spacing: 16

                    Rectangle {
                        width: 104
                        height: 42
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
                        width: 44
                        height: 44
                        radius: page.avatarRadius(backend.avatarShape, 44)
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.alpha(backend.accent, 0.95) }
                            GradientStop { position: 1; color: Theme.alpha(backend.accent, 0.45) }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "N"
                            color: "#071014"
                            font.family: backend.fontFamily
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }
                    }

                    Rectangle {
                        width: 168
                        height: 58
                        radius: backend.messageStyle === "bubble" ? backend.radius * 1.5 : backend.radius * 0.6
                        color: Theme.surfaceHigh
                        border.width: 1
                        border.color: Theme.outline

                        Text {
                            anchors.fill: parent
                            anchors.margins: 10
                            text: "This is how a message bubble feels."
                            color: backend.textColor
                            font.family: backend.fontFamily
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: page.t("shape.radiusHint")
                color: Theme.textFaint
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
        }

        Card {
            id: buttonsCard
            Layout.fillWidth: true
            title: page.t("shape.buttonsTitle")
            subtitle: page.t("shape.buttonsSubtitle")
            icon: "\uf0d0"
            opacity: 1
            transform: []

            Segmented {
                Layout.fillWidth: true
                model: page.buttonModel
                current: backend.buttonStyle
                onSelected: backend.buttonStyle = value
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                Repeater {
                    model: page.buttonModel

                    Rectangle {
                        id: styleTile
                        required property var modelData
                        readonly property bool active: backend.buttonStyle === modelData.value

                        Layout.fillWidth: true
                        Layout.preferredHeight: 64
                        radius: 12
                        color: Theme.bgSoft
                        border.width: styleTile.active ? 2 : 1
                        border.color: styleTile.active ? backend.accent : Theme.outline

                        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(128, parent.width - 28)
                            height: 34
                            radius: backend.radius
                            color: page.styleBg(styleTile.modelData.value)
                            border.width: styleTile.modelData.value === "outline" ? 1 : 0
                            border.color: backend.accent

                            Text {
                                anchors.centerIn: parent
                                text: styleTile.modelData.label
                                color: page.styleFg(styleTile.modelData.value)
                                font.family: backend.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.buttonStyle = styleTile.modelData.value
                        }
                    }
                }
            }
        }

        Card {
            id: avatarCard
            Layout.fillWidth: true
            title: page.t("shape.avatarTitle")
            subtitle: page.t("shape.avatarSubtitle")
            icon: "\uf007"
            opacity: 1
            transform: []

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: [
                        { value: "circle", label: t("shape.circle") },
                        { value: "squircle", label: t("shape.squircle") },
                        { value: "square", label: t("shape.square") }
                    ]

                    Rectangle {
                        id: shapeTile
                        required property var modelData
                        readonly property bool active: backend.avatarShape === modelData.value

                        Layout.fillWidth: true
                        Layout.preferredHeight: 104
                        radius: 12
                        color: Theme.bgSoft
                        border.width: shapeTile.active ? 2 : 1
                        border.color: shapeTile.active ? backend.accent : Theme.outline

                        Behavior on border.color { ColorAnimation { duration: Theme.anim } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 9

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 48
                                height: 48
                                radius: page.avatarRadius(shapeTile.modelData.value, 48)
                                gradient: Gradient {
                                    GradientStop { position: 0; color: Theme.alpha(backend.accent, 0.95) }
                                    GradientStop { position: 1; color: Theme.alpha(backend.accent, 0.40) }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "M"
                                    color: "#071014"
                                    font.family: backend.fontFamily
                                    font.pixelSize: 17
                                    font.weight: Font.Bold
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: shapeTile.modelData.label
                                color: shapeTile.active ? backend.textColor : Theme.textDim
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.avatarShape = shapeTile.modelData.value
                        }
                    }
                }
            }
        }

        Card {
            id: messagesCard
            Layout.fillWidth: true
            title: page.t("shape.messagesTitle")
            subtitle: page.t("shape.messagesSubtitle")
            icon: "\uf075"
            opacity: 1
            transform: []

            Segmented {
                Layout.fillWidth: true
                model: page.messageModel
                current: backend.messageStyle
                onSelected: backend.messageStyle = value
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
                    anchors.right: parent.right
                    anchors.margins: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Rectangle {
                        width: 34
                        height: 34
                        radius: page.avatarRadius(backend.avatarShape, 34)
                        color: Theme.alpha(Theme.rose, 0.85)

                        Text {
                            anchors.centerIn: parent
                            text: "M"
                            color: "#170a0c"
                            font.family: backend.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }
                    }

                    Rectangle {
                        width: parent.width - 44
                        height: 54
                        radius: backend.messageStyle === "bubble" ? backend.radius * 1.4 : backend.radius * 0.4
                        color: backend.messageStyle === "bubble"
                               ? Theme.alpha(backend.accent, 0.10)
                               : "transparent"

                        Column {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: backend.messageStyle === "bubble" ? 12 : 0
                            anchors.rightMargin: backend.messageStyle === "bubble" ? 12 : 0
                            spacing: 3

                            Text {
                                text: "Mira  ·  Today at 10:24"
                                color: Theme.rose
                                font.family: backend.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                            }

                            Text {
                                width: parent.width
                                text: "Flat is clean, bubbles are cozy. Both look great here."
                                color: backend.textColor
                                font.family: backend.fontFamily
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }
        }

        Card {
            id: scrollCard
            Layout.fillWidth: true
            title: page.t("shape.scrollTitle")
            subtitle: page.t("shape.scrollSubtitle")
            icon: "\uf0c9"
            opacity: 1
            transform: []

            Segmented {
                Layout.fillWidth: true
                model: page.scrollModel
                current: backend.scrollbarStyle
                onSelected: backend.scrollbarStyle = value
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: page.scrollModel

                    Rectangle {
                        id: scrollTile
                        required property var modelData
                        readonly property bool active: backend.scrollbarStyle === modelData.value

                        Layout.fillWidth: true
                        Layout.preferredHeight: 96
                        radius: 12
                        color: Theme.bgSoft
                        border.width: scrollTile.active ? 2 : 1
                        border.color: scrollTile.active ? backend.accent : Theme.outline

                        Rectangle {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -8
                            width: 7
                            height: 62
                            radius: 4
                            color: Theme.alpha(backend.textColor, 0.06)

                            Rectangle {
                                width: parent.width
                                height: 24
                                radius: 4
                                color: scrollTile.modelData.value === "accent" ? backend.accent
                                     : scrollTile.modelData.value === "minimal" ? Theme.alpha(backend.textColor, 0.45)
                                     : "transparent"
                                border.width: scrollTile.modelData.value === "hidden" ? 1 : 0
                                border.color: Theme.alpha(backend.textColor, 0.25)
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 9
                            text: scrollTile.modelData.label
                            color: scrollTile.active ? backend.textColor : Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: backend.scrollbarStyle = scrollTile.modelData.value
                        }
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 4 }
    }
}
