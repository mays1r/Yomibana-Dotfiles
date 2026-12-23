import QtQuick
import "."
import "Chapters.js" as Book

Rectangle {
    id: root
    property real unit: 1
    property bool still: Yomi.motion === "off"
    readonly property var current: Yomi.chapter
    readonly property string activeId: Yomi.chapter.id
    readonly property double until: Yomi.until
    property double now: Date.now()
    function u(n) { return Math.round(n * unit) }
    Timer {
        running: root.visible && root.until > 0
        interval: 1000
        triggeredOnStart: true
        repeat: true
        onTriggered: root.now = Date.now()
    }
    color: current.paper
    implicitWidth: u(384)
    implicitHeight: u(440)
    Behavior on color { enabled: !root.still; ColorAnimation { duration: 180 } }
    component Label: Text {
        color: root.current.ink
        font.family: "Sans Serif"
        font.pixelSize: root.u(13)
        font.bold: true
    }
    Row {
        x: root.u(14); y: root.u(12)
        spacing: root.u(9)
        YomiBloom { width: root.u(26); height: width; petal: root.current.accent; core: root.current.secondary }
        Label {
            text: "YOMIBANA"
            font.letterSpacing: root.u(2)
            font.pixelSize: root.u(16)
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    Label {
        anchors.right: parent.right; anchors.rightMargin: root.u(16)
        y: root.u(17)
        text: "ВЫБОР ГЛАВЫ"
        font.pixelSize: root.u(10)
        font.letterSpacing: 1
        color: root.current.accent
    }
    Column {
        x: root.u(14); y: root.u(48)
        spacing: root.u(7)
        Repeater {
            model: Book.chapters
            delegate: Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool chosen: root.activeId === modelData.id
                width: root.width - root.u(28)
                height: root.u(68)
                clip: true
                color: modelData.paper
                activeFocusOnTab: true
                function pick() { Yomi.choose(modelData.id) }
                Keys.onReturnPressed: pick()
                Keys.onSpacePressed: pick()
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                Accessible.onPressAction: pick()
                Image {
                    width: parent.width
                    height: width * 941 / 1672
                    y: parent.height * 0.48 - height * (card.index === 2 ? 0.25 : 0.32)
                    source: Qt.resolvedUrl("art/" + card.modelData.id + ".png")
                    sourceSize.width: Math.min(1024, root.u(712))
                    asynchronous: true
                    scale: mouse.containsMouse && !root.still ? 1.045 : 1
                    Behavior on scale { enabled: !root.still; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: card.modelData.paper }
                        GradientStop { position: 0.30; color: Qt.alpha(card.modelData.paper,0.93) }
                        GradientStop { position: 0.67; color: "transparent" }
                    }
                }
                Label {
                    x: root.u(12); y: root.u(14)
                    color: card.modelData.accent
                    text: "0" + (card.index + 1)
                    font.family: "Monospace"
                    font.pixelSize: root.u(12)
                }
                Label {
                    x: root.u(41); y: root.u(9)
                    color: card.modelData.ink
                    text: card.modelData.name
                    font.pixelSize: root.u(19)
                }
                Label {
                    x: root.u(42); y: root.u(37)
                    color: card.modelData.ink
                    text: card.modelData.subtitle
                    font.bold: false
                }
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: card.modelData.accent
                    border.width: card.chosen ? root.u(2) : mouse.containsMouse || card.activeFocus ? 1 : 0
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.pick()
                }
            }
        }
    }
    Repeater {
        model: [
            {label: "Движение", y: 280, options: ["Полное", "Мягкое", "Выкл"]},
            {label: "Фокус", y: 326, options: ["25 мин", "50 мин", "Стоп"]}
        ]
        delegate: Item {
            id: line
            required property var modelData
            required property int index
            width: root.width; height: root.u(32); y: root.u(modelData.y)
            Label {
                anchors.verticalCenter: parent.verticalCenter
                x: root.u(15)
                text: line.index && root.until > 0 ? Book.remaining(root.until, root.now) : line.modelData.label
                color: line.index && root.until > 0 ? root.current.accent : root.current.ink
            }
            Row {
                x: root.u(105)
                spacing: root.u(5)
                Repeater {
                    model: line.modelData.options
                    delegate: YomiChoice {
                        required property string modelData
                        required property int index
                        readonly property string mode: ["full","calm","off"][index]
                        chapter: root.current
                        still: root.still
                        unit: root.unit
                        width: Math.floor((root.width-root.u(119)-2*parent.spacing)/3)
                        label: modelData
                        selected: line.index === 0 && Yomi.motion === mode
                        onPicked: {
                            if (line.index === 0) Yomi.setMotion(mode)
                            else {
                                root.now = Date.now()
                                Yomi.timer([25,50,0][index])
                            }
                        }
                    }
                }
            }
        }
    }
    YomiChoice {
        x: root.u(14); y: root.u(372)
        width: root.width - root.u(28)
        chapter: root.current
        unit: root.unit
        still: root.still
        label: Yomi.showClock ? "Скрыть часы на рабочем столе" : "Показать часы на рабочем столе"
        onPicked: Yomi.toggleClock()
    }
    Label {
        y: root.u(414); width: root.width - root.u(16)
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        color: root.current.secondary
        font.pixelSize: root.u(10); font.bold: false
        text: "SUPER + SHIFT + Y    /    СЛЕДУЮЩАЯ ГЛАВА"
        elide: Text.ElideRight
    }
}
