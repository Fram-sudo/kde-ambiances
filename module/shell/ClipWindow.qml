// Presse-papiers (Meta+V) : ce que tu as copié, en cartes. On voit l'image, la couleur, le code, et d'où ça vient.
// En haut, les épinglés avec leur nom. Entrée ou double-clic copie, Espace coche (les textes cochés se copient
// ensemble), Tab change de filtre, Ctrl+E modifie avant de copier, Ctrl+P épingle, Suppr retire.
// Un mot de passe signalé par son appli reste caché et s'efface tout seul (voir clip_store dans ambiance-helper).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "components"

PanelWindow {
    id: cw
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-clip"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    property bool open: false
    visible: open || box.opacity > 0.01

    readonly property bool alive: open || box.opacity > 0.01
    readonly property var t: Theme.t
    readonly property int cols: 4
    property var items: []
    property bool loaded: false
    property string query: ""
    property int filter: 0
    readonly property var kinds: [["spark", "Tout", "All", x => true], ["note", "Textes", "Text", x => x.kind === "text" || x.kind === "mail"], ["globe", "Liens", "Links", x => x.kind === "link"], ["image", "Images", "Images", x => x.kind === "image"],
        ["code", "Code", "Code", x => x.kind === "code"], ["palette", "Couleurs", "Colours", x => x.kind === "color"], ["folder", "Fichiers", "Files", x => x.kind === "file"]]

    // ------------------------------------------------------------------ données
    component Ask: Process { property var done: null; stdout: StdioCollector { onStreamFinished: { let o = null; try { o = JSON.parse(text) } catch (e) {} if (o && done) done(o) } } }
    function cmd(p, args) { p.command = [ShellState.bin + "ambiance-helper"].concat(args); p.running = true }
    Ask { id: list; done: o => { const k = cw.cur ? cw.cur.id : "", y = lv.contentY; cw.items = o.map(cw.describe); cw.loaded = true
        if (cw.fresh) { cw.fresh = false; cw.first() } else { const i = cw.shown.findIndex(x => x.id === k); cw.sel = Math.max(0, i >= 0 ? i : Math.min(cw.sel, cw.shown.length - 1)); lv.contentY = Math.min(y, Math.max(0, lv.contentHeight - lv.height)) } } }
    Ask { id: act; onExited: if (cw.open) cw.reload() }      // épingler, nommer, retirer : on relit la liste après
    Ask { id: full; done: o => { if (cw.cur && o.id === cw.cur.id) { cw.detail = o; if (cw.mode === "edit" && edit.text === cw.cur.text) edit.text = o.text } } }
    Ask { id: save; done: o => { cw.saved = o.ok ? 1 : 2; savedT.restart() } }
    Ask { id: phoneAsk; done: o => cw.phone = !!o.connected }
    property bool phone: false
    property bool fresh: false      // on vient d'ouvrir : on se place sur la dernière chose copiée
    property var detail: null       // texte entier de l'entrée choisie
    property int saved: 0           // image enregistrée : 1 oui, 2 raté
    Timer { id: savedT; interval: 2200; onTriggered: cw.saved = 0 }
    function reload() { cmd(list, ["clip-list"]) }
    // heures : relues chaque seconde tant qu'un mot de passe attend, sinon chaque minute
    property double now: Date.now()
    readonly property bool secrets: items.some(x => x.sec)
    Timer { interval: cw.secrets ? 1000 : 60000; repeat: true; running: cw.open; onTriggered: { cw.now = Date.now(); if (cw.items.some(x => x.sec && x.until <= cw.now)) cw.items = cw.items.filter(x => !x.sec || x.until > cw.now) } }

    // ce que c'est, et comment le montrer
    function size(n) { const f = Config.fr; return n > 1048576 ? (n / 1048576).toFixed(1).replace(".", f ? "," : ".") + (f ? " Mo" : " MB") : Math.max(1, Math.round(n / 1024)) + (f ? " Ko" : " KB") }
    function describe(o) {
        const T = Config.tr
        o = Object.assign({ from: (e => e ? e.name : "")(cw.entry(o.app)) }, o)
        if (o.sec) return Object.assign({ kind: "secret", icon: "key", name: "••••••••••••", sub: T("Mot de passe", "Password"), until: Date.now() + o.left * 1000 }, o)
        if (o.img) return Object.assign({ kind: "image", icon: "image", name: T("Image", "Image") + (o.w ? " " + o.w + " × " + o.h : ""), sub: String(o.ext || "").toUpperCase().replace("JPEG", "JPG") + ", " + size(o.size) }, o)
        const x = String(o.text || ""), one = x.indexOf(" ") < 0
        let k = "text", icon = "note", name = x, sub = T("Texte", "Text")
        if (one && /^https?:\/\/\S+$/i.test(x)) { k = "link"; icon = "globe"; name = x.replace(/^https?:\/\/(www\.)?/i, "").replace(/\/$/, ""); sub = T("Lien", "Link") }
        else if (/^#([0-9a-f]{3}|[0-9a-f]{6})$/i.test(x)) { k = "color"; icon = "palette"; name = x.toUpperCase(); const c = Qt.color(x); sub = "rgb(" + [c.r, c.g, c.b].map(v => Math.round(v * 255)).join(", ") + ")" }
        else if (one && /^[\w.+-]+@[\w-]+(\.[\w-]+)+$/.test(x)) { k = "mail"; icon = "note"; sub = T("Adresse mail", "Email address") }
        else if (/^(file:\/\/\/|~\/|\/(home|usr|etc|opt|mnt|run|media|var|tmp)\/)/.test(x) && !/ (\/|file:|-)/.test(x)) { k = "file"; icon = "folder"; const p = pathOf(x); name = p.replace(/\/$/, "").split("/").pop(); sub = p.replace(Quickshell.env("HOME"), "~") }
        else if (/^(\$ |sudo |git |cd |ls |npm |pip3? |pacman |paru |yay |docker |ssh |systemctl |journalctl |ambiance |curl |python3? |mkdir |rm |cp |mv |cat |grep |chmod )/.test(x) || /(=>|\);|[{;] |&& | \| )/.test(x)) { k = "code"; icon = "term"; sub = T("Commande ou code", "Command or code") }
        return Object.assign({ kind: k, icon: icon, name: name, sub: sub }, o)
    }
    function pathOf(x) { let p = x.replace(/^file:\/\//, ""); if (p !== x) { try { p = decodeURIComponent(p) } catch (e) {} } return p.replace(/^~/, Quickshell.env("HOME")) }

    function nrm(s) { return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    // il y a combien de temps
    function days(ts) { return Math.floor((new Date(now).setHours(23, 59, 59, 999) - ts) / 86400000) }
    function ago(ts) {
        if (!ts) return ""
        const T = Config.tr, m = Math.floor((now - ts) / 60000), h = Qt.formatTime(new Date(ts), Config.use12h ? "h:mm AP" : "HH:mm"), d = days(ts)
        return m < 1 ? T("à l'instant", "just now") : m < 60 ? T("il y a " + m + " min", m + " min ago") : d < 1 ? h : d < 2 ? T("hier, ", "yesterday, ") + h : new Date(ts).toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "d MMM") + ", " + h
    }
    function entry(app) { return app ? DesktopEntries.byId(app) || DesktopEntries.heuristicLookup(app) : null }

    readonly property var shown: {
        const q = nrm(query.trim()), f = kinds[filter][3]
        return items.filter(x => f(x) && (!q || (!x.sec && nrm((x.text || "") + " " + (x.label || "") + " " + x.name + " " + x.sub + " " + x.from).indexOf(q) >= 0)))
    }
    readonly property int nPin: shown.filter(x => x.pin).length
    // rangées : { sec } = titre, { pins } ou { cards } = éléments, i = numéro du premier
    readonly property var rows: {
        const r = [], cut = (l, n, k, i) => { for (let a = 0; a < l.length; a += n) r.push({ [k]: l.slice(a, a + n), i: i + a }) }
        if (nPin) { r.push({ sec: Config.tr("Toujours sous la main", "Always at hand") }); cut(shown.slice(0, nPin), 3, "pins", 0) }
        const old = shown.slice(nPin), day = x => x.t ? Math.min(2, days(x.t)) : 2, names = [Config.tr("Aujourd'hui", "Today"), Config.tr("Hier", "Yesterday"), Config.tr("Plus ancien", "Older")]
        let i = nPin, a = 0
        while (a < old.length) { const d = day(old[a]); let b = a; while (b < old.length && (day(old[b]) === d || old[b].sec)) b++; r.push({ sec: names[Math.max(0, d)] }); cut(old.slice(a, b), cols, "cards", i + a); a = b }
        return r
    }
    property int sel: 0
    readonly property var cur: shown[sel] || null
    readonly property string curId: cur ? cur.id : ""
    onCurIdChanged: { detail = null; saved = 0; seen = false; if (mode) leaveMode(); if (cur && !cur.img && !cur.sec) fullT.restart() }
    onShownChanged: if (sel >= shown.length) sel = Math.max(0, shown.length - 1)
    Timer { id: fullT; interval: 90; onTriggered: { if (!cw.cur || cw.cur.img) return; if (full.running) { restart(); return } cw.cmd(full, ["clip-full", cw.cur.id]) } }
    property bool seen: false       // mot de passe montré
    function first() { sel = nPin < shown.length ? nPin : 0; lv.positionViewAtBeginning() }
    function rowOf(i) { return rows.findIndex(r => !r.sec && i >= r.i && i < r.i + (r.pins || r.cards).length) }
    function reveal(i) { const r = rowOf(i); if (r < 0) return; if (r <= 1) lv.positionViewAtBeginning(); else lv.positionViewAtIndex(rows[r - 1] && rows[r - 1].sec ? r - 1 : r, ListView.Contain); lv.positionViewAtIndex(r, ListView.Contain) }
    function move(dr, dc) {
        if (!shown.length) return
        if (dc) sel = Math.max(0, Math.min(shown.length - 1, sel + dc))
        else { let r = rowOf(sel); const from = rows[r], c = sel - from.i, wide = from.pins ? 3 : cols
            do r += dr; while (rows[r] && rows[r].sec)
            if (!rows[r]) return
            const l = rows[r].pins || rows[r].cards, w = rows[r].pins ? 3 : cols
            sel = rows[r].i + Math.min(l.length - 1, w === wide ? c : Math.floor((c + 0.5) / wide * w)) }
        reveal(sel)
    }
    function setFilter(i) { filter = (i + kinds.length) % kinds.length; picks = []; first(); field.forceActiveFocus() }

    // ------------------------------------------------------------------ actions
    Connections { target: ShellState; function onHideAllRequested() { cw.open = false } }
    function toggle() {
        if (open) { open = false; return }
        ShellState.hideAll()
        field.text = ""; query = ""; filter = 0; picks = []; mode = ""; seen = false; confirmWipe = false; fresh = true; detail = null; now = Date.now()
        first(); reload(); cmd(phoneAsk, ["phone"])
        open = true; focusT.restart()
    }
    function sh(p) { return "'" + String(p).replace(/'/g, "'\\''") + "'" }
    function copyText(x) { Quickshell.execDetached(["wl-copy", "--", x]); open = false }
    function pick(it) { if (!it) return; Quickshell.execDetached([ShellState.bin + "ambiance-helper", "clip-copy", String(it.id)]); open = false }
    function pin(it) { if (it && !it.sec && !act.running) cmd(act, ["clip-pin", String(it.id)]) }
    function remove(it) { if (!it || act.running) return; picks = picks.filter(x => x !== it.id); items = items.filter(x => x.id !== it.id); cmd(act, ["clip-del", String(it.id)]) }
    function run(c) { open = false; ShellState.openCmd(c) }
    // cocher plusieurs textes : ils se copient l'un sous l'autre, dans l'ordre
    property var picks: []
    function canCheck(it) { return !!it && !it.img && !it.sec }
    function check(it) { if (!canCheck(it)) return; picks = picks.indexOf(it.id) >= 0 ? picks.filter(x => x !== it.id) : picks.concat([it.id]) }
    readonly property bool many: picks.length > 1
    function copy() { if (many) { Quickshell.execDetached([ShellState.bin + "ambiance-helper", "clip-join"].concat(picks.map(String))); open = false } else pick(cur) }
    // sous la grille : les actions, ou un champ (« edit » : modifier avant de copier, « name » : nommer un épinglé)
    property string mode: ""
    function startEdit() { if (!cur || cur.img || cur.sec) return; edit.text = whole(cur); mode = "edit"; edit.forceActiveFocus(); edit.cursorPosition = edit.length; reveal(sel) }
    function startName() { if (!cur || !cur.pin) return; nameF.text = cur.label || ""; mode = "name"; nameF.forceActiveFocus(); nameF.selectAll() }
    function leaveMode() { mode = ""; field.forceActiveFocus() }
    function whole(it) { return detail && detail.id === it.id ? detail.text : it.text || "" }
    property bool confirmWipe: false
    Timer { id: wipeT; interval: 3000; onTriggered: cw.confirmWipe = false }
    function wipe() {       // les épinglés restent
        if (!confirmWipe) { confirmWipe = true; wipeT.restart(); return }
        if (act.running) return
        confirmWipe = false; wipeT.stop(); items = items.filter(x => x.pin); cmd(act, ["clip-wipe"])
    }
    // ce qu'on peut en faire : [icône, texte, action]
    readonly property var doable: {
        const it = cur, T = Config.tr
        if (!it) return []
        const r = [], x = (it.text || ""), text = () => whole(it).trim()
        if (it.sec) return [[seen ? "eyeoff" : "eye", seen ? T("Cacher", "Hide") : T("Voir", "Show"), () => { seen = !seen; if (seen && !detail) cmd(full, ["clip-full", it.id]) }]]
        if (!it.img) r.push(["edit", T("Modifier", "Edit"), startEdit])
        if (it.kind === "link") r.push(["globe", T("Ouvrir", "Open"), () => run("xdg-open " + sh(text()))])
        else if (it.kind === "mail") r.push(["send", T("Écrire", "Write"), () => run("xdg-open " + sh("mailto:" + x))])
        else if (it.kind === "file") { r.push(["playi", T("Ouvrir", "Open"), () => run("xdg-open " + sh(pathOf(text())))]); r.push(["folder", T("Montrer le dossier", "Show in folder"), () => run("dolphin --select " + sh(pathOf(text())))]) }
        else if (it.kind === "color") r.push(["palette", T("En rgb", "As rgb"), () => copyText(it.sub)])
        else if (it.kind === "code" && detail && detail.id === it.id && detail.lines < 2)      // écrite dans Konsole, à valider avec Entrée
            r.push(["term", T("Dans un terminal", "In a terminal"), () => { open = false; Quickshell.execDetached(["konsole", "-e", "bash", "-c", "read -e -r -p '$ ' -i \"$1\" c; s=${SHELL:-bash}; \"$s\" -ic \"$c\"; exec \"$s\"", "bash", text().replace(/^\$ /, "")]) }])
        else if (it.kind === "image") {
            r.push(["eye", T("En grand", "Full size"), () => run("xdg-open " + sh(it.path))])
            r.push(["edit", T("Annoter", "Annotate"), () => { open = false; cmd(annot, ["clip-save", it.id]) }])
            r.push([saved === 1 ? "check" : "download", saved === 1 ? T("Enregistrée", "Saved") : saved === 2 ? T("Raté", "Failed") : T("Dans Images", "To Pictures"), () => { if (!save.running) cmd(save, ["clip-save", it.id]) }]) }
        else if (it.kind === "text" && x.length < 120) r.push(["search", T("Chercher", "Search"), () => run("xdg-open " + sh("https://duckduckgo.com/?q=" + encodeURIComponent(x)))])
        if (phone) r.push(["phone", T("Au téléphone", "To phone"), () => { Quickshell.execDetached([ShellState.bin + "ambiance-helper", "phone-send", "clip", String(it.id)]); open = false }])
        return r
    }
    Ask { id: annot; done: o => { if (o.ok) ShellState.annotate(o.path) } }
    readonly property var aside: {
        const it = cur, T = Config.tr, r = []
        if (!it) return r
        if (it.pin && !it.img) r.push(["note", it.label ? T("Renommer", "Rename") : T("Nommer", "Name it"), startName])
        if (!it.sec) r.push(["pin", it.pin ? T("Détacher", "Unpin") : T("Épingler", "Pin"), () => pin(it)])
        r.push(["trash", T("Retirer", "Remove"), () => remove(it)])
        return r
    }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    // ------------------------------------------------------------------ dessin
    MouseArea { anchors.fill: parent; onClicked: cw.open = false }
    BackgroundEffect.blurRegion: Region { x: cw.open && Config.glass ? box.x : 0; y: cw.open && Config.glass ? box.y : 0; width: cw.open && Config.glass ? box.width : 0; height: cw.open && Config.glass ? box.height : 0; radius: box.radius }

    component Txt: Text { color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
    component Key: Rectangle { property alias text: kt.text; width: Math.max(26, kt.implicitWidth + 16); height: 24; radius: 8; color: cw.t.surf; Txt { id: kt; anchors.centerIn: parent; font.pixelSize: 12; font.weight: Font.Bold; color: cw.t.mu } }
    component Btn: Rectangle { id: bt; property string icon: ""; property string text: ""; property bool strong: false; signal clicked()
        width: br.width + 28; height: 40; radius: 15; color: strong ? Theme.acc : bm.containsMouse ? cw.t.btnH : cw.t.btn; opacity: strong && bm.containsMouse ? 0.9 : 1
        Bord { tone: bt.strong ? "accent" : "face" }
        Row { id: br; anchors.centerIn: parent; spacing: 8
            Icon { visible: bt.icon !== ""; name: bt.icon || "circle"; size: 15; color: bt.strong ? cw.t.af : cw.t.at; anchors.verticalCenter: parent.verticalCenter }
            Txt { text: bt.text; font.pixelSize: 13; font.weight: Font.Bold; color: bt.strong ? cw.t.af : cw.t.tx; anchors.verticalCenter: parent.verticalCenter } }
        MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bt.clicked() } }
    // la coche : un rond vide au survol, le numéro d'ordre une fois cochée
    component Tick: Rectangle { id: tk; property var it; property bool show: false; property color ink: cw.t.mu
        readonly property int n: it ? cw.picks.indexOf(it.id) : -1
        visible: cw.canCheck(it) && (n >= 0 || show); width: 22; height: 22; radius: 11; color: n >= 0 ? Theme.acc : "transparent"; border.width: n >= 0 ? 0 : 2; border.color: ink
        Txt { visible: tk.n >= 0; anchors.centerIn: parent; text: tk.n + 1; font.pixelSize: 12; font.weight: Font.ExtraBold; color: cw.t.af }
        MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: cw.check(tk.it) } }

    component PinCard: Rectangle { id: pc; property var it; property int n; readonly property bool on: cw.sel === n
        height: 62; radius: cw.t.radiusTile; color: on ? cw.t.soft : pm.containsMouse ? cw.t.btnH : cw.t.btn; border.width: on ? 2 : 0; border.color: Theme.acc
        Bord { on: !pc.on }
        MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: (m) => { cw.sel = pc.n; if (m.modifiers & Qt.ControlModifier) cw.check(pc.it) } onDoubleClicked: cw.pick(pc.it) }
        Icon { visible: !pt.ready; x: 15; anchors.verticalCenter: parent.verticalCenter; name: "pin"; size: 17; color: cw.t.at }
        RoundArt { id: pt; visible: ready; x: 8; anchors.verticalCenter: parent.verticalCenter; width: 58; height: 46; radius: 10; source: pc.it.img ? "file://" + pc.it.path : "" }
        Column { x: pt.ready ? 78 : 45; width: parent.width - x - 40; anchors.verticalCenter: parent.verticalCenter; spacing: 1
            Txt { width: parent.width; maximumLineCount: 1; text: pc.it.label || pc.it.name; font.weight: Font.Bold }
            Txt { width: parent.width; maximumLineCount: 1; text: pc.it.label && !pc.it.img ? pc.it.text : pc.it.sub; font.pixelSize: 12; color: cw.t.mu } }
        Tick { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; it: pc.it; show: pc.on || pm.containsMouse } }

    component Card: Rectangle { id: cd; property var it; property int n; readonly property bool on: cw.sel === n
        readonly property bool pic: it.kind === "image" && art.ready
        readonly property var e: cw.entry(it.app)
        height: 168; radius: Theme.rc; color: on ? cw.t.soft : cm.containsMouse ? cw.t.btnH : cw.t.carte
        Bord { on: !cd.on; tone: "info" }
        RoundArt { id: art; anchors.fill: parent; radius: cd.radius; source: cd.it.img ? "file://" + cd.it.path : "" }
        Rectangle { visible: cd.pic; width: parent.width; height: 74; topLeftRadius: cd.radius; topRightRadius: cd.radius; gradient: Gradient { GradientStop { position: 0; color: "#9a000000" } GradientStop { position: 1; color: "transparent" } } }
        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: (m) => { cw.sel = cd.n; if (m.modifiers & Qt.ControlModifier) cw.check(cd.it) } onDoubleClicked: cw.pick(cd.it) }
        Row { x: 14; y: 12; height: 20; spacing: 7
            Image { visible: !!cd.e; width: 18; height: 18; sourceSize: Qt.size(36, 36); anchors.verticalCenter: parent.verticalCenter; source: cd.e ? Quickshell.iconPath(cd.e.icon || "application-x-executable", "application-x-executable") : ""; smooth: true; mipmap: true }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: cw.ago(cd.it.t) || cd.it.sub; font.pixelSize: 12; font.weight: Font.DemiBold; color: cd.pic ? "white" : cw.t.mu } }
        Tick { anchors.right: parent.right; anchors.rightMargin: 11; y: 11; it: cd.it; show: cd.on || cm.containsMouse }
        Item { x: 14; y: 40; width: parent.width - 28; height: parent.height - 54; visible: !cd.pic
            Txt { visible: cd.it.kind === "text" || cd.it.kind === "code"; anchors.fill: parent; wrapMode: Text.Wrap; text: cd.it.text || ""; font.family: cd.it.kind === "code" ? "monospace" : cw.t.fontBody; font.pixelSize: cd.it.kind === "code" ? 12 : 14; lineHeight: 1.12; font.weight: Font.Medium }
            Rectangle { visible: cd.it.kind === "color"; width: parent.width; height: 68; radius: 11; color: visible ? cd.it.text : "transparent"; border.width: 1; border.color: cw.t.track }
            Rectangle { visible: ["link", "file", "mail", "secret", "image"].indexOf(cd.it.kind) >= 0; anchors.bottom: names.top; anchors.bottomMargin: 8; width: 42; height: 42; radius: 12; color: cw.t.track; Icon { anchors.centerIn: parent; name: cd.it.icon; size: 20; color: cw.t.at } }
            Column { id: names; visible: cd.it.kind !== "text" && cd.it.kind !== "code"; anchors.bottom: parent.bottom; width: parent.width; spacing: 1
                readonly property bool open: cd.it.kind === "secret" && cd.on && cw.seen && !!cw.detail
                Txt { width: parent.width; maximumLineCount: names.open ? 2 : 1; wrapMode: names.open ? Text.WrapAnywhere : Text.NoWrap; text: names.open ? cw.detail.text : cd.it.name; font.family: names.open ? "monospace" : cw.t.fontBody; font.weight: Font.Bold }
                Txt { width: parent.width; maximumLineCount: 1; font.pixelSize: 12; color: cw.t.mu; elide: cd.it.kind === "file" ? Text.ElideMiddle : Text.ElideRight
                    text: cd.it.kind === "secret" ? Config.tr("S'efface dans ", "Gone in ") + cw.left(cd.it.until) : cd.it.sub } } }
        Rectangle { visible: cd.on; anchors.fill: parent; radius: cd.radius; color: "transparent"; border.width: 2.5; border.color: Theme.acc } }
    function left(u) { const s = Math.max(0, Math.round((u - now) / 1000)); return s >= 60 ? Math.floor(s / 60) + " min " + String(s % 60).padStart(2, "0") : s + " s" }

    Glass {
        id: box
        width: Math.min(cw.width - 80, 1120); height: Math.min(cw.height - 170, 690)
        x: (parent.width - width) / 2; y: Math.max(70, (parent.height - height) * 0.32); radius: Math.min(cw.t.radius + 4, 30)
        opacity: cw.open ? 1 : 0; scale: cw.open ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
        MouseArea { anchors.fill: parent }

        Item { id: head; width: parent.width; height: 74
            Icon { x: 26; anchors.verticalCenter: parent.verticalCenter; name: "clip"; size: 25; color: cw.t.at }
            TextInput {
                id: field
                x: 68; width: parent.width - 180; anchors.verticalCenter: parent.verticalCenter
                color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 23; font.weight: Font.Medium; clip: true; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: cw.t.af
                onTextChanged: { cw.query = text; if (text) { cw.sel = 0; lv.positionViewAtBeginning() } else cw.first() }
                Keys.onEscapePressed: { if (cw.picks.length) cw.picks = []; else cw.open = false }
                Keys.onReturnPressed: cw.copy()
                Keys.onEnterPressed: cw.copy()
                Keys.onUpPressed: cw.move(-1, 0)
                Keys.onDownPressed: cw.move(1, 0)
                Keys.onLeftPressed: (k) => { if (text) k.accepted = false; else cw.move(0, -1) }
                Keys.onRightPressed: (k) => { if (text) k.accepted = false; else cw.move(0, 1) }
                Keys.onSpacePressed: (k) => { if (text) k.accepted = false; else cw.check(cw.cur) }
                Keys.onTabPressed: cw.setFilter(cw.filter + 1)
                Keys.onBacktabPressed: cw.setFilter(cw.filter - 1)
                Keys.onDeletePressed: (k) => { if (cursorPosition < text.length || selectedText) k.accepted = false; else cw.remove(cw.cur) }
                Keys.onPressed: (k) => { if (!(k.modifiers & Qt.ControlModifier)) return; if (k.key === Qt.Key_P) { cw.pin(cw.cur); k.accepted = true } else if (k.key === Qt.Key_E) { cw.startEdit(); k.accepted = true } }
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; width: parent.width; elide: Text.ElideRight
                    text: Config.tr("Chercher dans ce que tu as copié", "Search what you copied"); color: cw.t.mu; font: parent.font }
            }
            Key { anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter; text: "Meta + V" }
        }
        Row { id: chips; x: 22; y: head.height; spacing: 8
            Repeater { model: cw.kinds
                delegate: Rectangle { id: ch; required property var modelData; required property int index; readonly property bool on: cw.filter === index; width: cr.width + 28; height: 34; radius: 17; color: on ? Theme.acc : chm.containsMouse ? cw.t.btnH : cw.t.btn
                    Bord { tone: ch.on ? "accent" : "face" }
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Row { id: cr; anchors.centerIn: parent; spacing: 8
                        Icon { name: ch.modelData[0]; size: 15; color: ch.on ? cw.t.af : cw.t.tx; anchors.verticalCenter: parent.verticalCenter }
                        Txt { text: Config.fr ? ch.modelData[1] : ch.modelData[2]; font.pixelSize: 13; font.weight: Font.Bold; color: ch.on ? cw.t.af : cw.t.tx; anchors.verticalCenter: parent.verticalCenter } }
                    MouseArea { id: chm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cw.setFilter(ch.index) } } }
        }
        Rectangle {   // tout effacer : un clic arme, le deuxième (dans les 3 s) efface. Les épinglés restent
            visible: cw.items.some(x => !x.pin)
            anchors.right: parent.right; anchors.rightMargin: 22; y: chips.y; height: 34; radius: 17; width: wr.width + 28
            color: cw.confirmWipe ? "#dc2626" : wm.containsMouse ? cw.t.track : "transparent"
            Behavior on color { ColorAnimation { duration: Motion.fast } }
            Row { id: wr; anchors.centerIn: parent; spacing: 8
                Icon { name: "trash"; size: 14; color: cw.confirmWipe ? "white" : cw.t.mu; anchors.verticalCenter: parent.verticalCenter }
                Txt { text: cw.confirmWipe ? Config.tr("Clique encore pour confirmer", "Click again to confirm") : Config.tr("Tout effacer", "Clear all"); font.pixelSize: 13; font.weight: Font.Bold; color: cw.confirmWipe ? "white" : cw.t.mu; anchors.verticalCenter: parent.verticalCenter } }
            MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { cw.wipe(); field.forceActiveFocus() } }
        }
        Rectangle { id: hr; y: chips.y + chips.height + 14; width: parent.width; height: 1; color: cw.t.track }

        ListView {
            id: lv
            x: 20; y: hr.y + 1; width: parent.width - 40; height: foot.y - y
            bottomMargin: 12; clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 500; spacing: 0
            model: cw.alive ? cw.rows : []
            delegate: Item {
                id: li
                required property var modelData
                width: lv.width; height: modelData.sec ? 36 : modelData.pins ? 72 : 178
                Txt { visible: !!li.modelData.sec; x: 8; anchors.bottom: parent.bottom; anchors.bottomMargin: 7; text: li.modelData.sec || ""; font.pixelSize: 12; font.weight: Font.Bold; color: cw.t.mu }
                Row { spacing: 10
                    Repeater { model: li.modelData.pins || []; delegate: PinCard { required property var modelData; required property int index; width: (li.width - 20) / 3; it: modelData; n: li.modelData.i + index } }
                    Repeater { model: li.modelData.cards || []; delegate: Card { required property var modelData; required property int index; width: (li.width - (cw.cols - 1) * 10) / cw.cols; it: modelData; n: li.modelData.i + index } } }
            }
        }
        ScrollHint { target: lv; barOut: 12; color: Theme.solid; accent: cw.t.acc }

        Column { visible: cw.loaded && !cw.shown.length; anchors.horizontalCenter: parent.horizontalCenter; y: hr.y + 130; spacing: 14
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 78; height: 78; radius: 24; color: cw.t.surf; Icon { anchors.centerIn: parent; name: cw.query ? "search" : cw.kinds[cw.filter][0] === "spark" ? "clip" : cw.kinds[cw.filter][0]; size: 34; color: cw.t.at } }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: cw.query ? Config.tr("Rien de copié qui ressemble à ça", "Nothing copied looks like that") : Config.tr("Rien ici pour l'instant", "Nothing here yet"); font.pixelSize: 16; font.weight: Font.Bold }
            Txt { visible: !cw.query; anchors.horizontalCenter: parent.horizontalCenter; text: Config.tr("Ce que tu copies arrive ici tout seul", "What you copy shows up here on its own"); color: cw.t.mu } }

        // ---- en bas : ce qu'on peut en faire
        Item { id: foot; anchors.bottom: parent.bottom; width: parent.width; height: cw.mode === "edit" ? 178 : 64
            Behavior on height { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic; onRunningChanged: if (!running && cw.mode === "edit") cw.reveal(cw.sel) } }
            clip: true
            Rectangle { width: parent.width; height: 1; color: cw.t.track }
            Row { visible: !cw.mode && !cw.many && !!cw.cur; x: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                Btn { strong: true; icon: "copy"; text: Config.tr("Copier", "Copy"); onClicked: cw.pick(cw.cur) }
                Repeater { model: cw.doable; delegate: Btn { required property var modelData; icon: modelData[0]; text: modelData[1]; onClicked: modelData[2]() } } }
            Row { visible: !cw.mode && !cw.many && !!cw.cur; anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                Repeater { model: cw.aside; delegate: Btn { required property var modelData; icon: modelData[0]; text: modelData[1]; onClicked: modelData[2]() } } }
            // plusieurs textes cochés
            Row { visible: !cw.mode && cw.many; x: 26; anchors.verticalCenter: parent.verticalCenter; spacing: 12
                Txt { text: cw.picks.length + Config.tr(" éléments", " items"); font.pixelSize: 15; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
                Txt { text: Config.tr("Collés l'un sous l'autre, dans l'ordre où tu les as cochés", "Pasted one below the other, in the order you ticked them"); font.pixelSize: 13; color: cw.t.mu; anchors.verticalCenter: parent.verticalCenter } }
            Row { visible: !cw.mode && cw.many; anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                Btn { icon: "x"; text: Config.tr("Tout décocher", "Untick all"); onClicked: { cw.picks = []; field.forceActiveFocus() } }
                Btn { strong: true; icon: "copy"; text: Config.tr("Copier ensemble", "Copy together"); onClicked: cw.copy() } }
            // modifier avant de copier
            Item { visible: cw.mode === "edit"; anchors.fill: parent
                Rectangle { x: 20; y: 12; width: parent.width - 40; height: 104; radius: cw.t.radiusTile; color: cw.t.surf; border.width: 2; border.color: Theme.acc
                    Flickable { id: ef; anchors.fill: parent; anchors.margins: 12; clip: true; contentHeight: edit.height; boundsBehavior: Flickable.StopAtBounds
                        TextEdit { id: edit; width: ef.width; color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 15; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: cw.t.af
                            onCursorRectangleChanged: { const r = cursorRectangle; if (r.y < ef.contentY) ef.contentY = r.y; else if (r.y + r.height > ef.contentY + ef.height) ef.contentY = r.y + r.height - ef.height }
                            Keys.onEscapePressed: cw.leaveMode()
                            Keys.onPressed: (k) => { if ((k.key === Qt.Key_Return || k.key === Qt.Key_Enter) && (k.modifiers & Qt.ControlModifier)) { k.accepted = true; cw.copyText(text) } } } } }
                Row { x: 20; y: 126; spacing: 8
                    Btn { text: Config.tr("Sur une ligne", "On one line"); onClicked: { edit.text = edit.text.replace(/\s*\n\s*/g, " ").trim(); edit.forceActiveFocus() } }
                    Btn { text: Config.tr("MAJUSCULES", "UPPERCASE"); onClicked: { edit.text = edit.text.toUpperCase(); edit.forceActiveFocus() } }
                    Btn { text: Config.tr("minuscules", "lowercase"); onClicked: { edit.text = edit.text.toLowerCase(); edit.forceActiveFocus() } } }
                Row { anchors.right: parent.right; anchors.rightMargin: 20; y: 126; spacing: 8
                    Btn { icon: "x"; text: Config.tr("Annuler", "Cancel"); onClicked: cw.leaveMode() }
                    Btn { strong: true; icon: "copy"; text: Config.tr("Copier le texte modifié", "Copy the edited text"); onClicked: cw.copyText(edit.text) } } }
            // donner un nom à un épinglé
            Item { visible: cw.mode === "name"; anchors.fill: parent
                Rectangle { x: 20; anchors.verticalCenter: parent.verticalCenter; width: 420; height: 42; radius: cw.t.radiusTile; color: cw.t.surf; border.width: 2; border.color: Theme.acc
                    TextInput { id: nameF; x: 14; width: parent.width - 28; anchors.verticalCenter: parent.verticalCenter; clip: true; maximumLength: 40; color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 15; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: cw.t.af
                        function ok() { const it = cw.cur, n = text.trim(); cw.leaveMode(); if (it && !act.running) cw.cmd(act, ["clip-name", String(it.id), n]) }
                        Keys.onEscapePressed: cw.leaveMode(); Keys.onReturnPressed: ok(); Keys.onEnterPressed: ok()
                        Txt { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Un nom, par exemple « Mon adresse »", "A name, like \"My address\""); font.pixelSize: 15; color: cw.t.mu } } }
                Row { x: 452; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                    Btn { strong: true; icon: "check"; text: Config.tr("Garder ce nom", "Keep this name"); onClicked: nameF.ok() }
                    Btn { icon: "x"; text: Config.tr("Annuler", "Cancel"); onClicked: cw.leaveMode() } } }
        }
    }
}
