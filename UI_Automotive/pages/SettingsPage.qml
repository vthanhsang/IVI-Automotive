import QtQuick
import theme 1.0
import Qt5Compat.GraphicalEffects
import "../components"

Item {
    id: settings

    property int languageRevision: 0
    Connections {
        target: languageManager

        function onLanguageChanged() {
             languageRevision++
         }
    }


    property string signal_status: "#10B981"

    signal diagnosticRequested
    property int clickCount: 0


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
                text: {
                    languageRevision
                    return qsTr("Settings")
                }
                font.pixelSize: 28
                color: Theme.text_color
            }
            Text {
                id: secondtitle
                text: {
                    languageRevision
                    return qsTr("Personalize system preferences and connectivity")
                }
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
                text: {
                    languageRevision
                    return qsTr("System Online")
                }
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
                                text: {
                                    languageRevision
                                    return qsTr("System Theme")
                                }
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
                                        text: {
                                            languageRevision
                                            return qsTr("Dark")
                                        }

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
                                        text: {
                                            languageRevision
                                            return qsTr("Light")
                                        }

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
                                        text: {
                                            languageRevision
                                            return qsTr("Auto")
                                        }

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
                        SettingControlCard {
                            id: displaySetting

                            width: 253
                            height: 181

                            title: {
                                languageRevision
                                return qsTr("Display Settings")
                            }

                            mainText: {
                                languageRevision
                                return qsTr("Auto Brightness")
                            }

                            description: {
                                languageRevision
                                return qsTr("Adjust brightness based on ambient light")
                            }

                            sliderText: {
                                languageRevision
                                return qsTr("Brightness Level")
                            }

                            leftIconSource:
                                "../assets/images/setting_icon/bright_left_icon.svg"

                            rightIconSource:
                                "../assets/images/setting_icon/bright_icon.svg"

                            switchVisible: true
                            switchChecked: true

                            sliderVisible: true
                            sliderValue: 0.7

                            onSwitchClicked: {
                                console.log("Auto Brightness:", checked)
                            }

                            onSliderValueChanged: {
                                console.log("Brightness:", sliderValue)
                                // displayController.setBrightness(sliderValue)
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

                            Text {
                                id: textlangandinput
                                text: {
                                    languageRevision
                                    return qsTr("Language & Input")
                                }
                                width: 135
                                height: 19
                                font.pixelSize: 16
                                padding: 20
                                color: Theme.text_color
                            }
                            LanguageDropdown {
                                 id: langDropdown

                                 z: 100

                                 anchors.horizontalCenter: parent.horizontalCenter

                                 anchors.top: textlangandinput.bottom
                                 anchors.topMargin: 39

                                 onSelectedLanguageChanged: {
                                     console.log(
                                         "Language changed to:",
                                         selectedLanguage
                                     )

                                     // Sau này gọi i18n ở đây
                                 }
                             }

                            Item {
                                id: languagequick

                                width: 213.33
                                height: 27

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: 125

                                Row {
                                    anchors.fill: parent
                                    spacing: 10

                                    // Vietnamese
                                    Rectangle {
                                        width: (parent.width - 10) / 2
                                        height: 27
                                        color: Theme.languagecolor
                                        border.width: 1
                                        border.color: Theme.card_status_stroke
                                        radius: 8

                                        Text {
                                            text: qsTr("Vietnamese")
                                            color: Theme.text_color
                                            font.pixelSize: 12
                                            anchors.centerIn: parent
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: {
                                                languageManager.setLanguage("vi")

                                                langDropdown.isOpen = false

                                                console.log("Quick language selected: Vietnamese")
                                            }
                                        }
                                    }

                                    // English
                                    Rectangle {
                                        width: (parent.width - 10) / 2
                                        height: 27
                                        color: Theme.languagecolor
                                        border.width: 1
                                        border.color: Theme.card_status_stroke
                                        radius: 8

                                        Text {
                                            text: qsTr("English")
                                            color: Theme.text_color
                                            font.pixelSize: 12
                                            anchors.centerIn: parent
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor

                                            onClicked: {
                                                languageManager.setLanguage("en")

                                                langDropdown.isOpen = false

                                                console.log("Quick language selected: English")
                                            }
                                        }
                                    }
                                }
                            }

                        }

                        //sound
                        SettingControlCard {
                            id: soundSetting

                            width: 253
                            height: 181
                            title: {
                                languageRevision
                                return qsTr("Sound Settings")
                            }

                            mainText: {
                                languageRevision
                                return qsTr("Navigation Voice")
                            }

                            description: {
                                languageRevision
                                return qsTr(
                                    "Play directional voice instructions during travel"
                                )
                            }
                            sliderText: {
                                languageRevision
                                return qsTr("Media Volume")
                            }

                            leftIconSource:
                                "../assets/images/setting_icon/volumn_left_icon.svg"

                            rightIconSource:
                                "../assets/images/setting_icon/volumn_right_icon.svg"

                            switchVisible: true
                            switchChecked: false

                            sliderVisible: true
                            sliderValue: 0.55

                            onSwitchClicked: {
                                console.log(
                                    "Navigation Voice:",
                                    checked
                                )
                            }

                            onSliderValueChanged: {
                                console.log(
                                    "Media Volume:",
                                    sliderValue
                                )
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
                            width: 254
                            height: 264

                            Timer {
                                id: diagnosticTimer
                                interval: 30000
                                repeat: false

                                onTriggered: {
                                    clickCount = 0
                                    console.log("Diagnostic unlock timeout - reset")
                                }
                            }

                            property int clickCount: 0

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }

                            Text {
                                id: aboutsys
                                text: {
                                    languageRevision
                                    return qsTr("About System")
                                }
                                width: 110
                                height: 19
                                font.pixelSize: 16
                                anchors.left: parent.left
                                anchors.leftMargin: 20
                                anchors.top: parent.top
                                anchors.topMargin: 20
                                color: Theme.text_color
                            }

                            Rectangle {
                                id: divider

//                                visible: root.sliderVisible

                                width: 213.33
                                height: 1

                                anchors.horizontalCenter:
                                parent.horizontalCenter
                                anchors.top: aboutsys.bottom
                                anchors.topMargin: 16
                                color: Theme.card_status_stroke
                            }



                            Item {
                                id: columnctr

                                width: 213.33

                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: divider.bottom
                                anchors.topMargin: 16

                                Column {
                                    id: infoColumn

                                    width: parent.width

                                    spacing: 12

                                    // SOFTWARE VERSION


                                    Item {
                                        id: itemversion
                                        width: parent.width
                                        height: 23

                                        Text {
                                            id: textversion
                                            text: {
                                                languageRevision
                                                return qsTr("Software Version")
                                            }
                                            color: "#8A8795"
                                            font.pixelSize: 13
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            id: version
                                            text: qsTr("v2.4.12-build")
                                            color: Theme.text_color
                                            font.pixelSize: 13

                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    Item {
                                        id: itemhardware
                                        width: parent.width
                                        height: 23

                                        Text {
                                            id: texthardware
                                            text: {
                                                languageRevision
                                                return qsTr("Hardware ID")
                                            }
                                            color: "#8A8795"
                                            font.pixelSize: 13
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            id: idhardware
                                            text: qsTr("OBD-X-9982")
                                            color: Theme.text_color
                                            font.pixelSize: 13
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    // LAST CHECKED

                                    Item {
                                        id: itemlastupdate
                                        width: parent.width
                                        height: 23
                                        Text {
                                            id: textlastupdate
                                            text: {
                                                languageRevision
                                                return qsTr("Last Checked")
                                            }
                                            color: "#8A8795"
                                            font.pixelSize: 13
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            id: lastupdate
                                            text: qsTr("Today, 08:32 AM")
                                            color: Theme.text_color
                                            font.pixelSize: 13
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }

                            MouseArea {
                                id: diagnosticClickArea

                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.bottom: buttoncheck.top

                                anchors.bottomMargin: 10

                                onClicked: {
                                    clickCount++

                                    console.log("Diagnostic click:", clickCount)

                                    // Bắt đầu đếm 30 giây từ lần click đầu tiên
                                    if (clickCount === 1) {
                                        diagnosticTimer.start()
                                    }

                                    // Đủ 10 lần
                                    if (clickCount >= 10) {
                                        diagnosticTimer.stop()
                                        clickCount = 0

                                        console.log("Opening Diagnostic Page")

                                        diagnosticRequested()
                                    }
                                }
                            }

                            Item{
                                id:buttoncheck
                                width: 213
                                height: 46
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 24

                                Rectangle{
                                    anchors.fill: parent
                                    color: "#2F80ED"
                                    radius: 14
                                }

                                Image {
                                    width: 18
                                    height: 18
                                    id: iconcheck
                                    source: "../assets/images/setting_icon/refresh_icon.svg"
                                    fillMode: Image.PreserveAspectFit
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: 30
                                }

                                Text {
                                    id: textcheck
                                    text: {
                                        languageRevision
                                        return qsTr("Check for Updates")
                                    }
                                    anchors.centerIn: parent
                                    font.pixelSize: 14
                                    color: "#FFF"
                                }

                            }

                        }

                        //specification
                        Item {
                            id: specification
                            width: 253.33
                            height: 88

                            Rectangle{
                                anchors.fill: parent
                                radius: 20
                                color: Theme.card_status_background
                                border.width: 1
                                border.color: Theme.card_status_stroke
                            }

                            Item{
                                width: 48
                                height: 48
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 20
                                Rectangle{
                                    anchors.fill: parent
                                    radius: 12
                                    color: Theme.color_cpu
                                    border.width: 1
                                    border.color: Theme.card_status_stroke
                                }

                                Image {
                                    id: imagecpu
                                    source: "../assets/images/setting_icon/cpu.svg"
                                    fillMode: Image.PreserveAspectFit
                                    anchors.centerIn: parent
                                }

                            }

                            Item {
                                id: textt
                                width: 164
                                height: 36
                                anchors.right: parent.right
                                anchors.rightMargin: 5
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    id: textcpu
                                    text: qsTr("CPU Temp: Normal")
                                    font.pixelSize: 14
                                    width: parent.width
                                    height: 17
                                    color: Theme.text_color
                                }

                                Text {
                                    id: textxx
                                    text: qsTr("Operating at %1°C")
                                         .arg(systemMonitor.cpuTemperature.toFixed(1))
                                    anchors.bottom: parent.bottom
                                    font.pixelSize: 12
                                    color: "#8A8795"
                                }
                            }
                        }
                       }
                }
            }
    }

}
