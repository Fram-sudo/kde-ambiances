// Réglages du centre de contrôle. Le panneau prend la taille de la page ouverte et défile à l'intérieur.
import QtQuick
import QtQuick.Dialogs
import QtCore
import "../components"
import "../Ambiances.js" as Amb

Rectangle {
    id: st
    property var cc
    radius: cc.t.radius
    color: Qt.tint(cc.t.bg, Qt.rgba(Qt.color(cc.t.surf).r, Qt.color(cc.t.surf).g, Qt.color(cc.t.surf).b, 0.6))
    z: 30
    MouseArea { anchors.fill: parent }
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    property int avatarRev: 0

    component Row2: Rectangle {
        property alias title: tl.text
        property alias hint: hl.text
        default property alias content: right.data
        width: body.width; height: Math.max(52, right.height + 20); radius: st.cc.t.radiusTile; color: st.cc.t.tl
        Column { x: 14; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.42
            Label { id: tl; cc: st.cc; px: 13; bold: true; width: parent.width }
            Label { id: hl; cc: st.cc; px: 11; muted: true; visible: text !== ""; width: parent.width } }
        Row { id: right; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 6 }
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
            Repeater {
                model: [["gen", "Général", "General"], ["lays", "Dispositions", "Layouts"], ["keys", "Raccourcis", "Shortcuts"], ["modes", "Modes", "Modes"], ["hw", "Détection", "Detection"]]
                delegate: Chip { required property var modelData; cc: st.cc; h: 30; text: st.cc.fr ? modelData[1] : modelData[2]; active: st.cc.settingsTab === modelData[0]; onClicked: st.cc.settingsTab = modelData[0] }
            }
            Item { width: 6; height: 1 }
            IconButton { cc: st.cc; size: 36; round: true; icon: "x"; bg: st.cc.t.tl; tip: st.cc.tr("Fermer", "Close"); onClicked: st.cc.settingsOpen = false }
        }
    }

    Flickable {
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
                visible: st.cc.settingsTab === "gen"
                width: parent.width; spacing: 8
                Row2 {
                    title: st.cc.tr("Photo de profil", "Profile picture")
                    hint: st.cc.tr("Centre de contrôle, écran de verrouillage et session KDE", "Control centre, lock screen and KDE session")
                    Rectangle {
                        width: 40; height: 40; radius: 20; color: st.cc.t.acc
                        RoundArt { id: face; anchors.fill: parent; source: "file://" + st.home + "/.face.icon?" + st.avatarRev }
                        Label { anchors.centerIn: parent; visible: !face.ready; cc: st.cc; display: true; bold: true; px: 17; color: st.cc.t.af; text: ((st.cc.hw.user || {}).firstName || "?").charAt(0) }
                    }
                    Chip { cc: st.cc; h: 32; active: true; icon: "image"; text: st.cc.tr("Choisir une image", "Choose an image"); onClicked: avatarDlg.open() }
                }
                Row2 {
                    title: st.cc.tr("Ambiance par défaut", "Default ambiance")
                    hint: st.cc.tr("Celle que l'installeur et « ambiance default » appliquent", "The one the installer applies")
                    Flow {
                        width: 560; spacing: 4; layoutDirection: Qt.RightToLeft
                        Repeater { model: Amb.list.slice().reverse()
                            delegate: Chip { required property var modelData; cc: st.cc; h: 26; text: modelData.name; active: st.defaultAmb === modelData.id
                                onClicked: { st.defaultAmb = modelData.id; st.cc.sh('ambiance default ' + modelData.id) } } }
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
                    title: st.cc.tr("Ville de la météo", "Weather city")
                    hint: st.cc.tr("Données Open-Meteo, sans compte", "Open-Meteo data, no account")
                    Field { text: st.cc.backend.config.city || ""; placeholder: "Pau"; onDone: (v) => st.cc.backend.saveConfig("city", v) }
                }
                Row2 {
                    title: st.cc.tr("Agenda Google", "Google Calendar")
                    hint: st.cc.tr("Colle l'« adresse secrète au format iCal » (Google Agenda > Paramètres de l'agenda)", "Paste the \"secret address in iCal format\"")
                    Field { placeholder: st.cc.agendaConfigured ? st.cc.tr("Adresse enregistrée (colle pour remplacer)", "Saved (paste to replace)") : "https://calendar.google.com/…/basic.ics"
                        onDone: (v) => { if (v) st.cc.helper("agenda-url " + st.cc.q(v), function () { st.cc.refreshState() }) } }
                }
                Row2 {
                    title: st.cc.tr("Flux RSS", "RSS feed")
                    Field { text: st.cc.store.rss || ""; onDone: (v) => { st.cc.store.rss = v; st.cc.saveData() } }
                }
            }

            // ---------------------------------------------------------- Dispositions
            Column {
                visible: st.cc.settingsTab === "lays"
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
                visible: st.cc.settingsTab === "keys"
                width: parent.width; spacing: 8
                Repeater {
                    model: [["Ouvrir ou fermer le centre de contrôle", "Open or close the control centre", "Meta + C"], ["Recherche rapide (KRunner)", "Quick search (KRunner)", "Meta + Espace"], ["Verrouiller l'écran", "Lock the screen", "Meta + L"], ["Mode suivant", "Next mode", "Meta + J"], ["Ambiance suivante", "Next ambiance", "Meta + Maj + A"]]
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
                    Chip { cc: st.cc; h: 32; active: true; icon: "kbd"; text: st.cc.tr("Ouvrir Raccourcis clavier", "Open Keyboard shortcuts"); onClicked: st.cc.sh("systemsettings kcm_keys") }
                }
                Rectangle { width: parent.width; height: 46; radius: st.cc.t.radiusTile; color: "transparent"; border.width: 1; border.color: Qt.rgba(Qt.color(st.cc.t.tx).r, Qt.color(st.cc.t.tx).g, Qt.color(st.cc.t.tx).b, 0.12)
                    Row { x: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                        Icon { name: "shieldlock"; size: 16; color: st.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                        Label { cc: st.cc; muted: true; px: 12; width: body.width - 60; anchors.verticalCenter: parent.verticalCenter
                            text: st.cc.tr("Le déverrouillage n'a pas de raccourci : il demande toujours ton mot de passe (ou un lecteur d'empreinte, ou une YubiKey).", "Unlocking has no shortcut: it always asks for your password (or a fingerprint reader, or a YubiKey).") } } }
            }

            // ---------------------------------------------------------- Modes
            Column {
                visible: st.cc.settingsTab === "modes"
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
                visible: st.cc.settingsTab === "hw"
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
                    Rectangle { height: 4; radius: 2; color: st.cc.t.acc; width: parent.width * st.detShown / 8; Behavior on width { NumberAnimation { duration: 350 } } } }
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
    Component.onCompleted: cc.backend.run('ambiance default', function (o) { st.defaultAmb = String(o).trim() })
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
}
