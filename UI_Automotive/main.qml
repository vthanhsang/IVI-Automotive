import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12
import "components"
Window {
    visible: true

    width: 1024
    height: 600

    title: "Automotive IVI"


    Row {
        anchors.fill: parent

        // LEFT NAVIGATION
        SideNavigation {
            id: sideNavigation

            width: 96
            height: parent.height

            // Nhận signal từ SideNavigation
            onPageSelected: function(page) {

                if (page === "home") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/HomePage.qml")
                    )
                }
                else if (page === "music") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/MusicPage.qml")
                    )
                }
                else if (page === "phone") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/PhonePage.qml")
                    )
                }
                else if (page === "bluetooth") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/BluetoothPage.qml")
                    )
                }
                else if (page === "navigation") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/NavigationPage.qml")
                    )
                }
                else if (page === "settings") {
                    stackView.replace(
                        Qt.resolvedUrl("pages/SettingsPage.qml")
                    )
                }
            }
        }


        // ============================================
        // PAGE AREA
        // ============================================

        StackView {
            id: stackView

            width: parent.width - sideNavigation.width
            height: parent.height


            // Page đầu tiên
            initialItem: Qt.resolvedUrl(
                "pages/HomePage.qml"
            )
        }
    }
}
