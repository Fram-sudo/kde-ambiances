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
    // --- v4
    property alias keepL: a.keepL
    property alias keepC: a.keepC
    property alias keepR: a.keepR
    property alias keepD: a.keepD
    property alias keepRoom: a.keepRoom
    property alias glass: a.glass
    property alias rim: a.rim
    property alias fxStyle: a.fxStyle
    property alias fxPlace: a.fxPlace
    property alias fxPower: a.fxPower
    property alias fxGlow: a.fxGlow
    property alias fxSparks: a.fxSparks
    property alias hearFx: a.hearFx
    property alias prayOn: a.prayOn
    property alias prayAuto: a.prayAuto
    property alias prayLat: a.prayLat
    property alias prayLon: a.prayLon
    property alias prayCity: a.prayCity
    property alias prayTz: a.prayTz
    property alias prayMethod: a.prayMethod
    property alias prayAsr: a.prayAsr
    property alias prayBefore: a.prayBefore
    property alias prayTone: a.prayTone
    property alias prayFile: a.prayFile
    property alias prayMute: a.prayMute
    property alias prayShift: a.prayShift
    property alias cityTz: a.cityTz
    property alias majTell: a.majTell
    property alias majAuto: a.majAuto
    property alias majBack: a.majBack
    property alias majSeen: a.majSeen
    property alias majSaid: a.majSaid
    property alias ramOn: a.ramOn
    property alias ramFollow: a.ramFollow
    property alias ramFix: a.ramFix
    property alias ramPill: a.ramPill
    property alias ramSuhoor: a.ramSuhoor
    property alias ramEid: a.ramEid
    property alias ramAsked: a.ramAsked
    property alias dayOn: a.dayOn
    property alias dayAmbs: a.dayAmbs
    property alias dayMode: a.dayMode
    property alias dayHours: a.dayHours
    property alias dayKeep: a.dayKeep
    property alias dayDone: a.dayDone
    property alias dayHold: a.dayHold
    property alias notifPlace: a.notifPlace
    property alias notifTime: a.notifTime
    property alias notifSound: a.notifSound
    property alias capAfter: a.capAfter
    property alias capCopy: a.capCopy
    property alias capDelay: a.capDelay
    property alias capPointer: a.capPointer
    property alias capFormat: a.capFormat
    property alias capSound: a.capSound
    property alias capDir: a.capDir
    property alias lockWall: a.lockWall
    property alias lockNotif: a.lockNotif
    property alias lockMusic: a.lockMusic
    property alias lockWeather: a.lockWeather
    property alias lockEmblems: a.lockEmblems
    property alias lockWarn: a.lockWarn
    property alias quitDelay: a.quitDelay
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
    onLoadedChanged: if (loaded) { wallKey("Mode", "'" + (wallMode || "anim") + "'"); wallKey("EcoOnBattery", ecoOnBattery ? "true" : "false"); pushFx() }
    function wallKey(k, v) {
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell",
            "--method", "org.kde.PlasmaShell.evaluateScript",
            "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; d.writeConfig('" + k + "', " + v + ") })"])
    }
    // effet sonore du bureau (réglages du fond d'écran)
    function pushFx() { if (!loaded) return
        wallKeys({ FxStyle: fxStyle, FxPlace: fxPlace, FxPower: fxPower, FxGlow: fxGlow, FxSparks: fxSparks }) }
    onFxStyleChanged: pushFx()
    onFxPlaceChanged: pushFx()
    onFxPowerChanged: fxLater.restart()
    onFxGlowChanged: pushFx()
    onFxSparksChanged: pushFx()
    Timer { id: fxLater; interval: 250; onTriggered: cfg.pushFx() }
    function wallKeys(o) {
        const w = Object.keys(o).map(k => "d.writeConfig('" + k + "', " + JSON.stringify(o[k]).replace(/"/g, "'") + ")").join("; ")
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell", "--method", "org.kde.PlasmaShell.evaluateScript",
            "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; " + w + " })"])
    }
    function tr(f, e) { return fr ? f : e }

    FileView {
        id: fv
        path: cfg.dir + "/settings.json"
        printErrors: false
        onLoaded: { if (a.praySound === "adhan") { a.prayTone = "adhan"; a.praySound = "" } cfg.loaded = true }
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
            property bool keepL: false   // pastille de gauche toujours visible
            property bool keepC: false   // pastille du milieu toujours visible
            property bool keepR: false   // pastille de droite toujours visible
            property bool keepD: false   // dock toujours visible
            property bool keepRoom: true   // une fenêtre agrandie laisse la place à ce qui reste affiché
            property bool glass: true   // panneaux en verre (flou) ; sinon couleur pleine
            property string rim: "brillant"   // contour clair des pastilles, du dock et des panneaux : brillant | adouci | aucun
            property string fxStyle: "vagues"   // effet sonore du bureau : vagues | barres | couronne | aucun
            property string fxPlace: "bas"   // bas | heure
            property int fxPower: 70   // intensité de l'effet sonore
            property bool fxGlow: true   // lueur derrière l'heure
            property bool fxSparks: true   // étincelles
            property string hearFx: "deux"   // musique, au survol de la pastille du milieu : deux | halo | vagues | vinyle | lucioles
            property bool prayOn: false   // rappels de prière
            property bool prayAuto: true   // lieu : la ville de la météo ; sinon celle qui suit
            property real prayLat: 0
            property real prayLon: 0
            property string prayCity: ""
            property string prayTz: ""
            property string prayMethod: ""   // méthode de calcul (vide = d'après la ville), voir components/PrayFx.js
            property string prayAsr: "standard"   // standard | hanafite
            property int prayBefore: 10   // minutes de rappel avant l'heure (0 = non)
            property string prayTone: "doux"   // aucun | doux | souffle | gouttes | adhan
            property string praySound: ""   // ancien réglage : seul « adhan » est repris
            property string prayFile: ""   // fichier audio de l'adhan
            property var prayMute: []   // prières sans rappel (0 à 4)
            property var prayShift: [0, 0, 0, 0, 0]   // minutes ajoutées à chaque prière
            property string cityTz: ""   // fuseau de la ville de la météo
            property string notifPlace: "pastille"   // pastille | coin
            property int notifTime: 5   // secondes d'affichage d'une notification
            property bool notifSound: false   // petit son à l'arrivée
            property string capAfter: "montrer"   // après une capture : montrer | annoter | rien
            property bool capCopy: true   // copie dans le presse-papiers
            property int capDelay: 0   // secondes avant la capture
            property bool capPointer: false   // garder le pointeur
            property string capFormat: "png"   // png | jpg | webp
            property bool capSound: true   // son dans les vidéos
            property string capDir: ""   // dossier (vide = Images/Captures)
            property string lockWall: "anim"   // fond de l'écran verrouillé : anim | fixe
            property string lockNotif: "nombre"   // rien | nombre | contenu
            property bool lockMusic: true   // lecteur sur l'écran verrouillé
            property bool lockWeather: true   // météo sur l'écran verrouillé
            property bool lockEmblems: true   // emblèmes à la place des points
            property bool lockWarn: true   // prévenir 10 s avant de verrouiller
            property int quitDelay: 10   // secondes pour annuler une extinction
            property string majTell: "pastille"   // nouvelle version : pastille | point (sur Réglages) | jamais
            property bool majAuto: true   // vérifier une fois par jour (rien ne s'installe tout seul)
            property bool majBack: true   // revenir à la version d'avant si la nouvelle ne démarre pas
            property string majSeen: ""   // dernière version annoncée
            property string majSaid: ""   // dernière fin d'installation annoncée
            property bool ramOn: true   // ramadan : s'allume seul, si les rappels de prière sont activés
            property string ramFollow: "pays"   // dates : pays (celui de la ville) | saoudite
            property var ramFix: ({})   // par année : { d : décalage choisi, s et e : jours confirmés la veille }
            property string ramPill: "heure"   // compte à rebours dans la pastille : heure (la dernière) | jour | non
            property int ramSuhoor: 45   // rappel avant la fin du suhoor, en minutes (0 : non)
            property int ramEid: 0   // dernière année où l'Aïd a été souhaité
            property string ramAsked: ""   // dernière question posée
            property bool dayOn: false   // l'ambiance suit la journée
            property var dayAmbs: ["sakura", "foret", "golden", "lofi"]   // matin, après-midi, fin de journée, nuit
            property string dayMode: "soleil"   // soleil | heures
            property var dayHours: [7, 12, 18, 21]   // mes heures
            property string dayKeep: "suivant"   // changement fait à la main, gardé jusqu'au moment : suivant | demain
            property string dayDone: ""   // dernier moment appliqué
            property string dayHold: ""   // jour où on n'y touche plus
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
        function onKeepLChanged() { cfg.save() }
        function onKeepCChanged() { cfg.save() }
        function onKeepRChanged() { cfg.save() }
        function onKeepDChanged() { cfg.save() }
        function onKeepRoomChanged() { cfg.save() }
        function onGlassChanged() { cfg.save() }
        function onRimChanged() { cfg.save() }
        function onFxStyleChanged() { cfg.save() }
        function onFxPlaceChanged() { cfg.save() }
        function onFxPowerChanged() { cfg.save() }
        function onFxGlowChanged() { cfg.save() }
        function onFxSparksChanged() { cfg.save() }
        function onHearFxChanged() { cfg.save() }
        function onPrayOnChanged() { cfg.save() }
        function onPrayAutoChanged() { cfg.save() }
        function onPrayLatChanged() { cfg.save() }
        function onPrayLonChanged() { cfg.save() }
        function onPrayCityChanged() { cfg.save() }
        function onPrayTzChanged() { cfg.save() }
        function onPrayMethodChanged() { cfg.save() }
        function onPrayAsrChanged() { cfg.save() }
        function onPrayBeforeChanged() { cfg.save() }
        function onPrayToneChanged() { cfg.save() }
        function onPrayFileChanged() { cfg.save() }
        function onPrayMuteChanged() { cfg.save() }
        function onPrayShiftChanged() { cfg.save() }
        function onCityTzChanged() { cfg.save() }
        function onMajTellChanged() { cfg.save() }
        function onMajAutoChanged() { cfg.save() }
        function onMajBackChanged() { cfg.save() }
        function onMajSeenChanged() { cfg.save() }
        function onMajSaidChanged() { cfg.save() }
        function onRamOnChanged() { cfg.save() }
        function onRamFollowChanged() { cfg.save() }
        function onRamFixChanged() { cfg.save() }
        function onRamPillChanged() { cfg.save() }
        function onRamSuhoorChanged() { cfg.save() }
        function onRamEidChanged() { cfg.save() }
        function onRamAskedChanged() { cfg.save() }
        function onDayOnChanged() { cfg.save() }
        function onDayAmbsChanged() { cfg.save() }
        function onDayModeChanged() { cfg.save() }
        function onDayHoursChanged() { cfg.save() }
        function onDayKeepChanged() { cfg.save() }
        function onDayDoneChanged() { cfg.save() }
        function onDayHoldChanged() { cfg.save() }
        function onNotifPlaceChanged() { cfg.save() }
        function onNotifTimeChanged() { cfg.save() }
        function onNotifSoundChanged() { cfg.save() }
        function onCapAfterChanged() { cfg.save() }
        function onCapCopyChanged() { cfg.save() }
        function onCapDelayChanged() { cfg.save() }
        function onCapPointerChanged() { cfg.save() }
        function onCapFormatChanged() { cfg.save() }
        function onCapSoundChanged() { cfg.save() }
        function onCapDirChanged() { cfg.save() }
        function onLockWallChanged() { cfg.save() }
        function onLockNotifChanged() { cfg.save() }
        function onLockMusicChanged() { cfg.save() }
        function onLockWeatherChanged() { cfg.save() }
        function onLockEmblemsChanged() { cfg.save() }
        function onLockWarnChanged() { cfg.save() }
        function onQuitDelayChanged() { cfg.save() }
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
