// Disposition de départ du bureau Ambiances : pas de panneaux KDE (la coque dessine la barre et
// le dock), le fond d'écran animé, et pas d'icônes sur le bureau (dossier vide ; tes fichiers
// restent dans ton dossier Bureau).
const all = desktops();
for (let i = 0; i < all.length; i++) {
    const d = all[i];
    d.wallpaperPlugin = "com.framana.ambiances.wallpaper";
    d.currentConfigGroup = ["General"];
    d.writeConfig("url", "file://" + userDataPath() + "/ambiances/bureau-vide");
}
