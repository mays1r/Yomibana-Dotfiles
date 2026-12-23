pragma ComponentBehavior: Bound
import QtQuick
import qs.config

// Two original book-club sprites. Only the frame number changes during a blink.
Item {
    id: member
    property int unit: Theme.u
    property bool violet: Config.settingsUi.member === "violet"
    property bool blinking: false
    property bool raised: false
    width: unit * 29
    height: unit * 31
    Timer {
        interval: member.blinking ? 155 : 3300
        repeat: true
        running: member.visible && !Motion.still
        onTriggered: member.blinking = !member.blinking
    }
    Timer {
        interval: 1100
        repeat: true
        running: member.visible && !Motion.calm
        onTriggered: member.raised = !member.raised
    }
    PxIcon {
        anchors.horizontalCenter: parent.horizontalCenter
        y: member.raised && !Motion.calm ? 0 : member.unit
        pixel: member.unit
        palette: ({
            "#":"#2e1c37", "f":"#ffdbc3", "b":"#ff938d", "w":"#fff8ed",
            "d":member.violet ? "#483454" : "#853e5f",
            "h":member.violet ? "#775da0" : "#db6d85",
            "p":member.violet ? "#b497ec" : "#ffa6ab",
            "s":member.violet ? "#4bbcc9" : "#ff526d", "j":"#494772"
        })
        bitmap: [
            member.violet ? ".........#####..........." : "..###...#####............",
            member.violet ? ".......##hhhhh###........" : ".#sss###ssssh####........",
            member.violet ? ".....##hhpphhhhhh##......" : ".#bssswssss#hhhhh##......",
            member.violet ? "....#hhpphhhhhhhhhh#....." : ".#sssw#sssb#hhhhhhh#.....",
            member.violet ? "...#hhphhhphhhhhhhhh#...." : "..###hh###hhppphhhhh#....",
            "..#dhphhhphhhhhhhhhhhd#..",
            "..#hhhhhphhhhdhhhphhhh#..",
            ".#dhhphhhhhhdhhhhhhphhd#.",
            ".#hhhhdhhhdhdhhhdhhhhhh#.",
            ".#hhhdhhhdffdhhhfdhhdhh#.",
            ".#hhdhhdfffffdhfffdhdhh#.",
            ".#hdhddfffffffddfffddhh#.",
            member.blinking && !Motion.still ? ".#dhh#fffffffffffff#hhd#." : ".#dhh#ff##fffff##ff#hhd#.",
            member.blinking && !Motion.still ? ".#dhh#f###fffff###f#hhd#." : ".#dhh#ff#wfffff#wff#hhd#.",
            member.blinking && !Motion.still ? ".#dhh#fffffffffffff#hhd#." : ".#dhh#ffddfffffddff#hhd#.",
            ".#dhh#bbfffffffffbb#hhd#.",
            ".#ddhh#fffff#fffff#hhdd#.",
            member.violet ? ".#ddhhh##fffffff##hhhdd#." : "..#ddhh##fffffff##hhdd#..",
            member.violet ? ".#dhhddhh#######hhddhhd#." : "...#dddhh#######hhddd#...",
            member.violet ? ".#dhhdd##wwfffww##ddhhd#." : "....###.#wwfffww#.###....",
            member.violet ? ".#dhd##jjwwwwwwwjj##dhd#." : "......#jjwwwwwwwjj#......",
            member.violet ? ".#dd#jjjjjsswssjjjjj#dd#." : ".....#jjjjsswssjjjj#.....",
            "....#jjjjjssbssjjjjj#....",
            "....#jj#####s######j#....",
            "...#jj#ppppp#pppppp#j#...",
            "...#jj#psssp#pssssp#j#...",
            "...#jj#ppppp#pppppp#j#...",
            "...#jwffpppp#pppppffw#...",
            "....##ffpppp#pppppff#....",
            "......#############......"
        ]
    }
}
