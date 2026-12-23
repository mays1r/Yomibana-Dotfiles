import QtQuick

// A 13x13 sprite drawn only when its palette changes.
Canvas {
    id: root
    property color petal: "#ff97bd"
    property color core: "#fff1bd"
    property bool awake: false
    property bool still: false
    onPetalChanged: requestPaint()
    onCoreChanged: requestPaint()
    rotation: awake && !still ? 24 : 0
    Behavior on rotation { enabled: !root.still; NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
    onPaint: {
        const grid = [".....+++.....","....+++++....","....+###+....",
            ".++.+###+.++.","+#++#####++#+","+####ooo####+",
            ".++##ooo##++.","...##ooo##...","..+#######+..",
            ".+####.####+.",".+###+.+###+.","..+++...+++..","............."]
        const ctx = getContext("2d")
        ctx.clearRect(0,0,width,height)
        let u = Math.max(1, Math.floor(width/13))
        for (let y = 0; y < grid.length; y++) {
            for (let x = 0; x < grid[y].length; x++) {
                let c = grid[y][x]
                if (c === ".") continue
                ctx.fillStyle = c === "o" ? core : c === "#" ? petal : Qt.darker(petal,1.36)
                ctx.fillRect(x*u,y*u,u,u)
            }
        }
    }
}
