// Réglages du centre de contrôle. Le panneau prend la taille de la page ouverte et défile à l'intérieur.
import QtQuick
import QtQuick.Dialogs
import QtCore
import "../components"
import "../Ambiances.js" as Amb
import ".."

Rectangle {
    id: st
    property var cc
    radius: cc.t.radius
    color: Qt.tint(cc.t.bg, Qt.rgba(Qt.color(cc.t.surf).r, Qt.color(cc.t.surf).g, Qt.color(cc.t.surf).b, 0.6))
    z: 30
    MouseArea { anchors.fill: parent; hoverEnabled: true }   // prend aussi le survol : aucune infobulle venue de dessous
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    property int avatarRev: 0

    component Row2: Rectangle {
        property alias title: tl.text
        property alias hint: hl.text
        default property alias content: right.data
        width: body.width; height: Math.max(52, right.height + 20); radius: st.cc.t.radiusTile; color: st.cc.t.tl
        // recherche : seules les lignes dont le titre ou l'explication contient le mot restent
        visible: !st.query || (tl.text + " " + hl.text).toLowerCase().indexOf(st.query.toLowerCase()) >= 0
        Column { x: 14; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.42
            Label { id: tl; cc: st.cc; px: 13; bold: true; width: parent.width }
            Label { id: hl; cc: st.cc; px: 11; muted: true; visible: text !== ""; width: parent.width } }
        Row { id: right; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 6 }
    }
    // ligne de preuve sous un champ : coche verte si c'est bon, croix sinon, et ce qui a été compris
    component Status: Row {
        property bool ok: false
        property alias text: stl.text
        visible: text !== ""; spacing: 6; width: 330
        Icon { name: parent.ok ? "check" : "x"; size: 14; color: parent.ok ? "#22a06b" : "#e5484d"; anchors.verticalCenter: parent.verticalCenter }
        Label { id: stl; cc: st.cc; px: 11; width: 310; wrapMode: Text.WordWrap; elide: Text.ElideNone; maximumLineCount: 4 }
    }
    component Field: Rectangle {
        property alias text: inp.text
        property string placeholder: ""
        signal done(string v)
        width: 330; height: 32; radius: 16; color: st.cc.t.surf; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
        TextInput { id: inp; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; verticalAlignment: TextInput.AlignVCenter
            color: st.cc.t.tx; font.family: st.cc.t.fontBody; font.pixelSize: 12; clip: true; selectByMouse: true
            onEditingFinished: parent.done(text)
            Label { cc: st.cc; muted: true; px: 12; text: parent.parent.placeholder; visible: !parent.text && !parent.activeFocus; anchors.verticalCenter: parent.verticalCenter } }
    }

    // en-tête
    Item {
        id: head
        x: 16; y: 16; width: parent.width - 32; height: 40
        TileHead { cc: st.cc; icon: "gear"; text: st.cc.tr("Réglages", "Settings"); anchors.verticalCenter: parent.verticalCenter; scale: 1.15; transformOrigin: Item.Left }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            // recherche dans tous les réglages (« police », « fuseau »...)
            Rectangle {
                width: 190; height: 30; radius: 15; color: st.cc.t.surf; anchors.verticalCenter: parent.verticalCenter
                border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 13; color: st.cc.t.mu }
                TextInput { id: q; x: 30; width: parent.width - 40; anchors.verticalCenter: parent.verticalCenter; clip: true; selectByMouse: true
                    color: st.cc.t.tx; font.family: st.cc.t.fontBody; font.pixelSize: 12
                    onTextChanged: st.query = text.trim()
                    Keys.onEscapePressed: (e) => { if (text) { text = ""; e.accepted = true } else e.accepted = false }
                    Label { cc: st.cc; muted: true; px: 12; text: st.cc.tr("Rechercher", "Search"); visible: !parent.text && !parent.activeFocus; anchors.verticalCenter: parent.verticalCenter } }
            }
            Item { width: 4; height: 1 }
            Repeater {
                model: [["gen", "Général", "General"], ["lays", "Dispositions", "Layouts"], ["keys", "Raccourcis", "Shortcuts"], ["modes", "Modes", "Modes"], ["hw", "Détection", "Detection"]]
                delegate: Chip { required property var modelData; cc: st.cc; h: 30; text: st.cc.fr ? modelData[1] : modelData[2]; active: st.cc.settingsTab === modelData[0]; onClicked: st.cc.settingsTab = modelData[0] }
            }
            Item { width: 6; height: 1 }
            IconButton { cc: st.cc; size: 36; round: true; icon: "x"; bg: st.cc.t.tl; tip: st.cc.tr("Fermer", "Close"); onClicked: st.cc.settingsOpen = false }
        }
    }

    Flickable {
        id: setFlick
        x: 16; y: head.y + head.height + 12
        width: parent.width - 32; height: parent.height - y - 16
        contentHeight: body.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Column {
            id: body
            width: parent.width
            spacing: 8

            // ---------------------------------------------------------- Général
            Column {
                visible: !!st.query || st.cc.settingsTab === "gen"
                width: parent.width; spacing: 8
                Row2 {
                    title: st.cc.tr("Photo de profil", "Profile picture")
                    hint: st.cc.tr("Centre de contrôle, écran de verrouillage et session KDE", "Control centre, lock screen and KDE session")
                    Rectangle {
                        width: 40; height: 40; radius: 20; color: st.cc.t.acc
                        RoundArt { id: face; anchors.fill: parent; source: ShellState.avatarUrl }
                        Label { anchors.centerIn: parent; visible: !face.ready; cc: st.cc; display: true; bold: true; px: 17; color: st.cc.t.af; text: ((st.cc.hw.user || {}).firstName || "?").charAt(0) }
                    }
                    Chip { cc: st.cc; h: 32; active: true; icon: "image"; text: st.cc.tr("Choisir une image", "Choose an image"); onClicked: avatarDlg.open() }
                }
                Row2 {
                    title: st.cc.tr("Ambiance par défaut", "Default ambiance")
                    hint: st.cc.tr("Remise à chaque ouverture de session, même si tu en as changé entre-temps", "Restored at every login, even if you switched in between")
                    Column {   // deux lignes de 6, alignées à droite, dans l'ordre de lecture
                        width: 560; spacing: 4
                        Repeater { model: [Amb.list.slice(0, 6), Amb.list.slice(6)]
                            delegate: Row {
                                required property var modelData
                                anchors.right: parent.right; spacing: 4
                                Repeater { model: parent.modelData
                                    delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.name; active: st.defaultAmb === modelData.id
                                        onClicked: { st.defaultAmb = modelData.id; st.cc.sh('ambiance default ' + modelData.id) } } }
                            } }
                    }
                }
                Row2 {
                    title: st.cc.tr("Fond d'écran", "Wallpaper")
                    hint: st.cc.tr("Économe : 30 images par seconde au lieu de 60. Fixe : une image. L'animation ne s'arrête que quand le bureau ne peut pas se voir : plein écran et écran verrouillé",
                                   "Saver: 30 frames per second instead of 60. Still: one picture. The animation only stops when the desktop can't be seen: fullscreen and lock screen")
                    Repeater {
                        model: [["anim", st.cc.tr("Animé", "Animated")], ["eco", st.cc.tr("Économe", "Saver")], ["fixe", st.cc.tr("Fixe", "Still")]]
                        delegate: Chip { required property var modelData; cc: st.cc; h: 28; text: modelData[1]; active: (Config.wallMode || "anim") === modelData[0]
                            onClicked: Config.wallMode = modelData[0] }
                    }
                }
                Row2 {
                    visible: !!st.cc.hw.battery && (!st.query || (title + " " + hint).toLowerCase().indexOf(st.query.toLowerCase()) >= 0)
                    title: st.cc.tr("Sur batterie", "On battery")
                    hint: st.cc.tr("Portable débranché : le fond passe en Économe pour durer plus longtemps, puis revient à ton réglage sur secteur",
                                   "Unplugged laptop: the wallpaper switches to Saver to last longer, and back to your setting on AC")
                    Repeater {
                        model: [[true, st.cc.tr("Économe", "Saver")], [false, st.cc.tr("Comme réglé", "As set")]]
                        delegate: Chip { required property var modelData; cc: st.cc; h: 28; text: modelData[1]; active: Config.ecoOnBattery === modelData[0]
                            onClicked: Config.ecoOnBattery = modelData[0] }
                    }
                }
                Row2 {
                    title: st.cc.tr("Intensité de l'accent", "Accent intensity")
                    Slider { cc: st.cc; width: 300; from: 20; to: 100; value: st.cc.accInt; onMoved: (v) => st.cc.backend.saveConfig("accentIntensity", Math.round(v)); anchors.verticalCenter: parent.verticalCenter }
                    Label { cc: st.cc; bold: true; px: 12; text: st.cc.accInt + " %"; width: 44; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter }
                }
                Row2 {
                    title: st.cc.tr("Format de l'heure", "Time format")
                    Chip { cc: st.cc; h: 28; text: "24 h"; active: !st.cc.h12; onClicked: st.setH12(false) }
                    Chip { cc: st.cc; h: 28; text: "AM/PM"; active: st.cc.h12; onClicked: st.setH12(true) }
                }
                Row2 {
                    title: st.cc.tr("Langue", "Language")
                    hint: st.cc.tr("Du centre de contrôle et de l'écran de verrouillage", "Control centre and lock screen")
                    Chip { cc: st.cc; h: 28; text: "FR"; active: st.cc.fr; onClicked: st.cc.backend.saveConfig("lang", "fr") }
                    Chip { cc: st.cc; h: 28; text: "EN"; active: !st.cc.fr; onClicked: st.cc.backend.saveConfig("lang", "en") }
                }
                Row2 {
                    title: st.cc.tr("Veille et verrouillage", "Sleep and lock")
                    hint: st.cc.tr("Les réglages de KDE, en direct", "KDE's own settings, live")
                    Column {
                        spacing: 6
                        Repeater {
                            model: [["lock", st.cc.tr("Verrouiller", "Lock")], ["screenOff", st.cc.tr("Éteindre l'écran", "Screen off")], ["suspend", st.cc.tr("Mettre en veille", "Sleep")]]
                            delegate: Row {
                                required property var modelData
                                spacing: 4
                                Label { cc: st.cc; px: 11; width: 96; text: modelData[1]; anchors.verticalCenter: parent.verticalCenter }
                                Repeater {
                                    model: [0, 5, 10, 15, 30, 60]
                                    delegate: Chip { required property int modelData; cc: st.cc; h: 26
                                        text: modelData === 0 ? st.cc.tr("Jamais", "Never") : modelData + " min"
                                        active: st.sleep && st.sleep[parent.modelData[0]] === modelData
                                        onClicked: st.cc.helper("sleep-set " + (parent.modelData[0] === "screenOff" ? "screenoff" : parent.modelData[0]) + " " + modelData, o => { if (o) st.sleep = o }) }
                                }
                            }
                        }
                        Status { ok: !!st.sleep && (st.sleep.blockers || []).length === 0
                            text: !st.sleep ? "" : (st.sleep.blockers || []).length === 0 ? st.cc.tr("Rien n'empêche la veille en ce moment", "Nothing is blocking sleep right now")
                                  : st.cc.tr("Bloqué par : ", "Blocked by: ") + st.sleep.blockers.join(" · ") }
                    }
                }
                Row2 {
                    title: st.cc.tr("Ville de la météo", "Weather city")
                    hint: st.cc.tr("Données Open-Meteo, sans compte", "Open-Meteo data, no account")
                    Column {
                        spacing: 6
                        Field { placeholder: Config.cityLabel || Config.tr("Ta ville", "Your city"); onDone: (v) => st.searchCity(v) }
                        Flow {   // villes trouvées : on choisit la bonne
                            width: 330; spacing: 6; visible: st.cityResults.length > 0
                            Repeater {
                                model: st.cityResults
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.label; onClicked: st.pickCity(modelData) }
                            }
                        }
                        Status { ok: st.cityOk; text: st.cityStatus }
                    }
                }
                Row2 {
                    title: st.cc.tr("Animations", "Animations")
                    hint: st.cc.tr("Réduites : tout s'ouvre et se ferme quasi instantanément", "Reduced: everything opens and closes almost instantly")
                    Chip { cc: st.cc; h: 28; text: st.cc.tr("Normales", "Normal"); active: !Config.reduceMotion; onClicked: Config.reduceMotion = false }
                    Chip { cc: st.cc; h: 28; text: st.cc.tr("Réduites", "Reduced"); active: Config.reduceMotion; onClicked: Config.reduceMotion = true }
                }
                Row2 {
                    title: st.cc.tr("Heure du bureau", "Desktop clock")
                    hint: st.cc.tr("Fuseau de l'heure et de la date affichées sur le fond d'écran", "Time zone of the clock shown on the wallpaper")
                    Column {
                        spacing: 6
                        Flow { width: 330; spacing: 6
                            Chip { cc: st.cc; h: 26; text: st.cc.tr("Celle de l'ordinateur", "Computer's"); active: !Config.deskTz; onClicked: { Config.deskTzLabel = ""; Config.deskTz = "" } }
                            Chip { visible: !!Config.deskTz; cc: st.cc; h: 26; active: true; text: Config.deskTzLabel || Config.deskTz } }
                        Field { placeholder: st.cc.tr("Une ville (Tokyo, Bamako…)", "A city (Tokyo, Bamako…)"); onDone: (v) => st.searchTz(v) }
                        Flow { width: 330; spacing: 6; visible: st.tzResults.length > 0
                            Repeater { model: st.tzResults
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.label
                                    onClicked: { Config.deskTzLabel = modelData.name; Config.deskTz = modelData.tz; st.tzResults = [] } } } }
                    }
                }
                Row2 {
                    title: st.cc.tr("Police du système", "System font")
                    hint: st.cc.tr("Applis, menus et textes du centre. Les titres et l'heure gardent la police de l'ambiance", "Apps, menus and panel text. Titles and the clock keep the ambiance font")
                    Column {
                        spacing: 6
                        Flow { width: 330; spacing: 6
                            Repeater {
                                model: [["", st.cc.tr("Celle de l'ambiance", "Ambiance's")], ["Inter", "Inter"], ["Noto Sans", "Noto Sans"], ["Nunito", "Nunito"]]
                                delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData[1]
                                    active: (Config.sysFont || "") === modelData[0]; onClicked: Config.sysFont = modelData[0] } }
                            Chip { visible: !!Config.sysFont && ["Inter", "Noto Sans", "Nunito"].indexOf(Config.sysFont) < 0; cc: st.cc; h: 26; active: true; text: Config.sysFont } }
                        Field { placeholder: st.cc.tr("Ou le nom d'une police installée", "Or the name of an installed font"); onDone: (v) => { if (v.trim()) Config.sysFont = v.trim() } }
                    }
                }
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

            // ---------------------------------------------------------- Dispositions
            Column {
                visible: st.query ? st.tabHit("disposition dispositions layout layouts mode") : st.cc.settingsTab === "lays"
                width: parent.width; spacing: 8
                Label { cc: st.cc; muted: true; px: 12; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3
                    text: st.cc.tr("Crée autant de dispositions que tu veux. Sans disposition, le sélecteur disparaît. Lie une disposition à un mode pour qu'elle s'applique toute seule.", "Create as many layouts as you like. With none, the selector disappears. Link a layout to a mode so it applies by itself.") }
                Rectangle { visible: !(st.cc.store.lays || []).length; width: parent.width; height: 44; radius: st.cc.t.radiusTile; color: "transparent"; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                    Label { anchors.centerIn: parent; cc: st.cc; muted: true; px: 12; text: st.cc.tr("Aucune disposition : le centre de contrôle utilise sa disposition de base.", "No layout: the control centre uses its base layout.") } }
                Repeater {
                    model: { st.cc.dataRev; return st.cc.store.lays || [] }
                    delegate: Rectangle {
                        id: lr
                        required property var modelData
                        required property int index
                        width: body.width; height: 50; radius: st.cc.t.radiusTile; color: st.cc.t.tl
                        Row {
                            x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                            Icon { name: "grid"; size: 16; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                            Field { width: 170; text: lr.modelData.name; anchors.verticalCenter: parent.verticalCenter
                                onDone: (v) => { st.cc.store.lays[lr.index].name = v.slice(0, 22) || lr.modelData.name; st.cc.saveData() } }
                            Label { cc: st.cc; muted: true; px: 11; text: st.cc.tr("Mode lié", "Linked mode"); anchors.verticalCenter: parent.verticalCenter }
                            Repeater {
                                model: ["none", "jeu", "video", "travail", "custom"]
                                delegate: Chip { required property string modelData; cc: st.cc; h: 26
                                    text: modelData === "none" ? st.cc.tr("Aucun", "None") : st.cc.modeName(modelData)
                                    active: (lr.modelData.mode || "none") === modelData
                                    onClicked: { st.cc.store.lays.forEach((l, j) => { if (j === lr.index) l.mode = modelData; else if (l.mode === modelData && modelData !== "none") l.mode = "none" }); st.cc.saveData() } }
                            }
                        }
                        IconButton { cc: st.cc; size: 34; round: true; icon: "trash"; danger: true; tip: st.cc.tr("Supprimer la disposition", "Delete layout")
                            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                            onClicked: { st.cc.store.lays.splice(lr.index, 1); if (st.cc.store.laySel === lr.modelData.id) st.cc.store.laySel = (st.cc.store.lays[0] || {}).id || ""; st.cc.saveData() } }
                    }
                }
                Chip { cc: st.cc; h: 32; icon: "plus"; text: st.cc.tr("Ajouter une disposition", "Add a layout")
                    onClicked: { const id = "l" + Date.now(); const lays = st.cc.store.lays || []
                        st.cc.store.sets[id] = JSON.parse(JSON.stringify(st.cc.store.sets[st.cc.layoutId] || st.cc.store.sets.base))
                        lays.push({ id: id, name: st.cc.tr("Disposition ", "Layout ") + (lays.length + 1), mode: "none" }); st.cc.store.lays = lays; st.cc.store.laySel = id; st.cc.saveData() } }
            }

            // ---------------------------------------------------------- Raccourcis
            Column {
                visible: st.query ? st.tabHit("raccourci raccourcis clavier touche shortcut shortcuts keyboard meta") : st.cc.settingsTab === "keys"
                width: parent.width; spacing: 8
                Repeater {
                    model: [["Ouvrir ou fermer le centre de contrôle", "Open or close the control centre", "Meta + C"], ["Lanceur et recherche", "Launcher and search", "Meta"], ["Presse-papiers", "Clipboard", "Meta + V"], ["Aide-mémoire des raccourcis", "Shortcut cheat sheet", "Meta + /"], ["Verrouiller l'écran", "Lock the screen", "Meta + L"], ["Mode suivant", "Next mode", "Meta + J"], ["Ambiance suivante", "Next ambiance", "Meta + Maj + A"]]
                    delegate: Row2 {
                        required property var modelData
                        title: st.cc.fr ? modelData[0] : modelData[1]
                        Rectangle { width: 170; height: 32; radius: 16; color: st.cc.t.surf; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                            Row { anchors.centerIn: parent; spacing: 6; Icon { name: "kbd"; size: 15; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                                Label { cc: st.cc; bold: true; px: 12; text: modelData[2]; anchors.verticalCenter: parent.verticalCenter } } }
                    }
                }
                Row2 {
                    title: st.cc.tr("Changer un raccourci", "Change a shortcut")
                    hint: st.cc.tr("Les raccourcis sont ceux de KDE : tu les changes dans Raccourcis clavier", "These are KDE shortcuts: change them in Keyboard shortcuts")
                    Chip { cc: st.cc; h: 32; active: true; icon: "kbd"; text: st.cc.tr("Ouvrir Raccourcis clavier", "Open Keyboard shortcuts"); onClicked: st.cc.open("systemsettings kcm_keys") }
                }
                Rectangle { width: parent.width; height: 46; radius: st.cc.t.radiusTile; color: "transparent"; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                    Row { x: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                        Icon { name: "shieldlock"; size: 16; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                        Label { cc: st.cc; muted: true; px: 12; width: body.width - 60; anchors.verticalCenter: parent.verticalCenter
                            text: st.cc.tr("Le déverrouillage n'a pas de raccourci : il demande toujours ton mot de passe (ou un lecteur d'empreinte, ou une YubiKey).", "Unlocking has no shortcut: it always asks for your password (or a fingerprint reader, or a YubiKey).") } } }
            }

            // ---------------------------------------------------------- Modes
            Column {
                visible: st.query ? st.tabHit("mode modes jeu vidéo video travail custom déranger dock veille nuit discord game work") : st.cc.settingsTab === "modes"
                width: parent.width; spacing: 10
                property string view: "jeu"
                id: modesCol
                Row {
                    spacing: 6
                    Repeater { model: ["jeu", "video", "travail", "custom"]
                        delegate: Chip { required property string modelData; cc: st.cc; h: 34; text: st.cc.modeName(modelData); icon: ({ jeu: "pad", video: "film", travail: "brief", custom: "sliders" })[modelData]; active: modesCol.view === modelData; onClicked: modesCol.view = modelData } }
                }
                Grid {
                    columns: 2; spacing: 6; width: parent.width
                    Repeater {
                        model: [["dnd", "Ne pas déranger", "Do not disturb"], ["hideDock", "Masquer le dock", "Hide the dock"], ["hideHalo", "Masquer le halo", "Hide the halo"], ["perf", "Profil Performance", "Performance profile"], ["noSleep", "Pas de mise en veille", "No sleep"], ["night", "Lumière douce", "Night light"], ["replay", "Replay OBS 30 s", "OBS 30 s replay"], ["quietDiscord", "Discord silencieux", "Quiet Discord"]]
                        delegate: Rectangle {
                            required property var modelData
                            width: (body.width - 6) / 2; height: 42; radius: st.cc.t.radiusTile; color: st.cc.t.tl
                            Label { x: 14; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 13; bold: true; text: st.cc.fr ? modelData[1] : modelData[2] }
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
                    Label { x: 62; anchors.verticalCenter: parent.verticalCenter; cc: st.cc; px: 13; bold: true
                        text: st.cc.tr("Activer tout seul ", "Turn on by itself ") + ({ jeu: st.cc.tr("quand un jeu se lance (GameMode)", "when a game starts (GameMode)"), video: st.cc.tr("quand une vidéo passe en plein écran", "when a video goes fullscreen"), travail: st.cc.tr("en semaine, de 9 h à 18 h", "on weekdays, 9 am to 6 pm"), custom: st.cc.tr("avec le raccourci Meta + J", "with the Meta + J shortcut") })[modesCol.view] }
                }
            }

            // ---------------------------------------------------------- Détection
            Column {
                visible: st.query ? st.tabHit("détection detection matériel materiel écran ecran écrans manette appli applis hardware screen gamepad") : st.cc.settingsTab === "hw"
                width: parent.width; spacing: 10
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
                                    Label { cc: st.cc; muted: true; bold: true; px: 10; text: String(modelData[1]).toUpperCase(); font.letterSpacing: 1 }
                                    Label { cc: st.cc; bold: true; px: 13; text: modelData[2]; width: parent.width }
                                    Label { cc: st.cc; muted: true; px: 11; text: modelData[3]; width: parent.width } } }
                            Icon { name: "check"; size: 16; color: st.cc.t.acc; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------------ logique
    property string defaultAmb: ""
    property string query: ""
    // mots qui font apparaître un onglet entier pendant une recherche (ses réglages ne sont pas des lignes simples)
    function tabHit(words) { const q = query.toLowerCase(); return words.split(" ").some(w => w.indexOf(q) === 0 || q.indexOf(w) === 0) }
    onVisibleChanged: if (!visible) q.text = ""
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
    property bool cityOk: false
    property string cityStatus: ""
    function xhr(url, cb) { const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState === 4) { let o = null; try { o = x.status === 200 ? JSON.parse(x.responseText) : null } catch (e) {} cb(o) } }; x.open("GET", url); x.send() }
    function searchCity(name) {
        name = (name || "").trim(); if (!name) return
        st.cityStatus = st.cc.tr("Recherche…", "Searching…"); st.cityOk = false
        xhr("https://geocoding-api.open-meteo.com/v1/search?count=5&language=" + (st.cc.fr ? "fr" : "en") + "&name=" + encodeURIComponent(name), g => {
            const res = ((g && g.results) || []).map(c => ({ name: c.name, lat: c.latitude, lon: c.longitude, label: [c.name, c.admin1, c.country].filter(x => x).join(", ") }))
            st.cityResults = res
            st.cityStatus = res.length ? st.cc.tr("Choisis la bonne ville ci-dessus", "Pick the right city above") : st.cc.tr("Aucune ville trouvée pour « " + name + " » : vérifie l'orthographe", "No city found for \"" + name + "\": check the spelling")
        })
    }
    function pickCity(c) {
        Config.city = c.name; Config.cityLat = c.lat; Config.cityLon = c.lon; Config.cityLabel = c.label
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

    FileDialog {
        id: avatarDlg
        title: st.cc.tr("Choisis ta photo de profil", "Choose your profile picture")
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]
        onAccepted: st.cc.helper("avatar " + st.cc.q(String(selectedFile).replace("file://", "")), function () { st.avatarRev++ })
    }
    ScrollHint { target: setFlick; color: st.color; accent: st.cc.t.acc }
}
