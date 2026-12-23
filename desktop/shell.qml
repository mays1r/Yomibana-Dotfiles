//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland
import "Chapters.js" as Book

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            id: desk
            required property var modelData
            PanelWindow {
                screen: desk.modelData
                WlrLayershell.layer: WlrLayer.Background
                WlrLayershell.namespace: "yomibana-wall"
                exclusionMode: ExclusionMode.Ignore
                anchors { top: true; bottom: true; left: true; right: true }
                color: Yomi.chapter.paper
                Repeater {
                    model: Book.chapters
                    delegate: Image {
                        required property var modelData
                        anchors.fill: parent
                        source: Qt.resolvedUrl("art/" + modelData.id + ".png")
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        opacity: Yomi.chapter.id === modelData.id ? 1 : 0
                        Behavior on opacity {
                            enabled: Yomi.motion !== "off"
                            NumberAnimation { duration: 340; easing.type: Easing.InOutQuad }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: Yomi.toggle("themes",desk.modelData.name)
                }
                ClockCard {
                    x: Math.min(38, parent.width * 0.035); y: 36
                    visible: Yomi.showClock && parent.width >= 400
                }
            }
            PanelWindow {
                id: panel
                screen: desk.modelData
                WlrLayershell.namespace: "yomibana-bar"
                anchors { bottom: true; left: true; right: true }
                implicitHeight: 45
                color: "transparent"
                Bar { anchors.fill: parent; output: desk.modelData; host: panel }
            }
            PanelWindow {
                id: popup
                screen: desk.modelData
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "yomibana-popup"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
                visible: Yomi.panel !== "" && Yomi.output === desk.modelData.name
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                anchors { left: true; right: true; top: true; bottom: true }
                onVisibleChanged: if (visible) {
                    if (Yomi.panel === "apps") Qt.callLater(() => launcher.reset())
                    else backdrop.forceActiveFocus()
                }
                FocusScope {
                    id: backdrop
                    anchors.fill: parent
                    focus: true
                    Keys.onEscapePressed: Yomi.panel = ""
                    MouseArea { anchors.fill: parent; onClicked: Yomi.panel = "" }
                    Rectangle {
                        id: frame
                        x: Math.min(20, (parent.width-width)/2)
                        y: parent.height - height - 59
                        width: body.width + 4; height: body.height + 4
                        color: Yomi.chapter.accent
                        opacity: popup.visible ? 1 : 0
                        Behavior on opacity { enabled: Yomi.motion !== "off"; NumberAnimation { duration: 115 } }
                        MouseArea { anchors.fill: parent }
                        Item {
                            id: body
                            x: 2; y: 2
                            width: current.width; height: current.height
                            readonly property var current: Yomi.panel === "themes" ? book : Yomi.panel === "apps" ? launcher : power
                            YomiShelf {
                                id: book; visible: Yomi.panel === "themes"
                                unit: Math.min(1.07,(backdrop.width-26)/384,(backdrop.height-80)/440)
                            }
                            Launcher {
                                id: launcher; visible: Yomi.panel === "apps"
                                width: Math.min(430,backdrop.width-26)
                                height: Math.min(460,backdrop.height-80)
                            }
                            Rectangle {
                                id: power
                                visible: Yomi.panel === "power"
                                color: Yomi.chapter.paper
                                width: Math.min(304,backdrop.width-26); height: 164
                                Column {
                                    x: 12; y: 12; spacing: 4
                                    Repeater {
                                        model: ["Блокировка","Завершить сеанс…","Перезагрузка…","Выключение…"]
                                        delegate: YomiChoice {
                                            required property int index
                                            required property string modelData
                                            label: modelData; chapter: Yomi.chapter; width: power.width-24
                                            onPicked: {
                                                if (Quickshell.env("YOMIBANA_SESSION") === "preview" && index !== 1) {
                                                    Yomi.panel = ""
                                                    Yomi.flash("Только в основном сеансе")
                                                }
                                                else if (index === 0) Yomi.launch([Yomi.cli,"lock"])
                                                else if (index === 1) Yomi.launch(["niri","msg","action","quit"])
                                                else Yomi.launch([Yomi.cli,"confirm",index === 2 ? "reboot" : "poweroff"])
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            PanelWindow {
                screen: desk.modelData
                WlrLayershell.namespace: "yomibana-toast"
                WlrLayershell.layer: WlrLayer.Overlay
                visible: Yomi.toast.length > 0
                anchors { top: true }
                margins.top: 28
                implicitWidth: 350; implicitHeight: 52
                color: Yomi.chapter.paper
                Text { anchors.centerIn: parent; text: Yomi.toast; color: Yomi.chapter.ink; font.pixelSize: 16 }
            }
        }
    }
}
