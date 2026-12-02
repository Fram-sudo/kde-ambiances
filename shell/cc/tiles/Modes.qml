import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var modes: [["normal", "circle", "Ton bureau tel quel", "Your desktop as is"], ["jeu", "pad", "Performance, zéro distraction", "Performance, no distractions"], ["video", "film", "Films, séries, animés", "Movies, shows, anime"], ["travail", "brief", "Concentration, yeux reposés", "Focus, easy on the eyes"], ["custom", "sliders", "Tes propres règles", "Your own rules"]]
    readonly property bool two: tile.rs >= 2
    Grid {
        anchors.fill: parent
        columns: r.two ? 3 : 6
        spacing: 8
        Repeater {
            model: r.modes
            delegate: Rectangle {
                required property var modelData
                readonly property bool on: r.cc.mode === modelData[0]
                width: r.two ? (r.width - 16) / 3 : (r.width - 5 * 8 - 46) / 5
                height: r.two ? (r.height - 8) / 2 : r.height
                radius: r.cc.t.radiusTile; color: on ? r.cc.t.acc : r.cc.t.surf
                Row {
                    visible: !r.two
                    anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 9
                    Icon { name: modelData[1]; size: 17; color: on ? r.cc.t.af : r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
                    Label { cc: r.cc; bold: true; px: 14; color: on ? r.cc.t.af : r.cc.t.tx; text: r.cc.modeName(modelData[0]); anchors.verticalCenter: parent.verticalCenter }
                }
                Column {
                    visible: r.two
                    x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 3; width: parent.width - 24
                    Icon { name: modelData[1]; size: 17; color: on ? r.cc.t.af : r.cc.t.tx }
                    Label { cc: r.cc; bold: true; px: 14; color: on ? r.cc.t.af : r.cc.t.tx; text: r.cc.modeName(modelData[0]) }
                    Label { cc: r.cc; px: 10; color: on ? r.cc.t.af : r.cc.t.mu; text: r.cc.fr ? modelData[2] : modelData[3]; width: parent.width }
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.setMode(modelData[0])
                    onEntered: r.cc.showTip(parent, r.cc.fr ? modelData[2] : modelData[3]); onExited: r.cc.hideTip(parent) }
            }
        }
        IconButton { cc: r.cc; icon: "gear"; width: r.two ? (r.width - 16) / 3 : 46; height: r.two ? (r.height - 8) / 2 : r.height
            tip: r.cc.tr("Régler les modes", "Tune modes"); onClicked: { r.cc.settingsTab = "modes"; r.cc.settingsOpen = true } }
    }
}
