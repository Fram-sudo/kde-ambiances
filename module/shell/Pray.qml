pragma Singleton
// Rappels de prière : les horaires du jour, la prochaine prière, et le rappel quand vient l'heure.
// Tout est calculé ici (components/PrayFx.js), pour la ville de la météo ou une autre, dans son fuseau horaire.
import QtQuick
import Quickshell
import Quickshell.Io
import "components/PrayFx.js" as Fx

Singleton {
    id: pr
    // ---- le lieu
    readonly property bool auto: Config.prayAuto || !(Config.prayLat || Config.prayLon)
    readonly property real lat: auto ? Config.cityLat : Config.prayLat
    readonly property real lon: auto ? Config.cityLon : Config.prayLon
    readonly property bool ready: !!(lat || lon)
    readonly property string city: auto ? Info.city : Config.prayCity.split(",")[0]
    readonly property string tz: auto ? Config.cityTz : Config.prayTz
    readonly property string methodId: Config.prayMethod || Fx.usual(tz)
    // décalages avec l'heure universelle, en minutes : hier, aujourd'hui, demain (heure d'été comprise)
    property var offs: [0, 0, 0].map(() => -new Date().getTimezoneOffset())
    property string offsOf: ""
    onTzChanged: Qt.callLater(refreshTz)
    function refreshTz() { if (tzProc.running) return; tzProc.want = tz; tzProc.command = [ShellState.bin + "ambiance-helper", "tz-days", tz]; tzProc.running = true }
    Process { id: tzProc; property string want: ""
        stdout: StdioCollector { onStreamFinished: { try { const l = JSON.parse(text); if (l.length === 3) { if (JSON.stringify(l) !== JSON.stringify(pr.offs)) pr.offs = l; pr.offsOf = tzProc.want } } catch (e) {} if (tzProc.want !== pr.tz) Qt.callLater(pr.refreshTz) } } }
    Timer { interval: 600000; repeat: true; running: true; triggeredOnStart: true; onTriggered: pr.refreshTz() }

    // ---- les horaires
    property real now: Date.now()
    Timer { interval: 5000; repeat: true; running: true; onTriggered: { pr.now = Date.now(); pr.check() } }
    readonly property int dayNum: Math.floor((now / 60000 + offs[1]) / 1440)      // le jour qu'il est là-bas
    function make(k, id) {      // k : -1 hier, 0 aujourd'hui, 1 demain
        const n = dayNum + k, d = new Date(n * 864e5), T = Fx.times(d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate(), lat, lon, offs[k + 1] / 60, Fx.method(id || methodId), Config.prayAsr === "hanafite" ? 2 : 1, Config.prayShift || [])
        return { n: n, off: offs[k + 1], y: d.getUTCFullYear(), m: d.getUTCMonth() + 1, d: d.getUTCDate(), friday: d.getUTCDay() === 5, sun: T[1], t: [T[0], T[2], T[3], T[4], T[5]] }
    }
    readonly property var days: ready ? [make(-1), make(0), make(1)] : []
    function at(day, i) { return (day.n * 1440 + day.t[i] * 60 - day.off) * 60000 }      // l'instant exact, en ms
    // la prochaine : { i, at, day } ; l'Isha d'été peut tomber après minuit, elle appartient encore à la veille
    readonly property var next: {
        for (const d of days) for (let i = 0; i < 5; i++) if (at(d, i) > now) return { i: i, at: at(d, i), day: d }
        return null
    }
    // entre Fajr et le lever du soleil : { at, t, left }, sinon null. Fajr se prie jusque-là
    readonly property var dawn: {
        if (days.length < 3) return null
        const d = days[1], s = (d.n * 1440 + d.sun * 60 - d.off) * 60000
        return now >= at(d, 0) && now < s ? { at: s, t: d.sun, left: s - now } : null
    }
    readonly property int cur: dawn ? 0 : next ? next.i : -1      // celle à mettre en avant
    function till(d) { const s = Config.tr("usqu'au lever à ", "ntil sunrise at ") + hm(d.sun); return city.length > 11 ? Config.tr("J", "U") + s : Config.tr("À ", "In ") + city + Config.tr(", j", ", u") + s }
    readonly property var day: !days.length ? null : at(days[0], 4) > now ? days[0] : days[1]      // la journée à montrer
    readonly property real hour: day ? (now / 60000 + day.off - day.n * 1440) / 60 : 0
    function preview(id) { return make(day === days[0] ? -1 : 0, id) }

    readonly property var names: ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
    function name(i, d) { return i === 1 && d && d.friday ? "Jumu'a" : names[i] }
    function hm(x) { const m = ((Math.round(x * 60) % 1440) + 1440) % 1440, h = Math.floor(m / 60), p = String(m % 60).padStart(2, "0"); return Config.use12h ? ((h % 12) || 12) + ":" + p + (h < 12 ? " AM" : " PM") : String(h).padStart(2, "0") + ":" + p }
    function span(ms) { const m = Math.max(1, Math.ceil(ms / 60000)); return m < 60 ? m + " min" : Math.floor(m / 60) + " h " + String(m % 60).padStart(2, "0") }
    readonly property string hijri: day ? Fx.hijri(day.y, day.m, day.d, Config.fr) : ""
    function active(i) { return (Config.prayMute || []).indexOf(i) < 0 }
    function toggle(i) { const l = (Config.prayMute || []).slice(), k = l.indexOf(i); if (k < 0) l.push(i); else l.splice(k, 1); Config.prayMute = l }
    function shift(i, v) { const l = [0, 1, 2, 3, 4].map(k => (Config.prayShift || [])[k] || 0); l[i] = Math.max(-60, Math.min(60, l[i] + v)); Config.prayShift = l }

    // ---- le rappel
    property var note: null          // { i, name, time, hour, before, city }
    signal remind()
    property real last: Date.now()
    function check() {
        const t0 = last, t1 = now; last = t1
        if (!Config.loaded || !Config.prayOn || !ready || offsOf !== tz || t1 <= t0) return
        Ramadan.check(t0, t1)
        const warn = Config.prayBefore || 0
        for (const d of days) for (let i = 0; i < 5; i++) {
            if (!active(i)) continue
            const a = at(d, i), b = a - warn * 60000
            if (a > t0 && a <= t1) { if (t1 - a < 600000) fire(d, i, 0) }          // PC en veille à ce moment-là : 10 minutes de retard au plus
            else if (warn && b > t0 && b <= t1) fire(d, i, Math.max(1, Math.round((a - t1) / 60000)))
        }
    }
    function fire(d, i, before) {
        let n = { i: i, name: name(i, d), time: hm(d.t[i]), hour: ((d.t[i] % 24) + 24) % 24, before: before, city: city }
        if (i === 0 && !before) { n.till = till(d); n.sun = hm(d.sun) }
        if (i === 3 && !before) n = Ramadan.dress(n, d)
        // il s'affiche toujours : en jeu, en plein écran, en « Ne pas déranger ». Écran verrouillé : il attend dans les notifications
        if (Bridge.locked) keep(n)
        show(n)
    }
    function show(n) {
        note = n
        if (!Bridge.locked) remind()
        hear(Config.prayTone, n.before)
    }
    // le son, seul : le reste baisse un peu puis remonte (ambiance-helper remind)
    function hear(tone, before) {
        if (tone === "aucun") return
        const bin = ShellState.bin + "ambiance-helper"
        if (tone === "adhan" && Config.prayFile && !before) { player.running = false; player.command = [bin, "remind", Config.prayFile]; player.running = true }
        else Quickshell.execDetached([bin, "remind", tone === "adhan" ? "doux" : tone])
    }
    function sample() { const d = day, k = next; if (d && k) show({ i: k.i, name: name(k.i, k.day), time: hm(k.day.t[k.i]), hour: ((k.day.t[k.i] % 24) + 24) % 24, before: 0, city: city, till: k.i ? "" : till(k.day) }) }
    function keep(n) {
        Notifs.history = [{ id: "pray", app: Config.tr("Prières", "Prayers"), desktop: "", icon: "", image: "", summary: n.name, urgency: 1, time: Date.now(), n: null,
            body: n.sub ? n.sub : n.before ? Config.tr("À " + n.time + ", " + n.city, "At " + n.time + ", " + n.city) : Config.tr("C'était à " + n.time + ", " + n.city, "It was at " + n.time + ", " + n.city) + (n.sun ? Config.tr(". Lever du soleil à ", ". Sunrise at ") + n.sun : "") }].concat(Notifs.history.filter(x => x.id !== "pray")).slice(0, 60)
        Notifs.unread++
    }
    readonly property bool playing: player.running
    Process { id: player }
    function stop() { player.running = false }
}
