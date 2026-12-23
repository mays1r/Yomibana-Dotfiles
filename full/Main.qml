import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import "Chapters.js" as Book

Item {
    id: root
    property var plugin
    readonly property double until: plugin ? plugin.get("until", 0) : 0
    // A wall-clock deadline survives a shell reload and laptop suspend.
    Timer {
        interval: 1000
        running: root.until > 0 && Config.ready
        repeat: true
        onTriggered: {
            if (root.until > 0 && Date.now() >= root.until) {
                Book.timer(root.plugin, 0)
                Quickshell.execDetached(["notify-send", "-a", "Yomibana", "Глава закончена", "Время отдохнуть и размяться."])
            }
        }
    }
    IpcHandler {
        target: "yomibana"
        function status(): string {
            return Book.supported(Config, root.plugin) ? "ready " + (root.plugin.get("chapter", "") || "original") : "waiting"
        }
        function use(chapter: string): string { return Book.apply(Config, root.plugin, chapter) }
        function motion(level: string): string { return Book.motion(Config, root.plugin, level) }
        function walls(mode: string): string { return Book.overrides(Config, root.plugin, mode === "all") }
        function cleanup(): string {
            const result = Book.restore(Config, root.plugin)
            if (!result.startsWith("ok ")) return result
            // Remove only this plugin's widget records and timer.
            const widgets = Config.desktop.widgets || []
            if (widgets.some(w => w.type === "plugin:yomibana"))
                Config.desktop.widgets = widgets.filter(w => w.type !== "plugin:yomibana")
            Config.setIn(Config.plugins, "data", "yomibana", null)
            Book.flush(Config)
            return result
        }
        function restore(): string { return Book.restore(Config, root.plugin) }
    }
}
