import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12

import "components"

Window {
    visible: true

    property bool diagnosticMode: false

    width: 1024
    height: 600

    title: "IVI Screen"

    // LEFT NAVIGATION

    SideNavigation {
        id: sideNavigation

        x: 0
        y: 0

        width: 96
        height: parent.height

        z: 10
        visible: !diagnosticMode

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
    Loader {
        id: pageLoader

        x: diagnosticMode ? 0 : sideNavigation.width
        y: 0

        width: diagnosticMode
               ? parent.width
               : parent.width - sideNavigation.width

        height: parent.height

        source: Qt.resolvedUrl("pages/HomePage.qml")

        onLoaded: {

            // Diagnostic -> Service Test
            if (item && item.serviceTestRequested) {
                item.serviceTestRequested.connect(function() {
                    pageLoader.source =
                        Qt.resolvedUrl("pages/ServiceTestPage.qml")
                })
            }

            // Diagnostic -> Home
            if (item && item.backRequested) {
                item.backRequested.connect(function() {
                    diagnosticMode = false

                    pageLoader.source =
                        Qt.resolvedUrl("pages/SettingsPage.qml")
                })
            }

            // Settings -> Diagnostic
            if (item && item.diagnosticRequested) {
                item.diagnosticRequested.connect(function() {
                    diagnosticMode = true

                    pageLoader.source =
                        Qt.resolvedUrl("pages/DiagnosticPage.qml")
                })
            }

            if (item && item.backDia) {
                item.backDia.connect(function() {

                    // ServiceTestPage -> DiagnosticPage
                    if (diagnosticMode) {
                        pageLoader.source =
                            Qt.resolvedUrl("pages/DiagnosticPage.qml")
                    }
                })
            }
        }
    }
}
