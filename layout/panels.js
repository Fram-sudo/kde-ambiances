// Disposition de la maquette : une barre en haut (bureaux virtuels, centre de contrôle au milieu,
// zone de notification à droite) et un dock flottant en bas.
// Lancé par "install.sh --panels" (ton ancienne disposition est sauvegardée avant).
const LAUNCHERS = __LAUNCHERS__;

for (const p of panels()) p.remove();

const top = new Panel("org.kde.panel");
top.location = "top";
top.height = Math.round(gridUnit * 2.2);
top.floating = true;
top.addWidget("org.kde.plasma.pager");
top.addWidget("org.kde.plasma.panelspacer");
const cc = top.addWidget("com.framana.controlcentre");
cc.globalShortcut = "Meta+C";
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.systemtray");

const dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = Math.round(gridUnit * 3.6);
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "none";
const tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", LAUNCHERS);
tasks.writeConfig("iconSpacing", 2);
tasks.writeConfig("maxStripes", 1);
