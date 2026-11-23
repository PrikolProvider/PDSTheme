import QtQuick
import QtQuick.Effects
import "../Theme.js" as Theme

Item {
    id: root

    property bool vignette: true
    property bool useImage: true

    Rectangle {
        anchors.fill: parent
        color: backend.bgColor
    }

    Item {
        anchors.fill: parent
        clip: true
        visible: backend.bgType === "gradient"

        Rectangle {
            width: Math.max(root.width, root.height) * 2
            height: width
            anchors.centerIn: parent
            rotation: backend.gradAngle - 180
            gradient: Gradient {
                GradientStop { position: 0.0; color: backend.gradColor1 }
                GradientStop { position: 1.0; color: backend.gradColor2 }
            }
        }
    }

    Image {
        id: bgImage
        anchors.fill: parent
        visible: root.useImage && backend.bgType === "image" && backend.previewImage !== ""
        source: visible ? backend.previewImage : ""
        fillMode: backend.imageFit === "cover" ? Image.PreserveAspectCrop
                 : backend.imageFit === "contain" ? Image.PreserveAspectFit
                 : Image.Stretch
        asynchronous: true
        cache: false
        layer.enabled: visible
        layer.effect: MultiEffect {
            blurEnabled: backend.imageBlur > 0
            blur: backend.imageBlur / 40.0
            blurMax: 64
            brightness: (backend.imageBrightness - 100) / 100.0
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: backend.bgType === "image" && backend.previewImage === ""
        color: "transparent"
    }

    Rectangle {
        anchors.fill: parent
        visible: root.vignette
        gradient: Gradient {
            GradientStop { position: 0.35; color: "transparent" }
            GradientStop { position: 1.0; color: "#66000000" }
        }
    }
}
