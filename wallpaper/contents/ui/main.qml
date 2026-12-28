// Fond d'écran Ambiances : la scène animée de l'ambiance (moteur web), l'heure et la date,
// et l'effet qui suit la musique.
// Sous la scène : l'image fixe de la même scène (au chargement, en mode « Fixe », ou si le moteur
// web manque), et tout en dessous l'ancien fond en dégradé si même l'image manque.
// Réglages : Mode = anim | eco | fixe ; Paused est écrit par le pont (plein écran, jeu, verrouillage).
import QtQuick
import QtCore
import org.kde.plasma.plasmoid
import "Ambiances.js" as Amb

WallpaperItem {
    id: wp
    readonly property string ambianceId: wp.configuration.Ambiance || Amb.defaultId
    readonly property var t: Amb.byId(ambianceId)
    // sur batterie (PC portable), « Animé » passe tout seul en « Économe »
    readonly property string mode: { const m = wp.configuration.Mode || "anim"; return m === "anim" && wp.configuration.OnBattery && wp.configuration.EcoOnBattery !== false ? "eco" : m }
    readonly property bool paused: !!wp.configuration.Paused
    // une pause restée d'une session précédente (plein écran ou verrouillage au moment de quitter) est
    // levée au chargement ; le pont la remet tout de suite si besoin
    Component.onCompleted: if (wp.configuration.Paused) wp.configuration.Paused = false

    Backdrop {
        anchors.fill: parent
        ambianceId: wp.ambianceId
        animated: false
    }

    Image {
        id: still
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize.width: wp.width * Screen.devicePixelRatio; sourceSize.height: wp.height * Screen.devicePixelRatio   // net sur les écrans à mise à l'échelle
        source: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/wallpapers/Ambiances/ambiance-" + wp.ambianceId + ".jpg"
    }

    Loader {
        id: scene
        anchors.fill: parent
        active: wp.mode !== "fixe"
        source: "SceneView.qml"
        opacity: item && item.ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 600 } }
        onLoaded: {
            item.ambiance = Qt.binding(() => wp.ambianceId)
            item.mode = Qt.binding(() => wp.mode)
            item.font = Qt.binding(() => wp.t.fontBody)
            item.paused = Qt.binding(() => wp.paused)
            item.hold = Qt.binding(() => wp.hold)
        }
    }

    // halo très doux derrière l'heure et la date sur les fonds sombres (comme sur la maquette)
    ClockHalo {
        // centré sur ce qui est vraiment dessiné (chiffres et date), pas sur la boîte du texte
        width: clock.width + parent.height * (300 / 810); height: clock.inkHeight + parent.height * (150 / 810)
        x: clock.x + (clock.width - width) / 2
        y: clock.y + clock.inkCenter - height / 2
        visible: clock.visible && (!wp.t.light || !!wp.t.clockHalo)
        color: wp.t.clockHalo || Qt.rgba(Qt.color(wp.t.bg).r, Qt.color(wp.t.bg).g, Qt.color(wp.t.bg).b, 0.6)
    }

    // réglages reçus en direct ; ceux gardés par KDE servent en attendant (démarrage, service arrêté)
    Loader { id: direct; source: "SettingsSocket.qml" }
    readonly property bool hold: direct.item ? direct.item.hold : false   // centre de contrôle ouvert : flouter une image fixe ne coûte rien
    readonly property var live: direct.item ? direct.item.values : null

    DesktopClock {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * (226 / 810)
        visible: wp.configuration.ShowClock
        t: wp.t
        k: wp.height / 900
        use12h: wp.live ? wp.live.h12 : wp.configuration.Use12h
        lang: (wp.live ? wp.live.lang : wp.configuration.Lang) || ""   // vide = langue du système
        shift: wp.configuration.TzShift || 0
        zoneLabel: wp.configuration.TzLabel || ""
    }

    Halo {
        anchors.fill: parent
        visible: wp.configuration.ShowHalo
        paused: wp.paused
        hold: wp.hold
        eco: wp.mode !== "anim"
        t: wp.t
        k: wp.height / 900
        ambianceId: wp.ambianceId
        style: wp.configuration.FxStyle || "vagues"
        place: wp.configuration.FxPlace || "bas"
        power: (wp.configuration.FxPower === undefined ? 70 : wp.configuration.FxPower) / 100
        glow: wp.configuration.FxGlow !== false
        sparks: wp.configuration.FxSparks !== false
        centerY: clock.y + clock.inkCenter   // la lueur qui bat avec la musique, centrée sous l'heure et la date
    }
}
