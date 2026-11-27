import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Window
import QtCore
import pages
import components
import preview
import "Theme.js" as Theme

ApplicationWindow {
    id: window

    width: 1580
    height: 980
    minimumWidth: 1180
    minimumHeight: 740
    visible: true
    title: "PDSTheme"
    color: Theme.bg
    flags: Qt.Window | Qt.FramelessWindowHint

    property int currentPage: 0
    property bool previewOpen: true
    property bool previewCompact: false
    property real previewWidth: 720
    property bool exportAboutOpen: false
    property real windowEntranceProgress: 0
    property bool splashFinished: false

    readonly property var pageItems: [
        GeneralPage, TypographyPage, ColorsPage, BackgroundPage, ShapePage, EffectsPage
    ]

    // Beautiful splash screen animation
    Component.onCompleted: {
        splashAnim.start()
    }

    SequentialAnimation {
        id: splashAnim
        running: false

        // Phase 1: Logo appears on empty background
        ScriptAction {
            script: {
                splashLogo.opacity = 1
                splashLogoImg.transform[0].xScale = 0.6
                splashLogoImg.transform[0].yScale = 0.6
                splashTitle.opacity = 0
                splashTitle.y = 20
                sfx.play("startup")
            }
        }
        ParallelAnimation {
            NumberAnimation { target: splashLogoImg.transform[0]; property: "xScale"; from: 0.6; to: 1; duration: 600; easing.type: Easing.OutCubic }
            NumberAnimation { target: splashLogoImg.transform[0]; property: "yScale"; from: 0.6; to: 1; duration: 600; easing.type: Easing.OutCubic }
            NumberAnimation { target: splashLogo; property: "opacity"; from: 0; to: 1; duration: 400; easing.type: Easing.OutCubic }
        }

        // Phase 2: Title appears below logo
        PauseAnimation { duration: 200 }
        ScriptAction { script: { splashTitle.opacity = 1; splashTitle.y = 0 } }
        NumberAnimation { target: splashTitle; property: "opacity"; from: 0; to: 1; duration: 400; easing.type: Easing.OutCubic }
        NumberAnimation { target: splashTitle; property: "y"; from: 20; to: 0; duration: 500; easing.type: Easing.OutCubic }

        // Phase 3: Hold for a moment
        PauseAnimation { duration: 600 }

        // Phase 4: Logo flies to sidebar position, title fades out
        ScriptAction { script: { mainUI.opacity = 1 } }
        ParallelAnimation {
            // Logo flies to top-left
            NumberAnimation { target: splashLogo; property: "x"; to: 24; duration: 700; easing.type: Easing.InOutCubic }
            NumberAnimation { target: splashLogo; property: "y"; to: 20; duration: 700; easing.type: Easing.InOutCubic }
            NumberAnimation { target: splashLogoImg.transform[0]; property: "xScale"; to: 0.25; duration: 700; easing.type: Easing.InOutCubic }
            NumberAnimation { target: splashLogoImg.transform[0]; property: "yScale"; to: 0.25; duration: 700; easing.type: Easing.InOutCubic }
            // Title fades out
            NumberAnimation { target: splashTitle; property: "opacity"; to: 0; duration: 300; easing.type: Easing.InCubic }
            // Main UI fades in
            NumberAnimation { target: mainUI; property: "opacity"; from: 0; to: 1; duration: 500; easing.type: Easing.OutCubic }
        }

        // Phase 5: Cleanup splash, start entrance animations
        ScriptAction {
            script: {
                splashScreen.visible = false
                splashScreen.opacity = 0
                window.splashFinished = true
                windowEntranceAnim.start()
                entranceTimer.start()
            }
        }
    }

    Timer {
        id: entranceTimer
        interval: 400
        repeat: false
        onTriggered: {
            // Loader handles page creation automatically - no manual createObject needed
        }
    }

    SequentialAnimation {
        id: windowEntranceAnim
        running: false

        // Animate sidebar (sidebar already has logo in place)
        PauseAnimation { duration: 100 }
        ScriptAction { script: { sidebar.opacity = 1; sidebar.transform[0].x = 0; sidebar.startEntrance = true } }

        // Animate content column (staggered)
        PauseAnimation { duration: 100 }
        ScriptAction { script: { contentColumn.opacity = 1; contentColumn.transform[0].y = 0 } }

        // Animate preview wrap (staggered)
        PauseAnimation { duration: 150 }
        ScriptAction { script: { if (window.previewOpen) { previewWrap.opacity = 1; previewWrap.scale = 1; previewWrap.transform[0].x = 0 } } }

        // Progress for staggered content
        PropertyAction { target: window; property: "windowEntranceProgress"; value: 1 }
    }

    function pageTitle(index) {
        switch (index) {
        case 1: return t("typography.title")
        case 2: return t("colors.title")
        case 3: return t("background.title")
        case 4: return t("shape.title")
        case 5: return t("effects.title")
        default: return t("general.title")
        }
    }

    function pageSubtitle(index) {
        switch (index) {
        case 1: return t("typography.subtitle")
        case 2: return t("colors.subtitle")
        case 3: return t("background.subtitle")
        case 4: return t("shape.subtitle")
        case 5: return t("effects.subtitle")
        default: return t("general.subtitle")
        }
    }

    function pageNumber(index) {
        return String(index + 1).padStart(2, "0")
    }

    function t(key) {
        var _ = i18n.revision
        return i18n.text(key)
    }

    function openExport() {
        resetDialog.open = false
        aboutDialog.open = false
        exportAboutOpen = false
        exportDialog.open = true
    }

    function randomizeTheme() {
        backend.randomize()
        sfx.play("magic")
    }

    // ------------------------------------------------------------- background
    Rectangle {
        anchors.fill: parent
        color: Theme.bg
    }

    // Subtle warm glow top-left
    Rectangle {
        width: 480
        height: 480
        x: -200
        y: -200
        radius: 240
        color: Theme.alpha(Theme.accent, 0.035)
    }

    // Subtle warm glow bottom-right
    Rectangle {
        width: 420
        height: 420
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: -160
        anchors.bottomMargin: -160
        radius: 210
        color: Theme.alpha(Theme.accent, 0.025)
    }

    // ============================================================ SPLASH SCREEN
    Item {
        id: splashScreen
        anchors.fill: parent
        visible: !window.splashFinished
        opacity: 1
        z: 1000

        Rectangle {
            anchors.fill: parent
            color: Theme.bg
        }

        // Centered logo - NEW LIQUID GLASS ICON
        Item {
            id: splashLogo
            x: parent.width / 2 - 80
            y: parent.height / 2 - 80
            width: 160
            height: 160

            Image {
                id: splashLogoImg
                anchors.fill: parent
                source: "../assets/icon.svg"
                sourceSize.width: 320
                sourceSize.height: 320
                smooth: true
                antialiasing: true
                mipmap: true
                fillMode: Image.PreserveAspectFit

                transformOrigin: Item.Center
                transform: [
                    Scale { id: splashLogoScale; xScale: 0.6; yScale: 0.6 },
                    Translate { id: splashLogoTranslate; x: 0; y: 0 }
                ]

                // Subtle glow behind logo on splash
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -25
                    radius: 50
                    color: Theme.alpha(Theme.amber, 0.25)
                    opacity: 0
                    z: -1
                    Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
                }
            }
        }

        // Title at BOTTOM of screen (not below logo)
        Text {
            id: splashTitle
            x: parent.width / 2 - 180
            y: parent.height - 80
            width: 360
            text: "PDSTheme"
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 32
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
            opacity: 0
        }
    }

    // ============================================================ MAIN UI WRAPPER
    Item {
        id: mainUI
        anchors.fill: parent
        opacity: 0
        z: 100

        ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ---------------------------------------------------------- titlebar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            color: "transparent"

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                onPressed: window.startSystemMove()
                onDoubleClicked: {
                    if (window.visibility === Window.Maximized)
                        window.showNormal()
                    else
                        window.showMaximized()
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 12
                spacing: 10

                Text {
                    text: "PDSTheme"
                    color: Theme.textDim
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.letterSpacing: 0.4
                }

                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 14
                    color: Theme.outlineSoft
                }

                Text {
                    Layout.fillWidth: true
                    text: t("app.tagline")
                    color: Theme.textFaint
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }

                Row {
                    spacing: 6

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: Theme.green
                    }

                    Text {
                        text: t("titlebar.autosave")
                        color: Theme.textFaint
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                    }
                }

                Item { Layout.preferredWidth: 8 }

                WindowButton {
                    glyph: "\uf068"
                    onClicked: window.showMinimized()
                }

                WindowButton {
                    glyph: window.visibility === Window.Maximized ? "\uf2d2" : "\uf2d0"
                    onClicked: {
                        if (window.visibility === Window.Maximized)
                            window.showNormal()
                        else
                            window.showMaximized()
                    }
                }

                WindowButton {
                    glyph: "\uf00d"
                    danger: true
                    onClicked: window.close()
                }
            }
        }

        // ---------------------------------------------------------- main row
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Sidebar {
                id: sidebar
                Layout.fillHeight: true
                currentPage: window.currentPage
                onNavigate: function(index) { window.currentPage = index }
                onAboutRequested: {
                    sfx.play("select")
                    exportDialog.open = false
                    resetDialog.open = false
                    aboutDialog.open = true
                }
                onExportRequested: {
                    sfx.play("click")
                    window.openExport()
                }
                opacity: 0
                transform: [
                    Translate {
                        id: sidebarTranslate
                        x: -40
                        Behavior on x { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
                    }
                ]
                Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }

            ColumnLayout {
                id: contentColumn
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 28
                Layout.rightMargin: 24
                Layout.topMargin: 10
                Layout.bottomMargin: 22
                spacing: 14
                opacity: 0
                transform: [
                    Translate {
                        id: contentTranslate
                        y: 30
                        Behavior on y { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
                    }
                ]
                Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

                // header ----------------------------------------------
                RowLayout {
                    id: headerRow
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    spacing: 14

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            spacing: 9

                            Rectangle {
                                Layout.preferredWidth: 26
                                Layout.preferredHeight: 18
                                radius: 6
                                color: Theme.accentSoft
                                border.width: 1
                                border.color: Theme.alpha(Theme.accent, 0.25)

                                Text {
                                    anchors.centerIn: parent
                                    text: window.pageNumber(window.currentPage)
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 9
                                    font.weight: Font.DemiBold
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: window.pageTitle(window.currentPage)
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: 24
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.leftMargin: 35
                            text: window.pageSubtitle(window.currentPage)
                            color: Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    PdsIconButton {
                        icon: "\uf074"
                        size: 40
                        onClicked: window.randomizeTheme()
                    }

                    PdsIconButton {
                        icon: window.previewOpen ? "\uf06e" : "\uf070"
                        active: window.previewOpen
                        size: 40
                        onClicked: {
                            sfx.play(window.previewOpen ? "toggle_off" : "toggle_on")
                            window.previewOpen = !window.previewOpen
                        }
                    }

                    PdsButton {
                        text: t("top.export")
                        icon: "\uf019"
                        onClicked: {
                            sfx.play("click")
                            window.openExport()
                        }
                    }
                }

                // body ------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 0

                    Item {
                        id: pageHost
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        property int previousPage: 0
                        property bool transitioning: false

                        Connections {
                            target: window
                            function onCurrentPageChanged() { pageHost.previousPage = window.currentPage }
                        }

                        // Single loader that switches pages - no overlap possible
                        Loader {
                            id: pageLoader
                            anchors.fill: parent
                            sourceComponent: window.currentPage === 0 ? generalComp
                                : window.currentPage === 1 ? typoComp
                                : window.currentPage === 2 ? colorsComp
                                : window.currentPage === 3 ? bgComp
                                : window.currentPage === 4 ? shapeComp
                                : effectsComp
                            active: true
                            onStatusChanged: {
                                if (status === Loader.Ready) {
                                    item?.runEntranceAnim?.()
                                }
                            }
                        }

                        Component { id: generalComp; GeneralPage { anchors.fill: parent; onResetRequested: resetDialog.open = true } }
                        Component { id: typoComp; TypographyPage { anchors.fill: parent } }
                        Component { id: colorsComp; ColorsPage { anchors.fill: parent } }
                        Component { id: bgComp; BackgroundPage { anchors.fill: parent } }
                        Component { id: shapeComp; ShapePage { anchors.fill: parent } }
                        Component { id: effectsComp; EffectsPage { anchors.fill: parent } }
                    }

                    Item {
                        id: splitter
                        visible: window.previewOpen
                        Layout.preferredWidth: visible ? 12 : 0
                        Layout.fillHeight: true
                        property real startW: 720

                        Rectangle {
                            anchors.centerIn: parent
                            width: 3
                            height: 54
                            radius: 2
                            color: splitMouse.containsMouse || splitMouse.pressed
                                   ? Theme.accent
                                   : Theme.outlineSoft

                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }

                        MouseArea {
                            id: splitMouse
                            anchors.fill: parent
                            cursorShape: Qt.SplitHCursor
                            hoverEnabled: true
                            onPressed: splitter.startW = window.previewWidth
                            onPositionChanged: if (pressed)
                                window.previewWidth = Math.max(420, Math.min(980, splitter.startW - mouse.x))
                        }
                    }

                    Item {
                        id: previewWrap
                        visible: window.previewOpen
                        Layout.preferredWidth: window.previewOpen ? window.previewWidth : 0
                        Layout.minimumWidth: window.previewOpen ? 420 : 0
                        Layout.maximumWidth: window.previewOpen ? 980 : 0
                        Layout.fillHeight: true
                        clip: true
                        opacity: 0
                        scale: 0.98
                        transform: [
                            Translate {
                                id: previewTranslate
                                x: 30
                                Behavior on x { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                            }
                        ]

                        Behavior on Layout.preferredWidth { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

                        PreviewPanel {
                            anchors.fill: parent
                            compact: window.previewCompact
                            onCompactChanged: if (window.previewCompact !== compact) window.previewCompact = compact
                        }
                    }
                }
            }
        }
    } // end mainUI

    // ------------------------------------------------------------- shortcuts
    Shortcut {
        sequence: "Ctrl+E"
        onActivated: window.openExport()
    }

    Shortcut {
        sequence: "Ctrl+R"
        onActivated: window.randomizeTheme()
    }

    Shortcut {
        sequence: "Ctrl+P"
        onActivated: window.previewOpen = !window.previewOpen
    }

    // ------------------------------------------------------------ window edges
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 5
        cursorShape: Qt.SizeHorCursor
        onPressed: window.startSystemResize(Qt.LeftEdge)
    }

    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 5
        cursorShape: Qt.SizeHorCursor
        onPressed: window.startSystemResize(Qt.RightEdge)
    }

    MouseArea {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 5
        cursorShape: Qt.SizeVerCursor
        onPressed: window.startSystemResize(Qt.TopEdge)
    }

    MouseArea {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 5
        cursorShape: Qt.SizeVerCursor
        onPressed: window.startSystemResize(Qt.BottomEdge)
    }

    // ---------------------------------------------------------------- dialogs
    ModalCard {
        id: exportDialog
        anchors.centerIn: parent
        title: t("export.title")
        subtitle: t("export.subtitle")
        icon: "\uf019"
        cardWidth: 700

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 14

            Rectangle {
                Layout.fillWidth: true
                height: 320
                radius: 16
                color: Theme.bgSoft
                border.width: 1
                border.color: Theme.outline

                TextArea {
                    anchors.fill: parent
                    anchors.margins: 14
                    clip: true
                    font.family: backend.codeFont
                    font.pixelSize: 11
                    color: Theme.textDim
                    background: null
                    readOnly: true
                    text: backend.cssText
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 18
                    radius: 6
                    color: Theme.accentSoft

                    Text {
                        anchors.centerIn: parent
                        text: "\uf0c1"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 8
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: t("export.where") + ": " + backend.suggestedCssName()
                    color: Theme.textDim
                    font.family: backend.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            Text {
                Layout.fillWidth: true
                text: t("export.projectHint")
                color: Theme.textFaint
                font.family: backend.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Item { Layout.fillWidth: true }

                PdsButton {
                    text: t("export.copy")
                    icon: "\uf0c5"
                    variant: "outline"
                    onClicked: {
                        backend.copyToClipboard(backend.cssText)
                        backend.notifyIcon(t("export.copied"), "\uf0c5")
                        sfx.play("success")
                    }
                }

                PdsButton {
                    text: t("export.save")
                    icon: "\uf0c7"
                    variant: "tonal"
                    onClicked: cssSaveDialog.open()
                }

                PdsButton {
                    text: t("dialog.close")
                    variant: "ghost"
                    onClicked: exportDialog.open = false
                }
            }
        }
    }

    ModalCard {
        id: aboutDialog
        anchors.centerIn: parent
        title: t("about.title")
        icon: "\uf05a"
        cardWidth: 540

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: t("about.text")
                color: Theme.text
                font.family: backend.fontFamily
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                lineHeight: 1.4
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 7

                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    color: Theme.amber
                }

                Text {
                    Layout.fillWidth: true
                    text: t("about.version") + "  ·  " + t("about.license")
                    color: Theme.textFaint
                    font.family: backend.fontFamily
                    font.pixelSize: 10
                }
            }

            Text {
                Layout.fillWidth: true
                text: t("about.madeWith")
                color: Theme.textFaint
                font.family: backend.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Item { Layout.fillWidth: true }
                PdsButton {
                    text: t("dialog.close")
                    variant: "tonal"
                    onClicked: aboutDialog.open = false
                }
            }
        }
    }

    ModalCard {
        id: resetDialog
        anchors.centerIn: parent
        title: t("dialog.resetTitle")
        icon: "\uf00d"
        cardWidth: 500

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: t("dialog.resetText")
                color: Theme.text
                font.family: backend.fontFamily
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Item { Layout.fillWidth: true }
                PdsButton { text: t("dialog.cancel"); variant: "outline"; onClicked: resetDialog.open = false }
                PdsButton {
                    text: t("dialog.resetConfirm")
                    variant: "danger"
                    onClicked: {
                        backend.reset()
                        backend.notifyIcon(t("toast.reset"), "\uf021")
                        sfx.play("success")
                        resetDialog.open = false
                    }
                }
            }
        }
    }

    FileDialog {
        id: cssSaveDialog
        title: t("export.save")
        fileMode: FileDialog.SaveFile
        nameFilters: ["CSS theme (*.css)", "All files (*)"]
        defaultSuffix: "css"
        onAccepted: {
            if (backend.exportCss(selectedFile)) {
                backend.notifyIcon(t("export.saved"), "\uf00c")
                sfx.play("success")
            } else {
                backend.notifyIcon(t("export.error"), "\uf00d")
                sfx.play("error")
            }
        }
    }

    PdsToast {
        id: toastItem
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        z: 900
    }

    Connections {
        target: backend
        function onToast(message, icon) {
            toastItem.show(message, icon)
        }
    }

    // Small custom window control used by the frameless titlebar.
    component WindowButton: Rectangle {
        id: btn
        property string glyph: ""
        property bool danger: false
        signal clicked()

        width: 34
        height: 30
        radius: 9
        color: btnMouse.containsMouse
               ? (btn.danger ? Theme.alpha(Theme.danger, 0.22) : Theme.alpha(Theme.text, 0.075))
               : "transparent"

        Behavior on color { ColorAnimation { duration: Theme.animFast } }

        Text {
            anchors.centerIn: parent
            text: btn.glyph
            color: btnMouse.containsMouse && btn.danger ? Theme.danger : Theme.textDim
            font.family: Theme.fontFamily
            font.pixelSize: 10

            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }

        MouseArea {
            id: btnMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }
}
} // end ApplicationWindow
