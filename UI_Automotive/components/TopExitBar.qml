import QtQuick
import theme 1.0

// Vuốt từ mép trên màn hình xuống để hiện thanh điều khiển (Về Desktop / Thoát app)
Item {
    id: root

    property var targetWindow: null
    property bool open: false

    anchors.fill: parent
    z: 9998

    readonly property real barHeight: 68
    readonly property real openY: 14
    readonly property real closedY: -barHeight - 20

    property bool _dragging: false
    property real _dragY: closedY

    function showBar() {
        root._dragging = false
        root.open = true
        autoHideTimer.restart()
    }

    function hideBar() {
        root._dragging = false
        root.open = false
        autoHideTimer.stop()
    }

    Timer {
        id: autoHideTimer
        interval: 6000
        repeat: false
        onTriggered: root.hideBar()
    }

    // ── Backdrop mờ khi thanh đang mở (chạm ra ngoài để đóng) ──
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.open ? 0.35 : 0.0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 180 } }

        MouseArea {
            anchors.fill: parent
            enabled: root.open
            onClicked: root.hideBar()
        }
    }

    // ── Vùng cảm ứng vuốt từ mép trên cùng xuống (height 22px, không chắn nút bên dưới) ──
    Item {
        id: topEdgeZone
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 22
        visible: !root.open

        // Vạch gợi ý rất mờ ở chính giữa mép trên
        Rectangle {
            width: 56
            height: 4
            radius: 2
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 5
            color: "#FFFFFF"
            opacity: edgeMouse.pressed ? 0.65 : 0.22
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        MouseArea {
            id: edgeMouse
            anchors.fill: parent
            preventStealing: true

            property real startY: 0
            property real lastDy: 0

            onPressed: function(mouse) {
                startY = mouse.y
                lastDy = 0
            }

            onPositionChanged: function(mouse) {
                var dy = mouse.y - startY
                lastDy = dy
                if (dy > 8) {
                    root._dragging = true
                    var progress = Math.min(1.0, dy / (root.barHeight + root.openY))
                    root._dragY = root.closedY + progress * (root.openY - root.closedY)
                }
            }

            onReleased: {
                if (lastDy >= 35) {
                    root.showBar()
                } else {
                    root.hideBar()
                }
            }

            onCanceled: root.hideBar()
        }
    }

    // ── Thanh nổi (glass pill) trượt từ trên xuống ──
    Rectangle {
        id: drawerBar
        width: barRow.implicitWidth + 32
        height: root.barHeight
        radius: 20
        anchors.horizontalCenter: parent.horizontalCenter
        y: root._dragging ? root._dragY : (root.open ? root.openY : root.closedY)
        visible: y > root.closedY + 1

        color: Theme.isDark ? Qt.rgba(0.08, 0.11, 0.17, 0.94)
                            : Qt.rgba(0.96, 0.98, 1.0, 0.95)
        border.width: 1
        border.color: Theme.mpGlassStroke

        Behavior on y {
            enabled: !root._dragging
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        // Cho phép vuốt ngược lên trên thanh để đóng
        MouseArea {
            anchors.fill: parent
            property real startY: 0
            onPressed: function(mouse) {
                startY = mouse.y
                autoHideTimer.restart()
            }
            onReleased: function(mouse) {
                if (startY - mouse.y >= 24)
                    root.hideBar()
            }
        }

        Row {
            id: barRow
            anchors.centerIn: parent
            spacing: 12

            // Thu nhỏ về màn hình Raspberry Pi (vẫn giữ app chạy nền)
            Rectangle {
                width: 148
                height: 42
                radius: 12
                color: minMa.pressed ? Theme.mpGlassPressed : Theme.mpGlassFill
                border.width: 1
                border.color: Theme.mpGlassStroke

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Desktop")
                    color: Theme.mpTextPrimary
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: minMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.hideBar()
                        if (root.targetWindow)
                            root.targetWindow.showMinimized()
                    }
                }
            }

            // Thoát hẳn ứng dụng về màn hình Raspberry Pi
            Rectangle {
                width: 148
                height: 42
                radius: 12
                color: exitMa.pressed ? "#B91C1C" : "#EF4444"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.25)

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Exit App")
                    color: "#FFFFFF"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: exitMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.hideBar()
                        Qt.quit()
                    }
                }
            }

            // Đóng thanh kéo
            Rectangle {
                width: 42
                height: 42
                radius: 12
                color: closeMa.pressed ? Theme.mpGlassPressed : Theme.mpGlassFill
                border.width: 1
                border.color: Theme.mpGlassStroke

                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    color: Theme.mpTextSecondary
                    font.pixelSize: 16
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.hideBar()
                }
            }
        }
    }
}
