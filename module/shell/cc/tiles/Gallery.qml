// Dernières captures : copier, annoter, supprimer ; un clic pour l'ouvrir.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var files: []
    property string dir: ""
    readonly property int n: Math.max(2, Math.floor((width + 11) / 200))
    function refresh() { r.cc.helper("shots " + r.cc.q(Config.capDir), o => { if (o) { r.files = o.files; r.dir = o.dir } }) }
    Timer { interval: 8000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    function when(t) { const d = new Date(t), m = (Date.now() - t) / 60000; return m < 2 ? r.cc.tr("À l'instant", "Just now") : m < 60 ? Math.floor(m) + " min" : d.toDateString() === new Date().toDateString() ? Qt.formatTime(d, "HH:mm") : d.toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "ddd d MMM") }
    TileHead { cc: r.cc; icon: "image"; text: r.cc.tr("Dernières captures", "Latest captures") }
    Label { anchors.right: parent.right; cc: r.cc; bold: true; px: 13; color: r.cc.t.at; text: r.width > 330 ? r.cc.tr("Ouvrir le dossier", "Open folder") : r.cc.tr("Dossier", "Folder")
        MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.open("xdg-open " + r.cc.q(r.dir)) } }
    Label { visible: !r.files.length; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Tes captures arriveront ici", "Your captures will show up here") }
    Row { y: 32; width: parent.width; height: parent.height - y; spacing: 11
        Repeater { model: r.files.slice(0, r.n)
            delegate: RoundArt { id: im; required property var modelData; height: parent.height; width: (r.width - (r.n - 1) * 11) / r.n; radius: r.cc.t.radiusTile; source: "file://" + modelData.path
                HoverHandler { id: gh }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.open("xdg-open " + r.cc.q(im.modelData.path)) }
                Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0.55; color: "transparent" } GradientStop { position: 1; color: "#99000000" } } }
                Text { x: 11; anchors.bottom: parent.bottom; anchors.bottomMargin: 8; text: r.when(im.modelData.t); color: "white"; font.family: r.cc.t.fontBody; font.pixelSize: 12; font.weight: Font.Bold }
                Rectangle { anchors.fill: parent; color: "#73000000"; opacity: gh.hovered ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                    Row { anchors.centerIn: parent; spacing: 6
                        Repeater { model: [["clip", r.cc.tr("Copier", "Copy")], ["edit", r.cc.tr("Annoter", "Annotate")], ["trash", r.cc.tr("Supprimer", "Delete")]]
                            delegate: IconButton { required property var modelData; required property int index; cc: r.cc; size: 38; round: true; icon: modelData[0]; tip: modelData[1]; bg: "#ebffffff"; fg: "#111111"
                                onClicked: { const p = im.modelData.path; if (index === 0) { r.cc.helper("shot-done " + r.cc.q(p) + " 1", null); r.cc.toast(r.cc.tr("Copiée", "Copied"), null) } else if (index === 1) ShellState.annotate(p); else r.cc.helper("trash " + r.cc.q(p), () => r.refresh()) } } } } } } } }
}
