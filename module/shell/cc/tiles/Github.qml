// Tes contributions GitHub (page publique du profil). Clic sur le nom pour le changer.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var d: null
    readonly property string user: { r.cc.dataRev; return r.cc.store.github || "" }
    function load() { if (user) r.cc.helper("github " + r.cc.q(user), o => { r.d = o }) }
    onUserChanged: load()
    Timer { interval: 1800000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.load() }
    readonly property int cols: Math.floor((grid.width + 3) / ((grid.height + 3) / 7))
    readonly property var shown: { const l = (d && d.levels) || []; const k = l.length % 7 || 7; return l.slice(Math.max(0, l.length - (cols - 1) * 7 - k)) }
    Icon { name: "layers"; size: 17; color: r.cc.t.at }
    TextInput { x: 25; y: -1; width: parent.width * 0.5; clip: true; selectByMouse: true; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 15; font.weight: Font.Bold; text: r.user
        onEditingFinished: { const v = text.trim().replace(/^@/, ""); if (v !== r.user) { r.cc.store.github = v; r.cc.saveData() } }
        Label { visible: !parent.text; cc: r.cc; muted: true; px: 14; text: r.cc.tr("Ton pseudo GitHub", "Your GitHub name") } }
    Label { anchors.right: parent.right; cc: r.cc; px: 13; muted: true; text: !r.user ? "" : !r.d ? "" : !r.d.ok ? r.cc.tr("Introuvable", "Not found") : r.d.total ? r.d.total + r.cc.tr(" sur un an", " in a year") : "" }
    Item { id: grid; y: 32; width: parent.width; height: parent.height - y
        Grid { rows: 7; flow: Grid.TopToBottom; spacing: 3; anchors.right: parent.right
            Repeater { model: r.shown
                delegate: Rectangle { required property int modelData; width: (grid.height - 18) / 7; height: width; radius: 3; color: modelData ? Qt.rgba(Qt.color(r.cc.t.acc).r, Qt.color(r.cc.t.acc).g, Qt.color(r.cc.t.acc).b, [0, 0.3, 0.52, 0.76, 1][modelData]) : r.cc.t.surf } } }
        MouseArea { anchors.fill: parent; enabled: !!r.user; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.open("xdg-open https://github.com/" + r.user) } }
}
