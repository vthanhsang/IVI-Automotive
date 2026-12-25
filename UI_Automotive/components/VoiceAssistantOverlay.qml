import QtQuick
import Qt5Compat.GraphicalEffects
import theme 1.0

// Sidebar nổi cạnh phải ở giữa với mascot Sory sinh động (không chữ).
// Tự trượt ra khi gọi Sory từ ngoài trang AI; chạm vào để dừng/hủy phiên nói.
Item {
    id: root

    property bool suppressed: false

    readonly property string st: (typeof aiAssistant !== "undefined")
                                 ? aiAssistant.stateName
                                 : "disconnected"
    readonly property bool active: st === "listening"
                                   || st === "recording"
                                   || st === "thinking"
                                   || st === "speaking"
    readonly property bool shown: active && !suppressed
    readonly property real micLevel: (typeof aiAssistant !== "undefined")
                                     ? aiAssistant.level
                                     : 0

    property color stateColor: st === "recording" ? "#EF4444"
                             : st === "listening" ? "#22C55E"
                             : st === "thinking"  ? "#F59E0B"
                             : st === "speaking"  ? "#2F80ED"
                             : "#4A4E63"

    property color faceColor: st === "recording" ? "#FF6B6B"
                            : st === "listening" ? "#3DF5A5"
                            : st === "thinking"  ? "#FFC04D"
                            : "#19E3FF"

    Behavior on stateColor { ColorAnimation { duration: 220 } }
    Behavior on faceColor  { ColorAnimation { duration: 220 } }

    width: 86
    height: 130
    z: 90

    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.rightMargin: shown ? 12 : -(width + 20)

    opacity: shown ? 1.0 : 0.0
    visible: opacity > 0.01

    Behavior on anchors.rightMargin {
        NumberAnimation {
            duration: 280
            easing.type: Easing.OutCubic
        }
    }
    Behavior on opacity {
        NumberAnimation { duration: 220 }
    }

    // ── Nội dung thẻ kính nổi (scale khi chạm) ────────────
    Item {
        id: card
        anchors.fill: parent
        scale: ma.pressed ? 0.94 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        // Nền kính mờ + viền sáng theo trạng thái
        Rectangle {
            anchors.fill: parent
            radius: 22
            color: Theme.isDark ? "#D90B1120" : "#ECFFFFFF"
            border.width: 1.5
            border.color: Qt.rgba(root.stateColor.r, root.stateColor.g, root.stateColor.b,
                                  Theme.isDark ? 0.65 : 0.55)
            clip: true

            // Quầng sáng ambient phía sau bot
            RadialGradient {
                width: 116
                height: 116
                x: (parent.width - width) / 2
                y: -4
                horizontalRadius: width / 2
                verticalRadius: height / 2

                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: Qt.rgba(root.stateColor.r, root.stateColor.g, root.stateColor.b,
                                       Theme.isDark ? 0.32 : 0.22)
                    }
                    GradientStop {
                        position: 0.6
                        color: Qt.rgba(root.stateColor.r, root.stateColor.g, root.stateColor.b, 0.08)
                    }
                    GradientStop {
                        position: 1.0
                        color: "transparent"
                    }
                }
            }
        }

        // ── MASCOT SORY THU NHỎ ───────────────────────────
        Item {
            id: mascotHost
            width: 74
            height: 68
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 16

            property real eyeH: root.st === "thinking" ? 12
                              : (root.st === "listening" || root.st === "recording") ? 21
                              : 16
            Behavior on eyeH { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

            property real lid: 1.0
            property real lookSweep: 0
            property real lookX: root.st === "thinking" ? lookSweep : 0
            Behavior on lookX { NumberAnimation { duration: 350; easing.type: Easing.InOutQuad } }

            property real speakJitter: 10
            property real mouthW: root.st === "speaking" ? 50
                                : root.st === "recording" ? 44
                                : root.st === "listening" ? 38
                                : 52
            property real mouthH: root.st === "speaking" ? speakJitter
                                : root.st === "recording" ? (8 + Math.min(18, root.micLevel * 24))
                                : root.st === "listening" ? 13
                                : 17
            Behavior on mouthW { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on mouthH { NumberAnimation { duration: 100 } }

            property real pulse: 0
            property real ringPhase: 0

            SequentialAnimation on pulse {
                running: root.shown && root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: 550; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: 550; easing.type: Easing.InOutSine }
            }

            NumberAnimation on ringPhase {
                running: root.shown && root.visible && (root.st === "listening" || root.st === "recording")
                loops: Animation.Infinite
                from: 0; to: 1; duration: 1450
                easing.type: Easing.OutCubic
            }

            // Chớp mắt tự nhiên
            Timer {
                running: root.shown && root.visible
                repeat: true
                interval: 2600
                onTriggered: {
                    interval = 2200 + Math.random() * 2400
                    blinkAnim.start()
                }
            }
            SequentialAnimation {
                id: blinkAnim
                NumberAnimation { target: mascotHost; property: "lid"; to: 0.08; duration: 80; easing.type: Easing.InQuad }
                PauseAnimation { duration: 30 }
                NumberAnimation { target: mascotHost; property: "lid"; to: 1.0; duration: 110; easing.type: Easing.OutQuad }
            }

            // Miệng nhép theo nhịp khi Sory nói
            Timer {
                running: root.shown && root.visible && root.st === "speaking"
                repeat: true
                interval: 110
                onTriggered: mascotHost.speakJitter = 6 + Math.random() * 18
            }

            // Mắt liếc qua lại khi đang suy nghĩ
            Timer {
                running: root.shown && root.visible && root.st === "thinking"
                repeat: true
                interval: 750
                onTriggered: mascotHost.lookSweep = (mascotHost.lookSweep > 0 ? -7 : 7)
            }

            // Vòng sóng lan ra khi đang nghe / ghi âm
            Rectangle {
                anchors.centerIn: parent
                width: 56
                height: 46
                radius: 22
                color: "transparent"
                border.width: 2
                border.color: root.stateColor
                visible: root.st === "listening" || root.st === "recording"
                scale: 1.0 + 0.42 * mascotHost.ringPhase
                opacity: 0.55 * (1.0 - mascotHost.ringPhase)
            }

            // Bóng mềm dưới đầu robot
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                width: 38
                height: 5
                radius: 2.5
                color: "#000000"
                opacity: Theme.isDark ? 0.28 : 0.14
            }

            // ── Robot tỉ lệ chuẩn giống AiPage.qml (200×158 thu 0.34x) ──
            Item {
                id: robot
                width: 200
                height: 158
                anchors.centerIn: parent
                scale: 0.34

                property real floatY: 0
                y: (mascotHost.height - height) / 2 + floatY

                SequentialAnimation on floatY {
                    running: root.shown && root.visible
                    loops: Animation.Infinite
                    NumberAnimation { from: 4; to: -8; duration: 1200; easing.type: Easing.InOutSine }
                    NumberAnimation { from: -8; to: 4; duration: 1200; easing.type: Easing.InOutSine }
                }

                // Ăng-ten (vẫy nhẹ chào & nghe)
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
                                  + ((isLeft ? -1 : 1) * (root.st === "listening" || root.st === "recording" ? 10 : 5) * mascotHost.pulse)

                        Item {
                            x: (stem.width - 22) / 2
                            y: -12
                            width: 22; height: 22

                            Rectangle {
                                anchors.centerIn: parent
                                width: 42; height: 42; radius: 21
                                color: root.stateColor
                                opacity: 0.18 + 0.42 * mascotHost.pulse
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 11
                                border.width: 2; border.color: "#0B2F3F"
                                color: root.stateColor
                            }
                            Rectangle {
                                x: 5; y: 4; width: 7; height: 7; radius: 3.5
                                color: "#FFFFFF"; opacity: 0.78
                            }
                        }
                    }
                }

                // Tai (2 bên)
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

                        Repeater {
                            model: 2
                            delegate: Rectangle {
                                width: 5; height: 54 - index * 12; radius: 2.5
                                x: ear.isLeft ? 8 + index * 9 : ear.width - 13 - index * 9
                                y: (ear.height - height) / 2
                                color: (root.st === "speaking" || root.st === "recording")
                                       ? root.faceColor
                                       : "#B9D6F2"
                            }
                        }
                    }
                }

                // Đầu
                Rectangle {
                    x: 24; y: 38
                    width: 152; height: 116
                    radius: 52
                    border.width: 2; border.color: "#0B2F3F"
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#BCD2EA" }
                        GradientStop { position: 1.0; color: "#8CA9CF" }
                    }

                    // Vệt bóng trên đầu
                    Rectangle {
                        x: 28; y: 8; width: 54; height: 8; radius: 4
                        color: "#FFFFFF"; opacity: 0.4; rotation: -8
                    }

                    // Màn hình mặt
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 18
                        width: 126; height: 80; radius: 36
                        border.width: 2; border.color: "#052231"
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#0B4863" }
                            GradientStop { position: 1.0; color: "#052A3C" }
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 3
                            radius: parent.radius - 3
                            color: "transparent"
                            border.width: 1
                            border.color: Qt.rgba(root.faceColor.r, root.faceColor.g, root.faceColor.b, 0.30)
                        }

                        // Mắt
                        Row {
                            y: 16
                            x: (parent.width - width) / 2 + mascotHost.lookX
                            spacing: 52

                            Repeater {
                                model: 2
                                delegate: Item {
                                    width: 14; height: 22

                                    Rectangle {
                                        anchors.centerIn: miniEyeShape
                                        width: miniEyeShape.width + 8
                                        height: miniEyeShape.height + 8
                                        radius: height / 2
                                        color: root.faceColor
                                        opacity: 0.24
                                    }
                                    Rectangle {
                                        id: miniEyeShape
                                        anchors.centerIn: parent
                                        width: 14
                                        height: Math.max(2, mascotHost.eyeH * mascotHost.lid)
                                        radius: Math.min(width, height) / 2
                                        color: root.faceColor
                                    }
                                }
                            }
                        }

                        // Miệng
                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 46
                            width: 60; height: 26

                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: mascotHost.mouthW
                                height: mascotHost.mouthH
                                clip: true
                                opacity: root.st === "thinking" ? 0 : 1
                                Behavior on opacity { NumberAnimation { duration: 150 } }

                                Rectangle {
                                    y: -parent.height
                                    width: parent.width
                                    height: parent.height * 2
                                    radius: Math.min(width, height) / 2
                                    color: root.faceColor
                                }
                            }

                            // 3 chấm nhảy khi đang suy nghĩ
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 4
                                spacing: 8
                                opacity: root.st === "thinking" ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 180 } }

                                Repeater {
                                    model: 3
                                    delegate: Item {
                                        width: 8; height: 16
                                        Rectangle {
                                            id: miniDot
                                            width: 8; height: 8; radius: 4; y: 8
                                            color: root.faceColor
                                            SequentialAnimation {
                                                running: root.shown && root.visible && root.st === "thinking"
                                                loops: Animation.Infinite
                                                PauseAnimation { duration: index * 140 }
                                                NumberAnimation { target: miniDot; property: "y"; to: 1; duration: 220; easing.type: Easing.OutQuad }
                                                NumberAnimation { target: miniDot; property: "y"; to: 8; duration: 220; easing.type: Easing.InQuad }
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

        // ── SÓNG ÂM 7 VẠCH (không chữ) ────────────────────
        Item {
            id: miniWave
            width: 7 * 3 + 6 * 3
            height: 20
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16

            property real phase: 0
            NumberAnimation on phase {
                running: root.shown && root.visible
                from: 0; to: Math.PI * 2
                duration: 1200
                loops: Animation.Infinite
            }

            readonly property real amp: root.st === "recording" ? Math.max(0.25, root.micLevel * 1.15)
                                      : root.st === "listening" ? Math.max(0.18, root.micLevel * 0.9)
                                      : root.st === "speaking"  ? (0.55 + 0.30 * Math.sin(phase * 2))
                                      : 0.25

            Row {
                anchors.centerIn: parent
                spacing: 3

                Repeater {
                    model: 7
                    delegate: Item {
                        width: 3
                        height: miniWave.height

                        Rectangle {
                            anchors.centerIn: parent
                            width: 3
                            radius: 1.5
                            readonly property real env: 1.0 - Math.abs(index - 3) / 3.0 * 0.58
                            readonly property real wob: 0.45 + 0.55 * Math.abs(Math.sin(miniWave.phase + index * 0.7))
                            height: Math.max(4, Math.min(miniWave.height,
                                                         4 + (miniWave.height - 4) * miniWave.amp * env * wob))
                            color: root.stateColor

                            Behavior on height { NumberAnimation { duration: 80 } }
                        }
                    }
                }
            }
        }

        // Chạm vào bot để dừng/hủy phiên nói
        MouseArea {
            id: ma
            anchors.fill: parent
            enabled: root.shown && typeof aiAssistant !== "undefined"
            onClicked: aiAssistant.triggerVoiceCommand()
        }
    }
}
