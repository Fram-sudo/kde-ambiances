// Météo Open-Meteo (sans compte). Ville réglable dans Réglages > Général. Données partagées : Info.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var cur: Info.cur
    readonly property bool night: Info.night(Info.now.getHours())
    readonly property bool tiny: width < 130
    readonly property bool tall: height > 110
    readonly property bool wide: width > 330
    Label { visible: !Info.hasCity; anchors.centerIn: parent; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 3; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings")
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { r.cc.settingsTab = "gen"; r.cc.settingsOpen = true } } }
    Row {
        id: top
        visible: Info.hasCity
        anchors.horizontalCenter: r.tiny ? parent.horizontalCenter : undefined
        y: r.tall ? 0 : (parent.height - height) / 2; spacing: 13
        Icon { name: r.cur ? Info.icon(r.cur.code, r.night) : "cloud"; size: r.tiny ? 26 : 42; stroke: 1.7; color: r.cc.t.at; anchors.verticalCenter: parent.verticalCenter }
        Column { anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: r.tiny ? 20 : 27; text: r.cur ? r.cur.t + "°" : "--°" }
            Label { visible: !r.tiny; cc: r.cc; muted: true; px: 12.5; width: Math.min(implicitWidth, r.width - 58); text: Info.city + (r.cur ? ", " + Info.sky(r.cur.code) : "") } }
    }
    Row {   // les heures qui viennent sous la température, ou les jours à droite quand c'est bas et large
        visible: Info.hasCity && (r.tall || r.wide)
        x: r.tall ? 0 : r.width - width; y: r.tall ? parent.height - height : (parent.height - height) / 2
        width: r.tall ? r.width : 160
        Repeater { model: r.tall ? Info.hours.slice(0, 5) : Info.days
            delegate: Column { required property var modelData; width: parent.width / (r.tall ? 5 : 3); spacing: 4
                Label { anchors.horizontalCenter: parent.horizontalCenter; cc: r.cc; muted: true; px: 12; text: modelData.h !== undefined ? modelData.h + " h" : new Date(modelData.d).toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "ddd") }
                Icon { anchors.horizontalCenter: parent.horizontalCenter; name: Info.icon(modelData.code, modelData.h !== undefined && Info.night(+modelData.h)); size: 18; color: r.cc.t.tx }
                Label { anchors.horizontalCenter: parent.horizontalCenter; cc: r.cc; bold: true; px: 13; text: modelData.t + "°" } } }
    }
}
