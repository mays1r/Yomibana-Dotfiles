import QtQuick
import Quickshell

Rectangle {
    id: launcher
    readonly property var c: Yomi.chapter
    readonly property var matches: {
        const q = field.text.trim().toLowerCase()
        return DesktopEntries.applications.values.filter(app =>
            (app.name + " " + app.id + " " + (app.genericName || "")).toLowerCase().includes(q))
            .sort((a,b) => a.name.localeCompare(b.name))
    }
    color: c.paper
    implicitWidth: 430
    implicitHeight: 460
    function runApp(i) {
        if (i < 0 || i >= matches.length) return
        const entry = matches[i]
        Yomi.panel = ""
        entry.execute()
    }
    function reset() { field.text = ""; list.currentIndex = 0; field.forceActiveFocus() }
    Text {
        x: 18; y: 16; color: launcher.c.accent
        text: "ПРИЛОЖЕНИЯ"; font.bold: true; font.letterSpacing: 2; font.pixelSize: 14
    }
    Rectangle {
        x: 16; y: 48; width: parent.width - 32; height: 42
        color: Qt.lighter(launcher.c.paper,1.55)
        border.color: launcher.c.accent
        TextInput {
            id: field
            anchors.fill: parent; anchors.margins: 10
            color: launcher.c.ink
            focus: true; clip: true; font.pixelSize: 16
            onTextChanged: list.currentIndex = 0
            onAccepted: launcher.runApp(list.currentIndex)
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Text {
                visible: field.text === ""
                text: " Поиск по названию…"
                color: Qt.alpha(launcher.c.ink,0.64); font.pixelSize: 15
            }
        }
    }
    ListView {
        id: list
        x: 16; y: 100; width: parent.width-32; height: parent.height-116
        model: launcher.matches; clip: true; keyNavigationWraps: true
        delegate: Rectangle {
            id: row
            required property int index
            required property var modelData
            width: list.width; height: 43
            color: ListView.isCurrentItem || mouse.containsMouse ? Qt.lighter(launcher.c.paper,1.85) : "transparent"
            Image {
                x: 9; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26
                source: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
            }
            Text {
                x: 48; width: parent.width-56
                anchors.verticalCenter: parent.verticalCenter
                color: launcher.c.ink; text: row.modelData.name
                elide: Text.ElideRight; font.pixelSize: 15
            }
            MouseArea {
                id: mouse; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                hoverEnabled: true; onClicked: launcher.runApp(row.index)
            }
        }
        Text {
            visible: list.count === 0; x: 10; y: 15
            text: "Ничего не найдено"; color: launcher.c.ink
        }
    }
}
