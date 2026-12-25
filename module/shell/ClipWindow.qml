// Presse-papiers (Meta+V) : tout ce que tu as copié, dans la même fenêtre que la recherche.
// Filtres en haut, la liste à gauche, à droite l'aperçu et ce qu'on peut en faire selon ce que c'est
// (texte, commande, lien, adresse mail, fichier, couleur, image). Les épinglés restent toujours.
// Flèches pour choisir, Entrée pour copier, Tab pour le filtre, Ctrl+P pour épingler, Suppr pour retirer.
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

    readonly property var t: Theme.t
    property var items: []
    property bool loaded: false
    property string query: ""
    property int filter: 0          // 0 tout, 1 textes, 2 liens, 3 images, 4 épinglés

    // ------------------------------------------------------------------ données
    component Ask: Process { property var done: null; stdout: StdioCollector { onStreamFinished: { let o = null; try { o = JSON.parse(text) } catch (e) {} if (o && done) done(o) } } }
    function cmd(p, args) { p.command = [ShellState.bin + "ambiance-helper"].concat(args); p.running = true }
    Ask { id: list; done: o => { const k = cw.cur ? cw.cur.id : ""; cw.items = o.map(cw.describe); cw.loaded = true
        const i = k && !cw.fresh ? cw.shown.findIndex(x => x.id === k) : 0; cw.fresh = false; cw.sel = Math.max(0, i >= 0 ? i : Math.min(cw.sel, cw.shown.length - 1)) } }
    Ask { id: act; onExited: if (cw.open) cw.reload() }      // épingler, retirer : on relit la liste après
    Ask { id: full; done: o => { if (cw.cur && o.id === cw.cur.id) cw.detail = o } }
    Ask { id: save; done: o => { cw.saved = o.ok ? 1 : 2; savedT.restart() } }
    property bool fresh: false      // on vient d'ouvrir : la sélection part du haut
    property var detail: null       // texte entier de l'entrée choisie
    property int saved: 0           // image enregistrée : 1 oui, 2 raté
    Timer { id: savedT; interval: 2200; onTriggered: cw.saved = 0 }
    function reload() { cmd(list, ["clip-list"]) }

    // ce que c'est, et comment le montrer
    function size(n) { const f = Config.fr; return n > 1048576 ? (n / 1048576).toFixed(1).replace(".", f ? "," : ".") + (f ? " Mo" : " MB") : Math.max(1, Math.round(n / 1024)) + (f ? " Ko" : " KB") }
    function describe(o) {
        const T = Config.tr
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
    readonly property var shown: {
        const q = nrm(query.trim()), f = filter
        return items.filter(x => (f === 0 || (f === 1 && x.kind !== "image" && x.kind !== "link") || (f === 2 && x.kind === "link") || (f === 3 && x.kind === "image") || (f === 4 && x.pin))
            && (!q || nrm((x.text || "") + " " + x.name + " " + x.sub).indexOf(q) >= 0))
    }
    readonly property int nPin: shown.filter(x => x.pin).length
    property int sel: 0
    readonly property var cur: shown[sel] || null
    readonly property string curId: cur ? cur.id : ""
    onCurIdChanged: { detail = null; saved = 0; textFlick.contentY = 0; if (cur && !cur.img) fullT.restart() }
    onShownChanged: if (sel >= shown.length) sel = Math.max(0, shown.length - 1)
    Timer { id: fullT; interval: 90; onTriggered: { if (!cw.cur || cw.cur.img) return; if (full.running) { restart(); return } cw.cmd(full, ["clip-full", cw.cur.id]) } }
    function go(d) { sel = Math.max(0, Math.min(shown.length - 1, sel + d)); if (sel === 0) { lv.positionViewAtBeginning(); return }
        const y0 = lv.contentY; lv.positionViewAtIndex(sel, ListView.Contain)
        if (sel === shown.length - 1) lv.positionViewAtEnd(); else if (lv.contentY !== y0) lv.contentY += lv.contentY > y0 ? 26 : -26     // pas sous le fondu du bord
    }
    function setFilter(i) { filter = (i + 5) % 5; sel = 0; lv.positionViewAtBeginning(); field.forceActiveFocus() }

    // ------------------------------------------------------------------ actions
    Connections { target: ShellState; function onHideAllRequested() { cw.open = false } }
    function toggle() {
        if (open) { open = false; return }
        ShellState.hideAll()
        field.text = ""; query = ""; filter = 0; sel = 0; confirmWipe = false; fresh = true; detail = null
        lv.positionViewAtBeginning(); reload(); if (cur && !cur.img) fullT.restart()
        open = true; focusT.restart()
    }
    function sh(p) { return "'" + String(p).replace(/'/g, "'\\''") + "'" }
    function copyText(x) { Quickshell.execDetached(["wl-copy", "--", x]); open = false }
    function pick(it) { if (!it) return; Quickshell.execDetached([ShellState.bin + "ambiance-helper", "clip-copy", String(it.id)]); open = false }
    function pin(it) { if (it && !act.running) cmd(act, ["clip-pin", String(it.id)]) }
    function remove(it) { if (!it || act.running) return; items = items.filter(x => x.id !== it.id); cmd(act, ["clip-del", String(it.id)]) }
    function run(c) { open = false; ShellState.openCmd(c) }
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
        const r = [["copy", T("Copier", "Copy"), () => pick(it)]], x = it.text || ""
        const whole = () => detail && detail.id === it.id ? detail.text.trim() : x
        if (it.kind === "link") r.push(["globe", T("Ouvrir le lien", "Open link"), () => run("xdg-open " + sh(whole()))])
        else if (it.kind === "mail") r.push(["edit", T("Écrire un mail", "Write an email"), () => run("xdg-open " + sh("mailto:" + x))])
        else if (it.kind === "file") { r.push(["playi", T("Ouvrir", "Open"), () => run("xdg-open " + sh(pathOf(whole())))]); r.push(["folder", T("Montrer le dossier", "Show in folder"), () => run("dolphin --select " + sh(pathOf(whole())))]) }
        else if (it.kind === "color") r.push(["palette", T("Copier en rgb", "Copy as rgb"), () => copyText(it.sub)])
        else if (it.kind === "image") { r.push(["eye", T("Ouvrir en grand", "Open full size"), () => run("xdg-open " + sh(it.path))])
            r.push([saved === 1 ? "check" : "download", saved === 1 ? T("Enregistrée dans Images", "Saved to Pictures") : saved === 2 ? T("Ça n'a pas marché", "That didn't work") : T("Enregistrer dans Images", "Save to Pictures"), () => { if (!save.running) cmd(save, ["clip-save", String(it.id)]) }]) }
        else if (it.kind === "text" && x.length < 120) r.push(["search", T("Chercher sur le web", "Search the web"), () => run("xdg-open " + sh("https://duckduckgo.com/?q=" + encodeURIComponent(x)))])
        r.push(["pin", it.pin ? T("Ne plus épingler", "Unpin") : T("Épingler", "Pin"), () => pin(it)])
        r.push(["trash", T("Retirer", "Remove"), () => remove(it)])
        return r
    }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    // ------------------------------------------------------------------ dessin
    MouseArea { anchors.fill: parent; onClicked: cw.open = false }
    BackgroundEffect.blurRegion: Region { x: cw.open && Config.glass ? box.x : 0; y: cw.open && Config.glass ? box.y : 0; width: cw.open && Config.glass ? box.width : 0; height: cw.open && Config.glass ? box.height : 0; radius: box.radius }

    component Txt: Text { color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
    component Key: Rectangle { property alias text: kt.text; width: Math.max(26, kt.implicitWidth + 16); height: 24; radius: 8; color: cw.t.surf; Txt { id: kt; anchors.centerIn: parent; font.pixelSize: 12; font.weight: Font.Bold; color: cw.t.mu } }

    Glass {
        id: box
        width: Math.min(cw.width - 80, 940); height: Math.min(cw.height - 240, 610)
        x: (parent.width - width) / 2; y: Math.max(80, (parent.height - height) * 0.32); radius: Math.min(cw.t.radius + 4, 30)
        opacity: cw.open ? 1 : 0; scale: cw.open ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
        MouseArea { anchors.fill: parent }

        Item { id: head; width: parent.width; height: 74
            Icon { x: 26; anchors.verticalCenter: parent.verticalCenter; name: "clip"; size: 25; color: cw.t.at }
            TextInput {
                id: field
                x: 68; width: parent.width - 150; anchors.verticalCenter: parent.verticalCenter
                color: cw.t.tx; font.family: cw.t.fontBody; font.pixelSize: 23; font.weight: Font.Medium; clip: true; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: cw.t.af
                onTextChanged: { cw.query = text; cw.sel = 0; lv.positionViewAtBeginning() }
                Keys.onEscapePressed: cw.open = false
                Keys.onReturnPressed: cw.pick(cw.cur)
                Keys.onEnterPressed: cw.pick(cw.cur)
                Keys.onUpPressed: cw.go(-1)
                Keys.onDownPressed: cw.go(1)
                Keys.onTabPressed: cw.setFilter(cw.filter + 1)
                Keys.onBacktabPressed: cw.setFilter(cw.filter - 1)
                Keys.onDeletePressed: (k) => { if (cursorPosition < text.length || selectedText) k.accepted = false; else cw.remove(cw.cur) }
                Keys.onPressed: (k) => { if (k.key === Qt.Key_P && (k.modifiers & Qt.ControlModifier)) { cw.pin(cw.cur); k.accepted = true } }
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; width: parent.width; elide: Text.ElideRight
                    text: Config.tr("Chercher dans ce que tu as copié", "Search what you copied"); color: cw.t.mu; font: parent.font }
            }
            Key { anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter; text: "Meta + V" }
        }
        Row { id: chips; x: 22; y: head.height; spacing: 8
            Repeater { model: [["spark", "Tout", "All"], ["note", "Textes", "Text"], ["globe", "Liens", "Links"], ["image", "Images", "Images"], ["pin", "Épinglés", "Pinned"]]
                delegate: Rectangle { id: ch; required property var modelData; required property int index; readonly property bool on: cw.filter === index; width: cr.width + 28; height: 34; radius: 17; color: on ? Theme.acc : chm.containsMouse ? cw.t.track : cw.t.surf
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
        Rectangle { visible: !!cw.cur; x: lv.x + lv.width + 11; y: hr.y; width: 1; height: foot.y - y; color: cw.t.track }

        ListView {
            id: lv
            x: 12; y: hr.y + 8; width: parent.width - 340 - 24; height: foot.y - y - 4
            clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 400
            model: cw.open || box.opacity > 0.01 ? cw.shown : []
            delegate: Item {
                id: li
                required property var modelData
                required property int index
                readonly property bool on: index === cw.sel
                readonly property string title: cw.nPin && index === 0 && modelData.pin ? Config.tr("Épinglés", "Pinned") : index === cw.nPin ? Config.tr("Copié récemment", "Recently copied") : ""
                width: lv.width; height: 58 + (title ? 32 : 0)
                Txt { visible: li.title !== ""; x: 12; y: 10; text: li.title; font.pixelSize: 12; font.weight: Font.Bold; color: cw.t.mu }
                Rectangle {
                    y: parent.height - 57; width: parent.width; height: 56; radius: cw.t.radiusTile; color: li.on ? cw.t.soft : "transparent"
                    Rectangle {   // couleur, vignette de l'image, ou pictogramme
                        x: 11; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 42; radius: 12
                        color: li.modelData.kind === "color" ? li.modelData.text : cw.t.surf
                        border.width: li.modelData.kind === "color" ? 1 : 0; border.color: cw.t.track
                        Icon { visible: li.modelData.kind !== "color" && !th.ready; anchors.centerIn: parent; name: li.modelData.icon; size: 20; color: cw.t.at }
                        RoundArt { id: th; anchors.fill: parent; radius: 12; source: li.modelData.img ? "file://" + li.modelData.path : "" } }
                    Column { x: 67; width: parent.width - x - (li.on ? 92 : 14) - (li.modelData.pin ? 20 : 0); anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Txt { width: parent.width; text: li.modelData.name; maximumLineCount: 1; font.pixelSize: 15; font.weight: Font.Bold }
                        Txt { width: parent.width; text: li.modelData.sub; maximumLineCount: 1; elide: li.modelData.kind === "file" ? Text.ElideMiddle : Text.ElideRight; font.pixelSize: 12; color: cw.t.mu } }
                    Icon { visible: li.modelData.pin; anchors.right: parent.right; anchors.rightMargin: li.on ? 88 : 14; anchors.verticalCenter: parent.verticalCenter; name: "pin"; size: 13; color: cw.t.at }
                    Key { visible: li.on; anchors.right: parent.right; anchors.rightMargin: 13; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Entrée", "Enter") }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onPositionChanged: cw.sel = li.index
                        onClicked: (m) => { if (m.button === Qt.RightButton) cw.pin(li.modelData); else cw.pick(li.modelData) } }
                }
            }
        }
        ScrollHint { target: lv; color: Theme.solid; accent: cw.t.acc }

        Column {   // rien à montrer
            visible: cw.loaded && !cw.shown.length
            x: (box.width - width) / 2; y: hr.y + (foot.y - hr.y - height) / 2; spacing: 12; width: 420
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 78; height: 78; radius: 24; color: cw.t.surf; Icon { anchors.centerIn: parent; name: cw.query ? "search" : cw.filter === 4 ? "pin" : "clip"; size: 34; color: cw.t.at } }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 18; font.weight: Font.Bold
                text: cw.query ? Config.tr("Rien trouvé", "Nothing found") : cw.filter === 4 ? Config.tr("Rien d'épinglé", "Nothing pinned") : Config.tr("Rien ici pour l'instant", "Nothing here yet") }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: cw.t.mu; wrapMode: Text.Wrap
                text: cw.query ? Config.tr("Essaie un autre mot, ou un autre filtre", "Try another word, or another filter") : cw.filter === 4 ? Config.tr("Ctrl+P ou un clic droit pour garder quelque chose ici", "Ctrl+P or right-click to keep something here") : Config.tr("Copie un texte ou une image, il arrivera ici", "Copy some text or an image, it will show up here") }
        }

        // ---- à droite : l'aperçu et ce qu'on peut en faire
        Column {
            id: side
            visible: !!cw.cur
            x: lv.x + lv.width + 34; width: box.width - x - 24; y: hr.y + 22; spacing: 5
            readonly property string k: cw.cur ? cw.cur.kind : ""
            // la place laissée par les boutons
            readonly property real room: foot.y - y - 14 - 22 - 15 - (cw.doable.length * 45)
            Rectangle {
                width: parent.width; height: Math.max(90, side.room); radius: cw.t.radiusTile; color: side.k === "color" ? cw.cur.text : cw.t.surf
                border.width: side.k === "color" ? 1 : 0; border.color: cw.t.track
                Image { visible: side.k === "image"; anchors.fill: parent; anchors.margins: 8; source: side.k === "image" ? "file://" + cw.cur.path : ""; fillMode: Image.PreserveAspectFit; asynchronous: true; smooth: true; mipmap: true; sourceSize: Qt.size(900, 900) }
                Flickable {
                    id: textFlick
                    visible: side.k !== "image" && side.k !== "color"; anchors.fill: parent; anchors.margins: 14; clip: true; contentHeight: body.implicitHeight; boundsBehavior: Flickable.StopAtBounds
                    Text { id: body; width: textFlick.width; textFormat: Text.PlainText; wrapMode: Text.WrapAtWordBoundaryOrAnywhere; color: cw.t.tx
                        font.family: side.k === "code" ? "monospace" : cw.t.fontBody; font.pixelSize: side.k === "code" ? 13 : 14; lineHeight: 1.15
                        text: cw.detail && cw.detail.id === cw.curId ? cw.detail.text + (cw.detail.chars > 6000 ? "\n…" : "") : cw.cur ? cw.cur.text || "" : "" }
                }
            }
            Txt { width: parent.width; height: 22; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font.pixelSize: 12; color: cw.t.mu
                text: !cw.cur ? "" : side.k === "image" ? cw.cur.name + ", " + cw.cur.sub : side.k === "color" ? cw.cur.name + ", " + cw.cur.sub : cw.detail ? cw.detail.chars + Config.tr(" caractère", " character") + (cw.detail.chars > 1 ? "s" : "") + (cw.detail.lines > 1 ? ", " + cw.detail.lines + Config.tr(" lignes", " lines") : "") : "" }
            Repeater { model: cw.doable
                delegate: Rectangle { id: dob; required property var modelData; width: side.width; height: 40; radius: cw.t.radiusTile; color: dm.containsMouse ? cw.t.track : cw.t.surf
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: dob.modelData[0]; size: 16; color: cw.t.at }
                    Txt { x: 40; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter; text: dob.modelData[1]; font.weight: Font.DemiBold }
                    MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { dob.modelData[2](); if (cw.open) field.forceActiveFocus() } } } }
        }

        Item { id: foot; anchors.bottom: parent.bottom; width: parent.width; height: 44
            Rectangle { width: parent.width; height: 1; color: cw.t.track }
            component Hint: Row { property alias k: hk.text; property alias text: ht.text; spacing: 8; Key { id: hk } Txt { id: ht; font.pixelSize: 13; color: cw.t.mu; anchors.verticalCenter: parent.verticalCenter } }
            Row { x: 22; anchors.verticalCenter: parent.verticalCenter; spacing: 20
                Hint { k: "↑ ↓"; text: Config.tr("choisir", "choose") } Hint { k: Config.tr("Entrée", "Enter"); text: Config.tr("copier", "copy") } Hint { k: "Tab"; text: Config.tr("filtre suivant", "next filter") }
                Hint { k: "Ctrl + P"; text: Config.tr("épingler", "pin") } Hint { k: Config.tr("Suppr", "Del"); text: Config.tr("retirer", "remove") } }
            Hint { anchors.right: parent.right; anchors.rightMargin: 22; anchors.verticalCenter: parent.verticalCenter; k: Config.tr("Échap", "Esc"); text: Config.tr("fermer", "close") } }
    }
}
