import QtQuick 2.12

Item {
    id: root

    // =========================
    // PROPERTIES
    // =========================

    property string color_nav: "#110E15"
    property string color_button: "#110E15"
    property string color_button_selected: "#2F80ED"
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
        color: root.color_nav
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
                       ? root.color_button_selected
                       : root.color_button
                Image {
                    source: "../assets/images/home_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Home")
                    color: root.color_text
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
                       ? root.color_button_selected
                       : root.color_button
                Image {
                    source: "../assets/images/music_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Music")
                    color: root.color_text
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
            // PHONE

            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "phone"
                       ? root.color_button_selected
                       : root.color_button

                Image {
                    source: "../assets/images/phone_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40

                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Phone")
                    color: root.color_text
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
                       ? root.color_button_selected
                       : root.color_button
                Image {
                    source: "../assets/images/bluetooth_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Bluetooth")
                    color: root.color_text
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

            // NAVIGATION
            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "navigation"
                       ? root.color_button_selected
                       : root.color_button
                Image {
                    source: "../assets/images/navigation_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Navigation")
                    color: root.color_text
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
            // SETTINGS
            Rectangle {
                width: 68
                height: 87
                radius: 16
                color: root.currentPage === "settings"
                       ? root.color_button_selected
                       : root.color_button
                Image {
                    source: "../assets/images/setting_icon.svg"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 14
                    width: 40
                    height: 40
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    text: qsTr("Settings")
                    color: root.color_text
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
