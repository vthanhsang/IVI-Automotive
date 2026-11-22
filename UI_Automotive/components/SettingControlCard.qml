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
    property string description:
        "Adjust brightness based on ambient light"

    // Tiêu đề của slider
    property string sliderText:
        "Brightness Level"

    // Icon bên trái slider
    property string leftIconSource: ""

    // Icon bên phải slider
    property string rightIconSource: ""

    property bool switchChecked: true

    property bool switchVisible: true

    property bool sliderVisible: true

    // 0.0 -> 1.0
    property real sliderValue: 0.7

    property color sliderTrackColor:
        Theme.brightnessTrack

    property color sliderFillColor:
        "#2F80ED"

    property color iconColor:
        "#8A8795"


    signal switchClicked(bool checked)
    signal sliderMoved(real value)


    Rectangle {
        id: card

        anchors.fill: parent

        radius: 20

        color: Theme.card_status_background

        border.width: 1

        border.color:
            Theme.card_status_stroke
    }

    Text {
        id: titleText

        text:  root.title

        color: Theme.text_color

        font.pixelSize: 16
        font.bold: true

        anchors.left: parent.left
        anchors.leftMargin: 20

        anchors.top: parent.top
        anchors.topMargin: 20
    }


    // =========================================================
    // SWITCH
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

        anchors.horizontalCenter:
            parent.horizontalCenter

        anchors.top:
            switchButton.visible
            ? switchButton.bottom
            : parent.top

        anchors.topMargin:
            switchButton.visible
            ? 11
            : 62


        // -----------------------------------------------------
        // MAIN TEXT
        // -----------------------------------------------------

        Text {
            id: mainTextItem

            text: root.mainText

            color: Theme.text_color

            font.pixelSize: 13

            anchors.left: parent.left

            anchors.top: parent.top
        }


        // -----------------------------------------------------
        // DESCRIPTION
        // -----------------------------------------------------

        Text {
            id: descriptionText

            text: root.description

            width: parent.width

            color: "#8A8795"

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

        anchors.horizontalCenter:
            parent.horizontalCenter

        anchors.top:
            textArea.bottom

        anchors.topMargin: 16

        color: Theme.card_status_stroke
    }


    // =========================================================
    // SLIDER AREA
    // =========================================================

    Item {
        id: sliderArea

        visible: root.sliderVisible

        width: 213.33
        height: 44

        anchors.horizontalCenter:
            parent.horizontalCenter

        anchors.top:
            divider.bottom

        anchors.topMargin: 16


        // -----------------------------------------------------
        // SLIDER TITLE
        // -----------------------------------------------------

        Text {
            id: sliderTitle

            text: root.sliderText

            color: "#8A8795"

            font.pixelSize: 13

            anchors.left: parent.left

            anchors.top: parent.top
        }


        // -----------------------------------------------------
        // SLIDER
        // -----------------------------------------------------

        Item {
            id: slider

            width: parent.width
            height: 20

            anchors.bottom: parent.bottom


            // =================================================
            // LEFT ICON
            // =================================================

            Image {
                id: leftIcon

                visible:
                    root.leftIconSource !== ""

                source:
                    root.leftIconSource

                width: 20
                height: 20

                fillMode:
                    Image.PreserveAspectFit

                anchors.left:
                    parent.left

                anchors.verticalCenter:
                    parent.verticalCenter

                opacity: 0.7
            }

            ColorOverlay {
                visible: leftIcon.visible

                anchors.fill: leftIcon

                source: leftIcon

                color: root.iconColor
            }


            // =================================================
            // RIGHT ICON
            // =================================================

            Image {
                id: rightIcon

                visible:
                    root.rightIconSource !== ""

                source:
                    root.rightIconSource

                width: 20
                height: 20

                fillMode:
                    Image.PreserveAspectFit

                anchors.right:
                    parent.right

                anchors.verticalCenter:
                    parent.verticalCenter

                opacity: 0.7
            }

            ColorOverlay {
                visible: rightIcon.visible

                anchors.fill: rightIcon

                source: rightIcon

                color: root.iconColor
            }


            // =================================================
            // TRACK AREA
            // =================================================

            Item {
                id: trackArea

                width: 162
                height: parent.height
                anchors.horizontalCenter: parent.horizontalCenter

                readonly property real knobSize: 20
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

                // FILL (kết thúc đúng tâm dot)
                Rectangle {
                    id: fill
                    width: dot.x + dot.width / 2
                    height: track.height
                    radius: height / 2
                    anchors.left: track.left
                    anchors.verticalCenter: track.verticalCenter
                    color: root.sliderFillColor
                }

                // DOT
                Rectangle {
                    id: dot
                    width: trackArea.knobSize
                    height: trackArea.knobSize
                    radius: width / 2
                    anchors.verticalCenter: track.verticalCenter
                    x: trackArea.usableWidth * trackArea.clamped
                    color: root.sliderFillColor

                    Rectangle {
                        width: 16
                        height: 16
                        radius: 8
                        anchors.centerIn: parent
                        color: "#FFFFFF"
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
