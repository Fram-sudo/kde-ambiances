// Fond d'écran Ambiances : fond + motif animé, heure et date, halo qui bat avec la musique.
import QtQuick
import org.kde.plasma.plasmoid
import "Ambiances.js" as Amb

WallpaperItem {
    id: wp
    readonly property string ambianceId: wp.configuration.Ambiance || Amb.defaultId
    readonly property var t: Amb.byId(ambianceId)

    Backdrop {
        anchors.fill: parent
        ambianceId: wp.ambianceId
        animated: wp.configuration.Animated
    }

    DesktopClock {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.133
        visible: wp.configuration.ShowClock
        t: wp.t
        k: wp.height / 900
        use12h: wp.configuration.Use12h
        lang: wp.configuration.Lang || ""   // vide = langue du système
    }

    Halo {
        anchors.fill: parent
        visible: wp.configuration.ShowHalo
        t: wp.t
        k: wp.height / 900
    }
}
