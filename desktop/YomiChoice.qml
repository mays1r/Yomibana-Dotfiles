import QtQuick

Rectangle {
    id: root
    required property string label
    required property var chapter
    property bool selected: false
    property bool still: false
    property real unit: 1
    signal picked()
    height: Math.round(32 * unit)
    color: selected ? chapter.accent : mouse.containsMouse || activeFocus ? Qt.lighter(chapter.paper, 2.1) : Qt.lighter(chapter.paper, 1.52)
    border.width: mouse.containsMouse || activeFocus ? 1 : 0
    border.color: chapter.accent
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: picked()
    Keys.onReturnPressed: picked()
    Keys.onSpacePressed: picked()
    Behavior on color { enabled: !root.still; ColorAnimation { duration: 115 } }
    Text {
        anchors.centerIn: parent
        width: parent.width - 4
        horizontalAlignment: Text.AlignHCenter
        text: root.label
        color: root.selected ? root.chapter.paper : root.chapter.ink
        font.family: "Sans Serif"
        font.pixelSize: Math.round(13 * root.unit)
        font.bold: true
        minimumPixelSize: 9
        fontSizeMode: Text.HorizontalFit
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: root.picked()
    }
}
