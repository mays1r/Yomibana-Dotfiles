import QtQuick
import qs.config
import qs.services  // serp-skin

// The coloured square a settings section wears in the sidebar and in link cards (like
// macOS's): a pixel tile in the section's tint with its icon in white.
Rectangle {
    id: root

    property string icon: "gear"
    property color tint: Theme.accent
    property int size: Theme.u * 11
    // how much of the tile the icon takes (a big tile: a title plate's badge, less)
    property real iconFill: 1

    // serp-skin: the skin's accent, rounded, flat
    readonly property color face: Serp.on ? Serp.accent : Theme.accent  // serp-skin
    width: size
    height: size
    color: Serp.on ? face : Theme.mix(Theme.face, Theme.accent, 0.65)
    radius: Serp.on ? Serp.radiusSmall : Theme.u * 2  // serp-skin
    border.width: Serp.on ? 0 : Math.max(1, Theme.u / 2)  // serp-skin
    border.color: Theme.accent
    PxIcon {
        anchors.centerIn: parent
        name: root.icon
        // a 9-pixel icon filling the tile, a pixel of the tint around it
        pixel: Math.max(1, Math.floor((root.size * root.iconFill - Theme.u * 2) / 9))
        // white outline, the fills a lighter tint, the body a darker one: reads on any tint
        ink: Serp.on ? Serp.onAccent : Theme.selectText  // serp-skin
        fill: Theme.accent2  // serp-skin: face (= tint without the skin)
        fill2: Qt.lighter(root.face, 1.3)
        fill3: Qt.lighter(root.face, 1.6)
        light: Qt.lighter(root.face, 1.8)
        bad: Serp.on ? Serp.onAccent : "#ffffff"
        body: Qt.darker(root.face, 1.3)
    }
}
