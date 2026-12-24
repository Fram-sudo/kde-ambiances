// Steam : tes jeux récents (jaquettes locales), lancer en un clic, Big Picture.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var games: []
    Timer { interval: 120000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("steam", o => { if (o) r.games = o }) }
    Item { id: head; width: parent.width; height: 26
        TileHead { cc: r.cc; icon: "pad"; text: "Steam"; anchors.verticalCenter: parent.verticalCenter }
        Row { anchors.right: parent.right; spacing: 6
            IconButton { cc: r.cc; size: 26; icon: "monitor"; tip: "Big Picture"; onClicked: { r.cc.open("steam steam://open/bigpicture") } }
            IconButton { cc: r.cc; size: 26; icon: "window"; tip: r.cc.tr("Ouvrir Steam", "Open Steam"); onClicked: { r.cc.openApp("steam", "steam") } } } }
    Row {
        y: head.height + 8; width: parent.width; height: parent.height - y; spacing: 8
        readonly property int n: Math.max(1, Math.min(r.games.length, Math.floor((width + 8) / (height * 0.67 + 8))))
        Repeater {
            model: r.games.slice(0, parent.n)
            delegate: Rectangle {
                required property var modelData
                height: parent.height; width: height * 0.67; radius: Math.min(r.cc.t.radiusTile, width / 4); color: r.cc.t.surf
                // jaquette découpée aux coins arrondis, comme les tuiles
                RoundArt { anchors.fill: parent; radius: parent.radius; source: modelData.cover ? "file://" + modelData.cover : "" }
                Label { visible: !modelData.cover; anchors.centerIn: parent; width: parent.width - 10; wrapMode: Text.WordWrap; maximumLineCount: 3; horizontalAlignment: Text.AlignHCenter; cc: r.cc; px: 11.5; bold: true; text: modelData.name }
                Rectangle { anchors.fill: parent; radius: parent.radius; color: "#000"; opacity: ma.containsMouse ? 0.35 : 0
                    Icon { anchors.centerIn: parent; name: "playi"; size: 26; color: "white"; visible: ma.containsMouse } }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onEntered: r.cc.showTip(parent, r.cc.tr("Jouer à ", "Play ") + modelData.name); onExited: r.cc.hideTip(parent)
                    onClicked: { r.cc.open("steam steam://rungameid/" + modelData.id) } }
            }
        }
        Label { visible: !r.games.length; cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Aucun jeu installé trouvé", "No installed game found") }
    }
}
