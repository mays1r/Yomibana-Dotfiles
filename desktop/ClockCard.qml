import QtQuick
import Quickshell
import "Chapters.js" as Book

Rectangle {
    id: card
    readonly property var c: Yomi.chapter
    width: 320; height: 146
    color: Qt.alpha(c.paper,0.89)
    radius: 8
    border.color: Qt.alpha(c.accent,0.6)
    SystemClock {
        id: clock
        precision: Yomi.until ? SystemClock.Seconds : SystemClock.Minutes
    }
    YomiWeather {
        anchors.fill: parent
        chapter: card.c
        enabledFx: Yomi.motion === "full" && card.visible
        opacity: 0.42
    }
    Row {
        x: 20; y: 16; spacing: 9
        YomiBloom { width: 26; height: 26; petal: card.c.accent; core: card.c.secondary }
        Text {
            text: Yomi.until ? "ФОКУС" : card.c.name.toUpperCase()
            color: card.c.accent; font.pixelSize: 14; font.letterSpacing: 2
            font.bold: true; anchors.verticalCenter: parent.verticalCenter
        }
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: 18; y: 21
        color: card.c.secondary
        text: Qt.formatDate(clock.date, "dd.MM")
        font.pixelSize: 14; font.family: "Monospace"; font.bold: true
    }
    Text {
        x: 17; y: 37
        text: Yomi.until ? Book.remaining(Yomi.until,clock.date.getTime()) : Qt.formatTime(clock.date,"HH:mm")
        color: card.c.ink; font.family: "Monospace"; font.pixelSize: 54; font.bold: true
    }
    Text { x: 21; y: 111; text: card.c.subtitle; font.pixelSize: 14; color: card.c.ink }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 18; y: 119; spacing: 5
        Repeater {
            model: Book.chapters
            delegate: Rectangle {
                required property var modelData
                width: card.c.id === modelData.id ? 29 : 7; height: 4
                color: card.c.id === modelData.id ? card.c.accent : card.c.ink
                Behavior on width { enabled: Yomi.motion !== "off"; NumberAnimation { duration: 160 } }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Yomi.next()
    }
}
