var chapters = [
    { id: "sakura", name: "Sakura", subtitle: "Последний поезд",
      ink: "#ffd1df", accent: "#ff97bd", paper: "#221728", secondary: "#c2a7fc" },
    { id: "neko", name: "Neko", subtitle: "Кафе после дождя",
      ink: "#cffaf9", accent: "#79e6de", paper: "#101e2c", secondary: "#ffcf8c" },
    { id: "eclipse", name: "Eclipse", subtitle: "Пепел короны",
      ink: "#ffe3d9", accent: "#ff7580", paper: "#211417", secondary: "#dfc198" }
]
function byId(id) { return chapters.find(c => c.id === id) }
function remaining(until, now) {
    let s = Math.max(0, Math.ceil((until - now) / 1000))
    return ("0" + Math.floor(s / 60)).slice(-2) + ":" + ("0" + s % 60).slice(-2)
}
