// Disposition de la maquette. En haut, trois panneaux séparés (une pastille chacun) : les espaces
// entre eux laissent passer la souris, et les fenêtres passent dessous (elles gardent tout l'écran).
// En bas, le dock, qui se cache quand une fenêtre le recouvre.
// Lancé par install.sh (ta disposition d'avant est sauvegardée).
const LAUNCHERS = __LAUNCHERS__;

for (const p of panels()) p.remove();

function topPanel(align) {
    const p = new Panel("org.kde.panel");
    p.location = "top";
    p.height = 48;
    p.floating = true;
    p.lengthMode = "fit";
    p.alignment = align;
    p.hiding = "windowsbelow";
    return p;
}

const left = topPanel("left");
left.addWidget("com.framana.desktops");

const center = topPanel("center");
const cc = center.addWidget("com.framana.controlcentre");
cc.globalShortcut = "Meta+C";

const right = topPanel("right");
right.addWidget("com.framana.status");
right.addWidget("org.kde.plasma.systemtray");

const dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 118;
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "dodgewindows";
const d = dock.addWidget("com.framana.dock");
d.currentConfigGroup = ["General"];
d.writeConfig("launchers", LAUNCHERS);
