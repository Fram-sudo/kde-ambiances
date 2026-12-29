// Réglages > Ambiances : l'ambiance suit la journée. La journée est une bande : on clique un moment, puis son ambiance.
import QtQuick
import Quickshell
import Quickshell.Widgets
import "../components"
import "../Ambiances.js" as Amb
import ".."

Rectangle {
    id: d
    property var cc
    property int sel: Day.moment
    property int drag: -1
    property var live: null                // heures pendant qu'on fait glisser
    readonly property var hrs: live || Day.hours
    readonly property bool mine: !Day.sun
    radius: Theme.rc; color: cc.t.info; implicitHeight: Config.dayOn ? col.height + 78 : 66
    Bord { tone: "info" }
    Behavior on implicitHeight { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    clip: true
    function hm(h) { const m = Math.round(h * 60) % 1440, a = Math.floor(m / 60), p = String(m % 60).padStart(2, "0"); return Config.use12h ? ((a % 12) || 12) + ":" + p + (a < 12 ? " AM" : " PM") : a + ":" + p }
    function art(id) { return "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/Ambiances/ambiance-" + id + ".jpg" }
    Column { x: 16; y: 14; width: parent.width - 80; spacing: 2
        Label { cc: d.cc; px: 15; bold: true; text: d.cc.tr("L'ambiance suit la journée", "The ambiance follows the day") }
        Label { cc: d.cc; px: 12.5; muted: true; width: parent.width; text: d.cc.tr("Une ambiance pour chaque moment. Jamais pendant un jeu ou une vidéo", "One ambiance for each part of the day. Never during a game or a video") } }
    Switch { cc: d.cc; anchors.right: parent.right; anchors.rightMargin: 16; y: 22; checked: Config.dayOn; onToggled: (on) => { d.sel = Qt.binding(() => Day.moment); Day.turn(on) } }
    Column { id: col; x: 16; y: 62; width: parent.width - 32; spacing: 14; opacity: Config.dayOn ? 1 : 0; visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        Item { id: band; width: parent.width; height: 92
            ClippingRectangle { width: parent.width; height: 66; radius: d.cc.t.radiusTile; color: d.cc.t.surf
                Repeater { model: [[0, 0, 3], [0, 1, 0], [1, 2, 1], [2, 3, 2], [3, 4, 3]]      // [début, fin, moment] ; la nuit est aux deux bouts
                    delegate: Item { id: sg; required property var modelData; required property int index; readonly property int m: modelData[2]
                        readonly property real a: index === 0 ? 0 : d.hrs[index - 1]; readonly property real b: index === 4 ? 24 : d.hrs[index]
                        x: a / 24 * band.width; width: (b - a) / 24 * band.width; height: 66; clip: true
                        Image { anchors.fill: parent; source: d.art(Config.dayAmbs[sg.m]); fillMode: Image.PreserveAspectCrop; sourceSize.width: 700; asynchronous: true; smooth: true }
                        Rectangle { anchors.fill: parent; color: "black"; opacity: d.sel === sg.m ? 0 : 0.38; Behavior on opacity { NumberAnimation { duration: Motion.normal } } }
                        Rectangle { visible: d.sel === sg.m; height: 4; width: parent.width; anchors.bottom: parent.bottom; color: d.cc.t.acc }
                        Text { anchors.centerIn: parent; visible: implicitWidth + 12 < parent.width; text: Day.names(sg.m); color: "white"; style: Text.Raised; styleColor: "#80000000"; font.family: d.cc.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: d.sel = sg.m } } }
                Rectangle { x: Day.hour / 24 * band.width - 1; width: 2; height: 66; color: "white"; Rectangle { width: 8; height: 8; radius: 4; x: -3; y: 3; color: "white" } } }
            Repeater { model: 4      // les heures ; on fait glisser les poignées en « Mes heures »
                delegate: Item { id: hd; required property int index; readonly property bool held: d.drag === index; x: d.hrs[index] / 24 * band.width - 22; width: 44; height: 92
                    Rectangle { visible: d.mine; anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: hd.held ? 14 : 11; height: 40; radius: 7; color: "white"; border.width: 2; border.color: d.cc.t.acc }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 73; cc: d.cc; px: 12.5; bold: true; color: hd.held ? d.cc.t.at : d.cc.t.mu; font.features: ({ "tnum": 1 }); text: d.hm(d.hrs[hd.index]) }
                    MouseArea { enabled: d.mine; visible: enabled; x: 10; width: 24; height: 66; cursorShape: Qt.SizeHorCursor; preventStealing: true
                        onPressed: { d.live = Config.dayHours.slice(); d.drag = hd.index }
                        onPositionChanged: (m) => { if (d.drag < 0) return; const l = d.live.slice(), i = hd.index, v = Math.round(mapToItem(band, m.x, 0).x / band.width * 96) / 4; l[i] = Math.max(i ? l[i - 1] + 1 : 1, Math.min(i < 3 ? l[i + 1] - 1 : 23.5, v)); d.live = l }
                        onReleased: { const l = d.live; d.drag = -1; Config.dayHours = l; d.live = null; Day.redo() }
                        onCanceled: { d.drag = -1; d.live = null } } } } }
        Label { cc: d.cc; px: 14; bold: true; width: parent.width; text: Day.names(d.sel) + d.cc.tr(" : ", ": ") + (Amb.list.find(a => a.id === Config.dayAmbs[d.sel]) || { name: "" }).name }
        Grid { id: g; width: parent.width; columns: 6; spacing: 9
            Repeater { model: Amb.list
                delegate: AmbThumb { id: th; cc: d.cc; required property var modelData; amb: modelData; width: (g.width - 45) / 6; height: 54; radius: 11; ring: d.cc.t.acc; on: Config.dayAmbs[d.sel] === modelData.id
                    onClicked: Day.choose(d.sel, modelData.id); onHovered: (o) => { if (o) d.cc.showTip(th, modelData.name); else d.cc.hideTip(th) } } } }
    }
}
