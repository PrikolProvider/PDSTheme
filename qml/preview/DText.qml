import QtQuick

Text {
    property color tint: backend.textColor
    color: tint
    font.family: backend.fontFamily
    font.letterSpacing: backend.letterSpacing
    wrapMode: Text.WordWrap
    elide: Text.ElideNone
}
