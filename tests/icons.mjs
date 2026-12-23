// Node is needed for this test only. Compare the rendered cell map against each source bitmap.
import {readFileSync} from "node:fs"
import {runInNewContext} from "node:vm"
import assert from "node:assert/strict"
const base = new URL("../engine/.config/quickshell/angelos/widgets/", import.meta.url)
function load(name, expr) {
    const js = readFileSync(new URL(name + ".js", base), "utf8").replace(".pragma library", "")
    return runInNewContext(js + "\n" + expr)
}
const {icons, svg, size} = load("Icons", "({icons, svg, size: () => _cache.size})")
const emblems = load("Logos", "emblems")
const colors = Object.fromEntries([..."#oxywfrp"].map((k,i)=> [k, "#aaaaa" + i]))
let bytes = 0, count = 0
function verify(name, rows, hollow) {
    const result = svg(name, colors, hollow)
    const xml = decodeURIComponent(result.url.split(",")[1])
    const cells = Array.from({length:result.height},()=>Array(result.width).fill(null))
    for (const [,fill,path] of xml.matchAll(/<path fill="([^"]+)" d="([^"]+)"/g)) {
        for (const [,x,y,w,back] of path.matchAll(/M(\d+) (\d+)h(\d+)v1h-(\d+)Z/g)) {
            assert.equal(w,back)
            cells[y].fill(fill, +x, +x + +w)
        }
    }
    assert.equal(result.height,rows.length)
    assert.equal(result.width,Math.max(...rows.map(r=>r.length)))
    for (const [y,row] of rows.entries()) {
        for (let x=0;x<result.width;x++) {
            const c=row[x] || "."
            const expected= ". ".includes(c) || hollow && c!=="#" ? null : colors[c] || colors["#"]
            assert.equal(cells[y][x],expected)
        }
    }
    count++
    bytes+=result.url.length
}
for (const hollow of [true,false]) {
    for (const [key,rows] of Object.entries(icons)) verify(key,rows,hollow)
    for (const {rows} of Object.values(emblems)) verify(rows,rows,hollow)
}
for (let i=0;i<4100;i++) svg("heart",{...colors,"#":"#"+i.toString(16).padStart(6,"0")},false)
assert.equal(size(),4000)
console.log(count, "bitmaps matched,", bytes, "encoded bytes")
