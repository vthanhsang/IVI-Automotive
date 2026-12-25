import QtQuick
import theme 1.0
import Qt5Compat.GraphicalEffects

Item {
    id: aipage
    anchors.fill: parent
    clip: true

    property int languageRevision: 0
    Connections {
        target: typeof languageManager !== "undefined" ? languageManager : null
        function onLanguageChanged() { aipage.languageRevision++ }
    }

    // màu quầng sáng nền: xanh nhạt khi idle, đổi theo trạng thái khi hoạt động
    property color glowColor: main.aiState === "idle" ? Theme.mpAccent : main.stateColor
    Behavior on glowColor { ColorAnimation { duration: 300 } }

    // =========================================================
    // NÚT DẠNG VIÊN THUỐC (kính mờ / tô màu)
    // =========================================================
    component PillButton: Item {
        id: pb

        property string text: ""
        property color tint: "#2F80ED"
        property bool active: true      // true = tô màu tint, false = kính mờ

        signal clicked()
        signal down()
        signal up()

        height: 32
        scale: ma.pressed ? 0.95 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: pb.active ? pb.tint
                             : (ma.pressed ? Theme.mpGlassPressed : Theme.mpGlassFill)
            border.width: 1
            border.color: pb.active ? Qt.rgba(1, 1, 1, 0.3) : Theme.mpGlassStroke

            Behavior on color { ColorAnimation { duration: 150 } }
        }

        Text {
            anchors.centerIn: parent
            text: pb.text
            font.pixelSize: 12
            font.weight: Font.Medium
            color: pb.active ? "#FFFFFF" : Theme.mpTextPrimary
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: pb.clicked()
            onPressed: pb.down()
            onReleased: pb.up()
            onCanceled: pb.up()
        }
    }

    // =========================================================
    // BACKGROUND
    // =========================================================
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mpAiBgTop }
            GradientStop { position: 0.7; color: Theme.background }
        }
    }

    // quầng sáng lớn phía sau robot
    RadialGradient {
        width: 640
        height: 480
        x: aipage.width / 2 - width / 2
        y: main.y + avatarai.y + avatarai.height / 2 - height / 2
        horizontalRadius: width / 2
        verticalRadius: height / 2

        gradient: Gradient {
            GradientStop { position: 0.0;  color: Qt.rgba(aipage.glowColor.r, aipage.glowColor.g, aipage.glowColor.b, Theme.isDark ? 0.30 : 0.22) }
            GradientStop { position: 0.55; color: Qt.rgba(aipage.glowColor.r, aipage.glowColor.g, aipage.glowColor.b, 0.10) }
            GradientStop { position: 1.0;  color: "transparent" }
        }
    }

    // vòng tròn đồng tâm kiểu radar
    Repeater {
        model: [360, 520, 700]

        Rectangle {
            width: modelData
            height: modelData
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Theme.mpGlassStroke
            opacity: 0.65 - index * 0.2
            x: aipage.width / 2 - width / 2
            y: main.y + avatarai.y + avatarai.height / 2 - height / 2
        }
    }

    // hạt sáng bay lên chậm
    Repeater {
        model: 14

        Rectangle {
            id: particle

            readonly property real seed: ((index * 7919) % 101) / 101

            width: 2 + seed * 3
            height: width
            radius: width / 2
            color: Theme.mpAccentLight

            x: ((index * 5 + 3) % 14) / 14 * aipage.width + seed * 20
            y: aipage.height + 10

            opacity: (Theme.isDark ? 0.55 : 0.4)
                     * Math.sin(Math.PI * Math.max(0, Math.min(1, 1 - (y + 10) / (aipage.height + 20))))

            SequentialAnimation {
                running: aipage.visible
                PauseAnimation { duration: index * 650 }
                NumberAnimation {
                    target: particle
                    property: "y"
                    from: aipage.height + 10
                    to: -10
                    duration: 9000 + (index % 5) * 1800
                    loops: Animation.Infinite
                }
            }
        }
    }

    // =========================================================
    // HEADER
    // =========================================================
    Item {
        id: header
        width: 880
        height: 40
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20

        // icon trong vòng kính
        Rectangle {
            id: botBadge
            width: 40
            height: 40
            radius: 20
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.mpGlassFill
            border.width: 1
            border.color: Theme.mpGlassStroke

            Image {
                id: imgbot
                width: 22
                height: 22
                anchors.centerIn: parent
                source: "../assets/images/bot.svg"
                sourceSize: Qt.size(44, 44)
                fillMode: Image.PreserveAspectFit
                visible: false
            }
            ColorOverlay {
                anchors.fill: imgbot
                source: imgbot
                color: Theme.mpAccent
            }
        }

        Text {
            id: textheader
            text: qsTr("AI Assistant")
            anchors.left: botBadge.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.mpTextPrimary
            font.pixelSize: 18
            font.bold: true
        }

        // ── TEST PANEL (gọn lại thành 1 hàng) ───────────────
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            // trạng thái kết nối + state + mode
            Rectangle {
                height: 32
                width: statusRow.width + 22
                radius: 16
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.mpGlassFill
                border.width: 1
                border.color: Theme.mpGlassStroke

                Row {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 6

                    Rectangle {
                        width: 9; height: 9; radius: 4.5
                        anchors.verticalCenter: parent.verticalCenter
                        color: aiAssistant.connected ? "#22C55E" : "#EF4444"
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.mpTextSecondary
                        font.pixelSize: 11
                        text: main.stateLabel + "  |  " + aiAssistant.mode
                    }
                }
            }

            // mic level dạng vạch
            Row {
                spacing: 3
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: 10

                    Rectangle {
                        readonly property bool lit: aiAssistant.level > index / 10

                        width: 4
                        height: 14
                        radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: lit ? (index / 10 > 0.6 ? "#EF4444" : "#22C55E")
                                   : Theme.mpTrack
                    }
                }
            }

            // Kết nối / kết nối lại
            PillButton {
                width: 84
                anchors.verticalCenter: parent.verticalCenter
                text: { aipage.languageRevision; return aiAssistant.connected ? qsTr("Connected") : qsTr("Connect") }
                active: !aiAssistant.connected
                tint: Theme.mpAccent
                onClicked: if (!aiAssistant.connected) aiAssistant.connectToServer()
            }

            // Wake-word "Hey Sory"
            PillButton {
                width: 86
                anchors.verticalCenter: parent.verticalCenter
                text: { aipage.languageRevision; return aiAssistant.wakeWordEnabled ? qsTr("Wake: ON") : qsTr("Wake: OFF") }
                active: aiAssistant.wakeWordEnabled
                tint: aiAssistant.wakeWordReady ? "#22C55E" : "#F59E0B"
                onClicked: aiAssistant.toggleWakeWord()
            }

            // Auto listen (VAD)
            PillButton {
                width: 80
                anchors.verticalCenter: parent.verticalCenter
                text: { aipage.languageRevision; return aiAssistant.listening ? qsTr("Auto: ON") : qsTr("Auto: OFF") }
                active: aiAssistant.listening
                tint: "#22C55E"
                onClicked: aiAssistant.toggleListening()
            }

            // Tap to talk (1 chạm)
            PillButton {
                width: 96
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    aipage.languageRevision
                    if (aiAssistant.stateName === "recording")
                        return qsTr("Stop")
                    if (aiAssistant.stateName === "listening")
                        return qsTr("Listening...")
                    return qsTr("Tap to talk")
                }
                active: true
                tint: aiAssistant.stateName === "recording" ? "#EF4444"
                    : aiAssistant.stateName === "listening" ? "#22C55E"
                    : Theme.mpAccent
                onClicked: aiAssistant.triggerVoiceCommand()
            }
        }
    }

    // Lỗi (nếu có)
    Text {
        visible: aiAssistant.errorMessage !== ""
        anchors.right: header.right
        anchors.top: header.bottom
        anchors.topMargin: 6
        width: 400
        horizontalAlignment: Text.AlignRight
        wrapMode: Text.WordWrap
        color: "#EF4444"
        font.pixelSize: 11
        text: aiAssistant.errorMessage
    }

    // =========================================================
    // CONTENT BOT
    // =========================================================
    Item {
        id: main
        width: 880
        height: 455
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: header.bottom
        anchors.topMargin: 36

        // aiState suy ra từ controller thật
        property string aiState: {
            switch (aiAssistant.stateName) {
            case "listening":
            case "recording": return "listening"
            case "thinking":  return "thinking"
            case "speaking":  return "speaking"
            default:          return "idle"
            }
        }
        property string assistantName: "Sory"
        property string responseText: aiAssistant.lastReply

        readonly property color stateColor: aiState === "listening" ? "#22C55E"
                                           : aiState === "speaking"  ? "#2F80ED"
                                           : aiState === "thinking"  ? "#F59E0B"
                                           : "#4A4E63"
        readonly property string stateLabel: {
            aipage.languageRevision
            switch (aiAssistant.stateName) {
            case "disconnected": return qsTr("Offline")
            case "idle":         return qsTr("Ready")
            case "standby":      return qsTr("Say \"Hey Sory\"")
            case "listening":    return qsTr("Listening")
            case "recording":    return qsTr("Recording...")
            case "thinking":     return qsTr("Thinking...")
            case "speaking":     return qsTr("Speaking...")
            }
            return ""
        }

        property real eyeBaseHeight: 16
        property real browOffset: 0
        property real browTilt: 0

        onAiStateChanged: {
            if (aiState === "listening") { eyeBaseHeight = 20; browOffset = -4; browTilt = 8 }
            else if (aiState === "speaking") { eyeBaseHeight = 16; browOffset = -1; browTilt = 0 }
            else { eyeBaseHeight = 16; browOffset = 0; browTilt = 0 }
        }
        Behavior on eyeBaseHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on browOffset    { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on browTilt      { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        // ── AVATAR AI (robot mascot) ───────────────────────
        Item {
            id: avatarai
            width: 220; height: 180
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 40

            // ── trạng thái dùng chung ──
            property string st: main.aiState

            property color faceColor: st === "listening" ? "#3DF5A5"
                                    : st === "thinking"  ? "#FFC04D"
                                    : "#19E3FF"
            Behavior on faceColor { ColorAnimation { duration: 250 } }

            property real eyeH: st === "listening" ? 21 : st === "thinking" ? 12 : 16
            Behavior on eyeH { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            property real lid: 1            // chớp mắt: 1 = mở, ~0 = nhắm
            property real lookSweep: 0
            property real lookX: st === "thinking" ? lookSweep : 0
            Behavior on lookX { NumberAnimation { duration: 350; easing.type: Easing.InOutQuad } }

            property real speakJitter: 8
            property real mouthW: st === "speaking" ? 50 : st === "listening" ? 34 : 54
            property real mouthH: st === "speaking" ? speakJitter : st === "listening" ? 11 : 19
            Behavior on mouthW { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on mouthH { NumberAnimation { duration: 110 } }

            property real pulse: 0          // 0..1..0, cho ăng-ten và quầng sáng
            property real ringPhase: 0      // 0..1, vòng sóng lan ra

            SequentialAnimation on pulse {
                running: avatarai.st !== "idle"
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: 600; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: 600; easing.type: Easing.InOutSine }
            }
            NumberAnimation on ringPhase {
                running: avatarai.st !== "idle"
                loops: Animation.Infinite
                from: 0; to: 1; duration: 1600
                easing.type: Easing.OutCubic
            }

            // ── timers ──
            Timer {     // chớp mắt ngẫu nhiên
                running: true; repeat: true
                interval: 2600
                onTriggered: { interval = 2400 + Math.random() * 2600; blinkAnim.start() }
            }
            SequentialAnimation {
                id: blinkAnim
                NumberAnimation { target: avatarai; property: "lid"; to: 0.08; duration: 80; easing.type: Easing.InQuad }
                PauseAnimation { duration: 30 }
                NumberAnimation { target: avatarai; property: "lid"; to: 1; duration: 110; easing.type: Easing.OutQuad }
            }
            Timer {     // nói: miệng nhép theo nhịp
                running: avatarai.st === "speaking"; repeat: true; interval: 110
                onTriggered: avatarai.speakJitter = 6 + Math.random() * 18
            }
            Timer {     // suy nghĩ: mắt liếc qua lại
                running: avatarai.st === "thinking"; repeat: true; interval: 800
                onTriggered: avatarai.lookSweep = (avatarai.lookSweep > 0 ? -7 : 7)
            }

            // ── quầng sáng nền ──
            RadialGradient {
                width: 270; height: 210
                anchors.centerIn: parent
                horizontalRadius: width / 2
                verticalRadius: height / 2
                opacity: avatarai.st === "idle" ? 0.0 : 1.0
                Behavior on opacity { NumberAnimation { duration: 300 } }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(main.stateColor.r, main.stateColor.g, main.stateColor.b, 0.32) }
                    GradientStop { position: 0.6; color: Qt.rgba(main.stateColor.r, main.stateColor.g, main.stateColor.b, 0.10) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // ── vòng sóng lan ra ──
            Rectangle {
                x: (parent.width - width) / 2; y: 39
                width: 160; height: 124; radius: 60
                color: "transparent"
                border.width: 2
                border.color: main.stateColor
                scale: 1.0 + 0.4 * avatarai.ringPhase
                opacity: avatarai.st !== "idle" ? 0.5 * (1.0 - avatarai.ringPhase) : 0
            }

            // ── bóng dưới chân ──
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 166
                width: 110; height: 10; radius: 5
                color: "#000000"; opacity: 0.22
            }

            // ═════════════ ROBOT ═════════════
            Item {
                id: robot
                width: 200; height: 158
                anchors.horizontalCenter: parent.horizontalCenter
                y: 8

                // lơ lửng nhẹ (chạy trên render thread)
                SequentialAnimation {
                    running: true; loops: Animation.Infinite
                    YAnimator { target: robot; from: 8; to: 2; duration: 1300; easing.type: Easing.InOutSine }
                    YAnimator { target: robot; from: 2; to: 8; duration: 1300; easing.type: Easing.InOutSine }
                }

                // ── ăng-ten ──
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        id: stem
                        readonly property bool isLeft: index === 0
                        width: 7; height: 32; radius: 3.5
                        color: "#0E4660"
                        x: (isLeft ? 62 : 138) - width / 2
                        y: 46 - height
                        transformOrigin: Item.Bottom
                        rotation: (isLeft ? -22 : 22)
                                  + (avatarai.st === "listening" ? (isLeft ? -1 : 1) * 6 * avatarai.pulse : 0)

                        Item {                       // quả cầu đầu ăng-ten
                            x: (stem.width - 22) / 2
                            y: -12
                            width: 22; height: 22

                            Rectangle {              // quầng sáng
                                anchors.centerIn: parent
                                width: 40; height: 40; radius: 20
                                color: main.stateColor
                                opacity: avatarai.st !== "idle" ? 0.15 + 0.4 * avatarai.pulse : 0
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 11
                                border.width: 2; border.color: "#0B2F3F"
                                color: avatarai.st === "idle" ? "#C9D8EC" : main.stateColor
                                Behavior on color { ColorAnimation { duration: 300 } }
                            }
                            Rectangle {              // điểm sáng
                                x: 5; y: 4; width: 7; height: 7; radius: 3.5
                                color: "#FFFFFF"; opacity: 0.75
                            }
                        }
                    }
                }

                // ── tai (2 bên) ──
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        id: ear
                        readonly property bool isLeft: index === 0
                        x: isLeft ? 0 : 160
                        y: 59
                        width: 40; height: 74; radius: 20
                        border.width: 2; border.color: "#082B3A"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#1F6283" }
                            GradientStop { position: 1.0; color: "#0B3A4F" }
                        }

                        Repeater {                   // 2 sọc sáng
                            model: 2
                            delegate: Rectangle {
                                width: 5; height: 54 - index * 12; radius: 2.5
                                x: ear.isLeft ? 8 + index * 9 : ear.width - 13 - index * 9
                                y: (ear.height - height) / 2
                                color: avatarai.st === "speaking" ? avatarai.faceColor : "#B9D6F2"
                                Behavior on color { ColorAnimation { duration: 250 } }
                            }
                        }
                    }
                }

                // ── đầu ──
                Rectangle {
                    id: head
                    x: 24; y: 38
                    width: 152; height: 116
                    radius: 52
                    border.width: 2; border.color: "#0B2F3F"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#BCD2EA" }
                        GradientStop { position: 1.0; color: "#8CA9CF" }
                    }

                    Rectangle {                      // vệt bóng trên đầu
                        x: 28; y: 8; width: 54; height: 8; radius: 4
                        color: "#FFFFFF"; opacity: 0.4; rotation: -8
                    }

                    // ── màn hình mặt ──
                    Rectangle {
                        id: screen
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 18
                        width: 126; height: 80; radius: 36
                        border.width: 2; border.color: "#052231"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#0B4863" }
                            GradientStop { position: 1.0; color: "#052A3C" }
                        }

                        Rectangle {                  // viền sáng bên trong, đổi màu theo trạng thái
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: parent.radius - 3
                            color: "transparent"
                            border.width: 1
                            border.color: Qt.rgba(avatarai.faceColor.r, avatarai.faceColor.g, avatarai.faceColor.b, 0.28)
                        }

                        // ── mắt ──
                        Row {
                            id: eyesRow
                            y: 16
                            x: (parent.width - width) / 2 + avatarai.lookX
                            spacing: 52

                            Repeater {
                                model: 2
                                delegate: Item {
                                    width: 14; height: 22

                                    Rectangle {      // glow neon
                                        anchors.centerIn: eyeShape
                                        width: eyeShape.width + 8
                                        height: eyeShape.height + 8
                                        radius: height / 2
                                        color: avatarai.faceColor
                                        opacity: 0.22
                                    }
                                    Rectangle {
                                        id: eyeShape
                                        anchors.centerIn: parent
                                        width: 14
                                        height: Math.max(2, avatarai.eyeH * avatarai.lid)
                                        radius: Math.min(width, height) / 2
                                        color: avatarai.faceColor
                                    }
                                }
                            }
                        }

                        // ── miệng ──
                        Item {
                            id: mouth
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 46
                            width: 60; height: 26

                            // miệng cười hình chữ D (nửa dưới của hình viên thuốc)
                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: avatarai.mouthW
                                height: avatarai.mouthH
                                clip: true
                                opacity: avatarai.st === "thinking" ? 0 : 1
                                Behavior on opacity { NumberAnimation { duration: 150 } }

                                Rectangle {
                                    y: -parent.height
                                    width: parent.width
                                    height: parent.height * 2
                                    radius: Math.min(width, height) / 2
                                    color: avatarai.faceColor
                                }
                            }

                            // 3 chấm nhảy khi đang suy nghĩ
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 4
                                spacing: 8
                                opacity: avatarai.st === "thinking" ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 180 } }

                                Repeater {
                                    model: 3
                                    delegate: Item {
                                        width: 8; height: 16
                                        Rectangle {
                                            id: dot
                                            width: 8; height: 8; radius: 4; y: 8
                                            color: avatarai.faceColor
                                            SequentialAnimation {
                                                running: avatarai.st === "thinking"
                                                loops: Animation.Infinite
                                                PauseAnimation { duration: index * 140 }
                                                NumberAnimation { target: dot; property: "y"; to: 1; duration: 220; easing.type: Easing.OutQuad }
                                                NumberAnimation { target: dot; property: "y"; to: 8; duration: 220; easing.type: Easing.InQuad }
                                                PauseAnimation { duration: (2 - index) * 140 + 160 }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── ASSISTANT INFO ─────────────────────────────────
        Column {
            id: assistantinfor
            width: 260
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: avatarai.bottom
            anchors.topMargin: 16
            spacing: 6

            Text {
                id: namebot
                text: main.assistantName
                color: Theme.mpAccent
                font.pixelSize: 22
                font.bold: true
                font.letterSpacing: 4
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                id: subtitle
                text: {
                    aipage.languageRevision
                    if (aiAssistant.stateName === "standby" && aiAssistant.wakeWordEnabled && aiAssistant.wakeWordReady)
                        return qsTr("Say \"Hey Sory\" or tap mic")
                    return qsTr("Automotive AI / Ready to assist")
                }
                font.pixelSize: 13
                color: Theme.mpTextSecondary
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        // ── SÓNG ÂM: theo mic khi nghe, nhịp giả khi nói/nghĩ ──
        Item {
            id: wave
            width: 29 * 4 + 28 * 4
            height: 34
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: assistantinfor.bottom
            anchors.topMargin: 14

            property real phase: 0
            NumberAnimation on phase {
                running: main.aiState !== "idle" && aipage.visible
                from: 0; to: Math.PI * 2
                duration: 1400
                loops: Animation.Infinite
            }

            // biên độ chung theo trạng thái
            readonly property real amp: main.aiState === "listening" ? aiAssistant.level
                                       : main.aiState === "speaking"  ? 0.55 + 0.3 * Math.sin(phase * 2)
                                       : main.aiState === "thinking"  ? 0.25
                                       : 0

            Row {
                anchors.centerIn: parent
                spacing: 4

                Repeater {
                    model: 29

                    Item {
                        width: 4
                        height: wave.height

                        Rectangle {
                            anchors.centerIn: parent
                            width: 4
                            radius: 2

                            // giữa cao, hai bên thấp dần; mỗi vạch lệch pha một chút
                            readonly property real envelope: 1 - Math.abs(index - 14) / 14 * 0.7
                            readonly property real wobble: 0.55 + 0.45 * Math.abs(Math.sin(wave.phase + index * 0.6))

                            height: Math.max(4, Math.min(wave.height, 4 + (wave.height - 4) * wave.amp * envelope * wobble))
                            color: main.aiState === "idle" ? Theme.mpTrack : main.stateColor

                            Behavior on height { NumberAnimation { duration: 80 } }
                            Behavior on color  { ColorAnimation { duration: 250 } }
                        }
                    }
                }
            }
        }

        // ── CÂU TRẢ LỜI (bong bóng kính) ───────────────────
        Rectangle {
            id: bubble
            width: parent.width * 0.7
            height: replyText.implicitHeight + 28
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            radius: 20
            color: Theme.mpGlassFill
            border.width: 1
            border.color: Theme.mpGlassStroke

            opacity: main.responseText !== "" && main.aiState !== "listening" ? 1 : 0
            scale: opacity > 0.5 ? 1.0 : 0.96
            Behavior on opacity { NumberAnimation { duration: 250 } }
            Behavior on scale   { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

            // vạch nhấn bên trái, đổi màu theo trạng thái
            Rectangle {
                width: 4
                height: parent.height - 28
                radius: 2
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                color: main.aiState === "idle" ? Theme.mpAccent : main.stateColor
                Behavior on color { ColorAnimation { duration: 250 } }
            }

            Text {
                id: replyText
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter

                text: main.responseText
                color: Theme.mpTextPrimary
                font.pixelSize: 18
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignLeft
            }
        }
    }
}
