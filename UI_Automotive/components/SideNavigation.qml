import QtQuick
import Qt5Compat.GraphicalEffects
import theme 1.0


Item {
    id: root

    property int languageRevision: 0
    Connections {
        target: languageManager

        function onLanguageChanged() {
            languageRevision++
        }
    }

    property string color_text: "#FFFFFF"

    // Page hiện tại
    property string currentPage: "home"

    // Signal gửi page lên Main.qml
    signal pageSelected(string page)

    width: 96
    height: 600
    // NAVIGATION BACKGROUND

    Rectangle {
        anchors.fill: parent
        color: Theme.navBackground
    }
    // NAVIGATION CONTAINER

    Item {
        id: nav

        width: 68
        height: 572

        anchors.centerIn: parent


        Column {
            spacing: 10

            // HOME

            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "home"
                       ? Theme.navButtonSelected
                       : Theme.navButton
                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: homeIcon

                        source: "../assets/images/home_icon.svg"

                        anchors.fill: parent

                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: homeIcon

                        source: homeIcon

                        color: root.currentPage === "home"
                               ? "#FFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Home")
                    }

                    color: root.currentPage === "home"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentPage = "home"
                        root.pageSelected("home")
                    }
                }
            }
            // MUSIC
            Rectangle {
                width: 68
                height: 87
                radius: 16

                color: root.currentPage === "music"
                       ? Theme.navButtonSelected
                       : Theme.navButton
                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: musicIcon

                        anchors.fill: parent

                        source: "../assets/images/music_icon.svg"
                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: parent

                        source: musicIcon

                        color: root.currentPage === "music"
                               ? "#FFFFFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Music")
                    }

                    color: root.currentPage === "music"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentPage = "music"
                        root.pageSelected("music")
                    }
                }
            }


            // NAVIGATION
            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "navigation"
                       ? Theme.navButtonSelected
                       : Theme.navButton
                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: navigationIcon

                        anchors.fill: parent

                        source: "../assets/images/navigation_icon.svg"
                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: parent

                        source: navigationIcon

                        color: root.currentPage === "navigation"
                               ? "#FFFFFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Navigation")
                    }

                    color: root.currentPage === "navigation"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentPage = "navigation"
                        root.pageSelected("navigation")
                    }
                }
            }





            // PHONE

            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "phone"
                       ? Theme.navButtonSelected
                       : Theme.navButton

                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: phoneIcon

                        anchors.fill: parent

                        source: "../assets/images/phone_icon.svg"
                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: parent

                        source: phoneIcon

                        color: root.currentPage === "phone"
                               ? "#FFFFFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Phone")
                    }

                    color: root.currentPage === "phone"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentPage = "phone"
                        root.pageSelected("phone")
                    }
                }
            }
            // BLUETOOTH

            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "bluetooth"
                       ? Theme.navButtonSelected
                       : Theme.navButton
                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: bluetoothIcon

                        anchors.fill: parent

                        source: "../assets/images/bluetooth_icon.svg"
                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: parent

                        source: bluetoothIcon

                        color: root.currentPage === "bluetooth"
                               ? "#FFFFFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Bluetooth")
                    }

                    color: root.currentPage === "bluetooth"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentPage = "bluetooth"
                        root.pageSelected("bluetooth")
                    }
                }
            }

            // SETTINGS
            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "settings"
                       ? Theme.navButtonSelected
                       : Theme.navButton
                Item {
                    width: 40
                    height: 40

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14

                    Image {
                        id: settingIcon

                        anchors.fill: parent

                        source: "../assets/images/setting_icon.svg"
                        fillMode: Image.PreserveAspectFit

                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: parent

                        source: settingIcon

                        color: root.currentPage === "settings"
                               ? "#FFFFFF"
                               : "#8A94A6"
                    }
                }
                Text {
                    text: {
                        languageRevision
                        return qsTr("Settings")
                    }

                    color: root.currentPage === "settings"
                           ? Theme.navTextSelected
                           : Theme.navTextUnselected

                    font.pixelSize: 11

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                }
                MouseArea {
                    anchors.fill: parent

                    onClicked: {
                        root.currentPage = "settings"
                        root.pageSelected("settings")
                    }
                }
            }
        }
    }
}
