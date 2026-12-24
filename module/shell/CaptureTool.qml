// Captures : une zone, une fenêtre ou tout l'écran, puis une vignette en bas à droite (annoter, copier,
// garder à l'écran, supprimer). L'image est prise d'abord (Spectacle, en silence) et c'est elle qu'on
// découpe : ce qui bougeait à l'écran ne bouge plus. La vidéo passe par Spectacle.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "components"

Scope {
    id: ct
    readonly property var t: Theme.t
    property string stage: ""           // "" | attend | prend | choix | dessin
    property string mode: "zone"        // zone | fenetre | ecran
    property var scr: Quickshell.screens[0]
    property var wins: []
    property int left: 0                // délai : secondes restantes
    property string shot: ""            // image figée de l'écran
    property string dir: ""
    property string error: ""

    // ------------------------------------------------------------------ prendre l'image
    function take(m) {
        if (stage === "dessin") return
        mode = m; error = ""; picker.clear(); stage = "attend"
        ShellState.hideAll(); thumb.path = ""
        dirAsk.running = true
        left = Config.capDelay
        if (left > 0) tick.restart(); else settle.restart()
    }
    Timer { id: tick; interval: 1000; repeat: true; onTriggered: { ct.left--; if (ct.left <= 0) { stop(); settle.restart() } } }
    Timer { id: settle; interval: 360; onTriggered: { ct.stage = "prend"; ct.wins = []; Bridge.askLayout(); grab.start(ct.mode === "ecran" ? "-f" : "-m") } }     // le temps que tout se range
    Process { id: dirAsk; command: [ShellState.bin + "ambiance-helper", "cap-dir", Config.capDir]
        stdout: StdioCollector { onStreamFinished: { try { ct.dir = JSON.parse(text).dir || ct.dir } catch (e) {} } } }
    Connections { target: Bridge; function onLayoutAt(o) { if (ct.stage !== "prend" && ct.stage !== "choix") return; const s = Quickshell.screens.find(x => x.name === o.output); if (s) ct.scr = s; ct.wins = o.wins || []; picker.firstWin() } }
    Process {
        id: grab
        property string file: ""
        function start(flag) {
            file = (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ambiances-capture-" + Date.now() + ".png"
            command = ["sh", "-c", "rm -f \"${1%/*}\"/ambiances-capture-*.png; exec timeout 8 spectacle -b -n " + flag + (Config.capPointer ? " -p" : "") + " -o \"$1\"", "sh", file]; running = true
        }
        onExited: check.running = true
    }
    // Spectacle rend la main un peu avant d'avoir fini d'écrire : on attend que le fichier soit là
    Process { id: check; command: ["sh", "-c", "for i in $(seq 60); do s=$(stat -c %s \"$1\" 2>/dev/null || echo 0); [ \"$s\" -gt 0 ] && [ \"$s\" = \"$p\" ] && exit 0; p=$s; sleep 0.05; done; exit 1", "sh", grab.file]
        onExited: (c) => {
            if (c !== 0) { ct.stage = ""; Quickshell.execDetached([ShellState.bin + "ambiance-capture", ct.mode, "--deja-range"]); return }     // Spectacle prend le relais, à sa façon
            ct.shot = "file://" + grab.file
            if (ct.mode === "ecran") bake.whole(ct.shot); else ct.stage = "choix"
        } }
    function cancel() { stage = ""; shot = ""; tick.stop(); settle.stop() }

    // ------------------------------------------------------------------ découper et enregistrer
    function newName() {
        const d = new Date(), p = n => String(n).padStart(2, "0")
        return dir + "/Capture " + d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate()) + " " + p(d.getHours()) + "h" + p(d.getMinutes()) + "m" + p(d.getSeconds())
    }
    function save(result, base) {
        let f = base + "." + Config.capFormat
        if (!result.saveToFile(f)) { f = base + ".png"; if (!result.saveToFile(f)) { error = f; stage = ""; shot = ""; thumb.show("", true); return "" } }
        Quickshell.execDetached([ShellState.bin + "ambiance-helper", "shot-done", f, Config.capCopy ? "1" : "0"])
        return f
    }
    function done(result) {
        const f = save(result, newName())
        if (!f) return
        if (Config.capAfter === "annoter") { annotate(f); return }
        stage = ""; shot = ""
        if (Config.capAfter === "montrer") thumb.show(f)
    }
    function annotate(path) { ShellState.hideAll(); thumb.path = ""; note.load(path); stage = "dessin" }
    Connections { target: ShellState; function onAnnotateRequested(path) { ct.annotate(path) }
        function onCaptureAsked(mode) { ct.take(mode) } }

    IpcHandler { target: "capture"
        function prendre(m: string): string { ct.take(m); return "ok" }
        function annoter(path: string): string { ct.annotate(path); return "ok" } }

    component Txt: Text { color: ct.t.tx; font.family: ct.t.fontBody; font.pixelSize: 14; font.weight: Font.Bold; textFormat: Text.PlainText; elide: Text.ElideRight }
    component Tool: Rectangle { id: tb; property string icon: ""; property string text: ""; property bool on: false; property bool strong: false; signal clicked()
        width: tr.implicitWidth + (text ? 26 : 18); height: 40; radius: ct.t.radiusTile; color: strong ? Theme.acc : on ? ct.t.soft : tm.containsMouse ? ct.t.surf : "transparent"
        Row { id: tr; anchors.centerIn: parent; spacing: 8
            Icon { visible: !!tb.icon; name: tb.icon || "circle"; size: 17; color: tb.strong ? ct.t.af : tb.on ? ct.t.at : ct.t.tx; anchors.verticalCenter: parent.verticalCenter }
            Txt { visible: !!tb.text; text: tb.text; color: tb.strong ? ct.t.af : tb.on ? ct.t.at : ct.t.tx; anchors.verticalCenter: parent.verticalCenter } }
        MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tb.clicked() } }
    component Sep: Rectangle { width: 1; height: 22; color: ct.t.track; anchors.verticalCenter: parent.verticalCenter }

    // ================================================================== choisir (zone, fenêtre) et annoter
    PanelWindow {
        id: win
        screen: ct.scr
        visible: ct.stage === "attend" && ct.left > 0 || ct.stage === "choix" || ct.stage === "dessin" || (ct.stage === "prend" && ct.mode === "ecran" && !!ct.shot)
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "ambiances-capture"
        WlrLayershell.keyboardFocus: ct.stage === "choix" || ct.stage === "dessin" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        mask: ct.stage === "attend" ? count : null
        Region { id: count; item: counter }

        // ---- délai
        Glass { id: counter; visible: ct.stage === "attend" && ct.left > 0; anchors.horizontalCenter: parent.horizontalCenter; y: 16; width: cr.width + 40; height: 46; radius: Theme.rp
            Row { id: cr; anchors.centerIn: parent; spacing: 10
                Icon { name: "timer"; size: 18; color: ct.t.at; anchors.verticalCenter: parent.verticalCenter }
                Txt { text: Config.tr("Capture dans ", "Capture in ") + ct.left + " s"; font.features: ({ "tnum": 1 }) } }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ct.cancel() } }

        // ---- l'image qu'on enregistre, dessinée à la taille exacte de l'écran (cachée derrière le reste)
        Item {
            id: bake
            property rect r: Qt.rect(0, 0, 0, 0)
            property bool full: false
            property bool busy: false
            visible: busy
            property bool auto: false
            property real ratio: src.implicitWidth / Math.max(1, full ? width : win.width)
            x: 0; y: 0; z: -1; clip: true
            width: full ? src.implicitWidth / (ct.scr.devicePixelRatio || 1) : r.width; height: full ? src.implicitHeight / (ct.scr.devicePixelRatio || 1) : r.height
            function whole(u) { busy = true; full = true; auto = true; src.source = ""; src.source = u; if (src.status === Image.Ready) go() }
            function cut(q) { busy = true; full = false; r = q; src.source = ct.shot; if (src.status === Image.Ready) go(); else auto = true }
            function go() { auto = false; const k = bake.ratio; Qt.callLater(() => bake.grabToImage(o => { bake.busy = false; ct.done(o) }, Qt.size(Math.round(bake.width * k), Math.round(bake.height * k)))) }
            Image { id: src; cache: false; smooth: false; x: bake.full ? 0 : -bake.r.x; y: bake.full ? 0 : -bake.r.y; width: bake.full ? bake.width : win.width; height: bake.full ? bake.height : win.height; onStatusChanged: if (status === Image.Ready && bake.auto) bake.go() }
        }

        // ---- choix de la zone ou de la fenêtre
        Item {
            id: picker
            anchors.fill: parent; visible: ct.stage === "choix"; focus: visible; onVisibleChanged: if (visible) forceActiveFocus()
            property rect sel: Qt.rect(0, 0, 0, 0)
            property bool has: sel.width > 3 && sel.height > 3
            property int hot: -1
            property string grip: ""
            function clear() { sel = Qt.rect(0, 0, 0, 0); hot = -1 }
            function firstWin() { if (ct.mode === "fenetre" && ct.wins.length) { hot = Math.max(0, ct.wins.findIndex(w => w.active)); toWin() } }
            function toWin() { const w = ct.wins[hot]; if (w) sel = Qt.rect(w.x, w.y, w.w, w.h) }
            function shoot() { const s = has ? sel : Qt.rect(0, 0, width, height); const x = Math.round(s.x), y = Math.round(s.y); bake.cut(Qt.rect(x, y, Math.round(s.width), Math.round(s.height))) }
            function setMode(m) { ct.mode = m; clear(); if (m === "fenetre") firstWin(); if (m === "ecran") sel = Qt.rect(0, 0, width, height) }
            Keys.onEscapePressed: ct.cancel()
            Keys.onReturnPressed: shoot()
            Keys.onEnterPressed: shoot()
            Keys.onSpacePressed: shoot()
            Keys.onPressed: (e) => { const d = e.modifiers & Qt.ShiftModifier ? 10 : 1, k = { [Qt.Key_Left]: [-d, 0], [Qt.Key_Right]: [d, 0], [Qt.Key_Up]: [0, -d], [Qt.Key_Down]: [0, d] }[e.key]
                if (k && has) { sel = Qt.rect(Math.max(0, Math.min(width - sel.width, sel.x + k[0])), Math.max(0, Math.min(height - sel.height, sel.y + k[1])), sel.width, sel.height); e.accepted = true } }
            Image { anchors.fill: parent; source: ct.stage === "choix" ? ct.shot : ""; cache: false; smooth: false }
            // tout est assombri sauf ce qui est choisi
            Repeater { model: 4
                delegate: Rectangle { required property int index; readonly property rect s: picker.has ? picker.sel : Qt.rect(0, 0, 0, 0); color: "#80000000"
                    x: index === 3 ? s.x + s.width : 0; y: index === 0 ? 0 : index === 1 ? s.y + s.height : s.y
                    width: index < 2 ? picker.width : index === 2 ? s.x : picker.width - s.x - s.width; height: index === 0 ? s.y : index === 1 ? picker.height - s.y - s.height : s.height } }
            MouseArea {
                anchors.fill: parent; hoverEnabled: true; cursorShape: ct.mode === "fenetre" ? Qt.PointingHandCursor : over(mouseX, mouseY) ? Qt.SizeAllCursor : Qt.CrossCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property point a; property rect s0; property string act: ""
                function over(x, y) { const s = picker.sel; return picker.has && ct.mode === "zone" && x > s.x && y > s.y && x < s.x + s.width && y < s.y + s.height }
                onPressed: (m) => { if (m.button === Qt.RightButton) { ct.cancel(); return } if (ct.mode !== "zone") return; a = Qt.point(m.x, m.y); s0 = picker.sel; act = over(m.x, m.y) ? "move" : "new"; if (act === "new") picker.sel = Qt.rect(m.x, m.y, 0, 0) }
                onPositionChanged: (m) => {
                    if (ct.mode === "fenetre") { const i = ct.wins.findIndex(w => m.x >= w.x && m.y >= w.y && m.x < w.x + w.w && m.y < w.y + w.h); if (i >= 0 && i !== picker.hot) { picker.hot = i; picker.toWin() } return }
                    if (!pressed || ct.mode !== "zone") return
                    const x = Math.max(0, Math.min(width, m.x)), y = Math.max(0, Math.min(height, m.y))
                    if (act === "move") picker.sel = Qt.rect(Math.max(0, Math.min(width - s0.width, s0.x + m.x - a.x)), Math.max(0, Math.min(height - s0.height, s0.y + m.y - a.y)), s0.width, s0.height)
                    else picker.sel = Qt.rect(Math.min(a.x, x), Math.min(a.y, y), Math.abs(x - a.x), Math.abs(y - a.y)) }
                onClicked: (m) => { if (m.button === Qt.LeftButton && ct.mode === "fenetre" && picker.hot >= 0) picker.shoot() }
                onDoubleClicked: if (ct.mode === "zone" && picker.has) picker.shoot()
            }
            Rectangle { visible: picker.has; x: picker.sel.x - 2; y: picker.sel.y - 2; width: picker.sel.width + 4; height: picker.sel.height + 4; color: "transparent"; border.width: 2; border.color: Theme.acc; radius: ct.mode === "fenetre" ? 8 : 2
                Behavior on x { enabled: ct.mode === "fenetre"; NumberAnimation { duration: Motion.fast } } Behavior on y { enabled: ct.mode === "fenetre"; NumberAnimation { duration: Motion.fast } }
                Behavior on width { enabled: ct.mode === "fenetre"; NumberAnimation { duration: Motion.fast } } Behavior on height { enabled: ct.mode === "fenetre"; NumberAnimation { duration: Motion.fast } } }
            // poignées aux coins
            Repeater { model: ct.mode === "zone" && picker.has ? 4 : 0
                delegate: Rectangle { id: gp; required property int index; readonly property bool rx: index % 2 === 1; readonly property bool ry: index > 1; width: 14; height: 14; radius: 7; color: Theme.acc; border.width: 2; border.color: "white"
                    x: picker.sel.x + (rx ? picker.sel.width : 0) - 7; y: picker.sel.y + (ry ? picker.sel.height : 0) - 7
                    MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: gp.rx === gp.ry ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor; property point o
                        onPressed: { const s = picker.sel; o = Qt.point(gp.rx ? s.x : s.x + s.width, gp.ry ? s.y : s.y + s.height) }
                        onPositionChanged: (m) => { const q = mapToItem(picker, m.x, m.y), x = Math.max(0, Math.min(picker.width, q.x)), y = Math.max(0, Math.min(picker.height, q.y)); picker.sel = Qt.rect(Math.min(o.x, x), Math.min(o.y, y), Math.max(4, Math.abs(x - o.x)), Math.max(4, Math.abs(y - o.y))) } } } }
            Rectangle { visible: picker.has; x: Math.max(6, Math.min(picker.width - width - 6, picker.sel.x)); y: picker.sel.y > 40 ? picker.sel.y - 36 : picker.sel.y + 8; width: sz.width + 20; height: 28; radius: 10; color: "#d9101014"
                Text { id: sz; anchors.centerIn: parent; color: "white"; font.family: ct.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold; font.features: ({ "tnum": 1 })
                    text: { const k = bakeK; return ct.mode === "fenetre" && ct.wins[picker.hot] ? ct.wins[picker.hot].title.slice(0, 48) : Math.round(picker.sel.width * k) + " x " + Math.round(picker.sel.height * k) } readonly property real bakeK: ct.scr.devicePixelRatio || 1 } }
            Glass { id: cb; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 96; width: cbr.width + 20; height: 60; radius: Math.min(ct.t.radius, 26); color: Theme.solid
                MouseArea { anchors.fill: parent }
                Row { id: cbr; x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                    Tool { icon: "scan"; text: Config.tr("Zone", "Region"); on: ct.mode === "zone"; onClicked: picker.setMode("zone") }
                    Tool { visible: ct.wins.length > 0; icon: "window"; text: Config.tr("Fenêtre", "Window"); on: ct.mode === "fenetre"; onClicked: picker.setMode("fenetre") }
                    Tool { icon: "monitor"; text: Config.tr("Écran", "Screen"); on: ct.mode === "ecran"; onClicked: picker.setMode("ecran") }
                    Tool { icon: "video"; text: Config.tr("Vidéo", "Video"); onClicked: { ct.cancel(); ShellState.capture("video") } }
                    Sep {}
                    Tool { strong: true; text: picker.has ? Config.tr("Capturer", "Capture") : Config.tr("Tout capturer", "Capture all"); onClicked: picker.shoot() }
                    Tool { icon: "x"; onClicked: ct.cancel() } } }
            // un trait, un geste : relâcher ne capture pas, on peut encore ajuster
        }

        // ---- annotation
        Item {
            id: note
            anchors.fill: parent; visible: ct.stage === "dessin"; focus: visible; onVisibleChanged: if (visible) forceActiveFocus()
            property string path: ""
            property var items: []
            property var live: null
            property string tool: "arrow"
            property color col: "#ff3b4e"
            readonly property real iw: pic.implicitWidth / (ct.scr.devicePixelRatio || 1)
            readonly property real ih: pic.implicitHeight / (ct.scr.devicePixelRatio || 1)
            readonly property real k: Math.min(1, (width - 120) / Math.max(1, iw), (height - 210) / Math.max(1, ih))
            function load(p) { path = p; items = []; live = null; pic.source = ""; pic.source = "file://" + p }
            function close() { ct.stage = ""; ct.shot = ""; pic.source = "" }
            function undo() { items = items.slice(0, -1) }
            function finish() {
                const z = pic.implicitWidth / Math.max(1, sheet.width)
                if (!items.length) { const p = path; close(); if (Config.capCopy) Quickshell.execDetached([ShellState.bin + "ambiance-helper", "shot-done", p, "1"]); thumb.show(p); return }
                sheet.grabToImage(o => { const f = ct.save(o, path.replace(/\.[a-z]+$/i, "") + Config.tr(" annotée", " annotated")); note.close(); if (f) thumb.show(f) }, Qt.size(Math.round(sheet.width * z), Math.round(sheet.height * z)))
            }
            Keys.onEscapePressed: note.close()
            Keys.onReturnPressed: note.finish()
            Keys.onPressed: (e) => { if (e.key === Qt.Key_Z && e.modifiers & Qt.ControlModifier) { note.undo(); e.accepted = true } }
            Rectangle { anchors.fill: parent; color: "#b8000000"; MouseArea { anchors.fill: parent } }
            Item {
                id: sheet
                width: note.iw * note.k; height: note.ih * note.k; x: (parent.width - width) / 2; y: (parent.height - 90 - height) / 2; clip: true
                Image { id: pic; anchors.fill: parent; cache: false; mipmap: true }
                Repeater { model: note.live ? note.items.concat([note.live]) : note.items
                    delegate: Item { id: mk; required property var modelData; readonly property var d: modelData; readonly property real lw: Math.max(3, sheet.height / 160); anchors.fill: parent
                        readonly property real an: Math.atan2(d.y2 - d.y, d.x2 - d.x); readonly property real hl: lw * 5
                        Rectangle { visible: mk.d.k === "hide" || mk.d.k === "rect"; x: Math.min(mk.d.x, mk.d.x2); y: Math.min(mk.d.y, mk.d.y2); width: Math.abs(mk.d.x2 - mk.d.x); height: Math.abs(mk.d.y2 - mk.d.y); radius: 7; antialiasing: true
                            color: mk.d.k === "hide" ? "#101014" : "transparent"; border.width: mk.d.k === "rect" ? mk.lw : 0; border.color: mk.d.c }
                        Shape { visible: mk.d.k === "arrow" || mk.d.k === "pen"; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                            ShapePath { strokeColor: mk.d.c; strokeWidth: mk.lw; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                                PathPolyline { path: mk.d.k === "pen" ? mk.d.p : mk.d.k === "arrow" ? [Qt.point(mk.d.x, mk.d.y), Qt.point(mk.d.x2 - Math.cos(mk.an) * mk.hl * 0.6, mk.d.y2 - Math.sin(mk.an) * mk.hl * 0.6)] : [] } }
                            ShapePath { strokeColor: mk.d.c; strokeWidth: mk.lw * 0.5; fillColor: mk.d.c; joinStyle: ShapePath.RoundJoin
                                PathPolyline { path: mk.d.k !== "arrow" ? [] : [Qt.point(mk.d.x2, mk.d.y2), Qt.point(mk.d.x2 - Math.cos(mk.an - 0.5) * mk.hl, mk.d.y2 - Math.sin(mk.an - 0.5) * mk.hl), Qt.point(mk.d.x2 - Math.cos(mk.an + 0.5) * mk.hl, mk.d.y2 - Math.sin(mk.an + 0.5) * mk.hl), Qt.point(mk.d.x2, mk.d.y2)] } } } } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.CrossCursor
                    onPressed: (m) => note.live = { k: note.tool, c: String(note.col), x: m.x, y: m.y, x2: m.x, y2: m.y, p: [Qt.point(m.x, m.y)] }
                    onPositionChanged: (m) => { if (note.live) note.live = Object.assign({}, note.live, { x2: m.x, y2: m.y, p: note.live.k === "pen" ? note.live.p.concat([Qt.point(m.x, m.y)]) : note.live.p }) }
                    onReleased: { const l = note.live; note.live = null; if (l && (l.p.length > 2 || Math.hypot(l.x2 - l.x, l.y2 - l.y) > 5)) note.items = note.items.concat([l]) } }
            }
            Glass { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 96; width: abr.width + 20; height: 60; radius: Math.min(ct.t.radius, 26); color: Theme.solid
                Row { id: abr; x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                    Repeater { model: [["pen", "edit", "Crayon", "Pen"], ["arrow", "drawarrow", "Flèche", "Arrow"], ["rect", "rect", "Cadre", "Box"], ["hide", "eyeoff", "Cacher", "Hide"]]
                        delegate: Tool { required property var modelData; icon: modelData[1]; text: Config.fr ? modelData[2] : modelData[3]; on: note.tool === modelData[0]; onClicked: note.tool = modelData[0] } }
                    Sep {}
                    Repeater { model: ["#ff3b4e", "#ffb300", "#22c55e", "#3b82f6", "#ffffff", "#111111"]
                        delegate: Item { required property string modelData; readonly property bool on: Qt.colorEqual(note.col, modelData); width: 30; height: 40
                            Rectangle { anchors.centerIn: parent; width: 22; height: 22; radius: 11; color: modelData; border.width: 1; border.color: ct.t.track; scale: parent.on ? 1.1 : 1 }
                            Rectangle { visible: parent.on; anchors.centerIn: parent; width: 31; height: 31; radius: 16; color: "transparent"; border.width: 2; border.color: ct.t.tx }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: note.col = modelData } } }
                    Sep {}
                    Tool { icon: "undo"; text: Config.tr("Annuler", "Undo"); opacity: note.items.length ? 1 : 0.45; onClicked: note.undo() }
                    Tool { strong: true; text: Config.capCopy ? Config.tr("Copier et enregistrer", "Copy and save") : Config.tr("Enregistrer", "Save"); onClicked: note.finish() }
                    Tool { icon: "x"; onClicked: note.close() } } }
        }
    }

    // ================================================================== la vignette, en bas à droite
    PanelWindow {
        id: thumb
        property string path: ""
        property bool failed: false
        property string said: ""
        screen: ct.scr
        visible: !!path || failed || card.opacity > 0.01
        anchors { bottom: true; right: true }
        margins { bottom: Config.keepD ? 18 : 18; right: 18 }
        implicitWidth: 292; implicitHeight: card.height + 20
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "ambiances-vignette"
        BackgroundEffect.blurRegion: Region { x: 10; y: 10 + card.slide; width: Config.glass ? card.width : 0; height: Config.glass ? card.height : 0; radius: card.radius }
        function show(p, bad) { failed = !!bad; path = p; if (p) art.source = "file://" + p; said = bad ? Config.tr("Impossible d'enregistrer dans ce dossier", "Couldn't save to this folder") : Config.capCopy ? Config.tr("Copiée et enregistrée", "Copied and saved") : Config.tr("Enregistrée", "Saved"); hide.restart() }
        function drop() { path = ""; failed = false }
        Timer { id: hide; interval: 6500; onTriggered: if (hov.hovered) restart(); else thumb.drop() }
        SoftShadow { target: card }
        Glass {
            id: card
            readonly property bool on: !!thumb.path || thumb.failed
            property real slide: on ? 0 : 24
            x: 10; y: 10 + slide; width: 272; height: cc1.height + 24; radius: Math.min(ct.t.radius, 24); opacity: on ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.normal } } Behavior on slide { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack } }
            HoverHandler { id: hov }
            Column { id: cc1; x: 12; y: 12; width: parent.width - 24; spacing: 10
                RoundArt { id: art; visible: !thumb.failed; width: parent.width; height: Math.max(70, Math.min(160, width * sizer.implicitHeight / Math.max(1, sizer.implicitWidth))); radius: ct.t.radiusTile - 2
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { const p = thumb.path; thumb.drop(); ShellState.openCmd("xdg-open " + "'" + p.replace(/'/g, "'\\''") + "'") } } }
                Image { id: sizer; visible: false; source: art.source; sourceSize.width: 540 }
                Txt { width: parent.width; text: thumb.said }
                Row { visible: !thumb.failed; spacing: 7
                    component Act: Rectangle { id: ac; property string icon; property string tip; signal clicked(); width: (cc1.width - 21) / 4; height: 38; radius: ct.t.radiusTile - 2; color: am.containsMouse ? ct.t.track : ct.t.surf
                        Icon { anchors.centerIn: parent; name: ac.icon; size: 17; color: ct.t.tx }
                        MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ac.clicked(); onContainsMouseChanged: thumb.said = containsMouse ? ac.tip : Config.capCopy ? Config.tr("Copiée et enregistrée", "Copied and saved") : Config.tr("Enregistrée", "Saved") } }
                    Act { icon: "edit"; tip: Config.tr("Annoter", "Annotate"); onClicked: ct.annotate(thumb.path) }
                    Act { icon: "copy"; tip: Config.tr("Copier", "Copy"); onClicked: { Quickshell.execDetached([ShellState.bin + "ambiance-helper", "shot-done", thumb.path, "1"]); thumb.drop() } }
                    Act { icon: "pin"; tip: Config.tr("Garder à l'écran", "Keep on screen"); onClicked: { ct.pins = ct.pins.concat([{ path: thumb.path, id: Date.now(), r: sizer.implicitWidth / Math.max(1, sizer.implicitHeight) }]); thumb.drop() } }
                    Act { icon: "trash"; tip: Config.tr("Supprimer", "Delete"); onClicked: { Quickshell.execDetached([ShellState.bin + "ambiance-helper", "trash", thumb.path]); thumb.drop() } } }
            }
        }
    }

    // ================================================================== images gardées à l'écran
    property var pins: []
    Variants {
        model: ct.pins
        delegate: PanelWindow {
            id: pw
            required property var modelData
            property real px: ct.scr.width - 420
            property real py: 90
            property real w: 340
            screen: ct.scr
            anchors { top: true; left: true }
            margins { top: Math.round(py); left: Math.round(px) }
            implicitWidth: Math.round(w); implicitHeight: Math.round(w / modelData.r)
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "ambiances-epingle"
            RoundArt { anchors.fill: parent; radius: 14; source: "file://" + pw.modelData.path }
            Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: 1.5; border.color: Theme.edge }
            HoverHandler { id: ph }
            // glisser pour déplacer, molette pour la taille
            MouseArea { anchors.fill: parent; cursorShape: Qt.SizeAllCursor; property point a
                onPressed: (m) => a = Qt.point(m.x, m.y)
                onPositionChanged: (m) => { pw.px = Math.max(0, Math.min(ct.scr.width - pw.width, pw.px + m.x - a.x)); pw.py = Math.max(0, Math.min(ct.scr.height - pw.height, pw.py + m.y - a.y)) }
                onWheel: (e) => pw.w = Math.max(140, Math.min(ct.scr.width * 0.7, pw.w * (e.angleDelta.y > 0 ? 1.08 : 0.925))) }
            Rectangle { visible: ph.hovered; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; width: 30; height: 30; radius: 10; color: "#c8101014"
                Icon { anchors.centerIn: parent; name: "x"; size: 15; color: "white" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ct.pins = ct.pins.filter(p => p.id !== pw.modelData.id) } }
        }
    }
}
