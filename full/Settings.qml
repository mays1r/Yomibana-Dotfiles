import QtQuick
import qs.config
import "."
import "Chapters.js" as Book

Column {
    id: root
    property var plugin
    spacing: 8
    width: parent ? parent.width : 384
    YomiShelf {
        id: shelf
        plugin: root.plugin
        anchors.horizontalCenter: parent.horizontalCenter
        unit: Math.min(1.2, Math.max(0.65, root.width / 384))
        still: Motion.still
    }
    YomiChoice {
        anchors.horizontalCenter: parent.horizontalCenter
        width: shelf.width
        still: Motion.still
        unit: shelf.unit
        chapter: shelf.current
        readonly property bool paused: !!(root.plugin && root.plugin.get("walls", null))
        label: paused ? "Вернуть обои экранов и столов" : "Общие обои на всех экранах и столах"
        onPicked: Book.overrides(Config, root.plugin, !paused)
    }
}
