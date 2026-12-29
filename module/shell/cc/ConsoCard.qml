// Réglages > Consommation : le choix du profil, ce qu'il change, et la mesure.
import QtQuick
import "../components"
import ".."

Rectangle {
    id: u
    property var cc
    property string part: "profil"      // profil | table | mesure
    readonly property bool light: Profil.light
    function tr(f, e) { return u.cc.tr(f, e) }
    width: parent ? parent.width : 0
    radius: Theme.rc; color: cc.t.tl
    implicitHeight: (ld.item ? ld.item.implicitHeight : 0) + 32; height: implicitHeight
    Loader { id: ld; x: 16; y: 16; width: parent.width - 32; sourceComponent: u.part === "profil" ? choice : u.part === "table" ? table : meter }

    Component { id: choice
        Column { spacing: 12
            Item { width: parent.width; height: 20
                Label { cc: u.cc; px: 15; bold: true; text: u.tr("Profil", "Profile") }
                Label { anchors.right: parent.right; y: 1; cc: u.cc; px: 12.5; muted: true
                    text: Config.profile !== "auto" ? u.tr("Choisi à la main", "Picked by hand") : Profil.laptop ? u.tr("Portable détecté : profil Léger", "Laptop detected: Light profile") : u.tr("PC fixe détecté : profil Complet", "Desktop PC detected: Full profile") } }
            Row { id: row; width: parent.width; spacing: 10
                Repeater { model: [["auto", "spark", "Automatique", "Automatic", "Léger sur un portable, Complet sur un PC fixe", "Light on a laptop, Full on a desktop PC"], ["complet", "gauge", "Complet", "Full", "Le fond et la musique à 60 images par seconde", "Wallpaper and music effect at 60 frames per second"], ["leger", "leaf", "Léger", "Light", "Moins de batterie, de chaleur et de bruit", "Less battery, heat and noise"]]
                    delegate: Rectangle { id: op; required property var modelData; readonly property bool on: Config.profile === modelData[0]
                        width: (row.width - 20) / 3; height: 136; radius: u.cc.t.radiusTile; color: on ? u.cc.t.soft : ma.containsMouse ? u.cc.t.surf : u.cc.t.tl; border.width: on ? 2 : 1; border.color: on ? u.cc.t.acc : u.cc.t.surf
                        Relief { cc: u.cc; pressed: ma.pressed }
                        Rectangle { x: 14; y: 14; width: 36; height: 36; radius: 18; color: op.on ? u.cc.t.acc : u.cc.t.surf
                            Icon { anchors.centerIn: parent; size: 19; name: op.modelData[1]; color: op.on ? u.cc.t.af : u.cc.t.at } }
                        Label { x: 14; y: 60; cc: u.cc; px: 14.5; bold: true; text: u.tr(op.modelData[2], op.modelData[3]) }
                        Label { x: 14; y: 82; width: parent.width - 26; cc: u.cc; px: 12.5; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 3; text: u.tr(op.modelData[4], op.modelData[5]) }
                        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.profile = op.modelData[0] } } } } }
    }

    Component { id: table
        Column { id: tb
            readonly property real c0: Math.round(width * 0.42)
            readonly property real cw: (width - c0) / 2
            readonly property var rows: [[u.tr("Dock, pastilles, centre, tuiles", "Dock, pills, panel, tiles"), u.tr("Vitesse de ton écran", "Your screen's speed")],
                [u.tr("Flou, couleurs, netteté", "Blur, colours, sharpness"), u.tr("Au complet", "Untouched")],
                [u.tr("Fond caché par une fenêtre", "Wallpaper hidden by a window"), u.tr("En pause", "Paused")],
                [u.tr("Fond animé", "Living wallpaper"), u.tr("60 images/s", "60 frames/s"), u.tr("30 images/s", "30 frames/s")],
                [u.tr("Effet sur la musique", "Music effect"), u.tr("60 images/s", "60 frames/s"), u.tr("30 images/s", "30 frames/s")],
                [u.tr("Météo et prières", "Weather and prayers"), u.tr("60 images/s", "60 frames/s"), u.tr("30 images/s", "30 frames/s")],
                [u.tr("Trois minutes sans toucher au PC", "Three minutes without touching the PC"), u.tr("Le fond continue", "Wallpaper goes on"), u.tr("Le fond se met en pause", "Wallpaper pauses")]]
            Label { cc: u.cc; px: 15; bold: true; bottomPadding: 6; text: u.tr("Ce que ça change", "What it changes") }
            Item { width: parent.width; height: 32
                Rectangle { x: tb.c0 + (u.light ? tb.cw : 0); width: tb.cw; height: parent.height; color: u.cc.t.soft; topLeftRadius: 10; topRightRadius: 10 }
                Repeater { model: [u.tr("Complet", "Full"), u.tr("Léger", "Light")]
                    delegate: Label { required property string modelData; required property int index; x: tb.c0 + index * tb.cw + 12; anchors.verticalCenter: parent.verticalCenter; cc: u.cc; px: 13; bold: true; color: (index === 1) === u.light ? u.cc.t.at : u.cc.t.mu; text: modelData } } }
            Repeater { model: tb.rows
                delegate: Item { id: rw; required property var modelData; readonly property bool same: modelData.length === 2; width: tb.width; height: 37
                    Rectangle { visible: !rw.same; x: tb.c0 + (u.light ? tb.cw : 0); width: tb.cw; height: parent.height; color: u.cc.t.soft }
                    Rectangle { width: parent.width; height: 1; color: u.cc.t.surf }
                    Label { width: tb.c0 - 10; anchors.verticalCenter: parent.verticalCenter; cc: u.cc; px: 13; text: rw.modelData[0] }
                    Label { visible: rw.same; x: tb.c0; width: tb.cw * 2; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; cc: u.cc; px: 13; bold: true; text: rw.modelData[1] }
                    Repeater { model: rw.same ? 0 : 2
                        delegate: Label { required property int index; readonly property bool on: (index === 1) === u.light; x: tb.c0 + index * tb.cw + 12; width: tb.cw - 18; anchors.verticalCenter: parent ? parent.verticalCenter : undefined; cc: u.cc; px: 13; bold: on; muted: !on; text: rw.modelData[index + 1] } } } } }
    }

    Component { id: meter
        Column { id: mt; spacing: 12
            readonly property real v: Profil.used[u.light ? "leger" : "complet"] || 0
            readonly property real other: Profil.used[u.light ? "complet" : "leger"] || 0
            function pc(x) { return u.cc.fr ? String(Math.round(x * 10) / 10).replace(".", ",") + " %" : Math.round(x * 10) / 10 + "%" }
            Item { width: parent.width; height: 44
                Rectangle { width: 40; height: 40; radius: 20; anchors.verticalCenter: parent.verticalCenter; color: u.cc.t.soft
                    Icon { anchors.centerIn: parent; size: 20; name: "gauge"; color: u.cc.t.at } }
                Column { x: 54; width: parent.width - 54 - go.width - 14; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                    Label { cc: u.cc; px: 14.5; bold: true; width: parent.width
                        text: mt.v > 0 ? u.tr("Le thème utilise " + mt.pc(mt.v) + " du processeur", "The theme uses " + mt.pc(mt.v) + " of your processor") : u.tr("Combien utilise le thème ?", "How much does the theme use?") }
                    Label { cc: u.cc; px: 12.5; muted: true; width: parent.width
                        text: mt.v > 0 ? (Profil.still ? u.tr("Fond en pause pendant la mesure", "Wallpaper was paused while measuring") : u.tr("Avec le bureau KDE et le fond animé", "Including the KDE desktop and the living wallpaper")) + (mt.other > 0 ? u.tr(u.light ? ". En Complet : " : ". En Léger : ", u.light ? ". In Full: " : ". In Light: ") + mt.pc(mt.other) : "")
                            : u.tr("Le centre se ferme quelques secondes, puis revient avec le chiffre", "The panel closes for a few seconds, then comes back with the figure") } }
                Chip { id: go; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; cc: u.cc; h: 36; text: mt.v > 0 ? u.tr("Mesurer encore", "Measure again") : u.tr("Mesurer", "Measure"); onClicked: Profil.measure() } }
            Rectangle { visible: mt.v > 0; width: parent.width; height: 8; radius: 4; color: u.cc.t.track
                Rectangle { height: 8; radius: 4; color: u.cc.t.acc; width: Math.max(8, parent.width * Math.min(1, mt.v / 20)) } } }
    }
}
