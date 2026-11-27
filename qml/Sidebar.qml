import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import "Theme.js" as Theme
import "components"

Rectangle {
    id: root

    property int currentPage: 0
    property string query: ""
    property bool startEntrance: false
    signal navigate(int index)
    signal aboutRequested()
    signal exportRequested()

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }

    function matches(key) {
        if (root.query.length === 0)
            return true
        return root.t("nav." + key).toLowerCase().indexOf(root.query.toLowerCase()) >= 0
    }

    readonly property var navModel: [
        { key: "general", icon: "\uf013" },
        { key: "typography", icon: "\uf031" },
        { key: "colors", icon: "\uf53f" },
        { key: "background", icon: "\uf03e" },
        { key: "shape", icon: "\uf1fc" },
        { key: "effects", icon: "\uf0d0" }
    ]

    // Entrance animations - call runEntranceAnim() from parent after splash
    function runEntranceAnim() {
        titleAnim.start()
        taglineAnim.start()
        navAnim.start()
    }

    implicitWidth: 292
    color: Theme.bg

    Rectangle {
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: Theme.outlineSoft
    }

    // Warm amber wash in the top-left corner.
    Rectangle {
        width: 280
        height: 280
        x: -120
        y: -140
        radius: 140
        color: Theme.accentSoft
    }

    ColumnLayout {
        id: sidebarLayout
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.topMargin: 14
        anchors.bottomMargin: 16
        spacing: 12

        // Reusable timer for stagger animations
        Timer {
            id: staggerTimer
            property var target: null
            repeat: false
            onTriggered: {
                if (staggerTimer.target) {
                    staggerTimer.target.transform = [{ type: "Translate", y: 0 }]
                }
            }
        }

        SequentialAnimation {
            id: navAnim
            running: false
            ScriptAction {
                script: {
                    for (var i = 0; i < navColumn.children.length; i++) {
                        var child = navColumn.children[i]
                        if (child.opacity !== undefined) {
                            child.opacity = 0
                            child.transform = [{ type: "Translate", y: 10 }]
                        }
                    }
                    staggerAnim.start()
                }
            }
        }

        SequentialAnimation {
            id: staggerAnim
            running: false
            property int index: 0
            property var items: [themeGroupLabel, studioGroupLabel, exportNavItem, aboutNavItem]
            ScriptAction {
                script: {
                    var allItems = staggerAnim.items.concat()
                    // Add NavItems from repeater
                    for (var i = 0; i < navColumn.children.length; i++) {
                        var child = navColumn.children[i]
                        if (child.objectName === "NavItem" || (child.opacity !== undefined && child !== themeGroupLabel && child !== studioGroupLabel && child !== exportNavItem && child !== aboutNavItem)) {
                            allItems.push(child)
                        }
                    }
                    if (staggerAnim.index < allItems.length) {
                        var child = allItems[staggerAnim.index]
                        if (child && child.opacity !== undefined) {
                            child.opacity = 1
                            // Use the reusable timer with proper target
                            staggerTimer.interval = staggerAnim.index * 50
                            staggerTimer.target = child
                            staggerTimer.restart()
                        }
                        staggerAnim.index++
                        staggerAnim.restart()
                    }
                }
            }
            PauseAnimation { duration: 50 }
        }

        // ------------------------------------------------------------ brand
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            spacing: 11

            Image {
                id: brandLogo
                width: 40
                height: 40
                source: "../assets/icon.svg"
                sourceSize.width: 80
                sourceSize.height: 80
                smooth: true
                antialiasing: true
                mipmap: true

                transform: [
                    Scale { id: logoScale; xScale: 1; yScale: 1 }
                ]

                // Glow rectangle behind logo
                Rectangle {
                    id: logoGlow
                    anchors.centerIn: parent
                    width: 48
                    height: 48
                    radius: 16
                    color: Theme.alpha(Theme.amber, 0.25)
                    opacity: 0
                    Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                    Behavior on radius { NumberAnimation { duration: 1200; easing.type: Easing.InOutSine } }
                    z: -1
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    onEntered: {
                        logoGlow.opacity = 1
                        logoScale.xScale = 1.05
                        logoScale.yScale = 1.05
                        glowPulse.start()
                    }
                    onExited: {
                        logoGlow.opacity = 0
                        logoScale.xScale = 1
                        logoScale.yScale = 1
                    }
                }

                SequentialAnimation {
                    id: glowPulse
                    running: false
                    NumberAnimation { target: logoGlow; property: "opacity"; from: 0.25; to: 0.45; duration: 1200; easing.type: Easing.InOutSine; loops: Animation.Infinite }
                    NumberAnimation { target: logoGlow; property: "radius"; from: 16; to: 20; duration: 1200; easing.type: Easing.InOutSine; loops: Animation.Infinite }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    id: brandTitle
                    text: "PDSTheme"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                    opacity: 1
                    transform: Translate { id: brandTitleTranslate; y: 0 }
                }

                Text {
                    id: brandTagline
                    text: root.t("app.tagline")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    opacity: 1
                    transform: Translate { id: brandTaglineTranslate; y: 0 }
                }
            }
        }

        // ----------------------------------------------------------- search
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            radius: 12
            color: Theme.bgSoft
            border.width: 1
            border.color: searchField.activeFocus ? Theme.accent : Theme.outlineSoft

            Behavior on border.color { ColorAnimation { duration: Theme.anim } }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 10
                spacing: 9

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uf002"
                    color: searchField.activeFocus ? Theme.accent : Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 11

                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                }

                TextField {
                    id: searchField
                    width: parent.width - 28
                    anchors.verticalCenter: parent.verticalCenter
                    padding: 0
                    text: root.query
                    placeholderText: root.t("sidebar.search")
                    placeholderTextColor: Theme.textFaint
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    selectionColor: Theme.alpha(Theme.accent, 0.35)
                    selectedTextColor: Theme.text
                    background: null
                    onTextEdited: root.query = text

                    Binding {
                        target: searchField
                        property: "text"
                        value: root.query
                        when: !searchField.activeFocus
                        restoreMode: Binding.RestoreNone
                    }
                }
            }
        }

        // ------------------------------------------------------------- nav
        Flickable {
            id: navFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: width
            contentHeight: navColumn.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: navColumn
                width: navFlick.width
                spacing: 5

                Text {
                    id: themeGroupLabel
                    Layout.leftMargin: 4
                    Layout.topMargin: 4
                    Layout.bottomMargin: 3
                    text: root.t("sidebar.themeGroup").toUpperCase()
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                    font.weight: Font.DemiBold
                    opacity: 0
                    transform: Translate { y: 8 }
                }

                Repeater {
                    model: root.navModel

                    NavItem {
                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        Layout.preferredHeight: visible ? 44 : 0
                        visible: root.matches(modelData.key)
                        label: root.t("nav." + modelData.key)
                        icon: modelData.icon
                        active: root.currentPage === index
                        onClicked: root.navigate(index)
                    }
                }

                Text {
                    id: studioGroupLabel
                    Layout.leftMargin: 4
                    Layout.topMargin: 14
                    Layout.bottomMargin: 3
                    text: root.t("sidebar.studioGroup").toUpperCase()
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                    font.weight: Font.DemiBold
                    opacity: 0
                    transform: Translate { y: 8 }
                }

                NavItem {
                    id: exportNavItem
                    Layout.fillWidth: true
                    label: root.t("top.export")
                    icon: "\uf019"
                    onClicked: root.exportRequested()
                    opacity: 0
                    transform: Translate { y: 8 }
                }

                NavItem {
                    id: aboutNavItem
                    Layout.fillWidth: true
                    label: root.t("sidebar.about")
                    icon: "\uf05a"
                    onClicked: root.aboutRequested()
                    opacity: 0
                    transform: Translate { y: 8 }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    visible: !root.matches("general") && root.query.length > 0
                              && !root.matches("typography") && !root.matches("colors")
                              && !root.matches("background") && !root.matches("shape")
                              && !root.matches("effects")
                    horizontalAlignment: Text.AlignHCenter
                    text: root.t("sidebar.noResults")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }

                Item { Layout.preferredHeight: 8 }
            }
        }

        // ---------------------------------------------------------- footer
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Theme.outlineSoft
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                width: 28
                height: 28
                radius: 9
                color: Theme.accentSoft

                Text {
                    anchors.centerIn: parent
                    text: sfx.enabled ? "\uf028" : "\uf026"
                    color: sfx.enabled ? Theme.accent : Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 12

                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: root.t("sidebar.sound")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Text {
                    text: root.t("sidebar.soundHint")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }
            }

            PdsSwitch {
                checked: sfx.enabled
                onToggled: function(value) {
                    if (value) {
                        sfx.enabled = true
                        sfx.play("toggle_on")
                    } else {
                        sfx.play("toggle_off")
                        sfx.enabled = false
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                radius: 10
                color: langMouse.containsMouse ? Theme.surface : Theme.surface
                border.width: 1
                border.color: langMouse.containsMouse ? Theme.accent : Theme.surface

                Behavior on color { ColorAnimation { duration: Theme.anim } }
                Behavior on border.color { ColorAnimation { duration: Theme.anim } }

                Row {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\uf0ac"
                        color: Theme.textFaint
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: i18n.lang === "ru" ? "Русский" : "English"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }

                MouseArea {
                    id: langMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        sfx.play("select")
                        i18n.setLang(i18n.lang === "en" ? "ru" : "en")
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                radius: 10
                color: verMouse.containsMouse ? Theme.surface : Theme.surface
                border.width: 1
                border.color: Theme.surface

                Text {
                    anchors.centerIn: parent
                    text: "v1.8"
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }

                MouseArea {
                    id: verMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.aboutRequested()
                }
            }
        }
    }
}
