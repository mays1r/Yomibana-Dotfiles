import QtQuick
import qs.config
import "."
import "Chapters.js" as Book

Rectangle {
    id: root
    property var plugin
    property var widget
    property string screenName
    readonly property var c: Book.current(plugin)
    readonly property double until: plugin ? plugin.get("until", 0) : 0
    property date now: new Date()
    implicitWidth: 314
    implicitHeight: 148
    color: c.paper
    clip: true
    Timer {
        interval: root.until > 0 ? 1000 : Math.max(1000, 60000 - root.now.getSeconds()*1000)
        running: root.visible
        repeat: true
        onTriggered: root.now = new Date()
    }
    Image {
        anchors.fill: parent
        source: root.plugin ? root.plugin.url("art/" + root.c.id + ".png") : ""
        asynchronous: true
        sourceSize.width: 628
        fillMode: Image.PreserveAspectCrop
        verticalAlignment: Image.AlignTop
    }
    YomiWeather { anchors.fill: parent; chapter: root.c; enabledFx: !Motion.calm }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: root.c.paper }
            GradientStop { position: 0.32; color: Qt.alpha(root.c.paper,0.90) }
            GradientStop { position: 0.72; color: Qt.alpha(root.c.paper,0.02) }
        }
    }
    Text {
        x: 17; y: 15
        text: root.until > 0 ? "Ф О К У С" : Qt.formatDate(root.now, "dd.MM") + "   /   " + root.c.name.toUpperCase()
        font.family: "Monospace"; font.bold: true; font.pixelSize: 13
        color: root.c.accent
    }
    Text {
        x: 14; y: 34
        text: root.until > 0 ? Book.remaining(root.until, root.now.getTime()) : Qt.formatTime(root.now, "HH:mm")
        font.family: "Monospace"; font.pixelSize: 48; font.bold: true
        color: root.c.ink
    }
    Text {
        x: 17; y: 95
        text: root.c.subtitle
        font.family: "Sans Serif"; font.pixelSize: 13
        color: root.c.ink
    }
    Row {
        x: 17; y: 124; spacing: 5
        Repeater {
            model: Book.chapters
            delegate: Rectangle {
                required property var modelData
                width: root.c.id === modelData.id ? 38 : 12
                height: 4
                color: root.c.id === modelData.id ? root.c.accent : root.c.ink
                Behavior on width { enabled: !Motion.still; NumberAnimation { duration: 175; easing.type: Easing.OutCubic } }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Book.apply(Config, root.plugin, "next")
    }
}
