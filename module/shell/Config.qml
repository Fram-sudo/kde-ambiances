pragma Singleton
// Réglages de l'utilisateur, gardés dans ~/.config/ambiances/settings.json.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: cfg
    readonly property string dir: Quickshell.env("HOME") + "/.config/ambiances"
    // vrai une fois le fichier lu : avant ça, on n'écrit rien (sinon on écraserait les réglages par
    // les valeurs par défaut) et le centre de contrôle attend pour charger ses dispositions
    property bool loaded: false
    property alias lang: a.lang
    property alias use12h: a.use12h
    property alias cityLat: a.cityLat
    property alias cityLon: a.cityLon
    property alias cityLabel: a.cityLabel
    property alias accentIntensity: a.accentIntensity
    property alias city: a.city
    property alias launchers: a.launchers
    property alias store: a.store
    property alias dockMagnify: a.dockMagnify
    property alias launcherPins: a.launcherPins
    property alias appUsage: a.appUsage
    property alias darkLight: a.darkLight
    property alias wallMode: a.wallMode
    property alias sysFont: a.sysFont
    property alias reduceMotion: a.reduceMotion
    property alias ecoOnBattery: a.ecoOnBattery
    property alias deskTz: a.deskTz
    property alias deskTzLabel: a.deskTzLabel
    readonly property bool fr: (a.lang || Quickshell.env("LANGUAGE") || Quickshell.env("LANG") || Qt.locale().name || "fr").indexOf("fr") === 0   // la langue du système
    onLangChanged: Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell",
        "--method", "org.kde.PlasmaShell.evaluateScript",
        "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; d.writeConfig('Lang', '" + (lang === "en" ? "en_GB" : lang === "fr" ? "fr_FR" : "") + "') })"])
    // fond d'écran animé : anim | eco | fixe (réglage du fond d'écran Plasma)
    onWallModeChanged: Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell",
        "--method", "org.kde.PlasmaShell.evaluateScript",
        "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; d.writeConfig('Mode', '" + (wallMode || "anim") + "') })"])
    onEcoOnBatteryChanged: wallKey("EcoOnBattery", ecoOnBattery ? "true" : "false")
    // au chargement : le fond d'écran reprend les réglages enregistrés (au cas où il les aurait perdus)
    onLoadedChanged: if (loaded) { wallKey("Mode", "'" + (wallMode || "anim") + "'"); wallKey("EcoOnBattery", ecoOnBattery ? "true" : "false") }
    function wallKey(k, v) {
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell",
            "--method", "org.kde.PlasmaShell.evaluateScript",
            "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; d.writeConfig('" + k + "', " + v + ") })"])
    }
    function tr(f, e) { return fr ? f : e }

    FileView {
        id: fv
        path: cfg.dir + "/settings.json"
        printErrors: false
        onLoaded: cfg.loaded = true
        onLoadFailed: (err) => { if (err === 2) writeAdapter(); cfg.loaded = true }   // 2 = fichier absent : on le crée
        JsonAdapter {
            id: a
            property string lang: ""
            property string wallMode: "anim"
            property bool reduceMotion: false  // animations quasi instantanées
            property bool ecoOnBattery: true   // portable débranché : fond en Économe
            property string sysFont: ""      // police du système (vide = celle de l'ambiance)
            property string deskTz: ""       // fuseau de l'heure du bureau (vide = celui du système)
            property string deskTzLabel: ""  // ville affichée à côté de la date
            property bool use12h: false
            property int accentIntensity: 100
            property string city: ""
            property real cityLat: 0
            property real cityLon: 0
            property string cityLabel: ""
            property bool dockMagnify: true
            // applis gardées dans le dock (identifiants .desktop)
            property var launchers: ["firefox", "org.kde.dolphin", "org.kde.konsole", "discord", "steam", "com.obsproject.Studio", "spotify", "systemsettings"]
            // lanceur : logiciels épinglés en haut, et combien de fois chacun a été ouvert
            property var launcherPins: []
            property var appUsage: ({})
            // ambiances claires passées en version sombre (identifiants)
            property var darkLight: []
            // centre de contrôle : dispositions, tâches, notes, horloges...
            property var store: ({})
        }
    }
    // toute modification est enregistrée (regroupée : un curseur qu'on fait glisser en produit beaucoup)
    Connections {
        target: a
        function onLangChanged() { cfg.save() }
        function onUse12hChanged() { cfg.save() }
        function onAccentIntensityChanged() { cfg.save() }
        function onCityChanged() { cfg.save() }
        function onCityLatChanged() { cfg.save() }
        function onCityLonChanged() { cfg.save() }
        function onCityLabelChanged() { cfg.save() }
        function onLaunchersChanged() { cfg.save() }
        function onStoreChanged() { cfg.save() }
        function onDockMagnifyChanged() { cfg.save() }
        function onLauncherPinsChanged() { cfg.save() }
        function onAppUsageChanged() { cfg.save() }
        function onDarkLightChanged() { cfg.save() }
        function onWallModeChanged() { cfg.save() }
        function onReduceMotionChanged() { cfg.save() }
        function onSysFontChanged() { cfg.save(); if (cfg.loaded) Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ambiance", "police", cfg.sysFont]) }
        function onDeskTzChanged() { cfg.save() }
        function onDeskTzLabelChanged() { cfg.save() }
    }
    // on regroupe les écritures (un curseur qu'on fait glisser en produit beaucoup)
    Timer { id: saveTimer; interval: 400; onTriggered: fv.writeAdapter() }
    function save() { if (cfg.loaded) saveTimer.restart() }
}
