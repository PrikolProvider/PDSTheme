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

    implicitWidth: 292
    color: "#0a0910"

    Rectangle {
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: Theme.alpha(Theme.text, 0.045)
    }

    // Soft lavender wash in the top-left corner.
    Rectangle {
        width: 240
        height: 240
        x: -100
        y: -120
        radius: 120
        color: Theme.alpha(Theme.accent, 0.075)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.topMargin: 14
        anchors.bottomMargin: 16
        spacing: 12

        // ------------------------------------------------------------ brand
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            spacing: 11

            Rectangle {
                width: 40
                height: 40
                radius: 13
                gradient: Gradient {
                    GradientStop { position: 0; color: "#dfc7ff" }
                    GradientStop { position: 1; color: "#8b5cf6" }
                }

                RectangularShadow {
                    anchors.fill: parent
                    radius: parent.radius
                    blur: 24
                    color: Theme.alpha(Theme.accent, 0.45)
                    offset.y: 6
                    z: -1
                }

                Text {
                    anchors.centerIn: parent
                    text: "P"
                    color: Theme.accentInk
                    font.family: Theme.fontFamily
                    font.pixelSize: 19
                    font.weight: Font.Bold
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: "PDSTheme"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                }

                Text {
                    text: root.t("app.tagline")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }
        }

        // ----------------------------------------------------------- search
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            radius: 12
            color: Theme.alpha(Theme.text, 0.045)
            border.width: 1
            border.color: searchField.activeFocus ? Theme.alpha(Theme.accent, 0.55) : Theme.alpha(Theme.text, 0.06)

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
                    Layout.leftMargin: 4
                    Layout.topMargin: 4
                    Layout.bottomMargin: 3
                    text: root.t("sidebar.themeGroup").toUpperCase()
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                    font.weight: Font.DemiBold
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
                    Layout.leftMargin: 4
                    Layout.topMargin: 14
                    Layout.bottomMargin: 3
                    text: root.t("sidebar.studioGroup").toUpperCase()
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                    font.weight: Font.DemiBold
                }

                NavItem {
                    Layout.fillWidth: true
                    label: root.t("top.export")
                    icon: "\uf019"
                    onClicked: root.exportRequested()
                }

                NavItem {
                    Layout.fillWidth: true
                    label: root.t("sidebar.about")
                    icon: "\uf05a"
                    onClicked: root.aboutRequested()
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
            color: Theme.alpha(Theme.text, 0.055)
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                width: 28
                height: 28
                radius: 9
                color: Theme.alpha(Theme.accent, 0.12)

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
                color: langMouse.containsMouse ? Theme.alpha(Theme.text, 0.06) : "transparent"
                border.width: 1
                border.color: langMouse.containsMouse ? Theme.alpha(Theme.accent, 0.30) : Theme.alpha(Theme.text, 0.06)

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
                        color: Theme.textDim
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
                color: verMouse.containsMouse ? Theme.alpha(Theme.text, 0.06) : "transparent"
                border.width: 1
                border.color: Theme.alpha(Theme.text, 0.06)

                Text {
                    anchors.centerIn: parent
                    text: "v1.0"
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
