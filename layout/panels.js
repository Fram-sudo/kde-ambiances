// Disposition de la maquette : une barre transparente en haut (trois pastilles dessinées par le
// centre de contrôle, puis les icônes des applis en arrière-plan), et le dock en bas.
// Lancé par install.sh (ta disposition d'avant est sauvegardée).
const LAUNCHERS = __LAUNCHERS__;

for (const p of panels()) p.remove();

const top = new Panel("org.kde.panel");
top.location = "top";
top.height = 48;
top.floating = true;
top.hiding = "none";
const cc = top.addWidget("com.framana.controlcentre");
cc.globalShortcut = "Meta+C";
top.addWidget("org.kde.plasma.systemtray");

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

