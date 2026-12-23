// All entry points share the same profile and undo logic. No filesystem writes here.
var chapters = [
    { id: "sakura", name: "Sakura", subtitle: "Последний поезд", seed: "#f078ad",
      ink: "#ffd1df", accent: "#ff97bd", paper: "#221728", secondary: "#c2a7fc",
      emblem: "heart", sprite: "heart", heart: "sparkle", unlock: "heart" },
    { id: "neko", name: "Neko", subtitle: "Кафе после дождя", seed: "#49cacf",
      ink: "#cffaf9", accent: "#79e6de", paper: "#101e2c", secondary: "#ffcf8c",
      emblem: "kitty", sprite: "star", heart: "hop", unlock: "pixels" },
    { id: "eclipse", name: "Eclipse", subtitle: "Пепел короны", seed: "#df3d50",
      ink: "#ffe3d9", accent: "#ff7580", paper: "#211417", secondary: "#dfc198",
      emblem: "star", sprite: "star", heart: "slide", unlock: "gate" }
]
function byId(id) { return chapters.find(c => c.id === id) }
function current(p) { return byId(p && p.get("chapter", "")) || chapters[0] }
function next(p) {
    let i = chapters.findIndex(c => c.id === p.get("chapter", ""))
    return chapters[(i + 1) % chapters.length].id
}
function profile(c, p) {
    return {
        "appearance.mode": "dark", "appearance.autoWallpaperColors": false,
        "appearance.customAccent": c.seed, "appearance.flavor": "wallpaper",
        "appearance.opacity": 0.90,
        "bar.edge": "bottom", "bar.startLabel": "Yomibana",
        "bar.startButtonStyle": "capsule", "bar.logoEmblem": c.emblem,
        "bar.trayTint": "accent", "bar.workspaceStyle": "hearts",
        "workspaces.sprite": c.sprite, "workspaces.heartAnim": c.heart,
        "workspaces.heartSpeed": 1.08, "workspaces.switchSpeed": 1.06,
        "workspaces.switchFx": "soft", "lock.unlockFx": c.unlock,
        "wallpaper.duration": 460, "wallpaper.transition": "dither",
        "wallpaper.pixel": false, "wallpaper.releaseMark": false,
        "wallpaper.fallback": p.dir + "/art/" + c.id + ".png"
    }
}
function clone(v) { return JSON.parse(JSON.stringify(v)) }
function read(cfg, path) {
    let [section, key] = path.split(".")
    return cfg[section] ? cfg[section][key] : undefined
}
function assign(cfg, path, value) {
    let [section, key] = path.split(".")
    cfg[section][key] = clone(value)
}
function flush(cfg) { if (typeof cfg.flush === "function") cfg.flush() }
function update(cfg, p, patch) {
    let old = clone(p.get("undo", {}))
    let writes = []
    for (let key in patch) {
        let v = read(cfg, key)
        if (v === undefined || typeof patch[key] !== typeof v) continue
        if (!old[key] || old[key].after !== v)
            old[key] = {before: clone(v)}
        old[key].after = patch[key]
        writes.push(key)
    }
    p.set("undo", old)
    for (let k of writes) assign(cfg, k, patch[k])
    flush(cfg)
}
function otherSkin(cfg) {
    return cfg.settingsUi && ["goldengate", "desktop10", "serp"].includes(cfg.settingsUi.skin)
}
function supported(cfg, p) {
    return !!p && cfg.ready && !cfg.readOnly && cfg.appearance &&
        typeof cfg.appearance.customAccent === "string" && cfg.wallpaper &&
        typeof cfg.wallpaper.fallback === "string"
}
function apply(cfg, p, id) {
    if (!supported(cfg, p)) return "Оболочка ещё не готова или версия несовместима"
    let c = byId(id === "next" ? next(p) : id)
    if (!c) return "Неизвестная глава"
    if (otherSkin(cfg))
        return "Сначала включи Pixel"
    p.set("chapter", c.id)
    update(cfg, p, profile(c, p))
    return "ok " + c.id
}
function motion(cfg, p, mode) {
    if (!supported(cfg, p) || !["full", "calm", "off"].includes(mode)
            || typeof cfg.appearance.motion !== "string") return "Режим недоступен"
    update(cfg, p, {"appearance.motion": mode})
    return "ok " + mode
}
function restore(cfg, p) {
    if (!supported(cfg, p)) return "Оболочка не готова"
    if (otherSkin(cfg)) return "Для отката вернись в Pixel"
    overrides(cfg, p, false)
    let old = p.get("undo", {})
    let n = 0
    // Whitelist the keys we own. A later manual change takes priority.
    let keys = Object.keys(profile(chapters[0], p)).concat(["appearance.motion"])
    for (let k of keys) {
        let v = read(cfg, k)
        if (old[k] && v === old[k].after && typeof v === typeof old[k].before) {
            assign(cfg, k, old[k].before)
            n++
        }
    }
    p.set("undo", {})
    p.set("chapter", "")
    p.set("until", 0)
    flush(cfg)
    return "ok restored " + n
}
function timer(p, minutes) {
    p.set("until", minutes > 0 ? Date.now() + minutes * 60000 : 0)
}
function remaining(until, now) {
    let s = Math.max(0, Math.ceil((until - now) / 1000))
    return ("0" + Math.floor(s / 60)).slice(-2) + ":" + ("0" + s % 60).slice(-2)
}

// Keep monitor-specific and workspace-specific overrides unless explicitly paused.
// On restore, preserve any new choices made in AngelOS since the switch.
function overrides(cfg, p, pause) {
    if (!supported(cfg, p)) return "Оболочка не готова"
    if (otherSkin(cfg)) return "Сначала включи Pixel"
    let saved = p.get("walls", null)
    if (pause && !saved) {
        p.set("walls", clone({outputs: cfg.wallpaper.outputs, workspaces: cfg.wallpaper.workspaces}))
        cfg.wallpaper.outputs = {}
        cfg.wallpaper.workspaces = {}
    } else if (!pause && saved) {
        for (let key of ["outputs", "workspaces"])
            cfg.wallpaper[key] = Object.assign({}, saved[key], cfg.wallpaper[key])
        p.set("walls", null)
    }
    flush(cfg)
    return "ok " + (pause ? "all" : "default")
}
