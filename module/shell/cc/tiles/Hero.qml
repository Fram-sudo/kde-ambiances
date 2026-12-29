// Bandeau d'accueil : l'image de l'ambiance, un mot, la météo, les ambiances et les boutons de session.
import QtQuick
import Quickshell
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    component White: Text { color: "white"; font.family: r.cc.t.fontBody; font.pixelSize: 15; elide: Text.ElideRight }
    RoundArt { id: pic; anchors.fill: parent; radius: Theme.rc; source: "file://" + home + "/.local/share/wallpapers/Ambiances/ambiance-" + Theme.id + ".jpg"
        readonly property string home: Quickshell.env("HOME")
        Rectangle { anchors.fill: parent; gradient: Gradient { orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#c7000000" } GradientStop { position: 0.36; color: "#7a000000" } GradientStop { position: 0.68; color: "#22000000" } GradientStop { position: 1; color: "#70000000" } } }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0.4; color: "transparent" } GradientStop { position: 1; color: "#73000000" } } } }
    Column { x: 22; y: 18; spacing: 4
        Text { text: Info.hello + (Info.firstName ? " " + Info.firstName : ""); color: "white"; font.family: r.cc.t.fontDisplay; font.pixelSize: 35; font.weight: Font.Bold }
        White { opacity: 0.88; text: { const s = Info.now.toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "dddd d MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) + (Info.uptime ? r.cc.tr(", allumé depuis ", ", up for ") + Info.uptime : "") } } }
    Row { anchors.right: parent.right; anchors.rightMargin: 20; y: 18; spacing: 7
        Repeater { model: [["lock", r.cc.tr("Verrouiller", "Lock"), "lock"], ["moon", r.cc.tr("Veille", "Sleep"), "sleep"], ["logout", r.cc.tr("Fermer la session", "Log out"), "logout"], ["restart", r.cc.tr("Redémarrer", "Restart"), "restart"], ["power", r.cc.tr("Éteindre", "Shut down"), "power"]]
            delegate: Rectangle { id: pb; required property var modelData; width: 40; height: 40; radius: 20; color: pm.containsMouse ? "#66ffffff" : "#33ffffff"
                Behavior on color { ColorAnimation { duration: Motion.fast } }
                Relief { cc: r.cc; tone: "image"; pressed: pm.pressed }
                Icon { anchors.centerIn: parent; name: modelData[0]; size: 18; color: "white" }
                Hint { text: modelData[1] }
                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.leave(modelData[2]) } } } }
    Row { x: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 18; spacing: 12
        Icon { visible: !!Info.cur; name: Info.cur ? Info.icon(Info.cur.code, Info.night(Info.now.getHours())) : "sun"; size: 30; color: "white"; anchors.verticalCenter: parent.verticalCenter }
        White { visible: !!Info.cur; text: Info.cur ? Info.cur.t + " °C" : ""; font.pixelSize: 26; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
        White { visible: !!Info.cur; lineHeight: 1.12; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 14; text: Info.cur ? Info.city + ", " + Info.sky(Info.cur.code) + (Info.tMax || Info.tMin ? "\n" + Info.tMin + " ° / " + Info.tMax + " °" : "") : "" }
        White { visible: !Info.hasCity; text: r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings"); opacity: 0.85 } }
    Row { anchors.right: parent.right; anchors.rightMargin: 20; anchors.bottom: parent.bottom; anchors.bottomMargin: 18; spacing: 6
        Rectangle { visible: Theme.hasDark; width: dl.width + 48; height: 32; radius: 16; color: dm.containsMouse ? "#66ffffff" : "#33ffffff"
            Relief { cc: r.cc; tone: "image"; pressed: dm.pressed }
            Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: Theme.isDark ? "sun" : "moon"; size: 16; color: "white" }
            White { id: dl; x: 36; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 13; font.weight: Font.Bold; text: Theme.isDark ? r.cc.tr("Clair", "Light") : r.cc.tr("Sombre", "Dark") }
            Hint { text: Theme.isDark ? r.cc.tr("Passer en clair", "Switch to light") : r.cc.tr("Passer en sombre", "Switch to dark"); sub: r.cc.tr("Le fond d'écran ne change pas", "The wallpaper stays the same") }
            MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setDark(!Theme.isDark) } }
        Repeater { model: Theme.list
            delegate: AmbThumb { id: th; cc: r.cc; required property var modelData; amb: modelData; width: 42; height: 32; on: Theme.id === modelData.id
                onClicked: r.cc.setAmbiance(modelData.id); tip: modelData.name; tipSub: Theme.id === modelData.id ? r.cc.tr("Ambiance en cours", "Current ambiance") : r.cc.tr("Clique pour changer", "Click to switch") } } }
}
