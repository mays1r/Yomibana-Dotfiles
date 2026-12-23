pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "Chapters.js" as Book

Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string cli: home + "/.local/bin/yomibana"
    property var chapter: Book.chapters[0]
    property string motion: "full"
    property bool showClock: true
    property double until: 0
    property string panel: ""
    property string output: ""
    property var desks: []
    property string keymap: ""
    property var layouts: []
    property int volume: -1
    property bool muted: false
    property int battery: -1
    property bool charging: false
    property string toast: ""

    FileView {
        id: state
        path: root.home + "/.local/state/yomibana/desktop.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
    }
    FileView {
        id: palette
        path: root.home + "/.config/yomibana/palette.kdl"
        atomicWrites: true
    }
    function syncAccent() {
        // Only fixed chapter palette values are interpolated into the KDL.
        const value = 'layout {\n    focus-ring {\n        width 2\n' +
            '        active-gradient from="' + chapter.accent + '" to="' + chapter.secondary + '" angle=125\n' +
            '        inactive-color "' + chapter.paper + '"\n    }\n}\n'
        if (palette.text() !== value) palette.setText(value)
    }
    Component.onCompleted: {
        try {
            const s = JSON.parse(state.text() || "{}")
            chapter = Book.byId(s.chapter) || Book.chapters[0]
            motion = ["full", "calm", "off"].includes(s.motion) ? s.motion : "full"
            showClock = s.showClock !== false
            until = Number(s.until) || 0
        } catch (e) { console.warn("Yomibana: invalid desktop.json",e) }
    }
    function save() {
        state.setText(JSON.stringify({chapter: chapter.id, motion, showClock, until})+"\n")
    }
    function choose(name) {
        const c = Book.byId(name)
        if (!c) return false
        chapter = c
        syncAccent()
        save()
        return true
    }
    function next() {
        choose(Book.chapters[(Book.chapters.findIndex(c => c.id === chapter.id)+1)%Book.chapters.length].id)
    }
    function setMotion(level) {
        if (!["full","calm","off"].includes(level)) return false
        motion = level
        save()
        return true
    }
    function toggleClock() { showClock = !showClock; save() }
    function timer(minutes) {
        until = minutes > 0 ? Date.now()+minutes*60000 : 0
        save()
    }
    function flash(s) { toast = s; disappear.restart() }
    Timer { id: disappear; interval: 4200; onTriggered: root.toast = "" }
    Timer {
        interval: 1000
        running: root.until > 0
        repeat: true
        onTriggered: if (Date.now() >= root.until) {
            root.timer(0)
            root.flash("Время размяться  ·  фокус завершён")
            Quickshell.execDetached(["notify-send","-a","Yomibana","Время размяться","Сеанс фокуса завершён."])
        }
    }
    function toggle(name, screenName) {
        const current = desks.find(w => w.is_focused)
        const target = screenName || (current && current.output) || Quickshell.screens[0].name
        panel = (panel === name && output === target) ? "" : name
        output = target
    }
    function launch(args) { panel = ""; Quickshell.execDetached(args) }
    function action(...args) { Quickshell.execDetached(["niri","msg","action"].concat(args)) }
    function sound(op) {
        Quickshell.execDetached(["wpctl",...(op === "mute" ? ["set-mute","@DEFAULT_AUDIO_SINK@","toggle"] :
            ["set-volume","-l","1.0","@DEFAULT_AUDIO_SINK@",op === "up" ? "5%+" : "5%-"])])
        refresh.restart()
    }
    Timer { id: refresh; interval: 160; onTriggered: audio.running = true }
    Timer {
        interval: 4500; running: true; repeat: true; triggeredOnStart: true
        onTriggered: audio.running = true
    }
    Process {
        id: audio
        command: ["sh","-c","command -v wpctl >/dev/null && exec wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/([0-9]+\.[0-9]+)/)
                root.volume = m ? Math.round(Number(m[1])*100) : -1
                root.muted = text.includes("MUTED")
            }
        }
    }
    Timer {
        interval: 30000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: power.running = true
    }
    Process {
        id: power
        command: ["sh","-c",'for b in /sys/class/power_supply/BAT*; do if [ -r "$b/capacity" ]; then cat "$b/capacity" "$b/status"; break; fi; done']
        stdout: StdioCollector {
            onStreamFinished: {
                root.battery = text ? parseInt(text) : -1
                root.charging = text.includes("Charging")
            }
        }
    }
    Process {
        id: stream
        command: ["niri","msg","-j","event-stream"]
        running: true
        onExited: retry.restart()
        stdout: SplitParser {
            onRead: line => {
                try {
                    const e = JSON.parse(line)
                    if (e.WorkspacesChanged) root.desks = e.WorkspacesChanged.workspaces
                    if (e.WorkspaceActivated) {
                        const a = e.WorkspaceActivated, dest = root.desks.find(w => w.id === a.id)
                        if (dest) root.desks = root.desks.map(w => Object.assign({}, w, {
                            is_active: w.output === dest.output ? w.id === a.id : w.is_active,
                            is_focused: a.focused ? w.id === a.id : w.is_focused
                        }))
                    }
                    if (e.KeyboardLayoutsChanged) {
                        root.layouts = e.KeyboardLayoutsChanged.keyboard_layouts.names
                        root.setLayout(e.KeyboardLayoutsChanged.keyboard_layouts.current_idx)
                    }
                    if (e.KeyboardLayoutSwitched) root.setLayout(e.KeyboardLayoutSwitched.idx)
                } catch (err) { console.warn("niri",err) }
            }
        }
    }
    function setLayout(i) {
        const name = layouts[i] || ""
        keymap = name.startsWith("Ukrainian") ? "UA" : name.slice(0,2).toUpperCase()
    }
    Timer { id: retry; interval: 3000; onTriggered: stream.running = true }
    IpcHandler {
        target: "yomibana"
        function status(): string { return root.chapter.id + " " + root.motion + " " + (root.panel || "desktop") }
        function theme(name: string): bool { return root.choose(name) }
        function next(): void { root.next() }
        function menu(): void { root.toggle("themes","") }
        function apps(): void { root.toggle("apps","") }
        function widget(): void { root.toggleClock() }
        function motion(level: string): bool { return root.setMotion(level) }
        function sound(op: string): void { root.sound(op) }
    }
}
