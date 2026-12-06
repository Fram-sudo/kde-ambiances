// Lanceur unique : Meta seul, Meta+Espace, Meta+A ou le bouton de la pastille de gauche.
// Vide : tes logiciels épinglés, les plus utilisés, puis tous. Quand tu tapes : les logiciels
// trouvés, le résultat d'un calcul, et « Chercher partout » qui passe la main à KRunner
// (fichiers, réglages, web). Flèches pour choisir, Entrée pour lancer, Échap pour fermer.
// Clic droit sur un logiciel : épingler / désépingler.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "components"

PanelWindow {
    id: ln
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    property bool open: false
    visible: open || fade.running

    readonly property var t: Theme.t
    readonly property int cols: 7
    property string query: ""

    // ------------------------------------------------------------------ données
    readonly property var all: {
        const a = DesktopEntries.applications ? DesktopEntries.applications.values : []
        return a.filter(e => !e.noDisplay).sort((x, y) => x.name.localeCompare(y.name))
    }
    function byId(id) { return all.find(e => e.id === id) || null }
    readonly property var pins: (Config.launcherPins || []).map(byId).filter(e => e)
    readonly property var frequent: {
        const u = Config.appUsage || {}
        return Object.keys(u).sort((a, b) => u[b] - u[a]).map(byId)
            .filter(e => e && pins.indexOf(e) < 0).slice(0, cols)
    }
    function isPinned(e) { return (Config.launcherPins || []).indexOf(e.id) >= 0 }
    function togglePin(e) {
        const l = (Config.launcherPins || []).slice(), i = l.indexOf(e.id)
        if (i >= 0) l.splice(i, 1); else l.push(e.id)
        Config.launcherPins = l.slice(0, cols)
    }
    // recherche : début du nom d'abord, puis contient, puis mots-clés ; les plus utilisés remontent
    readonly property var found: {
        const q = query.trim().toLowerCase()
        if (!q) return []
        const u = Config.appUsage || {}
        const score = e => {
            const n = e.name.toLowerCase(), g = String(e.genericName || "").toLowerCase()
            let s = n.indexOf(q) === 0 ? 300 : n.split(/[\s\-_.]/).some(w => w.indexOf(q) === 0) ? 200 : n.indexOf(q) >= 0 ? 120
                  : g.indexOf(q) >= 0 ? 80 : (e.keywords || []).some(k => String(k).toLowerCase().indexOf(q) >= 0) ? 60
                  : String(e.execString || "").toLowerCase().indexOf(q) >= 0 ? 40 : 0
            return s ? s + Math.min(50, (u[e.id] || 0)) : 0
        }
        return all.map(e => ({ e: e, s: score(e) })).filter(x => x.s > 0).sort((a, b) => b.s - a.s).slice(0, 8).map(x => x.e)
    }
    // petite calculatrice : chiffres et opérateurs seulement (12*7, 2^10, (3+4)/2, 15 %)
    readonly property string calc: {
        const q = query.trim()
        if (!/[0-9]/.test(q) || !/[+\-*/^%]/.test(q) || !/^[0-9+\-*/().,%^\s]+$/.test(q)) return ""
        try {
            const v = Function('"use strict"; return (' + q.replace(/,/g, ".").replace(/\^/g, "**").replace(/(\d+(?:\.\d+)?)\s*%/g, "($1/100)") + ")")()
            if (typeof v !== "number" || !isFinite(v)) return ""
            return String(Math.round(v * 1e10) / 1e10).replace(".", Config.fr ? "," : ".")
        } catch (e) { return "" }
    }
    // lignes navigables au clavier : chaque ligne est une liste d'éléments { kind, e }
    readonly property var rows: {
        if (query.trim()) {
            const r = []
            if (calc) r.push([{ kind: "calc" }])
            for (const e of found) r.push([{ kind: "app", e: e }])
            r.push([{ kind: "search" }])
            return r
        }
        const r = []
        if (pins.length) r.push(pins.map(e => ({ kind: "app", e: e })))
        if (frequent.length) r.push(frequent.map(e => ({ kind: "app", e: e })))
        for (let i = 0; i < all.length; i += cols) r.push(all.slice(i, i + cols).map(e => ({ kind: "app", e: e })))
        return r
    }
    property int selR: 0
    property int selC: 0
    onRowsChanged: { selR = 0; selC = 0 }
    function isSel(r, c) { return selR === r && selC === c }
    function move(dr, dc) {
        if (!rows.length) return
        if (dc) {
            let c = selC + dc, r = selR
            if (c < 0 && r > 0) { r--; c = rows[r].length - 1 } else if (c >= rows[r].length && r < rows.length - 1) { r++; c = 0 }
            selR = r; selC = Math.max(0, Math.min(rows[r].length - 1, c))
        } else {
            selR = Math.max(0, Math.min(rows.length - 1, selR + dr))
            selC = Math.min(selC, rows[selR].length - 1)
        }
        ensureVisible()
    }
    function ensureVisible() {
        const it = flick.rowItem(selR)
        if (!it) return
        const p = it.mapToItem(flick.contentItem, 0, 0)
        if (p.y < flick.contentY) flick.contentY = Math.max(0, p.y - 8)
        else if (p.y + it.height > flick.contentY + flick.height) flick.contentY = p.y + it.height - flick.height + 8
    }

    // ------------------------------------------------------------------ actions
    // Meta seul peut arriver par deux chemins (KWin et kglobalaccel) : un seul appui compte
    property double lastToggle: 0
    function toggle() {
        const now = Date.now(); if (now - lastToggle < 300) return; lastToggle = now
        if (open) close(); else reveal()
    }
    function reveal() {
        ShellState.hideAll()
        field.text = ""; query = ""; selR = 0; selC = 0; flick.contentY = 0
        open = true; box.opacity = 0; fade.to = 1; fade.restart(); focusT.restart()
    }
    function close() { if (!open) return; open = false; fade.to = 0; fade.restart() }
    function activate(it) {
        if (!it) return
        if (it.kind === "app") { close(); ShellState.openApp(it.e.id, it.e.id) }
        else if (it.kind === "calc") { Quickshell.execDetached(["wl-copy", calc]); close() }
        else if (it.kind === "search") searchEverywhere()
    }
    function searchEverywhere() {
        const q = query.trim()
        close()
        ShellState.quiet("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.query " + "'" + q.replace(/'/g, "'\\''") + "'" + " || krunner")
    }
    Connections { target: Bridge; function onLauncherRequested() { ln.toggle() } }
    Connections { target: ShellState; function onHideAllRequested() { ln.close() } }

    NumberAnimation { id: fade; target: box; property: "opacity"; duration: Motion.fast; easing.type: Easing.OutCubic }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    // ------------------------------------------------------------------ dessin
    Rectangle { anchors.fill: parent; color: Qt.rgba(Qt.color(ln.t.bg).r, Qt.color(ln.t.bg).g, Qt.color(ln.t.bg).b, 0.45); opacity: box.opacity
        MouseArea { anchors.fill: parent; onClicked: ln.close() } }
    BackgroundEffect.blurRegion: Region { item: ln.open ? box : null }
    SoftShadow { target: box; lift: 2.5 }

    // tuile d'un logiciel (grille) ou ligne (résultats)
    component AppTile: Item {
        id: at
        property var e
        property int r
        property int c
        readonly property bool sel: ln.isSel(r, c)
        width: (flick.width) / ln.cols; height: 104
        Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 16
            color: at.sel ? Qt.tint(Theme.solid, Qt.rgba(Qt.color(Theme.acc).r, Qt.color(Theme.acc).g, Qt.color(Theme.acc).b, 0.16)) : (tma.containsMouse ? ln.t.tl : "transparent") }
        Image {
            anchors.horizontalCenter: parent.horizontalCenter; y: 14
            width: 48; height: 48; sourceSize.width: 96; sourceSize.height: 96
            fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
            cache: false   // icônes à la couleur d'accent : toujours celles de l'ambiance en cours
            source: at.e ? Quickshell.iconPath(at.e.icon || "application-x-executable", "application-x-executable") : ""
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 68; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.WordWrap; lineHeight: 0.9
            text: at.e ? at.e.name : ""; color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 12 }
        Icon { visible: at.e && ln.isPinned(at.e); x: parent.width - 22; y: 8; name: "pin"; size: 12; color: Theme.acc }
        MouseArea { id: tma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (m) => { if (m.button === Qt.RightButton) ln.togglePin(at.e); else ln.activate({ kind: "app", e: at.e }) } }
    }
    component Section: Text {
        color: ln.t.mu; font.family: ln.t.fontBody; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 0.8
        leftPadding: 8; topPadding: 6; bottomPadding: 2
    }

    Rectangle {
        id: box
        width: Math.min(ln.width - 120, 820); height: Math.min(ln.height - 180, 640)
        anchors.centerIn: parent
        radius: Math.min(ln.t.radius, 26); color: Theme.solid
        MouseArea { anchors.fill: parent }
        Rectangle {
            id: search
            x: 22; y: 20; width: parent.width - 44; height: 48; radius: 24; color: ln.t.tl
            Icon { x: 18; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 18; color: Theme.acc }
            TextInput {
                id: field
                x: 48; width: parent.width - 64; anchors.verticalCenter: parent.verticalCenter
                color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 16; clip: true; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: ln.t.af
                onTextChanged: ln.query = text
                Keys.onEscapePressed: ln.close()
                Keys.onReturnPressed: ln.activate(ln.rows.length ? ln.rows[ln.selR][ln.selC] : null)
                Keys.onEnterPressed: ln.activate(ln.rows.length ? ln.rows[ln.selR][ln.selC] : null)
                Keys.onUpPressed: ln.move(-1, 0)
                Keys.onDownPressed: ln.move(1, 0)
                Keys.onLeftPressed: (k) => { if (ln.query.trim() || cursorPosition === 0) ln.move(0, -1); else k.accepted = false }
                Keys.onRightPressed: (k) => { if (!ln.query.trim()) ln.move(0, 1); else k.accepted = false }
                Keys.onTabPressed: ln.move(0, 1)
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter
                    text: Config.tr("Logiciel, calcul, ou n'importe quoi…", "App, calculation, or anything…"); color: ln.t.mu; font: parent.font }
            }
        }

        Flickable {
            id: flick
            x: 16; y: search.y + search.height + 12; width: parent.width - 32; height: parent.height - y - 14
            clip: true; boundsBehavior: Flickable.StopAtBounds
            contentHeight: content.height
            function rowItem(r) {
                const ch = content.children
                for (let i = 0; i < ch.length; i++) if (ch[i].visible && ch[i].rowIndex === r) return ch[i]
                return null
            }
            Behavior on contentY { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            Column {
                id: content
                width: flick.width

                // ---------------- vide : épinglés, plus utilisés, tous
                Section { visible: !ln.query.trim(); text: (ln.pins.length ? Config.tr("ÉPINGLÉS", "PINNED") : Config.tr("ÉPINGLÉS · clic droit sur un logiciel pour l'épingler ici", "PINNED · right-click an app to pin it here")) }
                Row {
                    id: pinRow
                    visible: !ln.query.trim() && ln.pins.length > 0
                    readonly property int rowIndex: 0
                    Repeater { model: pinRow.visible ? ln.pins : []
                        delegate: AppTile { required property var modelData; required property int index; e: modelData; r: 0; c: index } }
                }
                Section { visible: !ln.query.trim() && ln.frequent.length > 0; text: Config.tr("LES PLUS UTILISÉS", "MOST USED") }
                Row {
                    id: freqRow
                    visible: !ln.query.trim() && ln.frequent.length > 0
                    readonly property int r: ln.pins.length ? 1 : 0
                    readonly property int rowIndex: r
                    Repeater { model: freqRow.visible ? ln.frequent : []
                        delegate: AppTile { required property var modelData; required property int index; e: modelData; r: freqRow.r; c: index } }
                }
                Section { visible: !ln.query.trim(); text: Config.tr("TOUS LES LOGICIELS", "ALL APPS") }
                Repeater {
                    model: ln.query.trim() ? 0 : Math.ceil(ln.all.length / ln.cols)
                    delegate: Row {
                        id: gr
                        required property int index
                        readonly property int r: index + (ln.pins.length ? 1 : 0) + (ln.frequent.length ? 1 : 0)
                        readonly property int rowIndex: r
                        Repeater { model: ln.all.slice(gr.index * ln.cols, gr.index * ln.cols + ln.cols)
                            delegate: AppTile { required property var modelData; required property int index; e: modelData; r: gr.r; c: index } }
                    }
                }

                // ---------------- recherche : une ligne par résultat
                Repeater {
                    model: ln.query.trim() ? ln.rows : []
                    delegate: Rectangle {
                        id: rl
                        required property var modelData
                        required property int index
                        readonly property var it: modelData[0]
                        readonly property bool sel: ln.isSel(index, 0)
                        readonly property int rowIndex: index
                        width: content.width; height: 52; radius: 14
                        color: sel ? Qt.tint(Theme.solid, Qt.rgba(Qt.color(Theme.acc).r, Qt.color(Theme.acc).g, Qt.color(Theme.acc).b, 0.16)) : (rma.containsMouse ? ln.t.tl : "transparent")
                        Item { x: 12; width: 32; height: 32; anchors.verticalCenter: parent.verticalCenter
                            Image { anchors.fill: parent; visible: rl.it.kind === "app"; cache: false; sourceSize.width: 64; sourceSize.height: 64; smooth: true; mipmap: true
                                source: rl.it.kind === "app" ? Quickshell.iconPath(rl.it.e.icon || "application-x-executable", "application-x-executable") : "" }
                            Icon { anchors.centerIn: parent; visible: rl.it.kind !== "app"; size: 18; color: Theme.acc
                                name: rl.it.kind === "calc" ? "calc" : "globe" } }
                        Column { x: 56; width: parent.width - 150; anchors.verticalCenter: parent.verticalCenter
                            Text { width: parent.width; elide: Text.ElideRight; color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold
                                text: rl.it.kind === "app" ? rl.it.e.name : rl.it.kind === "calc" ? "= " + ln.calc : Config.tr("Chercher « ", "Search \"") + ln.query.trim() + Config.tr(" » partout", "\" everywhere") }
                            Text { width: parent.width; elide: Text.ElideRight; color: ln.t.mu; font.family: ln.t.fontBody; font.pixelSize: 11
                                text: rl.it.kind === "app" ? (rl.it.e.genericName || rl.it.e.comment || "") : rl.it.kind === "calc" ? Config.tr("Entrée : copier le résultat", "Enter: copy the result") : Config.tr("fichiers, réglages, web… (KRunner)", "files, settings, web… (KRunner)") } }
                        Text { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                            visible: rl.sel; text: "↵"; color: ln.t.mu; font.pixelSize: 15 }
                        Icon { visible: rl.it.kind === "app" && ln.isPinned(rl.it.e) && !rl.sel; anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; name: "pin"; size: 12; color: Theme.acc }
                        MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: (m) => { if (m.button === Qt.RightButton) { if (rl.it.kind === "app") ln.togglePin(rl.it.e) } else ln.activate(rl.it) } }
                    }
                }
            }
        }
    }
}
