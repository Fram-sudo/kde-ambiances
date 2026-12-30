// Réglages, dans le centre de contrôle : les rubriques à gauche, leurs réglages à droite, une recherche.
import QtQuick
import QtCore
import Quickshell
import Quickshell.Widgets
import "../components"
import "../Ambiances.js" as Amb
import "../components/PrayFx.js" as Pr
import ".."

Item {
    id: st
    property var cc
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    property int avatarRev: 0
    readonly property string tab: tabs.some(t => t[0] === cc.settingsTab) ? cc.settingsTab : alias[cc.settingsTab] || "gen"
    readonly property real wanted: Math.max(nav.height, body.height) + 34
    onTabChanged: { q.text = ""; setFlick.contentY = 0 }
    property alias scroll: setFlick.contentY
    // le menu, par groupes : [groupe fr, en, [[page, fr, en, icône]]]
    readonly property var groups: [["", "", [["gen", "Général", "General", "gear"]]],
        ["Ton bureau", "Your desktop", [["look", "Ambiances", "Ambiances", "palette"], ["fond", "Fond d'écran", "Wallpaper", "image"], ["barre", "Pastilles et dock", "Pills and dock", "monitor"], ["lays", "Centre de contrôle", "Control centre", "grid"]]],
        ["Au quotidien", "Every day", [["notif", "Notifications", "Notifications", "bell"], ["pray", "Prières", "Prayers", "mosque"], ["cap", "Captures", "Captures", "scan"], ["modes", "Modes", "Modes", "layers"], ["keys", "Raccourcis", "Shortcuts", "kbd"]]],
        ["Ton PC", "Your PC", [["conso", "Consommation", "Power use", "leaf"], ["lock", "Verrouillage et veille", "Lock and sleep", "lock"], ["maj", "Mises à jour", "Updates", "up"], ["hw", "Matériel", "Hardware", "cpu"]]]]
    readonly property var tabs: groups.reduce((l, g) => l.concat(g[2]), [])
    readonly property var alias: ({ ecran: "barre", son: "fond" })      // noms d'avant le rangement

    component Card: Rectangle { width: parent ? parent.width : body.width; radius: Theme.rc; color: st.cc.t.info; Bord { tone: "info" } }
    component Row2: Rectangle {
        property alias title: tl.text
        property alias hint: hl.text
        default property alias content: right.data
        readonly property bool hit: !st.query || st.match(tl.text + " " + hl.text)
        width: parent ? parent.width : body.width; height: Math.max(62, right.height + 24, txt.height + 24); radius: Theme.rc; color: st.cc.t.info
        Bord { tone: "info" }
        Rectangle { visible: Theme.style === "epure"; anchors.bottom: parent.bottom; anchors.bottomMargin: -5; width: parent.width; height: 1; color: Qt.alpha(st.cc.t.tx, 0.1) }
        visible: hit
        Column { id: txt; x: 16; anchors.verticalCenter: parent.verticalCenter; width: Math.max(180, parent.width - right.width - 50); spacing: 2
            Label { id: tl; cc: st.cc; px: 14; bold: true; width: parent.width }
            Label { id: hl; cc: st.cc; px: 12.5; muted: true; visible: text !== ""; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3 } }
        Row { id: right; anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 6 }
    }
    // titre d'une partie de la page, et nom de la page au-dessus des résultats d'une recherche
    component Sec: Label { property bool when: true; cc: st.cc; px: 15; bold: true; leftPadding: 4; topPadding: 8; bottomPadding: 1; width: parent ? parent.width : 0; visible: when && !st.query }
    component PageHead: Label { id: ph; property string page; cc: st.cc; px: 15; bold: true; leftPadding: 4; topPadding: 6; bottomPadding: 1; width: parent ? parent.width : 0
        text: { const t = st.tabs.find(t => t[0] === page); return t ? (st.cc.fr ? t[1] : t[2]) : "" }
        visible: !!st.query && st.any(parent, ph) }
    // une page : pendant une recherche, elle ne garde que ce qui correspond, et disparaît s'il n'y a rien
    component Page: Column { id: pg; property string page
        visible: !!st.query || st.tab === page; width: parent ? parent.width : 0; spacing: 10; height: st.query && !pgh.visible ? 0 : implicitHeight
        PageHead { id: pgh; page: pg.page } }
    // réglages moins courants, repliés ; une recherche les montre directement
    component Fold: Column {
        id: fo
        property alias title: ft.text
        property alias hint: fh.text
        property bool open: false
        default property alias items: inner.data
        readonly property bool shown: open || st.query !== ""
        width: parent ? parent.width : 0; spacing: st.query ? 0 : box.height > 0 ? 10 : 0
        Rectangle { visible: !st.query; width: parent.width; height: 62; radius: Theme.rc; color: fm.containsMouse ? st.cc.t.btnH : st.cc.t.btn
            Bord {}
            Column { x: 16; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Label { id: ft; cc: st.cc; px: 14; bold: true; width: parent.width }
                Label { id: fh; cc: st.cc; px: 12.5; muted: true; width: parent.width } }
            Icon { name: "left"; size: 18; color: st.cc.t.mu; anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; rotation: fo.open ? 90 : -90; Behavior on rotation { NumberAnimation { duration: Motion.normal } } }
            MouseArea { id: fm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: fo.open = !fo.open } }
        Item { id: box; width: parent.width; height: !fo.shown || (st.query && !st.any(inner, null)) ? 0 : inner.implicitHeight; clip: true
            Behavior on height { enabled: !st.query; NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
            Rectangle { visible: !st.query; width: 3; height: parent.height; radius: 1.5; color: st.cc.t.soft }
            Column { id: inner; x: st.query ? 0 : 16; width: parent.width - x; spacing: 10; visible: fo.shown || box.height > 0 } }
    }
    component PlusMinus: Rectangle {      // une minute de plus ou de moins pour une prière
        property int sign: 1
        property int i: 0
        width: 23; height: 23; radius: 12; color: pmm.containsMouse ? st.cc.t.track : "transparent"
        Rectangle { anchors.centerIn: parent; width: 9; height: 2; radius: 1; color: st.cc.t.tx }
        Rectangle { visible: parent.sign > 0; anchors.centerIn: parent; width: 2; height: 9; radius: 1; color: st.cc.t.tx }
        MouseArea { id: pmm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Pray.shift(parent.i, parent.sign) }
    }
    // ligne de preuve sous un champ : coche verte si c'est bon, croix sinon, et ce qui a été compris
    component Status: Row {
        property bool ok: false
        property alias text: stl.text
        visible: text !== ""; spacing: 6; width: 300
        Icon { name: parent.ok ? "check" : "x"; size: 14; color: parent.ok ? "#22a06b" : "#e5484d"; anchors.verticalCenter: parent.verticalCenter }
        Label { id: stl; cc: st.cc; px: 12; width: 280; wrapMode: Text.WordWrap; elide: Text.ElideNone; maximumLineCount: 4 }
    }
    component Field: Rectangle {
        property alias text: inp.text
        property string placeholder: ""
        signal done(string v)
        width: 300; height: 40; radius: st.cc.t.radiusTile; color: st.cc.t.piste; border.width: inp.activeFocus ? 2 : 0; border.color: st.cc.t.acc
        Bord { tone: "champ" }
        TextInput { id: inp; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; verticalAlignment: TextInput.AlignVCenter
            color: st.cc.t.tx; font.family: st.cc.t.fontBody; font.pixelSize: 14; clip: true; selectByMouse: true
            onEditingFinished: parent.done(text)
            Label { cc: st.cc; muted: true; px: 14; text: parent.parent.placeholder; visible: !parent.text && !parent.activeFocus; anchors.verticalCenter: parent.verticalCenter } }
    }


    // ------------------------------------------------------------------ rubriques
    Column {
        id: nav
        x: 16; y: 16; width: 196; spacing: 3
        Rectangle {   // recherche dans tous les réglages
            width: parent.width; height: 40; radius: st.cc.t.radiusTile; color: st.cc.t.piste
            Bord { tone: "champ" }
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 15; color: st.cc.t.mu }
            TextInput { id: q; x: 36; width: parent.width - 46; anchors.verticalCenter: parent.verticalCenter; clip: true; selectByMouse: true
                color: st.cc.t.tx; font.family: st.cc.t.fontBody; font.pixelSize: 14
                onTextChanged: { st.query = text.trim(); setFlick.contentY = 0 }
                Keys.onEscapePressed: (e) => { if (text) { text = ""; e.accepted = true } else e.accepted = false }
                Label { cc: st.cc; muted: true; px: 13.5; text: st.cc.tr("Chercher un réglage", "Find a setting"); visible: !parent.text; anchors.verticalCenter: parent.verticalCenter } }
        }
        Item { width: 1; height: 5 }
        Repeater { model: st.groups
            delegate: Column { id: gr; required property var modelData; width: nav.width; spacing: 3
                Label { visible: gr.modelData[0] !== ""; leftPadding: 13; topPadding: 9; bottomPadding: 2; cc: st.cc; px: 12.5; bold: true; text: st.cc.fr ? gr.modelData[0] : gr.modelData[1] }
                Repeater { model: gr.modelData[2]
                    delegate: Rectangle { id: nb; required property var modelData; readonly property bool on: !st.query && st.tab === modelData[0]; width: nav.width; height: 38; radius: st.cc.t.radiusTile; color: on ? st.cc.t.nav : nm.containsMouse ? st.cc.t.btnH : "transparent"
                        Bord { on: nb.on; tone: "nav" }
                        Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: nb.modelData[3]; size: 18; color: nb.on ? st.cc.t.navInk : st.cc.t.mu }
                        Label { x: 43; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 13.5; font.weight: Font.DemiBold; color: nb.on ? st.cc.t.navInk : st.cc.t.mu; text: st.cc.fr ? nb.modelData[1] : nb.modelData[2] }
                        Rectangle { visible: nb.modelData[0] === "maj" && Upd.dot; width: 8; height: 8; radius: 4; color: st.cc.t.acc; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter }
                        MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { q.text = ""; st.cc.settingsTab = nb.modelData[0] } } } } } }
    }

    // ------------------------------------------------------------------ réglages
    Flickable {
        id: setFlick
        x: nav.x + nav.width + 16; y: 16; width: parent.width - x - 16; height: parent.height - 32
        contentHeight: body.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: body
            width: parent.width; spacing: 10

            Page {   // ---- gen
                page: "gen"
                Sec { text: st.cc.tr("Toi", "You") }
                Row2 {
                    title: st.cc.tr("Photo de profil", "Profile picture")
                    hint: st.cc.tr("Centre de contrôle, écran de verrouillage et session KDE", "Control centre, lock screen and KDE session")
                    Rectangle {
                        width: 40; height: 40; radius: 20; color: st.cc.t.acc
                        RoundArt { id: face; anchors.fill: parent; source: ShellState.avatarUrl }
                        Label { anchors.centerIn: parent; visible: !face.ready; cc: st.cc; display: true; bold: true; px: 17; color: st.cc.t.af; text: ((st.cc.hw.user || {}).firstName || "?").charAt(0) }
                    }
                    Chip { anchors.verticalCenter: parent.verticalCenter; cc: st.cc; h: 36; active: true; icon: "image"; text: st.cc.tr("Choisir une image", "Choose an image"); onClicked: avatarDlg.open() }
                }
                Row2 {
                    title: st.cc.tr("Langue", "Language")
                    Seg { cc: st.cc; value: st.cc.fr ? "fr" : "en"; options: [["fr", "Français"], ["en", "English"]]; onPicked: (v) => st.cc.backend.saveConfig("lang", v) }
                }
                Row2 {
                    title: st.cc.tr("Format de l'heure", "Time format")
                    Seg { cc: st.cc; value: st.cc.h12; options: [[false, st.cc.tr("24 heures", "24 hours")], [true, "AM / PM"]]; onPicked: (v) => st.setH12(v) }
                }
                Row2 {
                    title: st.cc.tr("Ville de la météo", "Weather city")
                    hint: st.cc.tr("Données Open-Meteo, sans compte", "Open-Meteo data, no account")
                    Column {
                        spacing: 6
                        Field { placeholder: Config.cityLabel || Config.tr("Ta ville", "Your city"); onDone: (v) => st.searchCity(v) }
                        Flow {   // villes trouvées : on choisit la bonne
                            width: 300; spacing: 6; visible: st.cityResults.length > 0
                            Repeater {
                                model: st.cityResults
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.label; onClicked: st.pickCity(modelData) }
                            }
                        }
                        Status { ok: st.cityOk; text: st.cityStatus }
                    }
                }
                Sec { text: st.cc.tr("Comptes", "Accounts") }
                Row2 {
                    title: st.cc.tr("Agenda Google", "Google Calendar")
                    hint: st.cc.tr("Colle l'« adresse secrète au format iCal » (Google Agenda > Paramètres de l'agenda)", "Paste the \"secret address in iCal format\"")
                    Column {
                        spacing: 6
                        Field { placeholder: st.cc.agendaConfigured ? st.cc.tr("Adresse enregistrée (colle pour remplacer)", "Saved (paste to replace)") : "https://calendar.google.com/…/basic.ics"
                            onDone: (v) => { if (v) st.checkAgenda(v) } }
                        Status { ok: st.agendaOk; text: st.agendaStatus }
                    }
                }
                Row2 {
                    title: st.cc.tr("Flux RSS", "RSS feed")
                    Column {
                        spacing: 6
                        Field { text: st.cc.store.rss || ""; onDone: (v) => st.checkRss(v) }
                        Status { ok: st.rssOk; text: st.rssStatus }
                    }
                }
            }
            Page {   // ---- look
                page: "look"
                Card {
                    height: 178; visible: !st.query || st.words("ambiance démarrage défaut session default start")
                    Label { x: 16; y: 15; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Ambiance au démarrage", "Startup ambiance") }
                    Label { anchors.right: parent.right; anchors.rightMargin: 16; y: 16; cc: st.cc; px: 12.5; muted: true; text: Config.dayOn ? st.cc.tr("En pause : l'ambiance suit la journée", "Paused: the ambiance follows the day") : st.cc.tr("Remise à chaque ouverture de session", "Restored at every login") }
                    Grid { id: sg; x: 16; y: 46; width: parent.width - 32; columns: 6; spacing: 9
                        Repeater { model: Amb.list
                            delegate: AmbThumb { id: sth; cc: st.cc; required property var modelData; amb: modelData; width: (sg.width - 45) / 6; height: 54; radius: 11; ring: st.cc.t.acc; on: st.defaultAmb === modelData.id
                                onClicked: { st.defaultAmb = modelData.id; st.cc.sh("ambiance default " + modelData.id) } onHovered: (o) => { if (o) st.cc.showTip(sth, modelData.name); else st.cc.hideTip(sth) } } } }
                }
                DayCard { cc: st.cc; width: parent.width; height: implicitHeight; visible: !st.query || st.words("ambiance suit journée matin après-midi soir nuit soleil automatique heure moment day night sun") }
                Row2 {
                    visible: Config.dayOn && hit
                    title: st.cc.tr("Les heures suivent", "Times follow")
                    hint: Config.dayMode === "heures" ? st.cc.tr("Fais glisser les poignées sur la bande", "Drag the handles on the band") : Day.sunOk ? st.cc.tr("Lever et coucher à " + Info.city + ", elles bougent avec les saisons", "Sunrise and sunset in " + Info.city + ", they move with the seasons") : st.cc.tr("Choisis ta ville dans Général pour suivre son soleil", "Pick your city in General to follow its sun")
                    Seg { cc: st.cc; value: Config.dayMode; options: [["soleil", st.cc.tr("Le soleil", "The sun")], ["heures", st.cc.tr("Mes heures", "My hours")]]; onPicked: (v) => { if (v === "heures" && Day.sun) Config.dayHours = Day.hours.map(h => Math.round(h * 4) / 4); Config.dayMode = v; Day.redo() } }
                }
                Row2 {
                    visible: Config.dayOn && hit
                    title: st.cc.tr("Si je change d'ambiance moi-même", "If I change the ambiance myself"); hint: st.cc.tr("La tienne reste", "Yours stays")
                    Seg { cc: st.cc; value: Config.dayKeep; options: [["suivant", st.cc.tr("Jusqu'au moment suivant", "Until the next part")], ["demain", st.cc.tr("Jusqu'à demain", "Until tomorrow")]]; onPicked: (v) => { Config.dayKeep = v; if (v === "suivant") Config.dayHold = "" } }
                }
                Card {
                    height: 190; visible: !st.query || st.words("sombre clair version dark light ambiance")
                    Label { x: 16; y: 15; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Version sombre", "Dark version") }
                    Label { anchors.right: parent.right; anchors.rightMargin: 16; y: 16; cc: st.cc; px: 12.5; muted: true; text: st.cc.tr("Pour les cinq ambiances claires", "For the five light ambiances") }
                    Row { x: 16; y: 46; spacing: 10; width: parent.width - 32
                        Repeater { model: Amb.list.filter(a => a.dark)
                            delegate: Rectangle { id: dk; required property var modelData; readonly property bool on: (Config.darkLight || []).indexOf(modelData.id) >= 0; readonly property var va: on ? Object.assign({}, modelData, modelData.dark) : modelData
                                width: (parent.width - 40) / 5; height: 128; radius: st.cc.t.radiusTile; color: dma.containsMouse ? st.cc.t.btnH : st.cc.t.btn; border.width: on ? 2 : 0; border.color: st.cc.t.acc
                                Bord { on: !dk.on }
                                RoundArt { x: 3; y: 3; width: parent.width - 6; height: 82; radius: st.cc.t.radiusTile - 3; source: "file://" + st.home + "/.local/share/wallpapers/Ambiances/ambiance-" + dk.modelData.id + ".jpg"
                                    Rectangle { x: 9; y: 42; width: parent.width - 18; height: 32; radius: 10; color: dk.va.bg; Behavior on color { ColorAnimation { duration: Motion.normal } }
                                        Rectangle { x: 10; width: 14; height: 14; radius: 7; color: dk.va.acc; anchors.verticalCenter: parent.verticalCenter } Text { x: 32; text: "Aa"; color: dk.va.tx; font.family: dk.modelData.fontBody; font.pixelSize: 13; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter } } }
                                Label { x: 11; y: 90; width: parent.width - 16; cc: st.cc; px: 13; bold: true; text: dk.modelData.name } Label { x: 11; y: 107; cc: st.cc; px: 12; muted: true; text: dk.on ? st.cc.tr("Sombre", "Dark") : st.cc.tr("Claire", "Light") }
                                MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (dk.modelData.id === Theme.id) { Theme.setDark(!dk.on); return } const l = (Config.darkLight || []).filter(x => x !== dk.modelData.id); if (!dk.on) l.push(dk.modelData.id); Config.darkLight = l } } } } }
                }
                Fold {
                    title: st.cc.tr("Couleurs et police", "Colours and font"); hint: st.cc.tr("Accent, police du système", "Accent, system font")
                    Row2 {
                        title: st.cc.tr("Intensité de l'accent", "Accent intensity")
                        FatSlider { cc: st.cc; width: 320; height: 42; icon: "sliders"; from: 20; to: 100; value: st.cc.accInt; onMoved: (v) => st.cc.backend.saveConfig("accentIntensity", Math.round(v)) }
                    }
                    Row2 {
                        title: st.cc.tr("Police du système", "System font")
                        hint: st.cc.tr("Applis, menus et textes du centre. Les titres et l'heure gardent la police de l'ambiance", "Apps, menus and panel text. Titles and the clock keep the ambiance font")
                        Column {
                            spacing: 6
                            Flow { width: 300; spacing: 6
                                Repeater {
                                    model: [["", st.cc.tr("Celle de l'ambiance", "Ambiance's")], ["Inter", "Inter"], ["Noto Sans", "Noto Sans"], ["Nunito", "Nunito"]]
                                    delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData[1]
                                        active: (Config.sysFont || "") === modelData[0]; onClicked: Config.sysFont = modelData[0] } }
                                Chip { visible: !!Config.sysFont && ["Inter", "Noto Sans", "Nunito"].indexOf(Config.sysFont) < 0; cc: st.cc; h: 26; active: true; text: Config.sysFont } }
                            Field { placeholder: st.cc.tr("Ou le nom d'une police installée", "Or the name of an installed font"); onDone: (v) => { if (v.trim()) Config.sysFont = v.trim() } }
                        }
                    }
                }
            }
            Page {   // ---- fond
                page: "fond"
                Sec { text: st.cc.tr("Le fond animé", "The living wallpaper") }
                Row2 {
                    title: st.cc.tr("Fond d'écran", "Wallpaper")
                    hint: Config.wallMode === "fixe" ? st.cc.tr("Une image, plus rien ne bouge", "One picture, nothing moves") : st.cc.tr("La vitesse suit le profil, dans Consommation", "Its speed follows the profile, in Power use")
                    Seg { cc: st.cc; value: Config.wallMode; options: [["anim", st.cc.tr("Animé", "Animated")], ["fixe", st.cc.tr("Fixe", "Still")]]; onPicked: (v) => Config.wallMode = v }
                }
                Row2 {
                    title: st.cc.tr("Heure du bureau", "Desktop clock")
                    hint: st.cc.tr("Fuseau de l'heure et de la date affichées sur le fond d'écran", "Time zone of the clock shown on the wallpaper")
                    Column {
                        spacing: 6
                        Flow { width: 300; spacing: 6
                            Chip { cc: st.cc; h: 26; text: st.cc.tr("Celle de l'ordinateur", "Computer's"); active: !Config.deskTz; onClicked: { Config.deskTzLabel = ""; Config.deskTz = "" } }
                            Chip { visible: !!Config.deskTz; cc: st.cc; h: 26; active: true; text: Config.deskTzLabel || Config.deskTz } }
                        Field { placeholder: st.cc.tr("Une ville (Tokyo, Bamako…)", "A city (Tokyo, Bamako…)"); onDone: (v) => st.searchTz(v) }
                        Flow { width: 300; spacing: 6; visible: st.tzResults.length > 0
                            Repeater { model: st.tzResults
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.label
                                    onClicked: { Config.deskTzLabel = modelData.name; Config.deskTz = modelData.tz; st.tzResults = [] } } } }
                    }
                }
                Sec { text: st.cc.tr("Avec la musique", "With music") }
                Card {
                    height: 200; visible: !st.query || st.words("effet son musique vagues barres couronne visualiseur halo sound music")
                    Label { x: 16; y: 15; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Quand un son est joué", "When sound plays") }
                    Label { anchors.right: parent.right; anchors.rightMargin: 16; y: 16; cc: st.cc; px: 12.5; muted: true; text: st.cc.tr("Sur le bureau", "On the desktop") }
                    Row { x: 16; y: 46; spacing: 10; width: parent.width - 32
                        Repeater { model: [["vagues", "Vagues", "Waves", "Des rubans de lumière", "Ribbons of light"], ["barres", "Barres", "Bars", "Comme avant, plus fines", "As before, thinner"], ["couronne", "Couronne", "Crown", "Autour de l'heure", "Around the clock"], ["aucun", "Aucun", "None", "Rien ne bouge", "Nothing moves"]]
                            delegate: Rectangle { id: fx; required property var modelData; readonly property bool on: Config.fxStyle === modelData[0]; width: (parent.width - 30) / 4; height: 138; radius: st.cc.t.radiusTile; color: fma.containsMouse ? st.cc.t.btnH : st.cc.t.btn; border.width: on ? 2 : 0; border.color: st.cc.t.acc
                                Bord { on: !fx.on }
                                FxPreview { x: 6; y: 6; width: parent.width - 12; height: 76; style: fx.modelData[0]; color: st.cc.t.at; running: st.visible && st.tab === "fond" && st.cc.expanded }
                                Label { x: 12; y: 88; cc: st.cc; px: 14; bold: true; text: st.cc.fr ? fx.modelData[1] : fx.modelData[2] } Label { x: 12; y: 108; width: parent.width - 18; cc: st.cc; px: 12; muted: true; text: st.cc.fr ? fx.modelData[3] : fx.modelData[4] }
                                MouseArea { id: fma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.fxStyle = fx.modelData[0] } } } }
                }
                Fold {
                    title: st.cc.tr("Régler l'effet", "Tune the effect"); hint: st.cc.tr("Place, intensité, lueur, étincelles", "Position, intensity, glow, sparks")
                    Row2 {
                        title: st.cc.tr("Place des vagues et des barres", "Where waves and bars go")
                        Seg { cc: st.cc; value: Config.fxPlace; options: [["bas", st.cc.tr("En bas", "Bottom")], ["heure", st.cc.tr("Sous l'heure", "Under the clock")]]; onPicked: (v) => Config.fxPlace = v }
                    }
                    Row2 {
                        title: st.cc.tr("Intensité", "Intensity")
                        FatSlider { cc: st.cc; width: 320; height: 42; icon: "sliders"; from: 10; to: 100; value: Config.fxPower; onMoved: (v) => Config.fxPower = Math.round(v) }
                    }
                    Row2 {
                        title: st.cc.tr("Lueur derrière l'heure", "Glow behind the clock")
                        hint: st.cc.tr("Elle bat avec les basses", "It beats with the bass")
                        Switch { cc: st.cc; checked: Config.fxGlow; onToggled: (on) => Config.fxGlow = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Row2 {
                        title: st.cc.tr("Étincelles sur les temps forts", "Sparks on strong beats")
                        Switch { cc: st.cc; checked: Config.fxSparks; onToggled: (on) => Config.fxSparks = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
            }
            Page {   // ---- barre
                page: "barre"
                Sec { text: st.cc.tr("Ce qui se voit", "What shows") }
                Card {   // ce qui reste à l'écran, ou se cache
                    height: kc.height + 32; visible: !st.query || st.words("reste cache dock pastille bureau fixe écran keep hide pill")
                    Column { id: kc; x: 16; y: 16; width: parent.width - 32; spacing: 13
                        Item { width: parent.width; height: 30
                            Label { cc: st.cc; px: 15; bold: true; text: st.cc.tr("Ce qui reste à l'écran", "What stays on screen"); anchors.verticalCenter: parent.verticalCenter }
                            Row { anchors.right: parent.right; spacing: 6
                                Chip { cc: st.cc; h: 30; text: st.cc.tr("Tout cacher", "Hide all"); active: st.kept === 0; onClicked: st.keepAll(false) }
                                Chip { cc: st.cc; h: 30; text: st.cc.tr("Tout garder", "Keep all"); active: st.kept === 4; onClicked: st.keepAll(true) } } }
                        Row { spacing: 18; width: parent.width
                            Item { id: mini; width: 262; height: 150; anchors.verticalCenter: parent.verticalCenter     // l'écran en miniature : on clique dessus
                                Rectangle { anchors.fill: parent; anchors.margins: -5; radius: st.cc.t.radiusTile + 5; color: Qt.tint(Theme.solid, st.cc.t.mu); opacity: 0.9 }
                                RoundArt { anchors.fill: parent; radius: st.cc.t.radiusTile; source: "file://" + st.home + "/.local/share/wallpapers/Ambiances/ambiance-" + Theme.id + ".jpg" }
                                Repeater { model: [["keepL", 9, 58], ["keepC", 94, 74], ["keepR", 195, 58], ["keepD", 71, 120]]
                                    delegate: Rectangle { required property var modelData; readonly property bool on: Config[modelData[0]]; readonly property bool dock: modelData[0] === "keepD"
                                        x: modelData[1]; width: modelData[2]; height: dock ? 24 : 17; radius: 8; y: dock ? (on ? 118 : 139) : (on ? 9 : -9); color: on ? Theme.t.bg : "#59000000"; border.width: 1.5; border.color: on ? st.cc.t.acc : "white"
                                        Behavior on y { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack } }
                                        MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: Config[parent.modelData[0]] = !parent.on } } } }
                            Column { width: parent.width - mini.width - 18; spacing: 5; anchors.verticalCenter: parent.verticalCenter
                                Repeater { model: [["keepL", "Pastille de gauche", "Left pill", "apps"], ["keepC", "Pastille du milieu", "Middle pill", "clock"], ["keepR", "Pastille de droite", "Right pill", "bell"], ["keepD", "Dock", "Dock", "grid"]]
                                    delegate: Item { required property var modelData; width: parent.width; height: 36
                                        Icon { name: modelData[3]; size: 18; color: st.cc.t.at; anchors.verticalCenter: parent.verticalCenter }
                                        Label { x: 30; width: parent.width - ks.width - 36; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 14; bold: true; text: st.cc.fr ? modelData[1] : modelData[2] }
                                        Seg { id: ks; cc: st.cc; h: 34; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; value: Config[modelData[0]]; options: [[false, st.cc.tr("Se cache", "Hides")], [true, st.cc.tr("Reste", "Stays")]]; onPicked: (v) => Config[modelData[0]] = v } } } } }
                        Item { width: parent.width; height: 42; opacity: st.kept ? 1 : 0.45
                            Icon { name: "window"; size: 18; color: st.cc.t.at; anchors.verticalCenter: parent.verticalCenter }
                            Column { x: 30; anchors.verticalCenter: parent.verticalCenter; Label { cc: st.cc; px: 14; bold: true; text: st.cc.tr("Laisser la place aux fenêtres", "Leave room for windows") }
                                Label { cc: st.cc; px: 12.5; muted: true; text: st.cc.tr("Une fenêtre agrandie s'arrête avant ce qui reste affiché.", "A maximized window stops before what stays on screen.") } }
                            Switch { cc: st.cc; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; checked: Config.keepRoom; onToggled: (on) => Config.keepRoom = on } } }
                }
                Sec { text: st.cc.tr("Ce qui bouge", "What moves") }
                Row2 {
                    title: st.cc.tr("Grossir les icônes du dock au survol", "Magnify dock icons on hover")
                    Switch { cc: st.cc; checked: Config.dockMagnify; onToggled: (on) => Config.dockMagnify = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Row2 {
                    title: st.cc.tr("Animations de l'interface", "Interface animations")
                    hint: st.cc.tr("Réduites : tout s'ouvre d'un coup", "Reduced: everything opens at once")
                    Seg { cc: st.cc; value: Config.reduceMotion; options: [[false, st.cc.tr("Normales", "Normal")], [true, st.cc.tr("Réduites", "Reduced")]]; onPicked: (v) => Config.reduceMotion = v }
                }
                Row2 {
                    id: vit
                    property real f: -1          // réglage de KDE : on le lit, on n'y touche que si la personne choisit
                    readonly property bool seen: st.visible && (st.tab === "barre" || !!st.query)
                    onSeenChanged: if (seen) st.cc.helper("anim", o => { if (o) vit.f = o.f })
                    Component.onCompleted: if (seen) st.cc.helper("anim", o => { if (o) vit.f = o.f })
                    title: st.cc.tr("Vitesse des fenêtres", "Window speed")
                    hint: f < 0 || [0.25, 0.5, 1].indexOf(f) >= 0 ? st.cc.tr("Ouvrir, fermer, réduire. Mets la même sur tes PC pour retrouver le même bureau", "Opening, closing, minimizing. Pick the same on all your PCs to get the same feel")
                        : st.cc.tr("Réglée autrement dans la Configuration du système", "Set to something else in System Settings")
                    Seg { cc: st.cc; value: vit.f; options: [[0.25, st.cc.tr("Vive", "Quick")], [0.5, st.cc.tr("Normale", "Normal")], [1, st.cc.tr("Posée", "Relaxed")]]; onPicked: (v) => { vit.f = v; st.cc.helper("anim-set " + v) } }
                }
                Card {   // musique, au survol de la pastille du milieu
                    height: 210; visible: !st.query || st.words("musique pastille survol halo vagues vinyle lucioles animation pochette music pill hover vinyl fireflies cover")
                    Pulse { id: hp; running: parent.visible && st.visible && st.tab === "barre" && st.cc.expanded; levels: hpl.levels; live: hpl.live && Media.playing }
                    AudioLevels { id: hpl; enabled: hp.running && Media.playing }
                    CoverTint { id: hpt; source: hp.running && Media.player ? String(Media.player.trackArtUrl || "") : "" }
                    Label { x: 16; y: 15; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Quand tu survoles la pastille du milieu", "When you hover the middle pill") }
                    Label { anchors.right: parent.right; anchors.rightMargin: 16; y: 16; cc: st.cc; px: 12.5; muted: true; text: st.cc.tr("Aux couleurs de la pochette", "In the cover's colours") }
                    Row { x: 16; y: 46; spacing: 10; width: parent.width - 32
                        Repeater { model: [["deux", "Les deux", "Both", "Halo et vagues ensemble", "Glow and waves together"], ["halo", "Halo", "Glow", "Des lueurs qui gonflent", "Lights that swell"], ["vagues", "Vagues", "Waves", "Montent et descendent", "Rise and fall"], ["vinyle", "Vinyle", "Vinyl", "Un disque sort de la pochette", "A record slides out"], ["lucioles", "Lucioles", "Fireflies", "S'envolent sur les temps forts", "Fly up on strong beats"]]
                            delegate: Rectangle { id: hx; required property var modelData; readonly property bool on: Config.hearFx === modelData[0]; width: (parent.width - 40) / 5; height: 148; radius: st.cc.t.radiusTile; color: hma.containsMouse ? st.cc.t.btnH : st.cc.t.btn; border.width: on ? 2 : 0; border.color: st.cc.t.acc
                                Bord { on: !hx.on }
                                ClippingRectangle { x: 6; y: 6; width: parent.width - 12; height: 72; radius: Math.max(4, hx.radius - 5); color: "transparent"
                                    MusicFx { anchors.fill: parent; pulse: hp; mode: hx.modelData[0]; cols: hpt.cols; cx: width * 0.56; r: height * 0.36; on: hp.running }
                                    Rectangle { visible: hx.modelData[0] === "vinyle"; width: 47; height: 47; radius: 7; x: parent.width * 0.56 - 48; y: 12; color: Qt.rgba(hpt.cols[1][0] / 255, hpt.cols[1][1] / 255, hpt.cols[1][2] / 255, 1) } }
                                Label { x: 12; y: 84; cc: st.cc; px: 14; bold: true; text: st.cc.fr ? hx.modelData[1] : hx.modelData[2] }
                                Label { x: 12; y: 104; width: parent.width - 18; cc: st.cc; px: 12; muted: true; wrapMode: Text.Wrap; maximumLineCount: 2; text: st.cc.fr ? hx.modelData[3] : hx.modelData[4] }
                                MouseArea { id: hma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.hearFx = hx.modelData[0] } } } }
                }
                Sec { text: st.cc.tr("Le style", "Style") }
                Row2 {
                    title: st.cc.tr("Style", "Style")
                    hint: ({ verre: st.cc.tr("Les boutons sont en verre transparent, ce qui est allumé prend la couleur", "Clear glass buttons, whatever is on takes the colour"),
                        epure: st.cc.tr("Moins de cadres, et un bouton allumé est plein", "Fewer frames, and a button that is on is filled"),
                        trait: st.cc.tr("Un trait fin autour des boutons, la couleur sur ce qui est allumé", "A thin line around buttons, colour on whatever is on"),
                        ambiance: st.cc.tr("Tout se teinte avec le fond d'écran, ce qui est allumé éclaire autour", "Everything takes the wallpaper's tint, whatever is on glows"),
                        classique: st.cc.tr("Tout est plat, la couleur est sur l'icône", "All flat, the colour is on the icon") })[Theme.style]
                    Seg { cc: st.cc; value: Theme.style; options: [["classique", st.cc.tr("Classique", "Classic")], ["verre", st.cc.tr("Verre", "Glass")], ["epure", st.cc.tr("Épuré", "Minimal")], ["trait", st.cc.tr("Trait fin", "Thin line")], ["ambiance", st.cc.tr("Ambiance", "Tinted")]]; onPicked: (v) => Config.style = v }
                }
                Row2 {
                    title: st.cc.tr("Panneaux", "Panels")
                    hint: st.cc.tr("Verre : on devine ce qu'il y a derrière, flouté", "Glass: you see what is behind, blurred")
                    Seg { cc: st.cc; value: Config.glass; options: [[true, st.cc.tr("Verre", "Glass")], [false, st.cc.tr("Pleins", "Solid")]]; onPicked: (v) => Config.glass = v }
                }
                Row2 {
                    visible: hit && Theme.style !== "epure"
                    title: st.cc.tr("Contour", "Outline")
                    hint: st.cc.tr("Le trait clair autour des pastilles, du dock et des panneaux", "The light line around the pills, the dock and the panels")
                    Seg { cc: st.cc; value: Config.rim; options: [["brillant", st.cc.tr("Brillant", "Glossy")], ["adouci", st.cc.tr("Adouci", "Soft")], ["aucun", st.cc.tr("Aucun", "None")]]; onPicked: (v) => Config.rim = v }
                }
            }
            Column {
                visible: st.query ? st.tabHit("disposition dispositions layout layouts mode tuile tile") : st.tab === "lays"
                width: parent.width; spacing: 8
                PageHead { page: "lays" }
                Label { cc: st.cc; muted: true; px: 13; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3
                    text: st.cc.tr("Crée autant de dispositions que tu veux. Sans disposition, le sélecteur disparaît. Lie une disposition à un mode pour qu'elle s'applique toute seule.", "Create as many layouts as you like. With none, the selector disappears. Link a layout to a mode so it applies by itself.") }
                Rectangle { visible: !(st.cc.store.lays || []).length; width: parent.width; height: 44; radius: st.cc.t.radiusTile; color: "transparent"; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                    Label { anchors.centerIn: parent; cc: st.cc; muted: true; px: 12; text: st.cc.tr("Aucune disposition : le centre de contrôle utilise sa disposition de base.", "No layout: the control centre uses its base layout.") } }
                Repeater {
                    model: { st.cc.dataRev; return st.cc.store.lays || [] }
                    delegate: Rectangle {
                        id: lr
                        required property var modelData
                        required property int index
                        width: body.width; height: 60; radius: Theme.rc; color: st.cc.t.tl
                        Row {
                            x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                            Icon { name: "grid"; size: 16; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                            Field { width: 150; text: lr.modelData.name; anchors.verticalCenter: parent.verticalCenter
                                onDone: (v) => { st.cc.store.lays[lr.index].name = v.slice(0, 22) || lr.modelData.name; st.cc.saveData() } }
                            Label { cc: st.cc; muted: true; px: 12.5; text: st.cc.tr("Mode lié", "Linked mode"); anchors.verticalCenter: parent.verticalCenter }
                            Seg { cc: st.cc; anchors.verticalCenter: parent.verticalCenter; value: lr.modelData.mode || "none"
                                options: ["none", "jeu", "video", "travail", "custom"].map(m => [m, m === "none" ? st.cc.tr("Aucun", "None") : st.cc.modeName(m)])
                                onPicked: (v) => { st.cc.store.lays.forEach((l, j) => { if (j === lr.index) l.mode = v; else if (l.mode === v && v !== "none") l.mode = "none" }); st.cc.saveData() } }
                        }
                        IconButton { cc: st.cc; size: 34; round: true; icon: "trash"; danger: true; tip: st.cc.tr("Supprimer la disposition", "Delete layout")
                            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                            onClicked: { st.cc.store.lays.splice(lr.index, 1); if (st.cc.store.laySel === lr.modelData.id) st.cc.store.laySel = (st.cc.store.lays[0] || {}).id || ""; st.cc.saveData() } }
                    }
                }
                Chip { cc: st.cc; h: 38; icon: "plus"; text: st.cc.tr("Ajouter une disposition", "Add a layout")
                    onClicked: { const id = "l" + Date.now(); const lays = st.cc.store.lays || []
                        st.cc.store.sets[id] = JSON.parse(JSON.stringify(st.cc.store.sets[st.cc.layoutId] || st.cc.store.sets.base))
                        lays.push({ id: id, name: st.cc.tr("Disposition ", "Layout ") + (lays.length + 1), mode: "none" }); st.cc.store.lays = lays; st.cc.store.laySel = id; st.cc.saveData() } }
            }
            Page {   // ---- notif
                page: "notif"
                Sec { text: st.cc.tr("Quand elles arrivent", "When they arrive") }
                Row2 {
                    title: st.cc.tr("Où elles arrivent", "Where they show up")
                    hint: st.cc.tr("Dans la pastille du milieu, ou en haut à droite", "In the middle pill, or top right")
                    Seg { cc: st.cc; value: Config.notifPlace; options: [["pastille", st.cc.tr("Dans la pastille", "In the pill")], ["coin", st.cc.tr("En haut à droite", "Top right")]]; onPicked: (v) => Config.notifPlace = v }
                }
                Row2 {
                    title: st.cc.tr("Combien de temps", "How long")
                    Seg { cc: st.cc; value: Config.notifTime; options: [[3, "3 s"], [5, "5 s"], [10, "10 s"]]; onPicked: (v) => Config.notifTime = v }
                }
                Row2 {
                    title: st.cc.tr("Petit son à l'arrivée", "Little sound on arrival")
                    Switch { cc: st.cc; checked: Config.notifSound; onToggled: (on) => Config.notifSound = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Sec { text: st.cc.tr("Pour être tranquille", "For some quiet") }
                Row2 {
                    title: st.cc.tr("Ne pas déranger", "Do not disturb"); hint: st.cc.tr("Tout arrive dans l'agenda, sans bulle", "Everything lands in the agenda, no pop-up")
                    Switch { cc: st.cc; checked: Notifs.dnd; onToggled: (on) => Notifs.setDnd(on ? -1 : 0); anchors.verticalCenter: parent.verticalCenter }
                }
                Row2 {
                    title: st.cc.tr("Appli par appli", "App by app"); hint: st.cc.tr("Les réglages de KDE", "KDE's own settings")
                    Chip { cc: st.cc; h: 36; active: true; text: st.cc.tr("Ouvrir", "Open"); onClicked: st.cc.open("systemsettings kcm_notifications") }
                }
            }
            Page {   // ---- pray
                page: "pray"
                Row2 {
                    title: st.cc.tr("Rappels de prière", "Prayer reminders")
                    hint: st.cc.tr("Les cinq prières du jour, calculées sur ton PC, même sans Internet", "The five daily prayers, computed on your PC, even offline")
                    Switch { cc: st.cc; checked: Config.prayOn; onToggled: (on) => Config.prayOn = on; anchors.verticalCenter: parent.verticalCenter }
                }
                RamCard { cc: st.cc; width: parent.width; height: implicitHeight; visible: !st.query && Ramadan.able && !!Ramadan.info && (Ramadan.question !== "" || Ramadan.day > 0 || Ramadan.info.s - Ramadan.dn <= 7) }
                Card {   // les horaires du jour
                    height: 214; visible: Config.prayOn && Pray.ready && (!st.query || st.words("horaires prière mosquée ajuster lever soleil sunrise fajr dhuhr asr maghrib isha prayer times"))
                    Label { x: 16; y: 15; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Aujourd'hui, ", "Today, ") + Pray.city }
                    Label { anchors.right: parent.right; anchors.rightMargin: 16; y: 16; cc: st.cc; px: 12.5; muted: true; text: st.cc.tr("Fajr se prie jusqu'au lever du soleil", "Fajr can be prayed until sunrise") }
                    Item { x: 16; y: 46; width: parent.width - 32; height: 116
                        Rectangle { id: lev; x: width + 8; width: (parent.width - 40) / 6; height: 116; radius: st.cc.t.radiusTile; color: "transparent"; border.width: 1; border.color: st.cc.t.track      // le lever, entre Fajr et Dhuhr
                            Icon { name: "rise"; size: 17; color: st.cc.t.at; y: 11; anchors.horizontalCenter: parent.horizontalCenter }
                            Label { y: 35; anchors.horizontalCenter: parent.horizontalCenter; cc: st.cc; px: 13.5; bold: true; text: st.cc.tr("Lever", "Sunrise") }
                            Label { y: 53; anchors.horizontalCenter: parent.horizontalCenter; cc: st.cc; px: Config.use12h ? 17 : 22; bold: true; display: true; text: Pray.day ? Pray.hm(Pray.day.sun) : "" }
                            Label { y: 90; anchors.horizontalCenter: parent.horizontalCenter; cc: st.cc; px: 11.5; muted: true; text: st.cc.tr("fin de Fajr", "Fajr ends") } }
                        Repeater { model: 5
                            delegate: Rectangle { id: pd; required property int index; readonly property bool on: Pray.cur === index; readonly property bool rings: Pray.active(index); readonly property int sh: (Config.prayShift || [])[index] || 0
                                x: (index ? index + 1 : 0) * (width + 8); width: (parent.width - 40) / 6; height: 116; radius: st.cc.t.radiusTile; color: on ? st.cc.t.soft : st.cc.t.surf; border.width: on ? 2 : 0; border.color: st.cc.t.acc
                                IconButton { cc: st.cc; size: 28; round: true; bg: "transparent"; y: 5; anchors.horizontalCenter: parent.horizontalCenter; icon: pd.rings ? "bell" : "belloff"; tip: pd.rings ? st.cc.tr("Couper ce rappel", "Mute this reminder") : st.cc.tr("Remettre ce rappel", "Turn this reminder back on"); onClicked: Pray.toggle(pd.index) }
                                Label { y: 35; anchors.horizontalCenter: parent.horizontalCenter; cc: st.cc; px: 13.5; bold: true; text: Pray.name(pd.index, Pray.day); opacity: pd.rings ? 1 : 0.55 }
                                Label { y: 53; anchors.horizontalCenter: parent.horizontalCenter; cc: st.cc; px: Config.use12h ? 17 : 22; bold: true; display: true; text: Pray.day ? Pray.hm(Pray.day.t[pd.index]) : ""; opacity: pd.rings ? 1 : 0.55 }
                                Row { y: 86; anchors.horizontalCenter: parent.horizontalCenter; spacing: 1
                                    PlusMinus { sign: -1; i: pd.index }
                                    Label { width: 50; horizontalAlignment: Text.AlignHCenter; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 11.5; muted: true; text: pd.sh ? (pd.sh > 0 ? "+" : "-") + Math.abs(pd.sh) + " min" : st.cc.tr("ajuster", "adjust") }
                                    PlusMinus { sign: 1; i: pd.index } } } } }
                    Label { x: 16; y: 175; width: parent.width - 32; cc: st.cc; px: 12.5; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 2; text: st.cc.tr("Clique sur une cloche pour couper le rappel de cette prière. Avec + et -, cale les horaires sur ceux de ta mosquée.", "Click a bell to mute that prayer's reminder. Use + and - to match your mosque's times.") } }
                Row2 {
                    visible: Config.prayOn && hit
                    title: st.cc.tr("Lieu", "Place")
                    hint: st.prayPick || !Pray.auto ? st.cc.tr("Avec le fuseau horaire de cette ville", "With that city's time zone") : Pray.ready ? st.cc.tr("Suit la ville de la météo (", "Follows the weather city (") + Pray.city + st.cc.tr(") et son fuseau horaire", ") and its time zone") : st.cc.tr("Choisis d'abord la ville de la météo dans Général, ou une autre ville ici", "First pick the weather city in General, or another city here")
                    Column { spacing: 8
                        Seg { cc: st.cc; anchors.right: parent.right; value: !Pray.auto || st.prayPick; options: [[false, st.cc.tr("Automatique", "Automatic")], [true, st.cc.tr("Une autre ville", "Another city")]]; onPicked: (v) => { st.prayPick = v; st.prayResults = []; Config.prayAuto = !v } }
                        Field { visible: !Pray.auto || st.prayPick; placeholder: Config.prayCity || st.cc.tr("Une ville (Bamako, Istanbul…)", "A city (Bamako, Istanbul…)"); onDone: (v) => { if (v.trim()) st.searchPray(v) } }
                        Flow { width: 300; spacing: 6; visible: st.prayResults.length > 0
                            Repeater { model: st.prayResults
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.label
                                    onClicked: { Config.prayTz = modelData.tz; Config.prayLat = modelData.lat; Config.prayLon = modelData.lon; Config.prayCity = modelData.label; Config.prayAuto = false; st.prayResults = []; st.prayPick = false } } } } }
                }
                Sec { when: Config.prayOn && Pray.ready; text: st.cc.tr("Le rappel", "The reminder") }
                Row2 {
                    visible: Config.prayOn && hit
                    title: st.cc.tr("Prévenir avant", "Remind me before"); hint: st.cc.tr("En plus du rappel à l'heure", "On top of the reminder at prayer time")
                    Seg { cc: st.cc; value: Config.prayBefore; options: [[0, st.cc.tr("Non", "No")], [5, "5 min"], [10, "10 min"], [15, "15 min"]]; onPicked: (v) => Config.prayBefore = v }
                }
                Row2 {
                    visible: Config.prayOn && hit
                    title: st.cc.tr("Son du rappel", "Reminder sound")
                    hint: Config.prayTone === "adhan" ? (Config.prayFile ? Config.prayFile.split("/").pop() : st.cc.tr("Choisis ton fichier audio ; en attendant, le son « Doux »", "Pick your audio file; until then, the \"Soft\" sound"))
                        : st.cc.tr("Ce que tu écoutes baisse un peu, puis remonte", "What you're listening to dips, then comes back")
                    Chip { cc: st.cc; h: 34; visible: Config.prayTone === "adhan"; text: st.cc.tr("Choisir…", "Choose…"); onClicked: adhanDlg.open(); anchors.verticalCenter: parent.verticalCenter }
                    Seg { cc: st.cc; value: Config.prayTone; options: [["aucun", st.cc.tr("Aucun", "None")], ["doux", st.cc.tr("Doux", "Soft")], ["souffle", st.cc.tr("Souffle", "Breath")], ["gouttes", st.cc.tr("Gouttes", "Drops")], ["adhan", "Adhan"]]
                        onPicked: (v) => { Config.prayTone = v; if (v === "adhan") { if (!Config.prayFile) adhanDlg.open() } else Pray.hear(v, 0) } }
                }
                Row2 {
                    visible: Config.prayOn && Pray.ready && hit
                    title: st.cc.tr("Essayer", "Try it"); hint: st.cc.tr("Un exemple de rappel, ou la tuile dans la page Agenda", "A sample reminder, or the tile on the Agenda page")
                    Chip { cc: st.cc; h: 34; text: st.cc.tr("Voir un rappel", "Show a reminder"); onClicked: Pray.sample() }
                    Chip { cc: st.cc; h: 34; active: true; text: st.cc.tr("Ajouter la tuile", "Add the tile"); onClicked: st.prayTile() }
                }
                Sec { when: Config.prayOn && Pray.ready; text: st.cc.tr("Pour aller plus loin", "Going further") }
                Fold {
                    visible: Config.prayOn && Pray.ready
                    title: st.cc.tr("Méthode de calcul", "Calculation method"); hint: st.cc.tr("À ouvrir si les horaires ne collent pas à ceux de ta mosquée", "Open it if the times don't match your mosque's")
                    Card {   // la méthode, expliquée
                        height: mc.height + 32; visible: Config.prayOn && Pray.ready && (!st.query || st.words("méthode calcul angle degrés fajr isha mosquée aube nuit soleil horizon method"))
                        Column { id: mc; x: 16; y: 16; width: parent.width - 32; spacing: 9
                            Label { cc: st.cc; px: 15; bold: true; text: st.cc.tr("Méthode de calcul", "Calculation method") }
                            Label { width: parent.width; cc: st.cc; px: 13; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 6; text: st.cc.tr("Fajr commence quand le ciel s'éclaircit, avant le lever du soleil. Isha commence quand la nuit est vraiment tombée. Mais à partir de quand il fait « vraiment nuit » ? Ça se mesure à la profondeur du soleil sous l'horizon, en degrés, et toutes les mosquées n'ont pas choisi le même chiffre.", "Fajr starts when the sky begins to brighten, before sunrise. Isha starts once night has really fallen. But when is it \"really night\"? It is measured by how deep the sun is below the horizon, in degrees, and not every mosque picked the same number.") }
                            ClippingRectangle { id: dr; width: parent.width; height: 176; radius: st.cc.t.radiusTile; color: "transparent"
                                readonly property var m: Pr.method(Pray.methodId)
                                component Ink: Text { color: "white"; font.family: st.cc.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold; textFormat: Text.PlainText }
                                Canvas { id: dc; anchors.fill: parent; onPaint: Pr.explain(getContext("2d"), width, height, dr.m); onWidthChanged: requestPaint()
                                    Connections { target: dr; function onMChanged() { dc.requestPaint() } } }
                                Repeater { model: [0, 4]
                                    delegate: Column { required property int modelData; x: dr.width * (modelData ? 0.856 : 0.144) - width / 2; y: 9
                                        Ink { text: Pray.names[modelData]; font.pixelSize: 14; font.weight: Font.Bold; anchors.horizontalCenter: parent.horizontalCenter }
                                        Ink { text: Pray.day ? Pray.hm(Pray.day.t[modelData]) : ""; font.pixelSize: 17; font.weight: Font.ExtraBold; anchors.horizontalCenter: parent.horizontalCenter } } }
                                Ink { text: st.cc.tr("Le jour", "Daytime"); anchors.horizontalCenter: parent.horizontalCenter; y: 38 }
                                Ink { text: Pray.day ? st.cc.tr("Lever ", "Sunrise ") + Pray.hm(Pray.day.sun) : ""; x: dr.width * 0.3; y: 70 }
                                Ink { text: Pray.day ? "Maghrib " + Pray.hm(Pray.day.t[3]) : ""; x: dr.width * 0.7 - width; y: 70 }
                                Ink { text: String(dr.m.f).replace(".", st.cc.fr ? "," : ".") + st.cc.tr("° sous l'horizon", "° below the horizon"); x: dr.width * 0.144 + 22; y: Pr.depth(0, dr.m.f) - height / 2 }
                                Ink { text: dr.m.m ? dr.m.m + st.cc.tr(" min après Maghrib", " min after Maghrib") : dr.m.i + st.cc.tr("° sous l'horizon", "° below the horizon"); x: dr.width * 0.856 - 22 - width; y: Pr.depth(0, dr.m.m ? 17 : dr.m.i) - height / 2 } }
                            Repeater { model: [null].concat(Pr.METHODS)
                                delegate: Rectangle { id: mt; required property var modelData; readonly property bool auto: !modelData; readonly property bool on: auto ? !Config.prayMethod : Config.prayMethod === modelData.id
                                    readonly property var d: { Pray.day; Config.prayAsr; return Pray.ready && Config.prayOn ? Pray.preview(auto ? Pr.usual(Pray.tz) : modelData.id) : null }
                                    width: mc.width; height: 52; radius: st.cc.t.radiusTile; color: on ? st.cc.t.soft : mtm.containsMouse ? st.cc.t.btnH : st.cc.t.btn; border.width: on ? 2 : 0; border.color: st.cc.t.acc
                                    Bord { on: !parent.on }
                                    Column { x: 14; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 170; spacing: 1
                                        Label { width: parent.width; cc: st.cc; px: 14; bold: true; text: mt.auto ? st.cc.tr("Automatique", "Automatic") : st.cc.fr ? mt.modelData.fr : mt.modelData.en }
                                        Label { width: parent.width; cc: st.cc; px: 12; muted: true; text: mt.auto ? st.cc.tr("D'après ta ville : ", "Based on your city: ") + Pr.method(Pr.usual(Pray.tz))[st.cc.fr ? "fr" : "en"] : st.cc.fr ? mt.modelData.dfr : mt.modelData.den } }
                                    Row { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 16
                                        Repeater { model: [0, 4]
                                            delegate: Column { required property int modelData
                                                Label { cc: st.cc; px: 11; muted: true; text: Pray.names[modelData]; anchors.horizontalCenter: parent.horizontalCenter }
                                                Label { cc: st.cc; px: 14.5; bold: true; font.features: ({ "tnum": 1 }); text: mt.d ? Pray.hm(mt.d.t[modelData]) : ""; anchors.horizontalCenter: parent.horizontalCenter } } } }
                                    MouseArea { id: mtm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.prayMethod = mt.auto ? "" : mt.modelData.id } } }
                            Label { width: parent.width; cc: st.cc; px: 13; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 4; text: st.cc.tr("Plus le chiffre est grand, plus Fajr est tôt et Isha est tard. Dhuhr, Asr et Maghrib ne changent pas. Si tu hésites, prends celle qui donne les mêmes heures que ta mosquée.", "The bigger the number, the earlier Fajr and the later Isha. Dhuhr, Asr and Maghrib don't change. If in doubt, pick the one that matches your mosque.") } }
                    }
                    Row2 {
                        visible: Config.prayOn && hit
                        title: st.cc.tr("Calcul de l'Asr", "Asr calculation")
                        hint: Config.prayAsr === "hanafite" ? st.cc.tr("Quand ton ombre s'est allongée de deux fois ta taille depuis midi", "When your shadow has grown by twice your height since noon") : st.cc.tr("Quand ton ombre s'est allongée d'une fois ta taille depuis midi", "When your shadow has grown by your height since noon")
                        Seg { cc: st.cc; value: Config.prayAsr; options: [["standard", "Standard"], ["hanafite", st.cc.tr("Hanafite", "Hanafi")]]; onPicked: (v) => Config.prayAsr = v }
                    }
                }
                Fold {
                    visible: Config.prayOn && Pray.ready
                    title: st.cc.tr("Ramadan", "Ramadan"); hint: st.cc.tr("Iftar, suhoor, dates", "Iftar, suhoor, dates")
                    Row2 {
                        visible: Config.prayOn && Pray.ready && hit
                        title: "Ramadan"; hint: st.cc.tr("Il s'allume seul le premier jour, et s'éteint après l'Aïd", "It turns on by itself on the first day, and off after Eid")
                        Switch { cc: st.cc; checked: Config.ramOn; onToggled: (on) => Config.ramOn = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                    RamCard { cc: st.cc; width: parent.width; height: implicitHeight; visible: Ramadan.able && !!Ramadan.info && (!st.query || st.words("ramadan iftar suhoor aïd jeûne date eid fasting")) }
                    Row2 {
                        visible: Ramadan.able && hit
                        title: st.cc.tr("Dates du ramadan", "Ramadan dates"); hint: st.cc.tr("Selon les pays, il commence le même jour que l'Arabie saoudite ou le lendemain", "Depending on the country, it starts with Saudi Arabia or a day later")
                        Seg { cc: st.cc; value: Config.ramFollow; options: [["pays", st.cc.tr("Mon pays", "My country")], ["saoudite", st.cc.tr("Arabie saoudite", "Saudi Arabia")]]; onPicked: (v) => Config.ramFollow = v }
                    }
                    Row2 {
                        visible: Ramadan.able && !!Ramadan.info && hit
                        title: st.cc.tr("Décaler d'un jour", "Shift by a day"); hint: st.cc.tr("Si ta mosquée annonce une autre date. Seulement pour cette année", "If your mosque announces another date. For this year only")
                        Seg { cc: st.cc; value: Ramadan.info ? Ramadan.info.d : 0; options: [[-1, st.cc.tr("Un jour avant", "A day earlier")], [0, st.cc.tr("Non", "No")], [1, st.cc.tr("Un jour après", "A day later")]]; onPicked: (v) => Ramadan.set("d", v) }
                    }
                    Row2 {
                        visible: Ramadan.able && hit
                        title: st.cc.tr("Compte à rebours dans la pastille", "Countdown in the pill"); hint: st.cc.tr("Jusqu'à l'iftar, et avant la fin du suhoor", "Until iftar, and before suhoor ends")
                        Seg { cc: st.cc; value: Config.ramPill; options: [["heure", st.cc.tr("La dernière heure", "The last hour")], ["jour", st.cc.tr("Toute la journée", "All day")], ["non", st.cc.tr("Non", "No")]]; onPicked: (v) => Config.ramPill = v }
                    }
                    Row2 {
                        visible: Ramadan.able && hit
                        title: st.cc.tr("Rappel pour le suhoor", "Suhoor reminder"); hint: st.cc.tr("Avant Fajr, si ton PC est allumé", "Before Fajr, if your PC is on")
                        Seg { cc: st.cc; value: Config.ramSuhoor; options: [[0, st.cc.tr("Non", "No")], [30, "30 min"], [45, "45 min"], [60, "1 h"]]; onPicked: (v) => Config.ramSuhoor = v }
                    }
                }
            }
            Page {   // ---- cap
                page: "cap"
                Card { height: 92; visible: !st.query
                    Item { x: 16; y: 14; width: parent.width - 32; height: 64
                        Row { anchors.fill: parent; spacing: 9
                            Repeater { model: [["scan", "Une zone", "A region", "zone"], ["window", "Une fenêtre", "A window", "fenetre"], ["monitor", "Tout l'écran", "Full screen", "ecran"], ["video", "Vidéo", "Video", "video"]]
                                delegate: CardButton { required property var modelData; cc: st.cc; strong: true; icon: modelData[0]; text: st.cc.fr ? modelData[1] : modelData[2]; width: (parent.width - 27) / 4; height: 64; onClicked: ShellState.capture(modelData[3]) } } } } }
                Sec { text: st.cc.tr("Une fois prise", "Once taken") }
                Row2 {
                    title: st.cc.tr("Après une capture", "After a capture")
                    Seg { cc: st.cc; value: Config.capAfter; options: [["montrer", st.cc.tr("Me montrer", "Show me")], ["annoter", st.cc.tr("Annoter", "Annotate")], ["rien", st.cc.tr("Rien", "Nothing")]]; onPicked: (v) => Config.capAfter = v }
                }
                Row2 {
                    title: st.cc.tr("Copier automatiquement", "Copy automatically")
                    hint: st.cc.tr("Tu peux coller juste après", "Paste right after")
                    Switch { cc: st.cc; checked: Config.capCopy; onToggled: (on) => Config.capCopy = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Row2 {
                    title: st.cc.tr("Dossier", "Folder")
                    Field { text: Config.capDir; placeholder: st.cc.tr("Images / Captures", "Pictures / Captures"); onDone: (v) => Config.capDir = v.trim() }
                }
                Fold {
                    title: st.cc.tr("Plus de réglages", "More settings"); hint: st.cc.tr("Délai, pointeur, format", "Delay, pointer, format")
                    Row2 {
                        title: st.cc.tr("Délai", "Delay")
                        Seg { cc: st.cc; value: Config.capDelay; options: [[0, st.cc.tr("Aucun", "None")], [3, "3 s"], [5, "5 s"], [10, "10 s"]]; onPicked: (v) => Config.capDelay = v }
                    }
                    Row2 {
                        title: st.cc.tr("Garder le pointeur de la souris", "Keep the mouse pointer")
                        Switch { cc: st.cc; checked: Config.capPointer; onToggled: (on) => Config.capPointer = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Row2 {
                        title: st.cc.tr("Format", "Format")
                        Seg { cc: st.cc; value: Config.capFormat; options: [["png", "PNG"], ["jpg", "JPG"], ["webp", "WebP"]]; onPicked: (v) => Config.capFormat = v }
                    }
                }
            }
            Column {   // ---- modes
                visible: st.query ? st.tabHit("mode modes jeu vidéo video travail perso déranger discord game work") : st.tab === "modes"
                width: parent.width; spacing: 10
                PageHead { page: "modes" }
                Card { id: modesCol; property string view: "jeu"
                    height: mcol.height + 28
                    Column { id: mcol; x: 14; y: 14; width: parent.width - 28; spacing: 10
                        Seg { cc: st.cc; fill: true; width: parent.width; h: 62; value: modesCol.view; options: ["jeu", "video", "travail", "custom"].map(m => [m, st.cc.modeName(m), ({ jeu: "pad", video: "film", travail: "brief", custom: "sliders" })[m]]); onPicked: (v) => modesCol.view = v }
                Grid {
                    columns: 2; spacing: 6; width: parent.width
                    Repeater {
                        model: [["dnd", "Ne pas déranger", "Do not disturb"], ["hideDock", "Masquer le dock", "Hide the dock"], ["hideHalo", "Couper l'effet sonore du bureau", "Turn off the desktop sound effect"], ["perf", "Profil Performance", "Performance profile"], ["noSleep", "Pas de mise en veille", "No sleep"], ["night", "Lumière douce", "Night light"], ["replay", "Replay OBS 30 s", "OBS 30 s replay"], ["quietDiscord", "Discord silencieux", "Quiet Discord"]]
                        delegate: Rectangle {
                            required property var modelData
                            width: (mcol.width - 6) / 2; height: 46; radius: st.cc.t.radiusTile; color: st.cc.t.tl
                            Label { x: 14; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 14; bold: true; text: st.cc.fr ? modelData[1] : modelData[2] }
                            Switch { cc: st.cc; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                                checked: { const m = (st.cc.modesCfg.modes || {})[modesCol.view] || {}; return !!m[modelData[0]] }
                                onToggled: (on) => st.setEffect(modesCol.view, modelData[0], on) }
                        }
                    }
                }
                Rectangle {
                    width: parent.width; height: 46; radius: st.cc.t.radiusTile; color: st.cc.t.tl
                    Switch { x: 14; anchors.verticalCenter: parent.verticalCenter; cc: st.cc
                        checked: !!((st.cc.modesCfg.auto || {})[modesCol.view])
                        onToggled: (on) => st.setAuto(modesCol.view, on) }
                    Label { x: 62; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 14; bold: true
                        text: st.cc.tr("Activer tout seul ", "Turn on by itself ") + ({ jeu: st.cc.tr("quand un jeu se lance (GameMode)", "when a game starts (GameMode)"), video: st.cc.tr("quand une vidéo passe en plein écran", "when a video goes fullscreen"), travail: st.cc.tr("en semaine, de 9 h à 18 h", "on weekdays, 9 am to 6 pm"), custom: st.cc.tr("avec le raccourci Meta + J", "with the Meta + J shortcut") })[modesCol.view] }
                }
                    } }
            }
            Page {   // ---- keys
                page: "keys"
                Card { height: kcol.height + 30; visible: !st.query || st.words("raccourci clavier touche shortcut keyboard meta")
                    Column { id: kcol; x: 16; y: 14; width: parent.width - 32
                        Item { width: parent.width; height: 32; Label { cc: st.cc; px: 15; bold: true; text: st.cc.tr("Raccourcis clavier", "Keyboard shortcuts") }
                            Label { anchors.right: parent.right; y: 1; cc: st.cc; px: 12.5; muted: !st.keyMsg; color: st.keyMsg ? "#e5484d" : st.cc.t.mu; text: st.keyMsg || st.cc.tr("Clique sur un raccourci pour le changer", "Click a shortcut to change it") } }
                        Repeater { model: st.keyList
                            delegate: Item { id: kr; required property var modelData; readonly property bool rec: st.recId === modelData.id; width: parent.width; height: 41
                                Label { cc: st.cc; px: 14; bold: true; text: st.cc.fr ? kr.modelData.fr : kr.modelData.en; anchors.verticalCenter: parent.verticalCenter }
                                Rectangle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: kr.rec ? rl.width + 26 : kk.width + 10; height: 34; radius: 11; color: kr.rec ? st.cc.t.acc : kma.containsMouse ? st.cc.t.surf : "transparent"
                                    Label { id: rl; visible: kr.rec; anchors.centerIn: parent; cc: st.cc; px: 13; bold: true; color: st.cc.t.af; text: st.cc.tr("Appuie sur les touches", "Press the keys") }
                                    Row { id: kk; visible: !kr.rec; anchors.centerIn: parent; spacing: 5
                                        Label { visible: !kr.modelData.keys.length; cc: st.cc; px: 13; muted: true; text: st.cc.tr("Aucun", "None") }
                                        Repeater { model: (kr.modelData.keys[0] || "").split("+").filter(x => x)
                                            delegate: Rectangle { required property string modelData; width: kt.width + 16; height: 25; radius: 8; color: st.cc.t.surf; Label { id: kt; anchors.centerIn: parent; cc: st.cc; px: 12; bold: true; text: st.keyName(modelData) } } } }
                                    MouseArea { id: kma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { st.keyMsg = ""; st.recId = kr.rec ? "" : kr.modelData.id; if (st.recId) recorder.forceActiveFocus() } } } } } }
                    Item { id: recorder; Keys.onPressed: (e) => st.record(e) }
                }
                Row2 {
                    title: st.cc.tr("Tous les raccourcis de KDE", "All KDE shortcuts"); hint: st.cc.tr("Verrouiller, bureaux, fenêtres...", "Lock, desktops, windows...")
                    Chip { cc: st.cc; h: 36; active: true; text: st.cc.tr("Ouvrir", "Open"); onClicked: st.cc.open("systemsettings kcm_keys") }
                }
            }
            Page {   // ---- lock
                page: "lock"
                Card { height: 112; visible: !st.query
                    Label { x: 16; y: 14; cc: st.cc; px: 15; bold: true; text: st.cc.tr("Voir les écrans", "See the screens") }
                    Row { x: 16; y: 42; width: parent.width - 32; spacing: 9
                        Repeater { model: [["lock", "Verrouiller", "Lock", "lock"], ["timer", "Inactivité", "Idle", "idle"], ["power", "Quitter", "Leave", "quit"], ["playi", "Accueil", "Welcome", "hello"]]
                            delegate: CardButton { required property var modelData; cc: st.cc; strong: true; icon: modelData[0]; text: st.cc.fr ? modelData[1] : modelData[2]; width: (parent.width - 27) / 4; height: 56
                                onClicked: { ShellState.ccOpen = false; if (modelData[3] === "lock") ShellState.leave("lock"); else if (modelData[3] === "quit") ShellState.leave(""); else if (modelData[3] === "idle") ShellState.tryIdle(); else ShellState.tryHello() } } } } }
                Sec { text: st.cc.tr("Quand tu ne touches plus au PC", "When you're away from the PC") }
                Row2 {
                    title: st.cc.tr("Verrouiller après", "Lock after")
                    Seg { cc: st.cc; value: st.sleep ? st.sleep.lock : -1; options: [[0, st.cc.tr("Jamais", "Never")], [5, "5 min"], [10, "10 min"], [15, "15 min"], [30, "30 min"], [60, "60 min"]]; onPicked: (v) => st.cc.helper("sleep-set lock " + v, o => { if (o) st.sleep = o }) }
                }
                Row2 {
                    title: st.cc.tr("Éteindre l'écran après", "Turn the screen off after")
                    Seg { cc: st.cc; value: st.sleep ? st.sleep.screenOff : -1; options: [[0, st.cc.tr("Jamais", "Never")], [5, "5 min"], [10, "10 min"], [15, "15 min"], [30, "30 min"], [60, "60 min"]]; onPicked: (v) => st.cc.helper("sleep-set screenoff " + v, o => { if (o) st.sleep = o }) }
                }
                Row2 {
                    title: st.cc.tr("Mettre en veille après", "Sleep after")
                    hint: !st.sleep ? "" : (st.sleep.blockers || []).length === 0 ? st.cc.tr("Rien n'empêche la veille en ce moment", "Nothing is blocking sleep") : st.cc.tr("Bloquée par ", "Blocked by ") + st.sleep.blockers.join(", ")
                    Seg { cc: st.cc; value: st.sleep ? st.sleep.suspend : -1; options: [[0, st.cc.tr("Jamais", "Never")], [5, "5 min"], [15, "15 min"], [30, "30 min"], [60, "60 min"]]; onPicked: (v) => st.cc.helper("sleep-set suspend " + v, o => { if (o) st.sleep = o }) }
                }
                Row2 {
                    title: st.cc.tr("Prévenir 10 s avant de verrouiller", "Warn 10 s before locking")
                    Switch { cc: st.cc; checked: Config.lockWarn; onToggled: (on) => Config.lockWarn = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Fold {
                    title: st.cc.tr("L'écran verrouillé", "The lock screen"); hint: st.cc.tr("Ce qui s'affiche dessus", "What it shows")
                    Row2 {
                        title: st.cc.tr("Fond pendant le verrouillage", "Wallpaper while locked")
                        Seg { cc: st.cc; value: Config.lockWall; options: [["anim", st.cc.tr("Animé", "Animated")], ["fixe", st.cc.tr("Fixe", "Still")]]; onPicked: (v) => Config.lockWall = v }
                    }
                    Row2 {
                        title: st.cc.tr("Notifications sur l'écran verrouillé", "Notifications while locked")
                        Seg { cc: st.cc; value: Config.lockNotif; options: [["rien", st.cc.tr("Rien", "None")], ["nombre", st.cc.tr("Le nombre", "Count")], ["contenu", st.cc.tr("Le contenu", "Content")]]; onPicked: (v) => Config.lockNotif = v }
                    }
                    Row2 {
                        title: st.cc.tr("Lecteur de musique", "Music player")
                        hint: st.cc.tr("Pause et chanson suivante sans déverrouiller", "Pause and skip without unlocking")
                        Switch { cc: st.cc; checked: Config.lockMusic; onToggled: (on) => Config.lockMusic = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Row2 {
                        title: st.cc.tr("Météo", "Weather")
                        Switch { cc: st.cc; checked: Config.lockWeather; onToggled: (on) => Config.lockWeather = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Row2 {
                        title: st.cc.tr("Emblèmes à la place des points", "Emblems instead of dots")
                        hint: st.cc.tr("Pour le mot de passe", "For the password")
                        Switch { cc: st.cc; checked: Config.lockEmblems; onToggled: (on) => Config.lockEmblems = on; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
                Fold {
                    title: st.cc.tr("Éteindre et redémarrer", "Shut down and restart"); hint: st.cc.tr("Le délai pour changer d'avis", "Time to change your mind")
                    Row2 {
                        title: st.cc.tr("Délai avant d'éteindre", "Delay before shutting down")
                        hint: st.cc.tr("Le temps de changer d'avis", "Time to change your mind")
                        Seg { cc: st.cc; value: Config.quitDelay; options: [[0, st.cc.tr("Aucun", "None")], [5, "5 s"], [10, "10 s"]]; onPicked: (v) => Config.quitDelay = v }
                    }
                }
            }
            Page {   // ---- conso
                page: "conso"
                ConsoCard { cc: st.cc; part: "profil"; visible: !st.query || st.words("consommation profil portable batterie léger complet automatique fluide performance économe power battery laptop light") }
                ConsoCard { cc: st.cc; part: "table"; visible: !st.query }
                ConsoCard { cc: st.cc; part: "mesure"; visible: !st.query || st.words("processeur mesurer utilise cpu measure") }
            }
            Page {   // ---- maj
                page: "maj"
                onVisibleChanged: if (visible && !st.query) Upd.read()
                UpdateCard { cc: st.cc; width: parent.width; height: implicitHeight; visible: !st.query || st.words("mise à jour mises version installer nouveautés update install") }
                Sec { text: st.cc.tr("Être prévenu", "Being told") }
                Row2 {
                    title: st.cc.tr("Me prévenir", "Tell me"); hint: st.cc.tr("Une fois par version, jamais pendant un jeu ou une vidéo", "Once per version, never during a game or a video")
                    Seg { cc: st.cc; value: Config.majTell; options: [["pastille", st.cc.tr("Dans la pastille", "In the pill")], ["point", st.cc.tr("Un point sur Réglages", "A dot on Settings")], ["jamais", st.cc.tr("Jamais", "Never")]]; onPicked: (v) => Config.majTell = v }
                }
                Row2 {
                    title: st.cc.tr("Vérifier tout seul", "Check by itself"); hint: st.cc.tr("Une fois par jour. L'installation, c'est toujours toi qui la lances", "Once a day. Installing is always up to you")
                    Switch { cc: st.cc; checked: Config.majAuto; onToggled: (on) => Config.majAuto = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Sec { text: st.cc.tr("En cas de souci", "If something goes wrong") }
                KeepCard { cc: st.cc; width: parent.width; height: implicitHeight; visible: !st.query || st.words("revenir arrière ancienne version retour rollback back previous") }
                Row2 {
                    title: st.cc.tr("Revenir tout seul si ça casse", "Go back by itself if it breaks"); hint: st.cc.tr("Si les pastilles ne démarrent pas après une mise à jour, la version d'avant revient", "If the pills don't start after an update, the previous version comes back")
                    Switch { cc: st.cc; checked: Config.majBack; onToggled: (on) => Config.majBack = on; anchors.verticalCenter: parent.verticalCenter }
                }
                Sec { text: st.cc.tr("Tes réglages", "Your settings") }
                KeepCard { cc: st.cc; saves: true; width: parent.width; height: implicitHeight; visible: !st.query || st.words("sauvegarde réglages reprendre fichier exporter backup restore export"); onFile: saveDlg.open() }
            }
            Column {
                visible: st.query ? st.tabHit("détection detection matériel materiel écran ecran écrans manette appli applis hardware screen gamepad") : st.tab === "hw"
                width: parent.width; spacing: 10
                PageHead { page: "hw" }
                Item {
                    width: parent.width; height: 36
                    Label { cc: st.cc; muted: true; px: 12; width: parent.width - 240; wrapMode: Text.WordWrap; maximumLineCount: 2; anchors.verticalCenter: parent.verticalCenter
                        text: st.cc.tr("L'installeur lance cette détection au premier démarrage. Relance-la quand tu changes de matériel.", "The installer runs this on first start. Run it again when your hardware changes.") }
                    Chip { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; h: 34; active: true
                        icon: st.detecting ? "refresh" : "scan"
                        text: st.detecting ? st.cc.tr("Analyse en cours…", "Scanning…") : st.cc.tr("Lancer la détection", "Run detection")
                        onClicked: st.runDetect() }
                }
                Rectangle { width: parent.width; height: 4; radius: 2; color: st.cc.t.track
                    Rectangle { height: 4; radius: 2; color: st.cc.t.acc; width: parent.width * st.detShown / 8; Behavior on width { NumberAnimation { duration: Motion.slow } } } }
                Grid {
                    columns: 2; spacing: 6; width: parent.width
                    Repeater {
                        model: st.hwRows.slice(0, st.detShown)
                        delegate: Rectangle {
                            required property var modelData
                            width: (body.width - 6) / 2; height: 58; radius: st.cc.t.radiusTile; color: st.cc.t.tl
                            Row { x: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                                Icon { name: modelData[0]; size: 17; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                                Column { width: (body.width - 6) / 2 - 80
                                    Label { cc: st.cc; muted: true; bold: true; px: 11.5; text: String(modelData[1]).toUpperCase(); font.letterSpacing: 1 }
                                    Label { cc: st.cc; bold: true; px: 13; text: modelData[2]; width: parent.width }
                                    Label { cc: st.cc; muted: true; px: 12.5; text: modelData[3]; width: parent.width } } }
                            Icon { name: "check"; size: 16; color: st.cc.t.acc; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }
            }
        }
    }
    ScrollHint { target: setFlick; color: st.cc.panelBg; accent: st.cc.t.acc }

    // ---- ce qui reste à l'écran
    readonly property int kept: (Config.keepL ? 1 : 0) + (Config.keepC ? 1 : 0) + (Config.keepR ? 1 : 0) + (Config.keepD ? 1 : 0)
    function keepAll(on) { Config.keepL = on; Config.keepC = on; Config.keepR = on; Config.keepD = on }
    // ---- recherche
    function any(col, but) { if (col) for (const c of col.children) if (c !== but && c.visible && c.height > 0) return true; return false }
    // début de mot, sans tenir compte des accents ni des majuscules
    function norm(w) { return " " + String(w).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9+]+/g, " ").trim() }
    function match(w) { const k = norm(query); return k === " " || norm(w).indexOf(k) >= 0 }
    function words(w) { return match(w) || norm(w).split(" ").some(x => x.length > 3 && norm(query).indexOf(" " + x) >= 0) }
    // ---- raccourcis
    property var keyList: []
    property string recId: ""
    property string keyMsg: ""
    function loadKeys() { cc.helper("keys", o => { if (o) keyList = o }) }
    function keyName(k) { return st.cc.fr ? ({ Shift: "Maj", Print: "Impr", Space: "Espace", Left: "Gauche", Right: "Droite", Up: "Haut", Down: "Bas", Del: "Suppr", Esc: "Échap" })[k] || k : k }
    readonly property var special: { const o = {}; o[Qt.Key_Space] = "Space"; o[Qt.Key_Print] = "Print"; o[Qt.Key_Left] = "Left"; o[Qt.Key_Right] = "Right"; o[Qt.Key_Up] = "Up"; o[Qt.Key_Down] = "Down"; o[Qt.Key_Tab] = "Tab"; o[Qt.Key_Delete] = "Del"; o[Qt.Key_Insert] = "Ins"; o[Qt.Key_Home] = "Home"; o[Qt.Key_End] = "End"; o[Qt.Key_PageUp] = "PgUp"; o[Qt.Key_PageDown] = "PgDown"; o[Qt.Key_Return] = "Return"; return o }
    function record(e) {
        if (!recId) return
        e.accepted = true
        if (e.key === Qt.Key_Escape) { recId = ""; return }
        if ([Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_AltGr].indexOf(e.key) >= 0) return
        const m = e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.ShiftModifier | Qt.MetaModifier)
        const f = e.key >= Qt.Key_F1 && e.key <= Qt.Key_F24
        const name = special[e.key] || (f ? "F" + (e.key - Qt.Key_F1 + 1) : e.key >= 33 && e.key <= 255 ? String.fromCharCode(e.key).toUpperCase() : "")
        if (!name) return
        if (!(m & ~Qt.ShiftModifier) && !f && e.key !== Qt.Key_Print) { keyMsg = st.cc.tr("Ajoute Meta, Ctrl ou Alt", "Add Meta, Ctrl or Alt"); return }
        const text = [(m & Qt.MetaModifier) && "Meta", (m & Qt.ControlModifier) && "Ctrl", (m & Qt.AltModifier) && "Alt", (m & Qt.ShiftModifier) && "Shift", name].filter(x => x).join("+")
        const id = recId; recId = ""
        cc.helper("keys-set " + id + " " + cc.q(text) + " " + (m + e.key), o => {
            if (o && !o.ok) keyMsg = st.cc.tr("Déjà pris par « ", "Already used by \"") + (o.by || "?") + st.cc.tr(" »", "\"")
            else if (o && !o.live) keyMsg = st.cc.tr("Actif après reconnexion", "Active after you log in again")
            loadKeys() })
    }
    // ------------------------------------------------------------------ logique
    property string defaultAmb: ""
    property string query: ""
    // mots qui font apparaître un onglet entier pendant une recherche (ses réglages ne sont pas des lignes simples)
    function tabHit(w) { return words(w) }
    // --- météo : on cherche, on montre les villes trouvées, on garde celle choisie avec ses coordonnées
    property var cityResults: []
    // --- heure du bureau : une ville, et son fuseau (donné par Open-Meteo)
    property var tzResults: []
    function searchTz(name) {
        name = (name || "").trim(); if (!name) return
        xhr("https://geocoding-api.open-meteo.com/v1/search?count=5&language=" + (st.cc.fr ? "fr" : "en") + "&name=" + encodeURIComponent(name), g => {
            st.tzResults = ((g && g.results) || []).filter(c => c.timezone).map(c => ({ name: c.name, tz: c.timezone, label: [c.name, c.country].filter(x => x).join(", ") }))
        })
    }
    // --- prières : une autre ville que celle de la météo, et la tuile
    property var prayResults: []
    property bool prayPick: false
    function searchPray(name) {
        xhr("https://geocoding-api.open-meteo.com/v1/search?count=5&language=" + (st.cc.fr ? "fr" : "en") + "&name=" + encodeURIComponent(name.trim()), g => {
            st.prayResults = ((g && g.results) || []).filter(c => c.timezone).map(c => ({ lat: c.latitude, lon: c.longitude, tz: c.timezone, label: [c.name, c.admin1, c.country].filter(x => x).join(", ") }))
        })
    }
    function prayTile() { st.cc.settingsOpen = false; st.cc.page = "agenda"; if (!st.cc.pageList.some(t => t.id === "pray")) st.cc.addTile("pray") }
    property bool cityOk: false
    property string cityStatus: ""
    function xhr(url, cb) { const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4) { let o = null; try { o = x.status === 200 ? JSON.parse(x.responseText) : null } catch (e) {} cb(o) } }; x.open("GET", url); x.send() }
    function searchCity(name) {
        name = (name || "").trim(); if (!name) return
        st.cityStatus = st.cc.tr("Recherche…", "Searching…"); st.cityOk = false
        xhr("https://geocoding-api.open-meteo.com/v1/search?count=5&language=" + (st.cc.fr ? "fr" : "en") + "&name=" + encodeURIComponent(name), g => {
            const res = ((g && g.results) || []).map(c => ({ name: c.name, lat: c.latitude, lon: c.longitude, tz: c.timezone || "", label: [c.name, c.admin1, c.country].filter(x => x).join(", ") }))
            st.cityResults = res
            st.cityStatus = res.length ? st.cc.tr("Choisis la bonne ville ci-dessus", "Pick the right city above") : st.cc.tr("Aucune ville trouvée pour « " + name + " » : vérifie l'orthographe", "No city found for \"" + name + "\": check the spelling")
        })
    }
    function pickCity(c) {
        Config.cityTz = c.tz; Config.city = c.name; Config.cityLat = c.lat; Config.cityLon = c.lon; Config.cityLabel = c.label
        st.cityResults = []; st.showCity()
    }
    function showCity() {
        if (!Config.cityLat && !Config.cityLon) { st.cityStatus = Config.city ? st.cc.tr("Ville tapée sans vérification : retape-la et choisis-la", "Unverified city: type it again and pick it") : ""; st.cityOk = false; return }
        xhr("https://api.open-meteo.com/v1/forecast?latitude=" + Config.cityLat + "&longitude=" + Config.cityLon + "&current=temperature_2m", w => {
            st.cityOk = !!(w && w.current)
            st.cityStatus = st.cityOk ? st.cc.tr("Météo de ", "Weather for ") + Config.cityLabel + st.cc.tr(" : " , ": ") + Math.round(w.current.temperature_2m) + st.cc.tr(" °C en ce moment", " °C right now")
                                      : st.cc.tr("Ville enregistrée (", "City saved (") + Config.cityLabel + st.cc.tr("), mais la météo ne répond pas : connexion ?", "), but the weather service isn't answering")
        })
    }
    // --- agenda : on télécharge l'adresse, on compte les événements, on montre le prochain
    property bool agendaOk: false
    property string agendaStatus: ""
    function agendaText(o) {
        if (!o) return st.cc.tr("Vérification impossible", "Couldn't check")
        if (!o.ok) return o.error === "not-ical" ? st.cc.tr("Cette adresse ne renvoie pas un agenda iCal : prends l'« adresse secrète au format iCal »", "This address isn't an iCal calendar")
                         : o.configured === false ? "" : st.cc.tr("Agenda inaccessible : ", "Calendar unreachable: ") + (o.error || "")
        const nx = o.next ? new Date(o.next.start) : null
        return st.cc.tr("Agenda connecté", "Calendar connected") + (o.name ? " (" + o.name + ")" : "") + " : " + o.count + st.cc.tr(" événements", " events")
             + (nx ? st.cc.tr(". Prochain : ", ". Next: ") + o.next.title + ", " + nx.toLocaleString(Qt.locale(st.cc.fr ? "fr_FR" : "en_GB"), "ddd d MMM HH:mm") : "")
    }
    function checkAgenda(url) {
        st.agendaStatus = st.cc.tr("Vérification…", "Checking…"); st.agendaOk = false
        st.cc.helper("agenda-check" + (url ? " " + st.cc.q(url) : ""), o => { st.agendaOk = !!(o && o.ok); st.agendaStatus = st.agendaText(o); if (st.agendaOk) st.cc.refreshState() })
    }
    // --- RSS : on lit le flux, on montre son titre et le dernier article
    property bool rssOk: false
    property string rssStatus: ""
    function checkRss(url) {
        url = (url || "").trim(); if (!url) return
        st.rssStatus = st.cc.tr("Vérification…", "Checking…"); st.rssOk = false
        st.cc.helper("rss-check " + st.cc.q(url), o => {
            st.rssOk = !!(o && o.ok)
            if (st.rssOk) { st.cc.store.rss = url; st.cc.saveData() }
            st.rssStatus = st.rssOk ? st.cc.tr("Flux lu", "Feed OK") + (o.title ? " (" + o.title + ")" : "") + " : " + o.count + st.cc.tr(" articles. Dernier : ", " items. Latest: ") + o.latest
                                    : st.cc.tr("Ce n'est pas un flux RSS valide (rien n'a été changé) : ", "Not a valid RSS feed (nothing changed): ") + ((o && o.error) || "")
        })
    }
    property var sleep: null
    onVisibleChanged: if (visible) { loadKeys(); st.cc.helper("sleep-status", o => { if (o) st.sleep = o }) } else { q.text = ""; recId = "" }
    Component.onCompleted: { st.cc.helper("sleep-status", o => { if (o) st.sleep = o }); cc.backend.run('ambiance default', function (o) { st.defaultAmb = String(o).trim() }); st.showCity(); st.checkAgenda(""); if (st.cc.store.rss) st.checkRss(st.cc.store.rss) }

    function setH12(on) {
        cc.backend.saveConfig("use12h", on)
        cc.sh("gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "
              + cc.q("for (const d of desktops()) { d.currentConfigGroup = ['Wallpaper','com.framana.ambiances.wallpaper','General']; d.writeConfig('Use12h', " + on + "); }"))
    }
    function setEffect(mode, key, on) {
        const m = JSON.parse(JSON.stringify(cc.modesCfg)); m.modes = m.modes || {}; m.modes[mode] = m.modes[mode] || {}; m.modes[mode][key] = on
        cc.modesCfg = m; cc.helper("modes-save " + cc.q(JSON.stringify(m)), null)
    }
    function setAuto(mode, on) {
        const m = JSON.parse(JSON.stringify(cc.modesCfg)); m.auto = m.auto || {}; m.auto[mode] = on
        cc.modesCfg = m; cc.helper("modes-save " + cc.q(JSON.stringify(m)), null)
    }

    property bool detecting: false
    property int detShown: hwRows.length
    property var hwRows: rowsFrom(cc.hw)
    function rowsFrom(h) {
        if (!h || !h.cpu) return []
        const g = h.gpu || {}, a = h.apps || {}, T = cc.tr
        const apps = ["steam", "obs", "discord", "spotify", "firefox", "chromium"].filter(k => a[k]).map(k => ({ steam: "Steam", obs: "OBS", discord: "Discord", spotify: "Spotify", firefox: "Firefox", chromium: "Chromium" })[k])
        return [
            ["cpu", "CPU", h.cpu.model || "?", T("capteur ", "sensor ") + (h.cpu.sensor || T("introuvable", "not found"))],
            ["gauge", "GPU", g.model || "?", (g.vendor || "") + (g.driver ? " · " + g.driver : "")],
            ["monitor", T("Écran", "Display"), ((h.displays || [])[0] || {}).model || T("écran", "display"), h.ddc ? T("DDC/CI : luminosité, contraste, entrée", "DDC/CI: brightness, contrast, input") : h.backlight ? T("rétroéclairage", "backlight") : T("pas de réglage de luminosité", "no brightness control")],
            ["zap", T("Alimentation", "Power"), h.battery ? T("Batterie détectée", "Battery found") : T("Secteur, pas de batterie", "AC only, no battery"), h.battery ? T("tuile Batterie disponible", "Battery tile available") : T("tuile Batterie masquée", "Battery tile hidden")],
            ["fan", T("Ventilateurs", "Fans"), (h.fans || []).length + T(" lu(s)", " read"), (h.fans || []).length ? (h.fans[0].chip || "") : T("tuile masquée", "tile hidden")],
            ["mouse", T("Périphériques", "Peripherals"), (h.peripherals || []).map(p => p.model).join(", ") || T("aucun avec batterie", "none with a battery"), "UPower"],
            ["apps", T("Applications", "Apps"), apps.join(", ") || "-", T("les tuiles des applis absentes sont masquées", "tiles for missing apps are hidden")],
            ["lang", "Session", (h.user || {}).firstName || "?", T("utilisé pour « Bonjour »", "used for \"Hello\"")]
        ]
    }
    function runDetect() {
        if (detecting) return
        detecting = true; detShown = 0
        cc.backend.run('ambiance-detect --json', function (out) {
            let h = null; try { h = JSON.parse(out) } catch (e) { h = null }
            if (h) cc.hw = h
            hwRows = rowsFrom(cc.hw)
            revealTimer.start()
        })
    }
    Timer { id: revealTimer; interval: 380; repeat: true
        onTriggered: { st.detShown++; if (st.detShown >= st.hwRows.length) { stop(); st.detecting = false } } }

    FilePick {
        id: saveDlg
        cc: st.cc
        title: st.cc.tr("Choisis une sauvegarde d'Ambiances", "Choose an Ambiances backup")
        nameFilters: [st.cc.tr("Sauvegarde", "Backup") + " (*.tar.gz)"]
        onPicked: (file, path) => Upd.restore(path)
    }
    FilePick {
        id: adhanDlg
        cc: st.cc
        title: st.cc.tr("Choisis le fichier audio de l'adhan", "Choose the adhan audio file")
        nameFilters: ["Audio (*.mp3 *.ogg *.opus *.m4a *.flac *.wav)"]
        onPicked: (file, path) => Config.prayFile = path
    }
    FilePick {
        id: avatarDlg
        cc: st.cc
        title: st.cc.tr("Choisis ta photo de profil", "Choose your profile picture")
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]
        onPicked: (file, path) => st.cc.helper("avatar " + st.cc.q(path), function () { st.avatarRev++ })
    }
}
