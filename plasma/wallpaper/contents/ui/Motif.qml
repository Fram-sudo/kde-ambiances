// Motifs animés de chaque ambiance : pétales, lucioles, néon, encre, pluie, nuages,
// ville la nuit (calme, rien ne défile), bulles, aurore.
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string motif: "petals"
    property color accent: "white"
    property bool running: true
    property real k: 1
    clip: true

    function rnd(seed) { const x = Math.sin(seed * 9301 + 49297) * 233280; return x - Math.floor(x); }

    // ---------------- Sakura : pétales qui tombent en tournoyant
    Repeater {
        model: root.motif === "petals" ? 22 : 0
        delegate: Item {
            id: pet
            required property int index
            readonly property real r1: root.rnd(index + 1)
            readonly property real r2: root.rnd(index + 50)
            x: r1 * root.width
            y: -30
            width: (9 + 5 * r2) * root.k; height: (7 + 3 * r1) * root.k
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "#f9a8d4"; opacity: 0.8
                topRightRadius: 0; bottomLeftRadius: 0
            }
            SequentialAnimation on y {
                running: root.running; loops: Animation.Infinite
                PauseAnimation { duration: pet.r2 * 9000 }
                NumberAnimation { from: -30; to: root.height + 30; duration: (10000 + 7000 * pet.r1) }
            }
            NumberAnimation on rotation { running: root.running; loops: Animation.Infinite; from: 0; to: 540; duration: 7000 + 5000 * pet.r2 }
            transform: Translate {
                SequentialAnimation on x {
                    running: root.running; loops: Animation.Infinite
                    NumberAnimation { from: 0; to: 80 * root.k; duration: 4000; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 80 * root.k; to: 0; duration: 4000; easing.type: Easing.InOutSine }
                }
            }
        }
    }

    // ---------------- Forêt : lucioles qui flottent et clignotent
    Repeater {
        model: root.motif === "fireflies" ? 24 : 0
        delegate: Rectangle {
            id: fly
            required property int index
            readonly property real r1: root.rnd(index + 3)
            readonly property real r2: root.rnd(index + 70)
            x: (0.03 + 0.94 * r1) * root.width
            y: (0.15 + 0.75 * r2) * root.height
            width: 5 * root.k; height: width; radius: width / 2
            color: "#e7f5a2"
            opacity: 0.1
            SoftBlob { cx: parent.width / 2; cy: parent.height / 2; rx: 9 * root.k; ry: rx; color: "#88e7f5a2" }
            SequentialAnimation on opacity {
                running: root.running; loops: Animation.Infinite
                PauseAnimation { duration: fly.r1 * 2500 }
                NumberAnimation { to: 1; duration: 900 + 1200 * fly.r2; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.1; duration: 900 + 1200 * fly.r1; easing.type: Easing.InOutSine }
            }
            transform: Translate {
                SequentialAnimation on x { running: root.running; loops: Animation.Infinite
                    NumberAnimation { to: 30 * root.k; duration: 5000 + 4000 * fly.r2; easing.type: Easing.InOutSine }
                    NumberAnimation { to: -20 * root.k; duration: 5000 + 3000 * fly.r1; easing.type: Easing.InOutSine } }
                SequentialAnimation on y { running: root.running; loops: Animation.Infinite
                    NumberAnimation { to: -24 * root.k; duration: 6000 + 3000 * fly.r1; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 12 * root.k; duration: 6000 + 3000 * fly.r2; easing.type: Easing.InOutSine } }
            }
        }
    }

    // ---------------- Néon : lignes de balayage et bande lumineuse
    Item {
        anchors.fill: parent
        visible: root.motif === "scanlines"
        Column {
            anchors.fill: parent
            Repeater {
                model: root.motif === "scanlines" ? Math.ceil(root.height / 4) : 0
                Rectangle { width: root.width; height: 4; color: "transparent"; Rectangle { width: parent.width; height: 1; color: "#08ffffff" } }
            }
        }
        Rectangle {
            width: parent.width; height: 140 * root.k
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.5; color: "#1722d3ee" }
                GradientStop { position: 1; color: "transparent" }
            }
            NumberAnimation on y { running: root.running && root.motif === "scanlines"; loops: Animation.Infinite; from: -140 * root.k; to: root.height; duration: 9000 }
        }
    }

    // ---------------- Encre : ensō qui se dessine, taches qui respirent, sceau rouge
    Item {
        anchors.fill: parent
        visible: root.motif === "ink"
        Repeater {
            model: root.motif === "ink" ? 5 : 0
            delegate: Rectangle {
                id: blot
                required property int index
                readonly property real r1: root.rnd(index + 11)
                x: (0.05 + 0.85 * r1) * root.width
                y: (0.1 + 0.75 * root.rnd(index + 21)) * root.height
                width: (120 + 140 * root.rnd(index + 31)) * root.k; height: width
                color: "transparent"
                SoftBlob { cx: blot.width / 2; cy: blot.width / 2; rx: blot.width / 2; ry: rx; color: "#1a1d1b18" }
                SequentialAnimation on scale { running: root.running; loops: Animation.Infinite
                    NumberAnimation { from: 0.8; to: 1.25; duration: 14000 + 10000 * blot.r1; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.25; to: 0.8; duration: 14000 + 10000 * blot.r1; easing.type: Easing.InOutSine } }
            }
        }
        Shape {
            id: enso
            width: 620 * root.k; height: width
            anchors.right: parent.right; anchors.rightMargin: 70 * root.k
            y: 150 * root.k
            opacity: 0.1
            preferredRendererType: Shape.CurveRenderer
            property real progress: 0
            NumberAnimation on progress { running: root.motif === "ink"; from: 0; to: 1; duration: 3200; easing.type: Easing.OutCubic }
            ShapePath {
                strokeColor: "#1d1b18"; strokeWidth: 34 * root.k; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: enso.width / 2; centerY: enso.height / 2; radiusX: enso.width * 0.43; radiusY: radiusX; startAngle: -80; sweepAngle: 320 * enso.progress }
            }
        }
        Rectangle {
            x: 70 * root.k; y: parent.height - 166 * root.k
            width: 46 * root.k; height: width; radius: 6 * root.k
            color: "#b3261e"; opacity: 0.55; rotation: -4
        }
    }

    // ---------------- Lo-fi : pluie fine et halo de lampe
    Item {
        anchors.fill: parent
        visible: root.motif === "rain"
        SoftBlob {
            cx: parent.width - 230 * root.k; cy: 210 * root.k
            rx: 90 * root.k; ry: rx; color: "#8cffb4a2"
            SequentialAnimation on opacity { running: root.running && root.motif === "rain"; loops: Animation.Infinite
                NumberAnimation { to: 0.6; duration: 3000; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 3000; easing.type: Easing.InOutSine } }
        }
        Repeater {
            model: root.motif === "rain" ? 60 : 0
            delegate: Rectangle {
                id: drop
                required property int index
                readonly property real r1: root.rnd(index + 5)
                x: r1 * (root.width + 40 * root.k)
                y: -80 * root.k
                width: 1; height: (30 + 30 * root.rnd(index + 9)) * root.k
                gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "#59ffdcf0" } }
                rotation: 2.3
                SequentialAnimation on y { running: root.running; loops: Animation.Infinite
                    PauseAnimation { duration: drop.r1 * 1500 }
                    NumberAnimation { from: -60 * root.k; to: root.height; duration: 900 + 700 * root.rnd(drop.index + 13) } }
            }
        }
    }

    // ---------------- Golden hour : soleil bas et nuages qui passent lentement
    Item {
        anchors.fill: parent
        visible: root.motif === "clouds"
        SoftBlob { cx: parent.width / 2; cy: parent.height * 0.58; rx: 260 * root.k; ry: rx; core: 0.25; color: "#e6ffd6a5" }
        Repeater {
            model: root.motif === "clouds" ? 6 : 0
            delegate: Item {
                id: cloud
                required property int index
                readonly property real r1: root.rnd(index + 17)
                y: (0.06 + 0.4 * r1) * root.height
                width: (260 + 180 * root.rnd(index + 23)) * root.k; height: (60 + 40 * r1) * root.k
                SoftBlob { cx: cloud.width / 2; cy: cloud.height / 2; rx: cloud.width / 2; ry: cloud.height / 2; core: 0.3; color: "#80ffffff" }
                NumberAnimation on x { running: root.running; loops: Animation.Infinite; from: -cloud.width - cloud.r1 * root.width; to: root.width + 40; duration: 50000 + 40000 * cloud.r1 }
            }
        }
    }

    // ---------------- Course de rue : ville la nuit, tout est calme (pas de défilement)
    Item {
        anchors.fill: parent
        visible: root.motif === "city"
        SoftBlob {
            cx: parent.width / 2; cy: parent.height + 40 * root.k
            rx: 650 * root.k; ry: 260 * root.k; color: "#4dff9f1c"
            SequentialAnimation on opacity { running: root.running && root.motif === "city"; loops: Animation.Infinite
                NumberAnimation { to: 0.7; duration: 8000; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 8000; easing.type: Easing.InOutSine } }
        }
        Repeater {
            model: root.motif === "city" ? [[0, 90, 120], [80, 60, 190], [135, 110, 150], [240, 50, 230], [285, 120, 170], [400, 70, 210], [465, 140, 130], [600, 60, 250], [655, 100, 180], [750, 130, 140], [875, 55, 220], [925, 120, 160], [1040, 80, 240], [1115, 120, 150], [1230, 60, 200], [1285, 155, 130]] : []
            delegate: Rectangle {
                required property var modelData
                x: modelData[0] / 1440 * root.width; width: modelData[1] / 1440 * root.width + 1
                height: modelData[2] * root.k; y: root.height - height
                color: "#08090c"
            }
        }
        Repeater {
            model: root.motif === "city" ? 46 : 0
            delegate: Rectangle {
                id: win
                required property int index
                readonly property real r1: root.rnd(index + 41)
                x: (0.01 + 0.98 * r1) * root.width
                y: root.height - (10 + 210 * root.rnd(index + 43)) * root.k
                width: 4 * root.k; height: 6 * root.k; radius: 1
                color: ["#ffb347", "#ffd29a", "#ff9f1c"][index % 3]
                opacity: 0.2
                SequentialAnimation on opacity { running: root.running; loops: Animation.Infinite
                    PauseAnimation { duration: win.r1 * 9000 }
                    NumberAnimation { to: 0.9; duration: 1600 }
                    PauseAnimation { duration: 3000 + 6000 * root.rnd(win.index + 47) }
                    NumberAnimation { to: 0.15; duration: 1600 } }
            }
        }
        Repeater {
            model: root.motif === "city" ? [[34, 0.12, 260, "#ff5a4e", 9000], [26, 0.56, 320, "#ffd29a", 11000], [40, 0.78, 200, "#ff9f1c", 8000]] : []
            delegate: Rectangle {
                required property var modelData
                x: modelData[1] * root.width; y: root.height - modelData[0] * root.k
                width: modelData[2] * root.k; height: 2; radius: 1
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "transparent" } GradientStop { position: 0.5; color: modelData[3] } GradientStop { position: 1; color: "transparent" } }
                opacity: 0
                SequentialAnimation on opacity { running: root.running; loops: Animation.Infinite
                    NumberAnimation { to: 0.55; duration: modelData[4] * 0.45; easing.type: Easing.InOutSine }
                    PauseAnimation { duration: modelData[4] * 0.1 }
                    NumberAnimation { to: 0; duration: modelData[4] * 0.45; easing.type: Easing.InOutSine } }
            }
        }
    }

    // ---------------- Abysses : bulles qui montent et reflets
    Item {
        anchors.fill: parent
        visible: root.motif === "bubbles"
        Repeater {
            model: root.motif === "bubbles" ? 26 : 0
            delegate: Rectangle {
                id: bub
                required property int index
                readonly property real r1: root.rnd(index + 61)
                x: (0.02 + 0.96 * r1) * root.width
                y: root.height + 20
                width: (4 + 10 * root.rnd(index + 63)) * root.k; height: width; radius: width / 2
                color: "#1affffff"; border.color: "#8c5eead4"; border.width: 1
                SequentialAnimation on y { running: root.running; loops: Animation.Infinite
                    PauseAnimation { duration: bub.r1 * 8000 }
                    NumberAnimation { from: root.height + 20; to: -30; duration: 8000 + 8000 * root.rnd(bub.index + 67); easing.type: Easing.InQuad } }
                transform: Translate { SequentialAnimation on x { running: root.running; loops: Animation.Infinite
                    NumberAnimation { to: 14 * root.k; duration: 2500; easing.type: Easing.InOutSine }
                    NumberAnimation { to: -8 * root.k; duration: 2500; easing.type: Easing.InOutSine } } }
            }
        }
    }

    // ---------------- Aurore : rubans qui ondulent et étoiles
    Item {
        anchors.fill: parent
        visible: root.motif === "aurora"
        Repeater {
            model: root.motif === "aurora" ? 40 : 0
            delegate: Rectangle {
                id: star
                required property int index
                x: root.rnd(index + 81) * root.width; y: root.rnd(index + 83) * root.height * 0.6
                width: 2; height: 2; radius: 1; color: "white"
                SequentialAnimation on opacity { running: root.running; loops: Animation.Infinite
                    NumberAnimation { to: 0.2; duration: 1500 + 2000 * root.rnd(star.index + 85) }
                    NumberAnimation { to: 1; duration: 1500 + 2000 * root.rnd(star.index + 87) } }
            }
        }
        Repeater {
            model: root.motif === "aurora" ? [[0.17, 0.3, 620, 150, "#4d7cf2c4", 14000], [0.2, 0.62, 560, 130, "#40788cff", 17000], [0.3, 0.45, 640, 120, "#38be78ff", 19000], [0.26, 0.8, 420, 110, "#407cf2c4", 15000]] : []
            delegate: Item {
                id: rib
                required property var modelData
                anchors.fill: parent
                SoftBlob { cx: rib.modelData[1] * root.width; cy: rib.modelData[0] * root.height; rx: rib.modelData[2] * root.k; ry: rib.modelData[3] * root.k; core: 0.15; color: rib.modelData[4] }
                transform: [
                    Translate { SequentialAnimation on x { running: root.running; loops: Animation.Infinite
                        NumberAnimation { to: 0.06 * root.width; duration: rib.modelData[5]; easing.type: Easing.InOutSine }
                        NumberAnimation { to: -0.06 * root.width; duration: rib.modelData[5]; easing.type: Easing.InOutSine } } },
                    Scale { origin.y: rib.modelData[0] * root.height; SequentialAnimation on yScale { running: root.running; loops: Animation.Infinite
                        NumberAnimation { to: 1.25; duration: rib.modelData[5]; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 0.8; duration: rib.modelData[5]; easing.type: Easing.InOutSine } } }
                ]
            }
        }
    }
}
