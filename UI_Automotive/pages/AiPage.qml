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

        // ── AVATAR AI ──────────────────────────────────────
        Item {
            id: avatarai
            width: 140; height: 140
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 40

            // 1 vòng glow duy nhất, chạy trên render thread (Animator) -> mượt
            Rectangle {
                id: glowRing
                anchors.centerIn: parent
                width: 100; height: 100; radius: 50
                color: "transparent"
                border.width: 2
                border.color: main.stateColor
                opacity: 0

                SequentialAnimation {
                    running: main.aiState !== "idle"
                    loops: Animation.Infinite
                    ParallelAnimation {
                        ScaleAnimator { target: glowRing; from: 1.0; to: 1.5; duration: 1400; easing.type: Easing.OutCubic }
                        SequentialAnimation {
                            OpacityAnimator { target: glowRing; from: 0;   to: 0.5; duration: 200 }
                            OpacityAnimator { target: glowRing; from: 0.5; to: 0;   duration: 1200 }
                        }
                    }
                    ScriptAction { script: glowRing.scale = 1.0 }
                }
            }

            // Quầng thở nhẹ lúc idle
            ScaleAnimator {
                target: avatarCircle
                running: main.aiState === "idle"
                loops: Animation.Infinite
                from: 1.0; to: 1.03
                duration: 1600
                easing.type: Easing.InOutSine
            }

            // Vòng tròn chính chứa mặt
            Rectangle {
                id: avatarCircle
                anchors.centerIn: parent
                width: 100; height: 100
                radius: 50
                color: "#111223"
                border.width: 2
                border.color: main.stateColor
                Behavior on border.color { ColorAnimation { duration: 300 } }

                // ── KHUÔN MẶT ──────────────────────────────
                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    // Mắt + lông mày
                    Row {
                        id: eyesRow
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 20

                        Repeater {
                            model: 2
                            delegate: Item {
                                id: eyeContainer
                                width: 14; height: 20
                                property bool isLeft: index === 0

                                // Lông mày
                                Rectangle {
                                    width: 14; height: 3; radius: 1.5
                                    color: "#EAF4FF"
                                    x: 0
                                    y: -2 + main.browOffset
                                    rotation: isLeft ? -main.browTilt : main.browTilt
                                }

                                // Mắt (nền trắng)
                                Rectangle {
                                    id: eyeShape
                                    width: 12
                                    height: main.eyeBaseHeight
                                    radius: 6
                                    color: "#EAF4FF"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.verticalCenterOffset: 6
                                }

                                // Mí mắt (chớp) - phủ từ trên xuống rồi mở lại
                                Rectangle {
                                    id: eyelid
                                    width: 14; height: 0
                                    color: "#111223"
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: eyeShape.top
                                    anchors.topMargin: -2
                                }

                                Timer {
                                    interval: 2600 + Math.random() * 2200
                                    running: true
                                    repeat: true
                                    onTriggered: blinkAnim.start()
                                }
                                SequentialAnimation {
                                    id: blinkAnim
                                    NumberAnimation { target: eyelid; property: "height"; to: 24; duration: 90;  easing.type: Easing.InQuad }
                                    PauseAnimation { duration: 40 }
                                    NumberAnimation { target: eyelid; property: "height"; to: 0;  duration: 120; easing.type: Easing.OutQuad }
                                }
                            }
                        }
                    }

                    // Miệng - đổi hình theo trạng thái
                    Item {
                        id: mouthArea
                        width: 40; height: 16
                        anchors.horizontalCenter: parent.horizontalCenter

                        // idle: 1 vạch tròn, thở nhẹ
                        Rectangle {
                            id: idleMouth
                            width: 26; height: 4; radius: 2
                            color: "#EAF4FF"
                            anchors.centerIn: parent
                            opacity: main.aiState === "idle" ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 200 } }
                            ScaleAnimator {
                                target: idleMouth
                                running: main.aiState === "idle"
                                loops: Animation.Infinite
                                from: 1.0; to: 1.15
                                duration: 1800
                                easing.type: Easing.InOutSine
                            }
                        }

                        // listening: chấm tròn, nhấp nháy nhẹ độ trong suốt
                        Rectangle {
                            id: listenMouth
                            width: 10; height: 10; radius: 5
                            color: main.stateColor
                            anchors.centerIn: parent
                            opacity: main.aiState === "listening" ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 200 } }
                            OpacityAnimator {
                                target: listenMouth
                                running: main.aiState === "listening"
                                loops: Animation.Infinite
                                from: 0.4; to: 1.0
                                duration: 700
                                easing.type: Easing.InOutSine
                            }
                        }

                        // speaking: 4 thanh equalizer nhảy theo Timer + Behavior (mượt, không giật)
                        Row {
                            id: mouthBars
                            anchors.centerIn: parent
                            spacing: 4
                            opacity: main.aiState === "speaking" ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 200 } }

                            Repeater {
                                model: 4
                                delegate: Rectangle {
                                    id: bar
                                    width: 4; radius: 2
                                    color: main.stateColor
                                    property real target: 5
                                    height: target
                                    anchors.bottom: parent.bottom
                                    Behavior on height { NumberAnimation { duration: 130; easing.type: Easing.OutQuad } }

                                    Timer {
                                        interval: 120 + index * 20
                                        running: main.aiState === "speaking"
                                        repeat: true
                                        onTriggered: bar.target = 4 + Math.random() * 14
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
