# Maintainer: Framana <https://github.com/Fram-sudo>
# Paquet construit depuis ce dossier par ./install.sh (makepkg -si).
pkgname=ambiances
pkgver=2.0.0
pkgrel=1
pkgdesc="Thème complet pour KDE Plasma 6 : 9 ambiances, barre, dock, centre de contrôle, verrouillage, connexion"
arch=('any')
url="https://github.com/Fram-sudo/kde-ambiances"
license=('MIT' 'OFL-1.1')
depends=('plasma-workspace' 'kwin' 'quickshell' 'python' 'python-gobject' 'cava' 'qt6-websockets'
         'pipewire' 'upower' 'power-profiles-daemon' 'pacman-contrib' 'libnotify' 'wl-clipboard' 'glib2' 'kscreenlocker')
optdepends=('ddcutil: luminosité des écrans externes'
            'gamemode: mode Jeu automatique'
            'obs-cmd: tuile OBS'
            'kdeconnect: tuile téléphone'
            'sddm: écran de connexion aux couleurs des ambiances')
install=ambiances.install
_gf="https://github.com/google/fonts/raw/main/ofl"
source=("Quicksand.ttf::${_gf}/quicksand/Quicksand%5Bwght%5D.ttf"
        "Nunito.ttf::${_gf}/nunito/Nunito%5Bwght%5D.ttf"
        "Outfit.ttf::${_gf}/outfit/Outfit%5Bwght%5D.ttf"
        "Inter.ttf::${_gf}/inter/Inter%5Bopsz%2Cwght%5D.ttf"
        "SpaceGrotesk.ttf::${_gf}/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf"
        "ChakraPetch-Regular.ttf::${_gf}/chakrapetch/ChakraPetch-Regular.ttf"
        "ChakraPetch-Medium.ttf::${_gf}/chakrapetch/ChakraPetch-Medium.ttf"
        "ChakraPetch-SemiBold.ttf::${_gf}/chakrapetch/ChakraPetch-SemiBold.ttf"
        "ChakraPetch-Bold.ttf::${_gf}/chakrapetch/ChakraPetch-Bold.ttf"
        "ZenKakuGothicNew-Regular.ttf::${_gf}/zenkakugothicnew/ZenKakuGothicNew-Regular.ttf"
        "ZenKakuGothicNew-Medium.ttf::${_gf}/zenkakugothicnew/ZenKakuGothicNew-Medium.ttf"
        "ZenKakuGothicNew-Bold.ttf::${_gf}/zenkakugothicnew/ZenKakuGothicNew-Bold.ttf"
        "ShipporiMincho-Regular.ttf::${_gf}/shipporimincho/ShipporiMincho-Regular.ttf"
        "ShipporiMincho-SemiBold.ttf::${_gf}/shipporimincho/ShipporiMincho-SemiBold.ttf"
        "ShipporiMincho-Bold.ttf::${_gf}/shipporimincho/ShipporiMincho-Bold.ttf")
sha256sums=('SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP' 'SKIP')

package() {
    local R="${startdir}"
    local S="${pkgdir}/usr/share"

    # commandes
    install -Dm755 "$R"/bin/ambiance "$R"/bin/ambiance-helper "$R"/bin/ambiance-detect "$R"/bin/ambiance-mode "$R"/bin/ambiance-audio -t "${pkgdir}/usr/bin"
    install -Dm755 "$R"/bridge/ambiance-bridge -t "${pkgdir}/usr/bin"
    install -Dm644 "$R"/bridge/kwin-watch.js -t "$S/ambiances/bridge"

    # données, coque Quickshell, écran de verrouillage (copié chez l'utilisateur par « ambiance setup »)
    install -Dm644 "$R"/data/ambiances.json -t "$S/ambiances/data"
    cp -r "$R"/shell "$S/ambiances/shell"
    mkdir -p "$S/ambiances/plasma"
    cp -r "$R"/plasma/lockscreen "$S/ambiances/plasma/lockscreen"

    # thèmes KDE
    mkdir -p "$S/plasma/wallpapers" "$S/plasma/desktoptheme" "$S/color-schemes" "$S/icons" "$S/konsole" "$S/sddm/themes"
    cp -r "$R"/plasma/wallpaper "$S/plasma/wallpapers/com.framana.ambiances.wallpaper"
    cp -r "$R"/build/themes/desktoptheme/* "$S/plasma/desktoptheme/"
    install -Dm644 "$R"/build/themes/color-schemes/*.colors -t "$S/color-schemes"
    cp -a "$R"/build/themes/cursors/* "$S/icons/"
    install -Dm644 "$R"/build/themes/konsole/*.colorscheme -t "$S/konsole"
    cp -r "$R"/sddm/ambiances "$S/sddm/themes/ambiances"

    # polices (OFL)
    install -Dm644 "$srcdir"/*.ttf -t "$S/fonts/ambiances"

    # services de session
    install -Dm644 "$R"/systemd/*.service "$R"/systemd/*.timer -t "${pkgdir}/usr/lib/systemd/user"

    install -Dm644 "$R"/LICENSE -t "$S/licenses/$pkgname"
}
