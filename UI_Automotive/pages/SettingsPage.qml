import QtQuick 2.12
import theme 1.0
import QtGraphicalEffects 1.12

Item {
    id: settings

    property string signal_status: "#10B981"


    Rectangle{
        anchors.fill: parent
        color: Theme.background
    }

    //header title
    Item {
        id: title
        width: 808
        height: 55
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 40

        //textheader
        Item {
            id: texttitle
            width: 329
            height: 55
            Text {
                id: primarytitle
                text: qsTr("Settings")
                font.pixelSize: 28
                color: Theme.text_color
            }
            Text {
                id: secondtitle
                text: qsTr("Personalize system preferences and connectivity")
                font.pixelSize: 14
                anchors.bottom: parent.bottom
                color: Theme.text_color
            }
        }

        //status system
        Item {
            id: cardstatus
            width: 132
            height: 31
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right

            Rectangle{
                anchors.fill: parent
                radius: 20
                color: Theme.card_status_background
                border.width: 1
                border.color: Theme.card_status_stroke
            }
            Rectangle{
                id: signal
                width: 8
                height: 8
                radius: 8
                color: signal_status
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 16
            }
            Text {
                id: textstatus
                text: qsTr("System Online")
                anchors.left: signal.right
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.text_color
                font.pixelSize: 12
            }
        }
    }

    //card setting
    Item {
        id: gridsetting
        width: 808
        height: 441
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40

        Row {
                anchors.fill: parent
                spacing: 24

                //mode and brightness
                Rectangle {
                    width: 253
                    height: 441
                    color: "transparent"

                    Column{
                        spacing: 24

                        //mode
                        Item {
                            id: systemtheme
                            width: 253
                            height: 181
                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }
                            Text {
                                id: textmode
                                text: qsTr("System Theme")
                                font.pixelSize: 16
                                color: Theme.text_color
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.leftMargin: 20
                                anchors.topMargin: 20
                            }

                            Row {
                                id: buttonmode

                                width: 213
                                height: 72

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 42

                                spacing: 12

                                // DARK MODE
                                Rectangle {
                                    id: darkButton

                                    width: 64.33
                                    height: 72
                                    radius: 12

                                    property bool selected: Theme.mode === "dark"
                                    color: Theme.card_status_background

                                    border.width: selected ? 2 : 1
                                    border.color: selected
                                                  ? Theme.button_selected
                                                  : Theme.card_status_stroke

                                    Image {
                                        id: imagedark

                                        source: "../assets/images/setting_icon/moon_icon.svg"

                                        width: 24
                                        height: 24

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top
                                        anchors.topMargin: 12

                                        visible: false
                                    }

                                    ColorOverlay {
                                        anchors.fill: imagedark
                                        source: imagedark

                                        color: darkButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text
                                    }

                                    Text {
                                        id: textdark

                                        text: qsTr("Dark")

                                        color: darkButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text

                                        font.pixelSize: 13

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 12
                                    }

                                    MouseArea {
                                        anchors.fill: parent

                                        onClicked: {
                                            Theme.setMode("dark")
                                        }
                                    }
                                }

                                // LIGHT MODE
                                Rectangle {
                                    id: lightButton

                                    width: 64.33
                                    height: 72
                                    radius: 12

                                    property bool selected: Theme.mode === "light"

                                    color: Theme.card_status_background

                                    border.width: selected ? 2 : 1
                                    border.color: selected
                                                  ? Theme.button_selected
                                                  : Theme.card_status_stroke

                                    Image {
                                        id: imagelight

                                        source: "../assets/images/setting_icon/light_icon.svg"

                                        width: 24
                                        height: 24

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top
                                        anchors.topMargin: 12

                                        visible: false
                                    }
                                    ColorOverlay {
                                        anchors.fill: imagelight
                                        source: imagelight

                                        color: lightButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text
                                    }

                                    Text {
                                        id: textlight

                                        text: qsTr("Light")

                                        color: lightButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text

                                        font.pixelSize: 13

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 12
                                    }

                                    MouseArea {
                                        anchors.fill: parent

                                        onClicked: {
                                            Theme.setMode("light")
                                        }
                                    }
                                }

                                // AUTO MODE

                                Rectangle {
                                    id: autoButton

                                    width: 64.33
                                    height: 72
                                    radius: 12

                                    property bool selected: Theme.mode === "auto"

                                    color: Theme.card_status_background

                                    border.width: selected ? 2 : 1
                                    border.color: selected
                                                  ? Theme.button_selected
                                                  : Theme.card_status_stroke

                                    Image {
                                        id: imageauto

                                        source: "../assets/images/setting_icon/auto_icon.svg"

                                        width: 24
                                        height: 24

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top
                                        anchors.topMargin: 12

                                        visible: false
                                    }
                                    ColorOverlay {
                                        anchors.fill: imageauto
                                        source: imageauto

                                        color: autoButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text
                                    }
                                    Text {
                                        id: textauto

                                        text: qsTr("Auto")

                                        color: autoButton.selected
                                               ? Theme.button_selected
                                               : Theme.button_normal_text

                                        font.pixelSize: 13

                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 12
                                    }

                                    MouseArea {
                                        anchors.fill: parent

                                        onClicked: {
                                            Theme.setMode("auto")
                                        }
                                    }
                                }
                            }

                        }

                        //brightness
                        Item {
                            id: displaysetting
                            width: 253
                            height: 181
                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }

                            Text {
                                id: textdisplay
                                text: qsTr("Display Settings")
                                font.pixelSize: 16
                                width: 126
                                height: 19
                                padding: 20
                                color: Theme.text_color
                            }

                            Item {
                                id: buttonbright

                                width: 56
                                height: 29

                                anchors.right: parent.right
                                anchors.top: parent.top

                                anchors.rightMargin: 20
                                anchors.topMargin: 15

                                property bool checked: true

                                Rectangle {
                                    id: switchBackground

                                    anchors.fill: parent

                                    radius: height / 2

                                    color: buttonbright.checked
                                           ? "#2F80ED"
                                           : "#2A2636"

                                    border.width: 1
                                    border.color: buttonbright.checked
                                                   ? "#2F80ED"
                                                   : "#3A3548"
                                }

                                Rectangle {
                                    id: switchHandle

                                    width: 27
                                    height: 27

                                    radius: width / 2

                                    y: 1

                                    x: buttonbright.checked
                                       ? parent.width - width - 1
                                       : 1

                                    color: "#FFFFFF"

                                    Behavior on x {
                                        NumberAnimation {
                                            duration: 150
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent

                                    onClicked: {
                                        buttonbright.checked = !buttonbright.checked
                                    }
                                }
                            }

                            //text
                            Item {
                                id: textautobr
                                width: 213.33
                                height: 30
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: buttonbright.bottom
                                anchors.topMargin: 11

                                Text {
                                    id: texth1
                                    text: qsTr("Auto Brightness")
                                    color: Theme.text_color
                                    width: 100
                                    height: 16
                                    font.pixelSize: 13

                                }

                                Text {
                                    id: texth2
                                    text: qsTr("Adjust brightness based on ambient light")
                                    width: 192
                                    height: 12
                                    font.pixelSize: 10
                                    anchors.bottom: parent.bottom
                                    color: "#8A8795"
                                }
                            }

                            //Line
                            Item {
                                id: line
                                width: 213.33
                                height: 1
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: textautobr.bottom
                                anchors.topMargin: 16

                                Rectangle{
                                    anchors.fill: parent
                                    border.width: 1
                                    border.color: "#2A2636"
                                }
                            }

                            //brightness level
                            Item {
                                id: brlv
                                width: 213.33
                                height: 44
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: line.bottom
                                anchors.topMargin: 16

                                Text {
                                    id: textbrlv
                                    text: qsTr("Brightness Level")
                                    font.pixelSize: 13
                                    color: "#8A8795"

                                }
                                //slider bar
                                Item {
                                    id: slidebar
                                    width: parent.width
                                    height: 20
                                    anchors.bottom: parent.bottom

                                    Image {
                                        id: minimaldark
                                        source: "../assets/images/setting_icon/bright_left_icon.svg"
                                        fillMode: Image.PreserveAspectFit
                                    }
                                    Image {
                                        id: maxdark
                                        source: "../assets/images/setting_icon/bright_icon.svg"
                                        fillMode: Image.PreserveAspectFit
                                        anchors.right: parent.right
                                    }
                                    Item {
                                        id: slide

                                        width: 162
                                        height: parent.height

                                        anchors.horizontalCenter: parent.horizontalCenter

                                        // Giá trị brightness: 0.0 -> 1.0
                                        property real value: 0.7

                                        // TRACK
                                        Rectangle {
                                            id: track
                                            width: parent.width
                                            height: 6
                                            anchors.verticalCenter: parent.verticalCenter
                                                color: Theme.brightnessTrack
                                            radius: height / 2
                                        }

                                        // BLUE FILL
                                        Rectangle {
                                            id: fill
                                            width: track.width * slide.value
                                            height: track.height
                                            anchors.left: track.left
                                            anchors.verticalCenter: track.verticalCenter
                                            color: "#2F80ED"
                                            radius: height / 2
                                        }

                                        // DOT
                                        Rectangle {
                                            id: dot
                                            width: 20
                                            height: 20
                                            radius: width / 2
                                            anchors.verticalCenter: track.verticalCenter
                                            x: (track.width - width) * slide.value
                                            color: "#2F80ED"

                                            Rectangle {
                                                width: 16
                                                height: 16
                                                radius: width / 2
                                                anchors.centerIn: parent
                                                color: "#FFFFFF"
                                            }
                                        }

                                        // DRAG
                                        MouseArea {
                                            anchors.fill: parent
                                            onPressed: {
                                                slide.updateValue(mouse.x)
                                            }
                                            onPositionChanged: {
                                                if (pressed)
                                                    slide.updateValue(mouse.x)
                                            }
                                            onReleased: {
                                                slide.updateValue(mouse.x)
                                            }
                                        }

                                        function updateValue(mouseX) {
                                            var pos = mouseX
                                            // Giới hạn trong thanh
                                            pos = Math.max(0, Math.min(track.width, pos))
                                            slide.value = pos / track.width
                                        }
                                    }
                                }
                            }

                        }
                    }
                }

                //language and sound
                Rectangle {
                    width: 253
                    height: 441
                    color: "transparent"

                    Column{
                        spacing: 24

                        //language
                        Item {
                            id: language
                            width: 253
                            height: 181

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }
                        }

                        //sound
                        Item {
                            id: soundsetting
                            width: 253
                            height: 181

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }
                        }

                        }
                }

                //about system and specification
                Rectangle {
                    width: 253
                    height: 441
                    color: "transparent"

                    Column{
                        spacing: 24

                        //about system
                        Item {
                            id: aboutsystem
                            width: 253
                            height: 264

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }
                        }

                        //specification
                        Item {
                            id: specification
                            width: 253
                            height: 88

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }
                        }
                       }
                }
            }
    }

}
