import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12

import "components"

Window {
    visible: true

    width: 1024
    height: 600

    title: "IVI Screen"

    // PAGE AREA

    Loader {
        id: pageLoader

        x: 96
        y: 0

        width: parent.width - 96
        height: parent.height

        source: Qt.resolvedUrl("pages/HomePage.qml")

        z: 0
    }

    // LEFT NAVIGATION

    SideNavigation {
        id: sideNavigation

        x: 0
        y: 0

        width: 96
        height: parent.height

        z: 10

        onPageSelected: function(page) {

            console.log("Selected page:", page)

            if (page === "home") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/HomePage.qml")
            }

            else if (page === "music") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/MusicPage.qml")
            }

            else if (page === "phone") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/PhonePage.qml")
            }

            else if (page === "bluetooth") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/BluetoothPage.qml")
            }

            else if (page === "navigation") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/NavigationPage.qml")
            }

            else if (page === "settings") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/SettingsPage.qml")
            }
        }
    }
}
