import QtQuick

// Lớp "không khí" cho Home: mây trôi 2 tầng, ánh chân trời nhấp nhô,
// sao nhấp nháy + sao băng (chỉ theme tối).
// Đặt giữa ảnh nền và RoadLines. Toàn bộ là texture tĩnh + transform,
// không shader, không blur -> nhẹ cho Raspberry Pi 4.
Item {
    id: root
    clip: true

    // ---- Điều khiển ----
    property bool dark: true          // nối với theme: dark: Theme.isDark
    property bool running: true       // false = tạm dừng toàn bộ animation
    property bool stars: true
    property bool meteors: true
    property real cloudSpeed: 1.0     // 2.0 = mây trôi nhanh gấp đôi

    // ---- Hiệu chỉnh theo ảnh nền (tỉ lệ 0..1) ----
    property real horizonY: 0.52
    property real vanishX: 0.497

    // ---- Asset ----
    property url cloudNight: "qrc:/assets/images/home_icon/clouds_night.png"
    property url cloudDay: "qrc:/assets/images/home_icon/clouds_day.png"
    property url glowSource: "qrc:/assets/images/home_icon/glow.png"

    readonly property bool active: running && visible
    readonly property url cloudSource: dark ? cloudNight : cloudDay

    function rnd(i, k) {              // hash giả ngẫu nhiên, cố định theo index
        var s = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453
        return s - Math.floor(s)
    }

    // ======================= Sao (theme tối) =======================
    Repeater {
        model: (root.dark && root.stars) ? 36 : 0

        delegate: Rectangle {
            required property int index
            readonly property real r1: root.rnd(index, 1)
            readonly property real r2: root.rnd(index, 2)
            readonly property real r3: root.rnd(index, 3)

            x: r1 * root.width
            y: r2 * root.height * 0.30
            width: r3 > 0.85 ? 2.5 : 1.5
            height: width
            radius: width / 2
            color: "#ffffff"
            opacity: 0.15

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: true
                paused: !root.active
                PauseAnimation { duration: 400 + r3 * 5000 }
                NumberAnimation { to: 0.85; duration: 900 + r1 * 900; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.15; duration: 1100 + r2 * 900; easing.type: Easing.InOutSine }
            }
        }
    }

    // ======================= Sao băng =======================
    Rectangle {
        id: meteor
        property real progress: 0
        property real x0: 0
        property real y0: 0
        readonly property real dx: 280
        readonly property real dy: 120

        visible: root.dark && root.meteors && progress > 0 && progress < 1
        width: 90
        height: 1.5
        radius: 1
        rotation: Math.atan2(dy, dx) * 180 / Math.PI
        x: x0 + progress * dx
        y: y0 + progress * dy
        opacity: Math.sin(Math.PI * progress) * 0.9

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 1) }
        }

        SequentialAnimation {
            loops: Animation.Infinite
            running: root.dark && root.meteors
            paused: !root.active
            PauseAnimation { duration: 9000 }
            ScriptAction {
                script: {
                    meteor.x0 = root.width * (0.10 + Math.random() * 0.50)
                    meteor.y0 = root.height * (0.03 + Math.random() * 0.10)
                }
            }
            NumberAnimation {
                target: meteor; property: "progress"
                from: 0.001; to: 0.999; duration: 900
                easing.type: Easing.OutQuad
            }
            ScriptAction { script: meteor.progress = 0 }
            PauseAnimation { duration: Math.round(6000 + Math.random() * 9000) }
        }
    }

    // ======================= Mây trôi =======================
    component CloudLayer: Item {
        id: layer
        property url source
        property real period: 300000        // ms để trôi hết 1 tile
        property bool flip: false
        property real layerOpacity: 0.6
        property real phase: 0
        property real viewWidth: 1024
        property real speed: 1.0
        property bool active: true
        readonly property real tileW: viewWidth * 2

        NumberAnimation on phase {
            from: 0; to: 1
            duration: Math.max(1000, layer.period / layer.speed)
            loops: Animation.Infinite
            running: true
            paused: !layer.active
        }

        Item {
            x: -layer.phase * layer.tileW
            width: layer.tileW * 2
            height: parent.height
            opacity: layer.layerOpacity

            Image {
                x: 0
                width: layer.tileW
                height: parent.height
                source: layer.source
                mirror: layer.flip
                fillMode: Image.Stretch
                smooth: true
                asynchronous: true
            }
            Image {
                x: layer.tileW
                width: layer.tileW
                height: parent.height
                source: layer.source
                mirror: layer.flip
                fillMode: Image.Stretch
                smooth: true
                asynchronous: true
            }
        }
    }

    // tầng xa: nhỏ hơn, mờ hơn, chậm hơn, ngược chiều gương
    CloudLayer {
        y: root.height * 0.04
        width: root.width
        height: root.height * 0.46
        viewWidth: root.width
        speed: root.cloudSpeed
        active: root.active
        source: root.cloudSource
        flip: true
        period: 420000
        layerOpacity: root.dark ? 0.40 : 0.50
    }

    // tầng gần
    CloudLayer {
        width: root.width
        height: root.height * 0.58
        viewWidth: root.width
        speed: root.cloudSpeed
        active: root.active
        source: root.cloudSource
        period: 260000
        layerOpacity: root.dark ? 0.62 : 0.75
    }

    // ======================= Ánh chân trời =======================
    Image {
        id: glow
        property real breath: 0

        width: root.width * 0.9
        height: width * 0.55
        x: root.width * root.vanishX - width / 2
        y: root.height * root.horizonY - height / 2
        source: root.glowSource
        smooth: true
        opacity: (root.dark ? 0.35 : 0.50) * (0.70 + 0.30 * breath)
        scale: 1.0 + 0.05 * breath

        SequentialAnimation on breath {
            loops: Animation.Infinite
            running: true
            paused: !root.active
            NumberAnimation { from: 0; to: 1; duration: 4500; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1; to: 0; duration: 4500; easing.type: Easing.InOutSine }
        }
    }
}
