import QtQuick
import Qt5Compat.GraphicalEffects
import theme 1.0

Item {
    id: root

    width: 253
    height: 181

    // Tiêu đề lớn trên cùng
    property string title: "Display Settings"

    // Tiêu đề chức năng
    property string mainText: "Auto Brightness"

    // Mô tả
    property string description: "Adjust brightness based on ambient light"

    // Tiêu đề của slider
    property string sliderText: "Brightness Level"

    // Icon bên trái / phải slider
    property string leftIconSource: ""
    property string rightIconSource: ""

    property bool switchChecked: true
    property bool switchVisible: true
    property bool sliderVisible: true

    // 0.0 -> 1.0
    property real sliderValue: 0.7

    property color sliderTrackColor: Theme.mpTrack
    property color sliderFillColor: Theme.mpAccentLight
    property color iconColor: Theme.mpTextSecondary

    signal switchClicked(bool checked)
    signal sliderMoved(real value)   // phát ra khi người dùng kéo, 0.0 -> 1.0

    // =========================================================
    // CARD
    // =========================================================
    Rectangle {
        id: card
        anchors.fill: parent
        radius: 20
        border.width: 1
        border.color: Theme.mpListStroke

        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mpListTop }
            GradientStop { position: 1.0; color: Theme.mpListBottom }
        }
    }

    // ---------- Tiêu đề có thanh nhấn xanh ----------
    Rectangle {
        id: titleBar
        width: 4
        height: 16
        radius: 2
        color: Theme.mpAccent
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.top: parent.top
        anchors.topMargin: 22
    }

    Text {
        id: titleText
        text: root.title
        color: Theme.mpTextPrimary
        font.pixelSize: 16
        font.weight: Font.DemiBold
        anchors.left: titleBar.right
        anchors.leftMargin: 10
        anchors.verticalCenter: titleBar.verticalCenter
    }

    // =========================================================
    // SWITCH (giữ chỗ để layout không đổi)
    // =========================================================
    Item {
        id: switchButton
        visible: root.switchVisible
        width: 56
        height: 29
        anchors.right: parent.right
        anchors.rightMargin: 27
        anchors.top: parent.top
        anchors.topMargin: 19
    }

    // =========================================================
    // MAIN TEXT + DESCRIPTION
    // =========================================================
    Item {
        id: textArea
        width: 213.33
        height: 30
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: switchButton.visible ? switchButton.bottom : parent.top
        anchors.topMargin: switchButton.visible ? 11 : 62

        Text {
            id: mainTextItem
            text: root.mainText
            color: Theme.mpTextPrimary
            font.pixelSize: 13
            anchors.left: parent.left
            anchors.top: parent.top
        }

        Text {
            id: descriptionText
            text: root.description
            width: parent.width
            color: Theme.mpTextSecondary
            font.pixelSize: 10
            elide: Text.ElideRight
            anchors.left: parent.left
            anchors.bottom: parent.bottom
        }
    }

    // =========================================================
    // DIVIDER
    // =========================================================
    Rectangle {
        id: divider
        visible: root.sliderVisible
        width: 213.33
        height: 1
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: textArea.bottom
        anchors.topMargin: 16
        color: Theme.mpGlassStroke
    }

    // =========================================================
    // SLIDER AREA
    // =========================================================
    Item {
        id: sliderArea
        visible: root.sliderVisible
        width: 213.33
        height: 44
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: divider.bottom
        anchors.topMargin: 16

        Text {
            id: sliderTitle
            text: root.sliderText
            color: Theme.mpTextSecondary
            font.pixelSize: 13
            anchors.left: parent.left
            anchors.top: parent.top
        }

        Item {
            id: slider
            width: parent.width
            height: 20
            anchors.bottom: parent.bottom

            // ---------- LEFT ICON ----------
            Image {
                id: leftIcon
                visible: false
                source: root.leftIconSource
                width: 20
                height: 20
                sourceSize: Qt.size(40, 40)
                fillMode: Image.PreserveAspectFit
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }
            ColorOverlay {
                visible: root.leftIconSource !== ""
                anchors.fill: leftIcon
                source: leftIcon
                color: root.iconColor
            }

            // ---------- RIGHT ICON ----------
            Image {
                id: rightIcon
                visible: false
                source: root.rightIconSource
                width: 20
                height: 20
                sourceSize: Qt.size(40, 40)
                fillMode: Image.PreserveAspectFit
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
            }
            ColorOverlay {
                visible: root.rightIconSource !== ""
                anchors.fill: rightIcon
                source: rightIcon
                color: root.iconColor
            }

            // ---------- TRACK AREA ----------
            Item {
                id: trackArea
                width: 162
                height: parent.height
                anchors.horizontalCenter: parent.horizontalCenter

                readonly property real knobSize: 18
                readonly property real usableWidth: width - knobSize
                readonly property real clamped: Math.max(0, Math.min(1, root.sliderValue))

                // TRACK
                Rectangle {
                    id: track
                    width: parent.width
                    height: 6
                    radius: height / 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.sliderTrackColor
                }

                // FILL (gradient, kết thúc đúng tâm dot)
                Rectangle {
                    id: fill
                    width: dot.x + dot.width / 2
                    height: track.height
                    radius: height / 2
                    anchors.left: track.left
                    anchors.verticalCenter: track.verticalCenter

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.mpProgressStart }
                        GradientStop { position: 1.0; color: root.sliderFillColor }
                    }
                }

                // DOT phát sáng
                Item {
                    id: dot
                    width: trackArea.knobSize
                    height: trackArea.knobSize
                    anchors.verticalCenter: track.verticalCenter
                    x: trackArea.usableWidth * trackArea.clamped

                    RectangularGlow {
                        anchors.fill: parent
                        glowRadius: 7
                        spread: 0.3
                        color: Theme.mpAccent
                        opacity: 0.8
                        cornerRadius: width / 2 + glowRadius
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "#FFFFFF"
                        border.width: Theme.isDark ? 0 : 2
                        border.color: Theme.mpAccent
                    }
                }

                // DRAG
                MouseArea {
                    anchors.fill: parent
                    preventStealing: true

                    function setFrom(mx) {
                        var v = (mx - trackArea.knobSize / 2) / trackArea.usableWidth
                        root.sliderMoved(Math.max(0, Math.min(1, v)))
                    }

                    onPressed: function(mouse) { setFrom(mouse.x) }
                    onPositionChanged: function(mouse) { if (pressed) setFrom(mouse.x) }
                }
            }
        }
    }
}
