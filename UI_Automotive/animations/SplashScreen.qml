import QtQuick
import QtQuick.Controls
import QtQuick.Shapes

Item {
    id: splash
    anchors.fill: parent

    // Signal phát ra khi splash xong → Main.qml chuyển sang HomePage
    signal finished()

    // Danh sách services cần load
    property var services: ["CAN Bus", "Bluetooth", "Audio", "AI Engine", "Navigation", "NETWORK/SERVER"]
    property int currentService: 0
    property bool allDone: false
    property bool serverCheckDone: false
    property bool serverCheckOk: false
    property bool carEntered: false
    property bool exiting: false

    function finishServerStep(ok) {
        if (splash.serverCheckDone)
            return
        splash.serverCheckOk = ok
        splash.serverCheckDone = true
        bootTimeoutTimer.stop()
        if (splash.currentService >= splash.services.length - 1) {
            splash.currentService = splash.services.length
            progressFill.width = 320
            serviceTimer.stop()
            splash.tryFinish()
        }
    }

    function tryFinish() {
        if (splash.exiting || !splash.carEntered || !splash.serverCheckDone)
            return
        if (splash.currentService < splash.services.length)
            return
        splash.exiting = true
        carExitAnim.start()
    }

    Component.onCompleted: {
        if (serverConfig.serverOnline) {
            splash.serverCheckOk = true
            splash.serverCheckDone = true
        } else {
            serverConfig.checkBootHealth(4000)
            bootTimeoutTimer.start()
        }
    }

    Connections {
        target: serverConfig
        function onBootHealthFinished(ok, latencyMs) {
            splash.finishServerStep(ok)
        }
        function onServerOnlineChanged() {
            if (serverConfig.serverOnline && !splash.serverCheckDone)
                splash.finishServerStep(true)
        }
    }

    // ── BACKGROUND ────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: "#07090f"
    }

    // ── ROAD (bottom strip) ───────────────────────────────
    Rectangle {
        id: road
        width: parent.width
        height: 90
        anchors.bottom: parent.bottom
        color: "#0a0d14"

        // Road edge line top
        Rectangle {
            width: parent.width; height: 2
            color: "#1a2535"
            anchors.top: parent.top
        }

        // Center dashed lane line
        Item {
            id: laneLineContainer
            width: parent.width
            height: 6
            anchors.verticalCenter: parent.verticalCenter
            clip: true

            Row {
                id: laneRow
                height: 6
                spacing: 0
                x: 0

                Repeater {
                    model: 30
                    Row {
                        Rectangle { width: 60; height: 6; color: "#00AFC0"; radius: 3 }
                        Rectangle { width: 40; height: 6; color: "transparent" }
                    }
                }

                NumberAnimation on x {
                    from: 0
                    to: -100
                    duration: 600
                    loops: Animation.Infinite
                    easing.type: Easing.Linear
                    running: !splash.allDone
                }
            }
        }
    }

    // ── CAR (drives in from left, stops center, then exits right) ──
    // Vẽ theo góc nhìn NGHIÊNG TỪ BÊN HÔNG (side profile), đầu xe (mũi/đèn pha)
    // luôn hướng về phía bên PHẢI vì xe đang di chuyển sang phải.
    Item {
        id: car
        width: 200
        height: 110
        y: parent.height - road.height - 90
        x: -220   // bắt đầu ngoài màn hình trái

        // === DRIVE IN ===
        SequentialAnimation {
            id: carEnterAnim
            running: false

            // 1. Xe chạy vào giữa màn hình
            NumberAnimation {
                target: car; property: "x"
                to: (splash.width - car.width) / 2
                duration: 1400
                easing.type: Easing.OutCubic
            }

            // 2. Dừng chờ loading + NETWORK/SERVER check (tối đa 5s)
            PauseAnimation { duration: 400 }

            ScriptAction {
                script: {
                    splash.carEntered = true
                    splash.tryFinish()
                }
            }
        }

        // === DRIVE OUT ===
        SequentialAnimation {
            id: carExitAnim
            running: false

            // 3. Xe lao đi sang phải
            NumberAnimation {
                target: car; property: "x"
                to: splash.width + 50
                duration: 900
                easing.type: Easing.InCubic
            }

            // 4. Kết thúc
            ScriptAction {
                script: {
                    splash.allDone = true
                    fadeOut.start()
                }
            }
        }

        // ── SHADOW dưới xe ────────────────────────────────
        Rectangle {
            width: 168; height: 12; radius: 6
            color: "#000"
            opacity: 0.4
            x: 16
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 0
        }

        // ── THÂN XE (side-profile silhouette, mũi xe bên phải) ─
        Shape {
            id: bodyShape
            x: 5; y: 24
            width: 195; height: 62
            preferredRendererType: Shape.CurveRenderer

            // Thân xe chính - dáng coupe thể thao, đuôi xe (trái, x nhỏ)
            // thấp, mui xe (phải, x lớn) dốc xuống mũi xe.
            ShapePath {
                strokeWidth: 1.5
                strokeColor: "#8a8f99"
                fillColor: "#dcdfe4"

                startX: 10; startY: 58
                PathCubic { control1X: 4;  control1Y: 55; control2X: 2;  control2Y: 49; x: 5;   y: 42 }
                PathCubic { control1X: 7;  control1Y: 35; control2X: 12; control2Y: 28; x: 20;  y: 24 }
                PathQuad  { controlX: 28;  controlY: 12; x: 46; y: 9 }
                PathLine  { x: 108; y: 7 }
                PathQuad  { controlX: 128; controlY: 8;  x: 140; y: 21 }
                PathLine  { x: 172; y: 31 }
                PathCubic { control1X: 184; control1Y: 35; control2X: 192; control2Y: 39; x: 195; y: 46 }
                PathCubic { control1X: 197; control1Y: 50; control2X: 197; control2Y: 54; x: 194; y: 58 }
                PathLine  { x: 10; y: 58 }
            }

            // Kính xe (kính chắn gió trước + kính hông), màu tối, hơi
            // trong suốt - nằm dưới đường mui, phía trên thân
            ShapePath {
                strokeWidth: 0
                fillColor: "#eb16202c"   // #16202c với alpha ~0.92

                startX: 40; startY: 22
                PathLine { x: 108; y: 20 }
                PathLine { x: 136; y: 32 }
                PathLine { x: 118; y: 36 }
                PathLine { x: 52;  y: 32 }
                PathLine { x: 40;  y: 22 }
            }

            // Highlight ánh sáng nhẹ trên mui xe cho có chiều sâu
            ShapePath {
                strokeWidth: 0
                fillColor: "#40ffffff"   // #ffffff với alpha ~0.25
                startX: 50; startY: 12
                PathLine { x: 112; y: 10 }
                PathLine { x: 112; y: 13 }
                PathLine { x: 50;  y: 15 }
                PathLine { x: 50; y: 12 }
            }
        }

        // Trụ cửa (B-pillar) chia kính hông / kính chắn gió
        Rectangle {
            x: 103; y: 32
            width: 3; height: 18
            color: "#c7cad0"
        }

        // Gương chiếu hậu (gần kính chắn gió, phía mũi xe)
        Rectangle {
            x: 148; y: 41
            width: 10; height: 6; radius: 2
            color: "#cfd3da"
        }
        Rectangle {
            x: 152; y: 38
            width: 2; height: 5
            color: "#9a9ea6"
        }

        // Cản trước / cản sau
        Rectangle {
            x: 8; y: 71
            width: 186; height: 8; radius: 3
            color: "#c0c0c0"
        }

        // ── ĐÈN PHA (mũi xe, bên phải - hướng di chuyển) ──────
        Rectangle {
            id: headlight
            x: 182; y: 58
            width: 15; height: 10; radius: 4
            color: "#eaf6ff"
            SequentialAnimation on opacity {
                loops: Animation.Infinite; running: true
                NumberAnimation { to: 1.0; duration: 600 }
                NumberAnimation { to: 0.7; duration: 600 }
            }
        }
        Rectangle {
            x: 183; y: 69
            width: 10; height: 4; radius: 2
            color: "#ffb020"
        }

        // ── ĐÈN HẬU (đuôi xe, bên trái) ───────────────────────
        Rectangle {
            id: taillight
            x: 6; y: 56
            width: 10; height: 16; radius: 4
            color: "#CC2200"
            SequentialAnimation on opacity {
                loops: Animation.Infinite; running: true
                NumberAnimation { to: 1.0; duration: 500 }
                NumberAnimation { to: 0.4; duration: 500 }
            }
        }

        // Cánh gió đuôi xe (spoiler) - nằm ở phía đuôi (trái)
        Rectangle {
            x: 34; y: 22
            width: 46; height: 4; radius: 2
            color: "#c9ccd2"
        }
        Rectangle { x: 34; y: 22;  width: 3; height: 8; radius: 1; color: "#c9ccd2" }
        Rectangle { x: 77; y: 22;  width: 3; height: 8; radius: 1; color: "#c9ccd2" }

        // LED strip dọc hông xe
        Rectangle {
            x: 18; y: 73
            width: 164; height: 3; radius: 1.5
            color: "#00C8D8"
            SequentialAnimation on opacity {
                loops: Animation.Infinite; running: true
                NumberAnimation { to: 1.0; duration: 700 }
                NumberAnimation { to: 0.3; duration: 700 }
            }
        }

        // ── BÁNH XE ───────────────────────────────────────
        // Bánh sau (đuôi xe, bên trái)
        Item {
            id: rearWheel
            x: 14
            width: 36; height: 36
            anchors.bottom: parent.bottom; anchors.bottomMargin: 2

            Rectangle { anchors.fill: parent; radius: 18; color: "#1A1A1A"; border.color: "#444"; border.width: 2 }
            Rectangle { width: 23; height: 23; radius: 11.5; color: "#2E2E2E"; anchors.centerIn: parent }
            Rectangle { width: 8; height: 8; radius: 4; color: "#555"; anchors.centerIn: parent }

            Item {
                anchors.fill: parent
                RotationAnimation on rotation {
                    from: 0; to: -360; duration: 500
                    loops: Animation.Infinite; easing.type: Easing.Linear
                    running: !splash.allDone
                }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.topMargin: 3 }
                Rectangle { width: 15; height: 2; radius: 1; color: "#666"; anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 3 }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; rotation: 45; anchors.centerIn: parent }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; rotation: -45; anchors.centerIn: parent }
            }
        }

        // Bánh trước (mũi xe, bên phải)
        Item {
            id: frontWheel
            x: 150
            width: 36; height: 36
            anchors.bottom: parent.bottom; anchors.bottomMargin: 2

            Rectangle { anchors.fill: parent; radius: 18; color: "#1A1A1A"; border.color: "#444"; border.width: 2 }
            Rectangle { width: 23; height: 23; radius: 11.5; color: "#2E2E2E"; anchors.centerIn: parent }
            Rectangle { width: 8; height: 8; radius: 4; color: "#555"; anchors.centerIn: parent }

            Item {
                anchors.fill: parent
                RotationAnimation on rotation {
                    from: 0; to: -360; duration: 500
                    loops: Animation.Infinite; easing.type: Easing.Linear
                    running: !splash.allDone
                }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.topMargin: 3 }
                Rectangle { width: 15; height: 2; radius: 1; color: "#666"; anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 3 }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; rotation: 45; anchors.centerIn: parent }
                Rectangle { width: 2; height: 15; radius: 1; color: "#666"; rotation: -45; anchors.centerIn: parent }
            }
        }
    }

    // ── SPEED LINES (motion blur khi xe chạy) ─────────────
    Repeater {
        model: 4
        delegate: Rectangle {
            property real baseY: 420 + index * 14
            width: 80 + index * 20
            height: 2
            radius: 1
            color: "#00C8D8"
            opacity: 0
            y: baseY
            x: -width

            SequentialAnimation on x {
                loops: Animation.Infinite
                running: true
                PauseAnimation { duration: index * 120 }
                NumberAnimation { from: -80; to: splash.width + 100; duration: 350; easing.type: Easing.Linear }
            }

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: true
                PauseAnimation { duration: index * 120 }
                NumberAnimation { to: 0.5; duration: 50 }
                NumberAnimation { to: 0.5; duration: 250 }
                NumberAnimation { to: 0;   duration: 50 }
            }
        }
    }

    // ── LOGO + BRAND ──────────────────────────────────────
    Column {
        id: brandBlock
        anchors.top:              parent.top
        anchors.topMargin:        80
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        opacity: 0

        NumberAnimation on opacity {
            from: 0; to: 1; duration: 800
            easing.type: Easing.OutCubic
            running: true
        }

        Text {
            text: "IVI AUTOMOTIVE"
            color: "#FFFFFF"
            font.pixelSize: 32
            font.letterSpacing: 6
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: "Intelligent Vehicle Interface"
            color: "#2e3a52"
            font.pixelSize: 13
            font.letterSpacing: 2
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Divider line
        Rectangle {
            width: 60; height: 1; color: "#00AFC0"; opacity: 0.6
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // ── SERVICE LOADING LIST ──────────────────────────────
    Column {
        id: serviceBlock
        anchors.top:              brandBlock.bottom
        anchors.topMargin:        40
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10
        opacity: 0

        SequentialAnimation on opacity {
            running: true
            NumberAnimation { from: 0; to: 1; duration: 800; easing.type: Easing.OutCubic }
        }

        Repeater {
            id: serviceRepeater
            model: splash.services

            delegate: Row {
                spacing: 10
                anchors.horizontalCenter: parent.horizontalCenter

                // Status icon
                Rectangle {
                    id: statusDot
                    width: 16; height: 16; radius: 8
                    readonly property bool isServerItem: index === splash.services.length - 1
                    readonly property bool serverOffline: isServerItem && index < splash.currentService && !splash.serverCheckOk
                    color: serverOffline ? "#F59E0B"
                         : index < splash.currentService ? "#10b981"
                         : index === splash.currentService ? "#00AFC0"
                         : "#1e2535"
                    border.color: index === splash.currentService ? "#00AFC0" : "transparent"
                    border.width: 1

                    // Spinner cho current item
                    RotationAnimation on rotation {
                        from: 0; to: 360; duration: 800
                        loops: Animation.Infinite
                        easing.type: Easing.Linear
                        running: index === splash.currentService
                    }

                    // Checkmark
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        color: "#ffffff"
                        anchors.centerIn: parent
                        visible: index < splash.currentService
                    }
                }

                Text {
                    readonly property bool isServerItem: index === splash.services.length - 1
                    readonly property bool serverOffline: isServerItem && index < splash.currentService && !splash.serverCheckOk
                    text: modelData
                    color: serverOffline ? "#F59E0B"
                         : index < splash.currentService  ? "#10b981"
                         : index === splash.currentService ? "#c8d0de"
                         : "#2e3a52"
                    font.pixelSize: 13
                    font.letterSpacing: 1
                    width: 150
                }

                Text {
                    readonly property bool isServerItem: index === splash.services.length - 1
                    readonly property bool serverOffline: isServerItem && index < splash.currentService && !splash.serverCheckOk
                    text: serverOffline ? "Server offline"
                        : isServerItem && index < splash.currentService ? "Online"
                        : index < splash.currentService  ? "Ready"
                        : index === splash.currentService ? (isServerItem ? "Checking..." : "Loading...")
                        : "Waiting"
                    color: serverOffline ? "#F59E0B"
                         : index < splash.currentService  ? "#10b981"
                         : index === splash.currentService ? "#00AFC0"
                         : "#1e2a3a"
                    font.pixelSize: 11
                    width: 100
                }
            }
        }
    }

    // ── PROGRESS BAR ─────────────────────────────────────
    Item {
        id: progressArea
        width: 320; height: 6
        anchors.top: serviceBlock.bottom; anchors.topMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter

        Rectangle {
            anchors.fill: parent; radius: 3; color: "#0d1221"
        }

        Rectangle {
            id: progressFill
            width: 0; height: 6; radius: 3
            color: "#00AFC0"

            Behavior on width {
                NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
            }
        }
    }

    Text {
        id: progressPct
        anchors.top: progressArea.bottom; anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#2e3a52"; font.pixelSize: 11
        text: Math.round((splash.currentService / splash.services.length) * 100) + "%"
    }

    // ── FADE OUT OVERLAY ──────────────────────────────────
    Rectangle {
        id: fadeOverlay
        anchors.fill: parent
        color: "#07090f"
        opacity: 0

        NumberAnimation {
            id: fadeOut
            target: fadeOverlay
            property: "opacity"
            from: 0; to: 1
            duration: 600
            easing.type: Easing.InCubic
            running: false
            onStopped: splash.finished()
        }
    }

    // ── TIMERS ────────────────────────────────────────────
    Timer {
        id: startTimer
        interval: 300; repeat: false; running: true
        onTriggered: {
            carEnterAnim.start()
            serviceTimer.start()
        }
    }

    Timer {
        id: bootTimeoutTimer
        interval: 5000; repeat: false; running: false
        onTriggered: {
            splash.finishServerStep(serverConfig.serverOnline)
        }
    }

    Timer {
        id: serviceTimer
        interval: 380; repeat: true; running: false
        onTriggered: {
            if (splash.currentService < splash.services.length - 1) {
                splash.currentService++
                progressFill.width = (splash.currentService / splash.services.length) * 320
            } else if (splash.currentService === splash.services.length - 1 && splash.serverCheckDone) {
                splash.currentService = splash.services.length
                progressFill.width = 320
                serviceTimer.stop()
                splash.tryFinish()
            }
        }
    }
}
