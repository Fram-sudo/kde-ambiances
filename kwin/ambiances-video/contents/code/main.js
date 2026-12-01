// Quand un lecteur vidéo ou un navigateur passe en plein écran, on active le mode Vidéo
// (via une unité systemd utilisateur, KWin ne lance pas de programmes lui-même).
const VIDEO = /mpv|vlc|haruna|celluloid|smplayer|totem|kodi|firefox|chromium|chrome|brave|vivaldi|jellyfin|stremio/i;
let active = false;

function check() {
    const any = workspace.windowList().some(w => w.fullScreen && w.normalWindow && VIDEO.test(String(w.resourceClass) + " " + String(w.resourceName)));
    if (any === active) return;
    active = any;
    callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1", "org.freedesktop.systemd1.Manager", "StartUnit",
             any ? "ambiance-video-on.service" : "ambiance-video-off.service", "replace");
}
function hook(w) { w.fullScreenChanged.connect(check); }

workspace.windowList().forEach(hook);
workspace.windowAdded.connect(w => { hook(w); check(); });
workspace.windowRemoved.connect(check);
