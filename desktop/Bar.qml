import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray

Rectangle {
    id: bar
    required property var output
    required property var host
    readonly property var c: Yomi.chapter
    readonly property bool compact: width < 880
    readonly property var spaces: Yomi.desks.filter(d => d.output === output.name).sort((a,b) => a.idx-b.idx)
    color: Qt.alpha(c.paper,0.97)
    Rectangle { width: parent.width; height: 1; color: Qt.alpha(bar.c.accent,0.6) }
    component Button: Rectangle {
        id: btn
        property string label: ""
        property bool active: false
        property color tint: bar.c.ink
        signal tap()
        signal secondary()
        implicitWidth: Math.max(31,caption.implicitWidth+18)
        height: 31; radius: 4
        color: active ? bar.c.accent : mouse.containsMouse ? Qt.lighter(bar.c.paper,1.95) : "transparent"
        Text {
            id: caption
            anchors.centerIn: parent; width: parent.width-6; horizontalAlignment: Text.AlignHCenter
            text: btn.label; color: btn.active ? bar.c.paper : btn.tint
            font.pixelSize: 13; font.bold: true; elide: Text.ElideRight
        }
        MouseArea {
            id: mouse; anchors.fill: parent; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: event => event.button === Qt.LeftButton ? btn.tap() : btn.secondary()
        }
    }
    Row {
        id: left
        x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 4
        Button {
            width: 35
            YomiBloom {
                anchors.centerIn: parent; width: 26; height: 26
                petal: bar.c.accent; core: bar.c.secondary
                awake: Yomi.panel === "themes"; still: Yomi.motion === "off"
            }
            onTap: Yomi.toggle("themes",bar.output.name)
            onSecondary: Yomi.next()
        }
        Button {
            label: bar.width < 680 ? "☰" : "Yomibana"
            active: true
            onTap: Yomi.toggle("apps",bar.output.name)
            onSecondary: Yomi.toggle("themes",bar.output.name)
        }
        Item { width: 6; height: 1 }
        Repeater {
            model: bar.spaces.slice(0,bar.compact ? 3 : 9)
            delegate: Button {
                required property var modelData
                label: modelData.is_active ? "♥ " + modelData.idx : "♡ " + modelData.idx
                tint: modelData.is_active ? bar.c.accent : Qt.alpha(bar.c.ink,0.78)
                onTap: {
                    Yomi.action("focus-workspace",String(modelData.idx))
                }
            }
        }
        Button { visible: bar.width > 590; label: ">_"; onTap: Yomi.launch([Yomi.cli,"terminal"]) }
        Button { visible: !bar.compact; label: "Файлы"; onTap: Yomi.launch(["xdg-open",Yomi.home]) }
    }
    Row {
        id: tasks
        x: left.x + left.width + 8; anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, right.x - x - 5); clip: true; spacing: 3
        Repeater {
            model: ToplevelManager.toplevels
            delegate: Button {
                required property var modelData
                width: Math.max(38,Math.min(154, Math.floor(tasks.width/Math.max(1,ToplevelManager.toplevels.values.length))-3))
                label: modelData.title || modelData.appId
                active: modelData.activated
                onTap: modelData.activate()
                onSecondary: Yomi.action("toggle-overview")
            }
        }
    }
    Row {
        id: right
        anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Repeater {
            model: SystemTray.items
            delegate: Item {
                id: tray
                required property var modelData
                width: 28; height: 31; visible: bar.width > 760
                Image { width: 19; height: 19; anchors.centerIn: parent; source: tray.modelData.icon }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        if ((event.button === Qt.RightButton || tray.modelData.onlyMenu) && tray.modelData.hasMenu)
                            tray.modelData.display(bar.host,tray.mapToItem(bar,0,0).x,0)
                        else tray.modelData.activate()
                    }
                }
            }
        }
        Button {
            visible: !bar.compact
            label: Yomi.until ? "●  Фокус" : bar.c.name
            tint: bar.c.accent; onTap: Yomi.toggle("themes",bar.output.name)
            onSecondary: Yomi.next()
        }
        Button {
            visible: Yomi.volume >= 0
            label: Yomi.muted ? "MUTE" : "♪  " + Yomi.volume + "%"
            onTap: Yomi.sound("mute")
            onSecondary: Yomi.launch(["pavucontrol"])
            WheelHandler { onWheel: event => Yomi.sound(event.angleDelta.y > 0 ? "up" : "down") }
        }
        Button {
            visible: Yomi.battery >= 0
            label: (Yomi.charging ? "+ " : "BAT ") + Yomi.battery + "%"
            tint: Yomi.battery < 15 && !Yomi.charging ? "#ff7787" : bar.c.ink
            onTap: Yomi.toggle("themes",bar.output.name)
        }
        Button { label: Yomi.keymap; onTap: Yomi.action("switch-layout","next") }
        Button {
            SystemClock { id: time; precision: SystemClock.Minutes }
            label: Qt.formatTime(time.date,"HH:mm")
            onTap: Yomi.toggleClock()
        }
        Button { visible: bar.width > 690; label: "⏻"; tint: bar.c.accent; onTap: Yomi.toggle("power",bar.output.name) }
    }
}
