import QtQuick

// Native Qt animations, confined to the clock. No JS frame callback or fullscreen layer.
Item {
    id: sky
    required property var chapter
    required property bool enabledFx
    readonly property bool rain: chapter.id === "neko"
    readonly property bool ash: chapter.id === "eclipse"
    clip: true
    Repeater {
        model: sky.enabledFx && sky.visible ? (sky.rain ? 17 : 10) : 0
        delegate: Rectangle {
            id: flake
            required property int index
            readonly property int pace: (sky.rain ? 670 : 5200) + (index * 983 % (sky.rain ? 410 : 3300))
            width: sky.rain ? 1 : sky.ash ? 2 : 4 + index % 3
            height: sky.rain ? 7 + index % 5 : sky.ash ? 2 : 3
            x: (index * 89 + 26) % sky.width
            y: sky.ash ? sky.height + 12 : -15
            rotation: sky.rain ? 7 : index * 23
            radius: sky.rain ? 0 : 2
            opacity: (sky.rain ? 0.18 : 0.48) + 0.07 * (index % 4)
            color: sky.ash ? sky.chapter.secondary : sky.chapter.ink
            SequentialAnimation {
                running: true
                PauseAnimation { duration: (flake.index * 413) % flake.pace }
                ParallelAnimation {
                    loops: Animation.Infinite
                    YAnimator {
                        target: flake
                        from: sky.ash ? sky.height + 12 : -15
                        to: sky.ash ? -15 : sky.height + 12
                        duration: flake.pace
                    }
                    XAnimator {
                        target: flake
                        from: (flake.index * 89 + 26) % sky.width
                        to: ((flake.index * 89 + 26) % sky.width) + (sky.rain ? -19 : sky.ash ? 23 : -56)
                        duration: flake.pace
                    }
                    RotationAnimator {
                        target: flake
                        from: sky.rain ? 7 : flake.index * 23
                        to: sky.rain ? 7 : flake.index * 23 + 321
                        duration: flake.pace
                    }
                }
            }
        }
    }
}
