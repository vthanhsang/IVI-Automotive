import QtQuick 2.12
import theme 1.0
import Qt5Compat.GraphicalEffects

Item{
    id: aipage
    anchors.fill: parent

    Rectangle{
        anchors.fill: parent
        color: Theme.background
    }

    //header

    Item {
        id: header
        width: 880
        height: 24
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20

        Image {
            id: imgbot
            width: 24
            height: 24
            source: "../assets/images/bot.svg"
            fillMode: Image.PreserveAspectFit

        }
        ColorOverlay {
            anchors.fill: imgbot

            source: imgbot

            color: "#2F80ED"
        }
        Text {
            id: textheader
            text: qsTr("AI Assistant")
            anchors.left: imgbot.right
            anchors.leftMargin: 10
            color:Theme.text_color
            width: 850
            height: 19
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 16
            font.bold: true

        }
    }
    //content bot
    Item {
        id: main
        width: 880
        height: 455
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: header.bottom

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
        property string assistantName: "ARIA"
        property string responseText: aiAssistant.lastReply

        readonly property color stateColor: aiState === "listening" ? "#22C55E"
                                           : aiState === "speaking"  ? "#2F80ED"
                                           : aiState === "thinking"  ? "#F59E0B"
                                           : "#4A4E63"
        readonly property string stateLabel: {
            switch (aiAssistant.stateName) {
            case "disconnected": return qsTr("Offline")
            case "idle":         return qsTr("Ready")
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
                color: "#2F80ED"
                font.pixelSize: 20
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                id: subtitle
                text: qsTr("Automotive AI / Ready to assist")
                font.pixelSize: 13
                color: Theme.text_color
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        // ── CÂU TRẢ LỜI ────────────────────────────────────
        Text {
            text: main.responseText
            color: Theme.text_color
            font.pixelSize: 20
            font.bold: true
            width: parent.width * 0.7
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 30
            opacity: main.responseText !== "" && main.aiState !== "listening" ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }

        // ── TEST PANEL ─────────────────────────────────────
        Column {
            anchors.top: parent.top
            anchors.right: parent.right
            spacing: 8

            // Hàng trạng thái: chấm kết nối + trạng thái + mode
            Row {
                spacing: 8
                anchors.right: parent.right
                Rectangle {
                    width: 10; height: 10; radius: 5
                    anchors.verticalCenter: parent.verticalCenter
                    color: aiAssistant.connected ? "#22C55E" : "#EF4444"
                }
                Text {
                    color: Theme.text_color; font.pixelSize: 12
                    text: main.stateLabel + "  |  " + aiAssistant.mode
                }
            }

            // Thanh mic level
            Rectangle {
                width: 220; height: 8; radius: 4
                anchors.right: parent.right
                color: "#1c1e2e"
                Rectangle {
                    width: parent.width * aiAssistant.level
                    height: parent.height; radius: 4
                    color: aiAssistant.level > 0.6 ? "#EF4444" : "#22C55E"
                }
            }

            // Các nút
            Row {
                spacing: 8
                anchors.right: parent.right

                // Kết nối / kết nối lại
                Rectangle {
                    width: 100; height: 34; radius: 17
                    color: aiAssistant.connected ? "#1c1e2e" : "#2F80ED"
                    border.width: 1; border.color: "#333"
                    Text {
                        anchors.centerIn: parent; color: "#fff"; font.pixelSize: 12
                        text: aiAssistant.connected ? qsTr("Connected") : qsTr("Connect")
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: if (!aiAssistant.connected) aiAssistant.connectToServer()
                    }
                }

                // Auto listen (VAD)
                Rectangle {
                    width: 100; height: 34; radius: 17
                    color: aiAssistant.listening ? "#22C55E" : "#1c1e2e"
                    border.width: 1; border.color: "#333"
                    Text {
                        anchors.centerIn: parent; color: "#fff"; font.pixelSize: 12
                        text: aiAssistant.listening ? qsTr("Auto: ON") : qsTr("Auto: OFF")
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: aiAssistant.toggleListening()
                    }
                }

                // Hold to talk
                Rectangle {
                    id: pttBtn
                    width: 110; height: 34; radius: 17
                    color: aiAssistant.stateName === "recording" ? "#EF4444" : "#2F80ED"
                    border.width: 1; border.color: "#333"
                    Text {
                        anchors.centerIn: parent; color: "#fff"; font.pixelSize: 12
                        text: aiAssistant.stateName === "recording"
                              ? qsTr("Recording...") : qsTr("Hold to talk")
                    }
                    MouseArea {
                        anchors.fill: parent
                        onPressed:  aiAssistant.pressToTalk()
                        onReleased: aiAssistant.releaseToTalk()
                        onCanceled: aiAssistant.releaseToTalk()
                    }
                }
            }

            // Lỗi (nếu có)
            Text {
                visible: aiAssistant.errorMessage !== ""
                anchors.right: parent.right
                width: 300
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.WordWrap
                color: "#EF4444"; font.pixelSize: 11
                text: aiAssistant.errorMessage
            }
        }
    }

    //footer quick action
    Item {
        id: footer
        width: 880
        height: 81
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: main.bottom

        Text{
            id:quickaction
            text: qsTr("QUICK ACTIONS")
            width: parent.width
            height: 13
            font.pixelSize: 11
            color: "#fff"

        }

        Item {
            id: actions
            width: parent.width
            height: 58
            anchors.bottom: parent.bottom

            Row{
                width: parent.width
                height: parent.height
                spacing: 27

                Item{
                    id:action1
                    width: 200
                    height: 58

                    Rectangle{
                        anchors.fill: parent
                        color: Theme.aiBackgroundCard
                        border.width: 1
                        border.color: Theme.aiStrokeCard
                        radius: 16
                    }

                    Item {
                        id: ac1
                        width: 32
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 16

                        Rectangle{
                            anchors.fill: parent
                            radius: 16
                            color: Theme.aiBackgroundimg

                        }

                        Image {
                            id: img1
                            source: "../assets/images/ai_icon/music.svg"
                            fillMode: Image.PreserveAspectFit
                            anchors.centerIn: parent
                        }
                    }

                    Text{
                        id: text1
                        width: 124
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        text: qsTr("Play music")
                        color: Theme.text_color
                    }

                }
                Item{
                    id:action2
                    width: 200
                    height: 58

                    Rectangle{
                        anchors.fill: parent
                        color: Theme.aiBackgroundCard
                        border.width: 1
                        border.color: Theme.aiStrokeCard
                        radius: 16
                    }
                    Item {
                        id: ac2
                        width: 32
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 16

                        Rectangle{
                            anchors.fill: parent
                            radius: 16
                            color: Theme.aiBackgroundimg

                        }

                        Image {
                            id: img2
                            source: "../assets/images/ai_icon/navigation.svg"
                            fillMode: Image.PreserveAspectFit
                            anchors.centerIn: parent
                        }
                    }

                    Text{
                        id: text2
                        width: 124
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        text: qsTr("Navigate home")
                        color: Theme.text_color
                    }

                }

                Item{
                    id:action3
                    width: 200
                    height: 58

                    Rectangle{
                        anchors.fill: parent
                        color: Theme.aiBackgroundCard
                        border.width: 1
                        border.color: Theme.aiStrokeCard
                        radius: 16
                    }

                    Item {
                        id: ac3
                        width: 32
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 16

                        Rectangle{
                            anchors.fill: parent
                            radius: 16
                            color: Theme.aiBackgroundimg

                        }

                        Image {
                            id: img3
                            source: "../assets/images/ai_icon/cloud.svg"
                            fillMode: Image.PreserveAspectFit
                            anchors.centerIn: parent
                        }
                    }

                    Text{
                        id: text3
                        width: 124
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        text: qsTr("Weather today")
                        color: Theme.text_color
                    }

                }

                Item{
                    id:action4
                    width: 200
                    height: 58

                    Rectangle{
                        anchors.fill: parent
                        color: Theme.aiBackgroundCard
                        border.width: 1
                        border.color: Theme.aiStrokeCard
                        radius: 16
                    }

                    Item {
                        id: ac4
                        width: 32
                        height: 32
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 16

                        Rectangle{
                            anchors.fill: parent
                            radius: 16
                            color: Theme.aiBackgroundimg

                        }

                        Image {
                            id: img4
                            source: "../assets/images/ai_icon/Frame.svg"
                            fillMode: Image.PreserveAspectFit
                            anchors.centerIn: parent
                        }
                    }

                    Text{
                        id: text4
                        width: 124
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        text: qsTr("Recommend food")
                        color: Theme.text_color
                    }

                }


            }
        }

    }

}
