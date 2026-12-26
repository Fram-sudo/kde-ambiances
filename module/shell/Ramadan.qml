pragma Singleton
// Ramadan : le jour où on en est, l'iftar, le suhoor, l'Aïd. Le calcul seul ne suffit pas : selon les pays,
// le mois commence le même jour que l'Arabie saoudite ou le lendemain. Dans l'ordre, on suit donc :
//   1. ce que tu as répondu la veille (« Le ramadan commence demain ? ») ou réglé toi-même ;
//   2. la date annoncée dans ton pays (ramadan.json, rafraîchi avec la vérification des mises à jour) ;
//   3. l'habitude du pays (lune souvent vue un jour après) ; 4. le calendrier Umm al-Qura.
import QtQuick
import Quickshell
import Quickshell.Io
import "components/PrayFx.js" as Fx

Singleton {
    id: rm
    property var bundled: ({})
    property var fresh: ({})
    readonly property var dates: Object.assign({}, bundled, fresh)
    function parse(t) { try { const o = JSON.parse(t); return o && typeof o === "object" ? o : {} } catch (e) { return {} } }
    FileView { path: Quickshell.env("HOME") + "/.local/share/ambiances/shell/ramadan.json"; printErrors: false; onLoaded: rm.bundled = rm.parse(text()) }
    FileView { path: Quickshell.env("HOME") + "/.cache/ambiances/ramadan.json"; printErrors: false; watchChanges: true; onFileChanged: reload(); onLoaded: rm.fresh = rm.parse(text()) }

    readonly property bool able: Config.prayOn && Config.ramOn && Pray.ready
    readonly property int dn: Pray.dayNum
    function num(iso) { return Math.round(Date.parse(iso + "T00:00:00Z") / 864e5) }
    readonly property string zone: { const z = dates.zones || {}; for (const k in z) if (z[k].indexOf(Pray.tz) >= 0) return k; return "" }
    readonly property int year: Fx.ramadanYear(dn)
    // { y, s (premier jour), e (Aïd), by (qui l'annonce), sure, mine (réglé par toi), late }
    readonly property var info: {
        const y = year, b = y ? Fx.ramadan(y) : null; if (!b) return null
        const mine = Config.ramFollow !== "saoudite", off = mine && zone && dates[y] ? dates[y][zone] || null : null, late = mine && !off && (dates.tard || []).indexOf(Pray.tz) >= 0 ? 1 : 0
        const f = (Config.ramFix || {})[y] || {}, d = f.d || 0
        let s = (off ? num(off.start) : b.s + late) + d, e = (off ? num(off.eid) : b.e + late) + d
        if (f.s) s = f.s
        if (f.e) e = f.e
        e = Math.max(s + 29, Math.min(s + 30, e))
        return { y: y, s: s, e: e, base: b.s, by: off && off.par || "", sure: !!(off && off.sur), mine: !!(f.s || f.d), late: !!late, d: d }
    }
    function dayOf(n) { return able && info && n >= info.s && n < info.e ? n - info.s + 1 : 0 }
    readonly property int day: dayOf(dn)                                  // 0 : pas en ce moment
    readonly property int len: info ? info.e - info.s : 0
    function date(n) { const s = new Date(n * 864e5 + 432e5).toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), Config.fr ? "dddd d MMMM" : "dddd d MMMM"); return s }

    // ce qu'on attend : l'iftar entre Fajr et Maghrib, la fin du suhoor avant Fajr
    readonly property var now: {
        if (!day || Pray.days.length < 3) return null
        const d = Pray.days[1], f = Pray.at(d, 0), m = Pray.at(d, 3), t = Pray.now
        if (t < f) return { k: "suh", at: f, p: Math.max(0, 1 - (f - t) / 72e5), t: d.t[0] }
        if (t < m) return { k: "ift", at: m, p: (t - f) / (m - f), t: d.t[3] }
        return null
    }
    readonly property bool pill: !!now && Config.ramPill !== "non" && (now.at - Pray.now <= 36e5 || (Config.ramPill === "jour" && now.k === "ift"))
    function until(ms) { const s = Math.max(0, Math.round(ms / 1000)); return s < 60 ? s + " s" : Pray.span(ms) }

    // ---- la veille : c'est toi qui confirmes, la lune ou ta mosquée peut décider autrement
    readonly property string question: {
        if (!able || !info || Pray.days.length < 3 || Pray.now < Pray.at(Pray.days[1], 3) + 18e5) return ""
        const f = (Config.ramFix || {})[year] || {}
        if (!f.s && !f.d && dn + 1 <= info.s && dn + 1 >= (info.late ? info.s : Math.min(info.s, info.base))) return "s"
        if (!f.e && dn === info.s + 28) return "e"
        return ""
    }
    function set(k, v) { const o = Object.assign({}, Config.ramFix || {}); o[year] = k === "d" ? (v ? { d: v } : {}) : Object.assign({}, o[year] || {}, { [k]: v }); Config.ramFix = o }
    function answer(k, tomorrow) { set(k, dn + (tomorrow ? 1 : 2)) }
    readonly property string said: !info ? "" : info.by ? Config.tr("D'après ", "According to ") + info.by : ""
    function ask() {
        const k = question, key = year + k + dn
        if (!k || Bridge.locked || Config.ramAsked === key || askProc.running) return
        Config.ramAsked = key; askProc.k = k
        const n = k === "s" ? info.s : info.e
        askProc.command = ["notify-send", "-a", "Ambiances", "-i", "preferences-desktop-theme", "-A", "oui=" + Config.tr("Oui, demain", "Yes, tomorrow"), "-A", "non=" + Config.tr("Non, après-demain", "No, the day after"),
            k === "s" ? Config.tr("Le ramadan commence demain ?", "Does Ramadan start tomorrow?") : Config.tr("L'Aïd, c'est demain ?", "Is Eid tomorrow?"),
            (said ? said + Config.tr(" : ", ": ") : Config.tr("Prévu ", "Expected ")) + date(n)]
        askProc.running = true
    }
    Process { id: askProc; property string k: ""; stdout: StdioCollector { onStreamFinished: { const r = text.trim(); if (r === "oui" || r === "non") rm.answer(askProc.k, r === "oui") } } }

    // ---- appelé par Pray toutes les 5 s, avec le temps écoulé depuis la dernière fois
    function check(t0, t1) {
        if (!able || !info) return
        const w = Config.ramSuhoor
        if (w) for (const d of Pray.days) {
            const f = Pray.at(d, 0), b = f - w * 60000
            if (dayOf(d.n) && b > t0 && b <= t1) { const m = Math.max(1, Math.round((f - t1) / 60000)); tell("suh", d, m) }
        }
        if (dn === info.e && Pray.hour >= 8 && Pray.hour < 22 && Config.ramEid !== year && !Bridge.locked && !Bridge.gameFullscreen) { Config.ramEid = year; tell("aid") }
        ask()
    }
    function tell(k, d, m) {
        if (k === "aid") { Pray.show({ ram: k, i: 0, name: Config.tr("Aïd moubarak !", "Eid Mubarak!"), sub: Config.tr("Le ramadan est terminé, bonne fête", "Ramadan is over, enjoy the day"), time: "", hour: 9, before: 1, city: Pray.city }); return }
        const n = { ram: k, i: 0, name: Config.tr("Suhoor : encore ", "Suhoor: ") + (m === 60 ? "1 h" : m + " min") + Config.tr("", " left"), sub: "Fajr" + Config.tr(" à ", " at ") + Pray.hm(d.t[0]) + ", " + Pray.city, time: Pray.hm(d.t[0]), hour: d.t[0], before: m, city: Pray.city }
        if (Bridge.locked) Pray.keep(n)
        Pray.show(n)
    }
    // le rappel du Maghrib devient celui de l'iftar
    function dress(n, d) { const k = dayOf(d.n); return k ? Object.assign(n, { ram: "ift", name: Config.tr("C'est l'iftar", "Time for iftar"), sub: Config.tr("Maghrib à " + n.city + ", jour " + k + " du ramadan", "Maghrib in " + n.city + ", day " + k + " of Ramadan") }) : n }
}
