import QtQuick
import qs.config
import "Chapters.js" as Book

QtObject {
    property var plugin
    property string pluginId
    readonly property string prefix: "yomi"
    readonly property bool global: false
    signal changed()
    function query(text, prefixed) {
        if (!prefixed || !plugin) return []
        let q = text.toLowerCase().trim()
        return Book.chapters.filter(c => (c.name + " " + c.subtitle).toLowerCase().includes(q))
            .map(c => ({id: c.id, title: c.name, subtitle: c.subtitle, icon: "heart",
                        image: plugin.dir + "/art/" + c.id + ".png", score: 100}))
    }
    function activate(id) { Book.apply(Config, plugin, id) }
}
