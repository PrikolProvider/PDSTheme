import QtQuick
import "../Theme.js" as Theme
import "../components"

Item {
    id: root

    implicitWidth: 960
    implicitHeight: 620
    property bool compact: false

    readonly property real a: Math.max(0.25, Math.min(1.0, backend.surfaceOpacity / 100.0))
    readonly property bool membersVisible: !compact
    readonly property string serverName: backend.themeName.length > 0 ? backend.themeName : "Nebula Lounge"

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }

    function c(hex, alpha) {
        var col = Qt.color(hex)
        return Qt.rgba(col.r, col.g, col.b, alpha)
    }

    function panel(hex) {
        return c(hex, root.a)
    }

    function bubbleBg() {
        if (backend.messageStyle !== "bubble") return "transparent"
        return c(Theme.mix(backend.bgSecondary, backend.textColor, 0.055), Math.min(1.0, root.a + 0.08))
    }

    function accentA(alpha) {
        return c(backend.accent, alpha)
    }

    function textA(alpha) {
        return c(backend.textColor, alpha)
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 14
        clip: true
        color: root.panel(backend.bgTertiary)
        border.width: 1
        border.color: Theme.alpha("#ffffff", 0.10)

        ThemeBackground {
            anchors.fill: parent
            vignette: true
        }

        // ---------------------------------------------------------- title bar
        Rectangle {
            id: titleBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 30
            color: root.c(backend.bgTertiary, Math.min(1.0, root.a + 0.12))

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 7

                Repeater {
                    model: ["#f87171", "#fbbf24", "#34d399"]
                    Rectangle {
                        required property string modelData
                        width: 9
                        height: 9
                        radius: 4.5
                        color: modelData
                        opacity: 0.85
                    }
                }
            }

            DText {
                anchors.centerIn: parent
                text: "Discord"
                tint: Theme.textFaint
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                DText { text: "\uf068"; tint: Theme.textFaint; font.pixelSize: 9 }
                DText { text: "\uf2d0"; tint: Theme.textFaint; font.pixelSize: 9 }
                DText { text: "\uf00d"; tint: Theme.textFaint; font.pixelSize: 9 }
            }
        }

        // -------------------------------------------------------- server rail
        Rectangle {
            id: serverRail
            anchors.left: parent.left
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            width: 62
            color: root.c(backend.bgTertiary, Math.min(1.0, root.a + 0.06))

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 10
                spacing: 8

                Rectangle {
                    width: 44
                    height: 44
                    radius: backend.radius
                    color: backend.accent

                    DText {
                        anchors.centerIn: parent
                        text: "\uf392"
                        tint: Theme.isLight(backend.accent) ? "#081014" : "#ffffff"
                        font.pixelSize: 18
                    }
                }

                Rectangle {
                    width: 44
                    height: 44
                    radius: backend.avatarShape === "circle" ? 22
                          : backend.avatarShape === "squircle" ? 15 : 8
                    color: root.c("#1b6670", 0.9)
                    border.width: 1
                    border.color: Theme.alpha("#ffffff", 0.14)

                    DText {
                        anchors.centerIn: parent
                        text: "NL"
                        tint: "#e8fffb"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: -13
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: 18
                        radius: 2
                        color: backend.accent
                    }
                }

                Rectangle {
                    width: 44
                    height: 44
                    radius: backend.avatarShape === "circle" ? 22
                          : backend.avatarShape === "squircle" ? 15 : 8
                    color: root.c("#8a5a24", 0.9)
                    border.width: 1
                    border.color: Theme.alpha("#ffffff", 0.14)

                    DText {
                        anchors.centerIn: parent
                        text: "DS"
                        tint: "#fff4e2"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    width: 44
                    height: 44
                    radius: backend.avatarShape === "circle" ? 22
                          : backend.avatarShape === "squircle" ? 15 : 8
                    color: root.c("#2f5f46", 0.9)
                    border.width: 1
                    border.color: Theme.alpha("#ffffff", 0.14)

                    DText {
                        anchors.centerIn: parent
                        text: "PX"
                        tint: "#e9fff3"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                }

                Rectangle {
                    width: 44
                    height: 44
                    radius: 22
                    color: root.c(backend.bgSecondary, 0.6)
                    border.width: 1
                    border.color: Theme.alpha("#ffffff", 0.12)

                    DText {
                        anchors.centerIn: parent
                        text: "\uf067"
                        tint: Theme.green
                        font.pixelSize: 14
                    }
                }
            }
        }

        // ------------------------------------------------------ channel panel
        Rectangle {
            id: channelPanel
            anchors.left: serverRail.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            width: 206
            color: root.panel(backend.bgSecondary)

            Rectangle {
                id: serverHeader
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 46
                color: root.c(backend.bgSecondary, Math.min(1.0, root.a + 0.04))
                border.width: 0

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: root.textA(0.06)
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    DText {
                        width: parent.width - 18
                        text: root.serverName
                        tint: backend.textColor
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    DText {
                        text: "\uf078"
                        tint: Theme.textFaint
                        font.pixelSize: 9
                    }
                }
            }

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: serverHeader.bottom
                anchors.topMargin: 10
                spacing: 2

                DText {
                    leftPadding: 14
                    bottomPadding: 3
                    text: "TEXT CHANNELS"
                    tint: Theme.textFaint
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.1
                }

                Repeater {
                    model: [
                        { name: "general", active: true, unread: false },
                        { name: "design-talk", active: false, unread: false },
                        { name: "showcase", active: false, unread: true },
                        { name: "off-topic", active: false, unread: false }
                    ]

                    Rectangle {
                        required property var modelData
                        width: channelPanel.width - 12
                        x: 6
                        height: 29
                        radius: backend.radius * 0.55
                        color: modelData.active ? root.accentA(0.14)
                              : channelMouse.containsMouse ? root.textA(0.05) : "transparent"

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 7

                            DText {
                                text: "\uf292"
                                tint: modelData.active ? backend.accent : Theme.textFaint
                                font.pixelSize: 12
                            }

                            DText {
                                text: modelData.name
                                tint: modelData.active ? backend.textColor : backend.mutedColor
                                font.pixelSize: 12
                                font.weight: modelData.active ? Font.DemiBold : Font.Normal
                            }
                        }

                        Rectangle {
                            visible: modelData.unread
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 6
                            height: 6
                            radius: 3
                            color: backend.accent
                        }

                        MouseArea {
                            id: channelMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }

                DText {
                    leftPadding: 14
                    topPadding: 10
                    bottomPadding: 3
                    text: "VOICE CHANNELS"
                    tint: Theme.textFaint
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.1
                }

                Repeater {
                    model: [
                        { name: "Lounge", people: 4 },
                        { name: "Focus Room", people: 2 }
                    ]

                    Rectangle {
                        required property var modelData
                        width: channelPanel.width - 12
                        x: 6
                        height: 29
                        radius: backend.radius * 0.55
                        color: voiceMouse.containsMouse ? root.textA(0.05) : "transparent"

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 7

                            DText {
                                text: "\uf028"
                                tint: Theme.textFaint
                                font.pixelSize: 11
                            }

                            DText {
                                text: modelData.name
                                tint: backend.mutedColor
                                font.pixelSize: 12
                            }

                            DText {
                                text: "· " + modelData.people
                                tint: Theme.textFaint
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: voiceMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }

            // user panel
            Rectangle {
                id: userPanel
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 54
                color: root.c(backend.bgTertiary, Math.min(1.0, root.a + 0.1))

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: root.textA(0.06)
                }

                DAvatar {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    name: "You"
                    tint: Theme.blue
                    avatarSize: 30
                    statusTint: Theme.green
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 48
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    DText {
                        text: "you"
                        tint: backend.textColor
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    DText {
                        text: "Online"
                        tint: Theme.green
                        font.pixelSize: 9
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 9

                    DText { text: "\uf130"; tint: backend.mutedColor; font.pixelSize: 11 }
                    DText { text: "\uf025"; tint: backend.mutedColor; font.pixelSize: 11 }
                    DText { text: "\uf013"; tint: backend.mutedColor; font.pixelSize: 11 }
                }
            }
        }

        // --------------------------------------------------------- chat panel
        Rectangle {
            id: chat
            anchors.left: channelPanel.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            width: parent.width - channelPanel.width - serverRail.width - (root.membersVisible ? 190 : 0)
            color: root.panel(backend.bgPrimary)

            Rectangle {
                id: chatHeader
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 47
                color: root.c(backend.bgPrimary, Math.min(1.0, root.a + 0.04))

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: root.textA(0.06)
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    DText {
                        text: "\uf292"
                        tint: Theme.textFaint
                        font.pixelSize: 18
                    }

                    DText {
                        text: "general"
                        tint: backend.textColor
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        width: 1
                        height: 18
                        color: root.textA(0.12)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    DText {
                        text: "Design, palettes and pixel-perfect vibes"
                        tint: backend.mutedColor
                        font.pixelSize: 10
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 13

                    DText { text: "\uf0f3"; tint: backend.mutedColor; font.pixelSize: 12 }
                    DText { text: "\uf08d"; tint: backend.mutedColor; font.pixelSize: 12 }
                    DText { text: "\uf0c0"; tint: backend.mutedColor; font.pixelSize: 12 }

                    Rectangle {
                        width: 116
                        height: 26
                        radius: 13
                        color: root.c("#000000", 0.18)
                        border.width: 1
                        border.color: root.textA(0.06)

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6

                            DText { text: "\uf002"; tint: Theme.textFaint; font.pixelSize: 9 }
                            DText { text: "Search"; tint: Theme.textFaint; font.pixelSize: 9 }
                        }
                    }
                }
            }

            Item {
                id: messageArea
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: chatHeader.bottom
                anchors.bottom: composer.top
                clip: true

                Column {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    anchors.topMargin: 12
                    spacing: 11

                    // message 1
                    Rectangle {
                        width: parent.width
                        height: body1.implicitHeight + (backend.messageStyle === "bubble" ? 20 : 10)
                        radius: backend.messageStyle === "bubble" ? Math.max(8, backend.radius) : 0
                        color: root.bubbleBg()

                        DAvatar {
                            id: ava1
                            x: backend.messageStyle === "bubble" ? 10 : 0
                            y: backend.messageStyle === "bubble" ? 10 : 0
                            name: "Mira"
                            tint: Theme.rose
                            avatarSize: 34
                            statusTint: Theme.green
                        }

                        Column {
                            id: body1
                            x: (backend.messageStyle === "bubble" ? 10 : 0) + 46
                            y: backend.messageStyle === "bubble" ? 10 : 2
                            width: parent.width - ((backend.messageStyle === "bubble" ? 10 : 0) + 46) - (backend.messageStyle === "bubble" ? 10 : 0)
                            spacing: 3

                            Row {
                                spacing: 7

                                DText {
                                    text: "Mira"
                                    tint: Theme.rose
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                Rectangle {
                                    width: 32
                                    height: 13
                                    radius: 4
                                    color: root.accentA(0.18)
                                    anchors.verticalCenter: parent.verticalCenter

                                    DText {
                                        anchors.centerIn: parent
                                        text: "MOD"
                                        tint: backend.accent
                                        font.pixelSize: 6
                                        font.weight: Font.Bold
                                    }
                                }

                                DText {
                                    text: "Today at 10:24"
                                    tint: Theme.textFaint
                                    font.pixelSize: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            DText {
                                width: parent.width
                                text: "Okay, this new theme builder is actually gorgeous. The preview alone sold me."
                                tint: backend.textColor
                                font.pixelSize: backend.messageSize
                                font.weight: backend.fontWeight
                                wrapMode: Text.WordWrap
                                lineHeight: 1.35
                            }

                            Row {
                                spacing: 6
                                topPadding: 2

                                Rectangle {
                                    width: 42
                                    height: 20
                                    radius: 7
                                    color: root.accentA(0.12)
                                    border.width: 1
                                    border.color: root.accentA(0.24)

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4
                                        DText { text: "\uf004"; tint: backend.accent; font.pixelSize: 8 }
                                        DText { text: "4"; tint: backend.accent; font.pixelSize: 9 }
                                    }
                                }

                                Rectangle {
                                    width: 42
                                    height: 20
                                    radius: 7
                                    color: root.textA(0.06)
                                    border.width: 1
                                    border.color: root.textA(0.10)

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 4
                                        DText { text: "\uf0e7"; tint: backend.mutedColor; font.pixelSize: 8 }
                                        DText { text: "2"; tint: backend.mutedColor; font.pixelSize: 9 }
                                    }
                                }
                            }
                        }
                    }

                    // message 2
                    Rectangle {
                        width: parent.width
                        height: body2.implicitHeight + (backend.messageStyle === "bubble" ? 20 : 10)
                        radius: backend.messageStyle === "bubble" ? Math.max(8, backend.radius) : 0
                        color: root.bubbleBg()

                        DAvatar {
                            x: backend.messageStyle === "bubble" ? 10 : 0
                            y: backend.messageStyle === "bubble" ? 10 : 0
                            name: "Kai"
                            tint: Theme.blue
                            avatarSize: 34
                            statusTint: Theme.amber
                        }

                        Column {
                            id: body2
                            x: (backend.messageStyle === "bubble" ? 10 : 0) + 46
                            y: backend.messageStyle === "bubble" ? 10 : 2
                            width: parent.width - ((backend.messageStyle === "bubble" ? 10 : 0) + 46) - (backend.messageStyle === "bubble" ? 10 : 0)
                            spacing: 3

                            Row {
                                spacing: 7

                                DText {
                                    text: "Kai"
                                    tint: Theme.blue
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                DText {
                                    text: "Today at 10:25"
                                    tint: Theme.textFaint
                                    font.pixelSize: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            DText {
                                width: parent.width
                                text: "Midnight Tide + squircle avatars = chef's kiss."
                                tint: backend.textColor
                                font.pixelSize: backend.messageSize
                                font.weight: backend.fontWeight
                                wrapMode: Text.WordWrap
                                lineHeight: 1.35
                            }
                        }
                    }

                    // message 3
                    Rectangle {
                        width: parent.width
                        height: body3.implicitHeight + (backend.messageStyle === "bubble" ? 20 : 10)
                        radius: backend.messageStyle === "bubble" ? Math.max(8, backend.radius) : 0
                        color: root.bubbleBg()

                        DAvatar {
                            x: backend.messageStyle === "bubble" ? 10 : 0
                            y: backend.messageStyle === "bubble" ? 10 : 0
                            name: "Nova"
                            tint: Theme.green
                            avatarSize: 34
                            statusTint: Theme.green
                        }

                        Column {
                            id: body3
                            x: (backend.messageStyle === "bubble" ? 10 : 0) + 46
                            y: backend.messageStyle === "bubble" ? 10 : 2
                            width: parent.width - ((backend.messageStyle === "bubble" ? 10 : 0) + 46) - (backend.messageStyle === "bubble" ? 10 : 0)
                            spacing: 3

                            DText {
                                text: "Replying to Mira"
                                tint: Theme.textFaint
                                font.pixelSize: 9
                            }

                            Row {
                                spacing: 7

                                DText {
                                    text: "Nova"
                                    tint: Theme.green
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                DText {
                                    text: "Today at 10:26"
                                    tint: Theme.textFaint
                                    font.pixelSize: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            DText {
                                width: parent.width
                                textFormat: Text.StyledText
                                text: "Try lowering surface opacity — the wallpaper shows through beautifully. <font color=\"" + backend.accent + "\">@Mira</font>"
                                tint: backend.textColor
                                font.pixelSize: backend.messageSize
                                font.weight: backend.fontWeight
                                wrapMode: Text.WordWrap
                                lineHeight: 1.35
                            }
                        }
                    }

                    // message 4
                    Rectangle {
                        width: parent.width
                        height: body4.implicitHeight + (backend.messageStyle === "bubble" ? 20 : 10)
                        radius: backend.messageStyle === "bubble" ? Math.max(8, backend.radius) : 0
                        color: root.bubbleBg()

                        DAvatar {
                            x: backend.messageStyle === "bubble" ? 10 : 0
                            y: backend.messageStyle === "bubble" ? 10 : 0
                            name: "Leo"
                            tint: Theme.amber
                            avatarSize: 34
                            statusTint: Theme.textFaint
                            online: false
                        }

                        Column {
                            id: body4
                            x: (backend.messageStyle === "bubble" ? 10 : 0) + 46
                            y: backend.messageStyle === "bubble" ? 10 : 2
                            width: parent.width - ((backend.messageStyle === "bubble" ? 10 : 0) + 46) - (backend.messageStyle === "bubble" ? 10 : 0)
                            spacing: 4

                            Row {
                                spacing: 7

                                DText {
                                    text: "Leo"
                                    tint: Theme.amber
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                DText {
                                    text: "Today at 10:27"
                                    tint: Theme.textFaint
                                    font.pixelSize: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            Rectangle {
                                width: Math.min(300, parent.width)
                                height: 78
                                radius: Math.max(8, backend.radius)
                                color: root.c(Theme.mix(backend.bgSecondary, backend.textColor, 0.05), Math.min(1.0, root.a + 0.08))
                                border.width: 1
                                border.color: root.textA(0.08)

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 66
                                    height: 66
                                    radius: Math.max(6, backend.radius * 0.7)
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: root.c(backend.accent, 0.85) }
                                        GradientStop { position: 1; color: root.c(Theme.mix(backend.accent, "#081014", 0.55), 0.95) }
                                    }

                                    DText {
                                        anchors.centerIn: parent
                                        text: "\uf03e"
                                        tint: "#081014"
                                        font.pixelSize: 20
                                    }
                                }

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 82
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3

                                    DText {
                                        text: "moodboard.png"
                                        tint: backend.accent
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                    }

                                    DText {
                                        text: "PNG · 2.4 MB"
                                        tint: Theme.textFaint
                                        font.pixelSize: 9
                                    }
                                }

                                DText {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "\uf019"
                                    tint: backend.mutedColor
                                    font.pixelSize: 12
                                }
                            }

                            DText {
                                width: parent.width
                                text: "Found our new wallpaper. Thoughts?"
                                tint: backend.textColor
                                font.pixelSize: backend.messageSize
                                font.weight: backend.fontWeight
                                wrapMode: Text.WordWrap
                                lineHeight: 1.35
                            }
                        }
                    }
                }
            }

            // composer
            Rectangle {
                id: composer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 75
                color: "transparent"

                Rectangle {
                    id: typingRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 21
                    color: "transparent"

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5

                        Repeater {
                            model: 3
                            Rectangle {
                                required property int index
                                width: 4
                                height: 4
                                radius: 2
                                y: 0
                                color: backend.mutedColor

                                SequentialAnimation on opacity {
                                    running: true
                                    loops: Animation.Infinite
                                    PauseAnimation { duration: index * 160 }
                                    NumberAnimation { from: 0.25; to: 1.0; duration: 320 }
                                    NumberAnimation { from: 1.0; to: 0.25; duration: 320 }
                                    PauseAnimation { duration: 320 - index * 160 }
                                }
                            }
                        }

                        DText {
                            text: "Nova is typing…"
                            tint: Theme.textFaint
                            font.pixelSize: 9
                            leftPadding: 2
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    anchors.bottomMargin: 12
                    height: 44
                    radius: backend.radius * 0.85
                    color: root.c(Theme.mix(backend.bgSecondary, backend.textColor, 0.05), Math.min(1.0, root.a + 0.06))
                    border.width: 1
                    border.color: root.textA(0.07)

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24
                        radius: 12
                        color: root.textA(0.08)

                        DText {
                            anchors.centerIn: parent
                            text: "\uf067"
                            tint: backend.mutedColor
                            font.pixelSize: 10
                        }
                    }

                    DText {
                        anchors.left: parent.left
                        anchors.leftMargin: 42
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.t("preview.placeholder")
                        tint: Theme.textFaint
                        font.pixelSize: 12
                    }

                    Row {
                        anchors.right: sendButton.left
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        DText { text: "\uf06b"; tint: backend.mutedColor; font.pixelSize: 12 }
                        DText { text: "\uf118"; tint: backend.mutedColor; font.pixelSize: 12 }
                    }

                    Rectangle {
                        id: sendButton
                        anchors.right: parent.right
                        anchors.rightMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        width: 31
                        height: 31
                        radius: backend.buttonStyle === "filled" ? backend.radius * 0.75 : backend.radius * 0.6
                        color: backend.buttonStyle === "filled" ? backend.accent
                             : backend.buttonStyle === "soft" ? root.accentA(0.20)
                             : backend.buttonStyle === "outline" ? "transparent"
                             : root.textA(0.10)
                        border.width: backend.buttonStyle === "outline" ? 1 : 0
                        border.color: backend.accent

                        DText {
                            anchors.centerIn: parent
                            text: "\uf1d8"
                            tint: backend.buttonStyle === "filled"
                                  ? (Theme.isLight(backend.accent) ? "#071014" : "#ffffff")
                                  : backend.buttonStyle === "glass" ? backend.textColor : backend.accent
                            font.pixelSize: 13
                        }
                    }
                }
            }
        }

        // ------------------------------------------------------- member list
        Rectangle {
            id: members
            visible: root.membersVisible
            anchors.right: parent.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            width: 190
            color: root.panel(backend.bgSecondary)

            Rectangle {
                anchors.left: parent.left
                width: 1
                height: parent.height
                color: root.textA(0.05)
            }

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 12
                spacing: 2

                DText {
                    leftPadding: 14
                    bottomPadding: 2
                    text: "ONLINE — 12"
                    tint: Theme.textFaint
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.9
                }

                Repeater {
                    model: [
                        { name: "Mira", color: Theme.rose, status: Theme.green, tag: "MOD" },
                        { name: "Nova", color: Theme.green, status: Theme.amber, tag: "" },
                        { name: "Kai", color: Theme.blue, status: Theme.green, tag: "" },
                        { name: "Sable", color: Theme.text, status: Theme.green, tag: "" },
                        { name: "Juno", color: Theme.amber, status: Theme.green, tag: "" }
                    ]

                    Rectangle {
                        required property var modelData
                        width: members.width - 12
                        x: 6
                        height: 30
                        radius: 8
                        color: memberMouse.containsMouse ? root.textA(0.05) : "transparent"

                        DAvatar {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            name: modelData.name
                            tint: modelData.color
                            avatarSize: 21
                            statusTint: modelData.status
                        }

                        DText {
                            anchors.left: parent.left
                            anchors.leftMargin: 36
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                            tint: modelData.color
                            font.pixelSize: 11
                        }

                        Rectangle {
                            visible: modelData.tag.length > 0
                            anchors.left: parent.left
                            anchors.leftMargin: 36 + 34
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: 11
                            radius: 3
                            color: root.accentA(0.16)

                            DText {
                                anchors.centerIn: parent
                                text: modelData.tag
                                tint: backend.accent
                                font.pixelSize: 6
                                font.weight: Font.Bold
                            }
                        }

                        MouseArea {
                            id: memberMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }

                DText {
                    leftPadding: 14
                    topPadding: 10
                    bottomPadding: 2
                    text: "OFFLINE — 8"
                    tint: Theme.textFaint
                    font.pixelSize: 8
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.9
                }

                Repeater {
                    model: [
                        { name: "Leo", color: Theme.amber },
                        { name: "Ash", color: Theme.textDim },
                        { name: "Rin", color: Theme.blue }
                    ]

                    Rectangle {
                        required property var modelData
                        width: members.width - 12
                        x: 6
                        height: 30
                        radius: 8
                        color: offlineMouse.containsMouse ? root.textA(0.05) : "transparent"

                        DAvatar {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            name: modelData.name
                            tint: modelData.color
                            avatarSize: 21
                            online: false
                        }

                        DText {
                            anchors.left: parent.left
                            anchors.leftMargin: 36
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                            tint: Theme.textFaint
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: offlineMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }
        }
    }
}
