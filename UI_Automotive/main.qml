import QtQuick
import QtQuick.Window
import QtQuick.Controls

import "components"
import "animations"
import theme 1.0
Window {
    id: mainRoot
    visible: true
    visibility: isFullscreen ? Window.FullScreen : Window.Windowed
    MusicVoiceBridge {
        id: musicVoice
        assistant: aiAssistant      // context property bạn đã setContextProperty trong main.cpp
    }

    // ── State ─────────────────────────────────────────────
    property bool showSplash:    true
    property bool diagnosticMode: false
    property string currentPage: "home"

    Loader {
        id: splashLoader
        anchors.fill: parent
        source: Qt.resolvedUrl("animations/SplashScreen.qml")
        visible: mainRoot.showSplash
        z: 100   // luôn trên cùng

            Connections {
                target: splashLoader.item

                function onFinished() {
                    mainRoot.showSplash = false
                    splashLoader.source = ""
            }
        }
    }
    // width: Screen.width
    // height: Screen.height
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
        visible: !mainRoot.showSplash && !mainRoot.diagnosticMode

        onPageSelected: function(page) {

            console.log("Selected page:", page)

            mainRoot.currentPage = page

            if (page === "home") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/HomePage.qml")
            }

            else if (page === "music") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/MusicPage.qml")
            }

            else if (page === "ai") {
                pageLoader.source =
                    Qt.resolvedUrl("pages/AiPage.qml")
            }

            // else if (page === "bluetooth") {
            //     pageLoader.source =
            //         Qt.resolvedUrl("pages/BluetoothPage.qml")
            // }

            else if (page === "navigation") {
                navLoader.active = true
                pageLoader.source = ""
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

        source: mainRoot.showSplash ? "" : Qt.resolvedUrl("pages/HomePage.qml")
        visible: !mainRoot.showSplash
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

    // ── Tự động mở tab Navigation khi có lệnh điều hướng bằng giọng nói ──
    Connections {
        target: typeof navigationState !== "undefined" ? navigationState : null

        function onDestinationRequested() {
            if (mainRoot.showSplash) {
                mainRoot.showSplash = false
                splashLoader.source = ""
            }
            mainRoot.diagnosticMode = false
            mainRoot.currentPage = "navigation"
            sideNavigation.currentPage = "navigation"
            navLoader.active = true
            pageLoader.source = ""
        }
    }

    // ── NavigationPage luôn sống (không bị hủy khi đổi page) ──
    Loader {
        id: navLoader

        x: sideNavigation.width
        y: 0

        width: parent.width - sideNavigation.width
        height: parent.height

        source: Qt.resolvedUrl("pages/NavigationPage.qml")
        active: false

        visible: !mainRoot.showSplash
                 && !mainRoot.diagnosticMode
                 && mainRoot.currentPage === "navigation"
    }


    // ── Floating Sory Bot Sidebar (cạnh phải ở giữa, hiện khi gọi Sory ngoài trang AI) ──
    VoiceAssistantOverlay {
        id: voiceOverlay
        suppressed: mainRoot.showSplash
                    || mainRoot.diagnosticMode
                    || mainRoot.currentPage === "ai"
    }

    // Vuốt từ mép trên xuống để thu nhỏ về Desktop hoặc thoát app
    TopExitBar {
        id: topExitBar
        targetWindow: mainRoot
    }

    // Phím tắt thoát nhanh khi có gắn bàn phím (Ctrl+Q / Alt+F4)
    Shortcut {
        sequences: ["Ctrl+Q", "Alt+F4"]
        onActivated: Qt.quit()
    }

    Rectangle {
        id: brightnessOverlay
        anchors.fill: parent
        z: 99999
        color: "black"
        enabled: false   // không chặn chuột/cảm ứng

        // Tối đa 75% để không bao giờ đen hẳn, vẫn nhìn thấy để kéo lại
        opacity: (1.0 - DisplaySettings.brightness) * 0.75

        Behavior on opacity { NumberAnimation { duration: 80 } }
    }
}
