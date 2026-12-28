//@ pragma UseQApplication
//@ pragma Env QSG_RENDER_LOOP=threaded
//@ pragma AppId fr.framana.ambiances
// Coque Ambiances : la barre du haut, le dock, le centre de contrôle et les notifications de la
// maquette, dessinés par Quickshell au-dessus de KWin. Plasma garde le fond d'écran, la recherche
// et l'écran de verrouillage.
import QtQuick
import Quickshell
import Quickshell.Io
import "bar"
import "dock"
import "cc"
import "notifs"

ShellRoot {
    // le centre de contrôle : un seul, sur l'écran principal. Créé en premier : tout le reste
    // (pastilles, dock) reste devant lui.
    CCWindow { modelData: Quickshell.screens[0] }
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            id: sc
            required property var modelData
            TopBar { modelData: sc.modelData }
            Dock { modelData: sc.modelData }
            Popups { modelData: sc.modelData }
            Reserve { modelData: sc.modelData }
        }
    }

    // presse-papiers (Meta+V)
    ClipWindow { id: clipWin; modelData: Quickshell.screens[0] }
    Launcher { id: launcher; modelData: Quickshell.screens[0] }
    IpcHandler { target: "apps"; function toggle(): void { launcher.toggle() } }   // ancien nom, gardé
    IpcHandler { target: "launcher"; function toggle(): void { launcher.toggle() } }
    IpcHandler {
        target: "clip"
        function toggle(): void { clipWin.toggle() }
    }

    // voile de transition, créé en dernier : il passe devant tout
    Variants { model: Quickshell.screens; delegate: TransitionVeil {} }
    Variants { model: Quickshell.screens; delegate: SessionNotice {} }
    Variants { model: Quickshell.screens; delegate: LeaveScreen {} }
    Component.onCompleted: Watch.start()
    Variants { model: Quickshell.screens; delegate: IdleWarn {} }
    CaptureTool {}
    HelpWindow { id: helpWin; modelData: Quickshell.screens[0] }
    IpcHandler { target: "quitter"; function toggle(): void { if (ShellState.leaving) ShellState.leaving = null; else ShellState.leave("") } }
    IpcHandler { target: "aide"; function toggle(): void { helpWin.toggle() } }
    Variants { model: Quickshell.screens; delegate: Greeting {} }   // en dernier : par-dessus le voile des ambiances

    // connecté = le fond animé se fige (derrière le centre, sous une fenêtre agrandie… voir Profil.qml)
    Loader { active: Profil.hold; source: "HoldSocket.qml" }

    // raccourcis clavier (déclarés dans KDE, ils appellent « qs ipc call ... »)
    IpcHandler {
        target: "cc"
        function toggle(): void { ShellState.toggleCC() }
        function open(page: string): void { ShellState.ccPage = page; ShellState.ccOpen = true }
        function close(): void { ShellState.ccOpen = false }
    }
    IpcHandler {
        target: "ambiance"
        function set(id: string): void { Theme.apply(id) }
        function next(): void { const l = Theme.list; Theme.apply(l[(l.findIndex(a => a.id === Theme.id) + 1) % l.length].id) }
    }
    IpcHandler { target: "fond"; function etat(): string { return Profil.why || "il tourne" } }
    IpcHandler {
        target: "dnd"
        function set(minutes: int): void { Notifs.setDnd(minutes) }
    }
}
