import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import "."
import "Chapters.js" as Book

Item {
    id: root
    property var plugin
    property string screenName
    property var barWindow
    property bool barInk: false
    property int hpad: -1
    readonly property var chapter: Book.current(plugin)
    readonly property bool barOpen: popup.visible
    readonly property double until: plugin ? plugin.get("until", 0) : 0
    readonly property int dot: Math.max(1, Math.round(Theme.u))
    implicitWidth: dot * 17
    implicitHeight: dot * 13
    Accessible.name: "Yomibana"
    Accessible.role: Accessible.Button
    Accessible.onPressAction: popup.toggle()
    YomiBloom {
        anchors.centerIn: parent
        width: root.dot * 13; height: width
        petal: root.chapter.accent
        core: root.chapter.secondary
        awake: hot.containsMouse || popup.visible
        still: Motion.still
    }
    Rectangle {
        visible: root.until > 0
        width: root.dot * 4; height: width
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: root.chapter.secondary
        border.color: root.chapter.paper
    }
    MouseArea {
        id: hot
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton) Book.apply(Config, root.plugin, "next")
            else popup.toggle()
        }
    }
    LazyPopup {
        id: popup
        panelId: "yomibana"
        anchorItem: root
        warm: hot.containsMouse
        BarPopup {
            id: frame
            anchorItem: root
            above: BarLayout.bottom
            panelId: "yomibana"
            title: Skin.title("yomibana")
            flatChrome: !Skin.mac
            readonly property real fitScale: Math.max(0.65, Math.min(1.25, Theme.fs,
                root.barWindow && root.barWindow.screen ? (root.barWindow.screen.height-105)/440 : 1,
                root.barWindow && root.barWindow.screen ? (root.barWindow.screen.width-32)/384 : 1))
            contentWidth: Math.round(384 * fitScale)
            contentHeight: Math.round(440 * fitScale)
            YomiShelf {
                anchors.fill: parent
                plugin: root.plugin
                unit: frame.fitScale
                still: Motion.still
            }
        }
    }
}
