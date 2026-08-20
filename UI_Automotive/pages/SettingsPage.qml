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
