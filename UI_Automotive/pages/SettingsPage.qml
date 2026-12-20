import QtQuick
import theme 1.0
import Qt5Compat.GraphicalEffects
import "../components"

Item {
    id: settings
    clip: true

    property int languageRevision: 0
    Connections {
        target: languageManager

        function onLanguageChanged() {
            languageRevision++
        }
    }

    property string signal_status: serverConfig.serverOnline ? "#10B981" : "#F59E0B"

    signal diagnosticRequested
    property int clickCount: 0

    // nền card kính, cùng kiểu với playlist trang nhạc
    component GlassCard: Rectangle {
        radius: 20
        border.width: 1
        border.color: Theme.mpListStroke

        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mpListTop }
            GradientStop { position: 1.0; color: Theme.mpListBottom }
        }
    }

    // tiêu đề card có thanh nhấn xanh
    component CardTitle: Item {
        property alias text: t.text

        width: t.implicitWidth + 16
        height: 20

        Rectangle {
            width: 4
            height: 16
            radius: 2
            color: Theme.mpAccent
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: t
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.mpTextPrimary
        }
    }

    // nút chọn chế độ Dark / Light / Auto
    component ModeButton: Item {
        id: mb

        property url iconSource
        property string label: ""
        property bool selected: false
        signal clicked()

        scale: mbMouse.pressed ? 0.95 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        RectangularGlow {
            anchors.fill: mbBg
            visible: mb.selected
            glowRadius: 8
            spread: 0.05
            color: Theme.mpAccent
            opacity: Theme.isDark ? 0.35 : 0.25
            cornerRadius: 12 + glowRadius
        }

        Rectangle {
            id: mbBg
            anchors.fill: parent
            radius: 12
            color: mb.selected ? Theme.mpItemBgSelected : Theme.mpGlassFill
            border.width: mb.selected ? 2 : 1
            border.color: mb.selected ? Theme.mpItemStrokeSelected : Theme.mpGlassStroke

            Behavior on color { ColorAnimation { duration: 150 } }
        }

        Image {
            id: mbIcon
            source: mb.iconSource
            width: 24
            height: 24
            sourceSize: Qt.size(48, 48)
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 12
            visible: false
        }
        ColorOverlay {
            anchors.fill: mbIcon
            source: mbIcon
            color: mb.selected ? Theme.mpAccent : Theme.mpTextSecondary
            Behavior on color { ColorAnimation { duration: 150 } }
        }

        Text {
            text: mb.label
            color: mb.selected ? Theme.mpAccent : Theme.mpTextSecondary
            font.pixelSize: 13
            font.weight: mb.selected ? Font.DemiBold : Font.Normal
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
        }

        MouseArea {
            id: mbMouse
            anchors.fill: parent
            onClicked: mb.clicked()
        }
    }

    // nút nhỏ chọn nhanh ngôn ngữ
    component QuickButton: Item {
        id: qb

        property string text: ""
        signal clicked()

        scale: qbMouse.pressed ? 0.96 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: qbMouse.pressed ? Theme.mpGlassPressed : Theme.mpGlassFill
            border.width: 1
            border.color: Theme.mpGlassStroke
        }
        Text {
            anchors.centerIn: parent
            text: qb.text
            color: Theme.mpTextPrimary
            font.pixelSize: 12
            font.weight: Font.Medium
        }
        MouseArea {
            id: qbMouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: qb.clicked()
        }
    }

    // 1 dòng "nhãn ... giá trị" trong About System
    component InfoRow: Item {
        property string label: ""
        property string value: ""

        height: 23

        Text {
            text: parent.label
            color: Theme.mpTextSecondary
            font.pixelSize: 13
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: parent.value
            color: Theme.mpTextPrimary
            font.pixelSize: 13
            font.weight: Font.Medium
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // =========================================================
    // BACKGROUND (cùng kiểu trang AI)
    // =========================================================
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.mpAiBgTop }
            GradientStop { position: 0.7; color: Theme.background }
        }
    }

    // quầng sáng xanh nhẹ ở trên
    RadialGradient {
        width: 760
        height: 360
        x: settings.width / 2 - width / 2
        y: -height / 2
        horizontalRadius: width / 2
        verticalRadius: height / 2

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.18, 0.5, 0.93, Theme.isDark ? 0.28 : 0.18) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // =========================================================
    // CONTENT WRAPPER (trượt lên khi bàn phím ảo đang mở)
    // =========================================================
    Item {
        id: settingsContent
        width: parent.width
        height: parent.height
        y: serverInput.activeFocus ? -220 : 0
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    // =========================================================
    // HEADER TITLE
    // =========================================================
    Item {
        id: title
        width: 808
        height: 52
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20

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
                font.weight: Font.DemiBold
                color: Theme.mpTextPrimary
            }
            Text {
                id: secondtitle
                text: {
                    languageRevision
                    return qsTr("Personalize system preferences and connectivity")
                }
                font.pixelSize: 14
                anchors.bottom: parent.bottom
                color: Theme.mpTextSecondary
            }
        }

        // status system
        Rectangle {
            id: cardstatus
            height: 32
            width: statusRow.width + 32
            radius: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            color: Theme.mpGlassFill
            border.width: 1
            border.color: Theme.mpGlassStroke

            Row {
                id: statusRow
                anchors.centerIn: parent
                spacing: 8

                Item {
                    width: 10
                    height: 10
                    anchors.verticalCenter: parent.verticalCenter

                    RectangularGlow {
                        anchors.fill: parent
                        glowRadius: 5
                        spread: 0.3
                        color: settings.signal_status
                        opacity: 0.7
                        cornerRadius: 5 + glowRadius
                    }
                    Rectangle {
                        id: signal
                        anchors.fill: parent
                        radius: 5
                        color: settings.signal_status
                    }
                }

                Text {
                    id: textstatus
                    text: {
                        languageRevision
                        return serverConfig.serverOnline
                               ? qsTr("Server Online")
                               : qsTr("Server Offline")
                    }
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.mpTextPrimary
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }

    // =========================================================
    // GRID CARD
    // =========================================================
    Item {
        id: gridsetting
        width: 808
        height: 386
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: title.bottom
        anchors.topMargin: 16

        Row {
            anchors.fill: parent
            spacing: 24

            // ───────────── CỘT 1: theme + độ sáng ─────────────
            Item {
                width: 253
                height: parent.height

                Column {
                    spacing: 24

                    // system theme
                    Item {
                        id: systemtheme
                        width: 253
                        height: 181

                        GlassCard { anchors.fill: parent }

                        CardTitle {
                            id: textmode
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            anchors.top: parent.top
                            anchors.topMargin: 20
                            text: {
                                languageRevision
                                return qsTr("System Theme")
                            }
                        }

                        Row {
                            id: buttonmode
                            width: 213
                            height: 72
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 42
                            spacing: 12

                            ModeButton {
                                id: darkButton
                                width: (buttonmode.width - 24) / 3
                                height: 72
                                iconSource: "../assets/images/setting_icon/moon_icon.svg"
                                selected: Theme.mode === "dark"
                                label: {
                                    languageRevision
                                    return qsTr("Dark")
                                }
                                onClicked: Theme.setMode("dark")
                            }

                            ModeButton {
                                id: lightButton
                                width: (buttonmode.width - 24) / 3
                                height: 72
                                iconSource: "../assets/images/setting_icon/light_icon.svg"
                                selected: Theme.mode === "light"
                                label: {
                                    languageRevision
                                    return qsTr("Light")
                                }
                                onClicked: Theme.setMode("light")
                            }

                            ModeButton {
                                id: autoButton
                                width: (buttonmode.width - 24) / 3
                                height: 72
                                iconSource: "../assets/images/setting_icon/auto_icon.svg"
                                selected: Theme.mode === "auto"
                                label: {
                                    languageRevision
                                    return qsTr("Auto")
                                }
                                onClicked: Theme.setMode("auto")
                            }
                        }
                    }

                    // brightness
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
                        leftIconSource: "../assets/images/setting_icon/bright_left_icon.svg"
                        rightIconSource: "../assets/images/setting_icon/bright_icon.svg"

                        sliderValue: DisplaySettings.brightness
                        onSliderMoved: function(value) {
                            DisplaySettings.brightness = value
                            // displayController.setBrightness(value)  // sau này nếu điều khiển được phần cứng
                        }
                    }
                }
            }

            // ───────────── CỘT 2: ngôn ngữ + âm thanh ─────────────
            Item {
                width: 253
                height: parent.height

                Column {
                    spacing: 24

                    // language
                    Item {
                        id: language
                        width: 253
                        height: 181

                        GlassCard { anchors.fill: parent }

                        CardTitle {
                            id: textlangandinput
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            anchors.top: parent.top
                            anchors.topMargin: 20
                            text: {
                                languageRevision
                                return qsTr("Language & Input")
                            }
                        }

                        LanguageDropdown {
                            id: langDropdown

                            z: 100

                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 58

                            onSelectedLanguageChanged: {
                                console.log("Language changed to:", selectedLanguage)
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

                                QuickButton {
                                    width: (parent.width - 10) / 2
                                    height: 27
                                    text: qsTr("Vietnamese")
                                    onClicked: {
                                        languageManager.setLanguage("vi")
                                        langDropdown.isOpen = false
                                        console.log("Quick language selected: Vietnamese")
                                    }
                                }

                                QuickButton {
                                    width: (parent.width - 10) / 2
                                    height: 27
                                    text: qsTr("English")
                                    onClicked: {
                                        languageManager.setLanguage("en")
                                        langDropdown.isOpen = false
                                        console.log("Quick language selected: English")
                                    }
                                }
                            }
                        }
                    }

                    // sound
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
                            return qsTr("Play directional voice instructions during travel")
                        }
                        sliderText: {
                            languageRevision
                            return qsTr("Media Volume")
                        }
                        leftIconSource: "../assets/images/setting_icon/volumn_left_icon.svg"
                        rightIconSource: "../assets/images/setting_icon/volumn_right_icon.svg"

                        sliderValue: musicController.volume
                        onSliderMoved: function(value) {
                            musicController.volume = value
                        }
                    }
                }
            }

            // ───────────── CỘT 3: about + cấu hình ─────────────
            Item {
                width: 253
                height: parent.height

                Column {
                    spacing: 24

                    // about system
                    Item {
                        id: aboutsystem
                        width: 253
                        height: 264

                        OtaDialog { id: otaDialog }

                        Timer {
                            id: diagnosticTimer
                            interval: 30000
                            repeat: false

                            onTriggered: {
                                clickCount = 0
                                console.log("Diagnostic unlock timeout - reset")
                            }
                        }

                        GlassCard { anchors.fill: parent }

                        CardTitle {
                            id: aboutsys
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            anchors.top: parent.top
                            anchors.topMargin: 20
                            text: {
                                languageRevision
                                return qsTr("About System")
                            }
                        }

                        Rectangle {
                            id: divider
                            width: 213.33
                            height: 1
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: aboutsys.bottom
                            anchors.topMargin: 16
                            color: Theme.mpGlassStroke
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

                                    InfoRow {
                                        width: infoColumn.width
                                        label: { languageRevision; return qsTr("Software Version") }
                                        value: "v" + ota.currentVersion
                                    }
                                    InfoRow {
                                        width: infoColumn.width
                                        label: { languageRevision; return qsTr("Last Checked") }
                                        value: ota.lastChecked
                                    }
                                }
                        }

                        // 10 lần chạm trong 30s để mở trang chẩn đoán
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

                        // nút Check Updates (gradient xanh + glow như nút play)
                        Item {
                            id: buttoncheck
                            width: 213
                            height: 46
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 24
                            opacity: ota.busy ? 0.6 : 1.0

                            scale: checkMouse.pressed ? 0.97 : 1.0
                            Behavior on scale { NumberAnimation { duration: 90 } }

                            RectangularGlow {
                                anchors.fill: checkBg
                                glowRadius: 10
                                spread: 0.1
                                color: Theme.mpAccent
                                opacity: Theme.isDark ? 0.45 : 0.3
                                cornerRadius: 14 + glowRadius
                            }

                            Rectangle {
                                id: checkBg
                                anchors.fill: parent
                                radius: 14
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.3)

                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#4FA3FF" }
                                    GradientStop { position: 1.0; color: "#1F63E8" }
                                }
                            }

                            Image {
                                id: iconcheck
                                width: 18
                                height: 18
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
                                    return qsTr("Check Updates")
                                }
                                anchors.centerIn: parent
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: "#FFFFFF"
                            }

                            MouseArea {
                                id: checkMouse
                                anchors.fill: parent
                                enabled: !ota.busy
                                onClicked: {
                                    ota.checkForUpdates()
                                    otaDialog.open()
                                }
                            }
                        }
                    }

                    // specification
                    Item {
                        id: specification
                        width: 253
                        height: 98

                        GlassCard { anchors.fill: parent }

                        Rectangle {
                            id: cpuBox
                            width: 48
                            height: 48
                            radius: 12
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 20
                            color: Theme.mpGlassFill
                            border.width: 1
                            border.color: Theme.mpGlassStroke

                            Image {
                                id: imagecpu
                                source: "../assets/images/setting_icon/cpu.svg"
                                fillMode: Image.PreserveAspectFit
                                anchors.centerIn: parent
                            }
                        }

                        Item {
                            id: textt
                            height: 50
                            anchors.left: cpuBox.right
                            anchors.leftMargin: 14
                            anchors.right: parent.right
                            anchors.rightMargin: 20
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                id: textcpu
                                text: qsTr("CPU Temp: Normal")
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                width: parent.width
                                elide: Text.ElideRight
                                color: Theme.mpTextPrimary
                            }

                            Text {
                                id: textxx
                                text: qsTr("Operating at %1°C")
                                      .arg(systemMonitor.cpuTemperature.toFixed(1))
                                y: 22
                                font.pixelSize: 12
                                color: Theme.mpTextSecondary
                            }

                            // thanh nhiệt độ: xanh < 60, vàng < 80, đỏ từ 80 trở lên
                            Rectangle {
                                y: 44
                                width: parent.width
                                height: 4
                                radius: 2
                                color: Theme.mpTrack

                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(1, systemMonitor.cpuTemperature / 100))
                                    height: parent.height
                                    radius: 2
                                    color: systemMonitor.cpuTemperature < 60 ? "#22C55E"
                                           : systemMonitor.cpuTemperature < 80 ? "#F59E0B"
                                           : "#EF4444"

                                    Behavior on width { NumberAnimation { duration: 300 } }
                                    Behavior on color { ColorAnimation { duration: 300 } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================
    // SERVER ADDRESS CARD (Tailscale / manual override)
    // =========================================================
    Item {
        id: serverCard
        width: 808
        height: 92
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: gridsetting.bottom
        anchors.topMargin: 16

        GlassCard { anchors.fill: parent }

        CardTitle {
            id: serverCardTitle
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.top: parent.top
            anchors.topMargin: 14
            text: {
                languageRevision
                return qsTr("Server Address")
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: serverCardTitle.verticalCenter
            spacing: 8

            Rectangle {
                width: 8
                height: 8
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: serverConfig.testing
                       ? "#00AFC0"
                       : serverConfig.testStatus === "ok"
                         ? "#10B981"
                         : serverConfig.testStatus === "fail"
                           ? "#EF4444"
                           : serverConfig.serverOnline
                             ? "#10B981"
                             : "#F59E0B"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 12
                font.weight: Font.Medium
                color: serverConfig.testing
                       ? "#00AFC0"
                       : serverConfig.testStatus === "ok"
                         ? "#10B981"
                         : serverConfig.testStatus === "fail"
                           ? "#EF4444"
                           : Theme.mpTextSecondary
                text: {
                    var suffix = serverConfig.envOverridden ? " (ENV)" : ""
                    if (serverConfig.testing)
                        return qsTr("Testing...") + suffix
                    if (serverConfig.testStatus === "ok")
                        return qsTr("OK (%1 ms)").arg(serverConfig.testLatencyMs) + suffix
                    if (serverConfig.testStatus === "fail")
                        return qsTr("Fail: %1").arg(serverConfig.testMessage) + suffix
                    var base = serverConfig.serverOnline ? qsTr("Connected") : qsTr("Offline")
                    if (serverConfig.saveWarning !== "")
                        base += " • " + serverConfig.saveWarning
                    return base + suffix
                }
            }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            height: 36
            spacing: 12

            Rectangle {
                id: serverInputBox
                width: 470
                height: 36
                radius: 10
                color: Theme.mpGlassFill
                border.width: serverInput.activeFocus ? 2 : 1
                border.color: serverInput.activeFocus ? Theme.mpAccent : Theme.mpGlassStroke

                TextInput {
                    id: serverInput
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.mpTextPrimary
                    font.pixelSize: 13
                    selectByMouse: true
                    clip: true
                    text: serverConfig.serverUrl

                    onAccepted: {
                        serverConfig.setServerUrl(serverInput.text)
                        serverInput.focus = false
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: "ws://sang-pc:8000"
                    color: Theme.mpTextSecondary
                    opacity: 0.55
                    font.pixelSize: 13
                    visible: serverInput.text.length === 0 && !serverInput.activeFocus
                }

                Connections {
                    target: serverConfig
                    function onServerUrlChanged() {
                        serverInput.text = serverConfig.serverUrl
                    }
                }
            }

            QuickButton {
                width: 112
                height: 36
                text: {
                    languageRevision
                    return qsTr("Save")
                }
                onClicked: {
                    serverInput.focus = false
                    serverConfig.setServerUrl(serverInput.text)
                }
            }

            Item {
                id: testBtn
                width: 162
                height: 36
                opacity: serverConfig.testing ? 0.6 : 1.0
                scale: testMouse.pressed ? 0.96 : 1.0
                Behavior on scale { NumberAnimation { duration: 90 } }

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.25)
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#4FA3FF" }
                        GradientStop { position: 1.0; color: "#1F63E8" }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: {
                        languageRevision
                        return serverConfig.testing
                               ? qsTr("Testing...")
                               : qsTr("Test Connection")
                    }
                    color: "#FFFFFF"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: testMouse
                    anchors.fill: parent
                    enabled: !serverConfig.testing
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        serverInput.focus = false
                        serverConfig.testConnection(serverInput.text)
                    }
                }
            }
        }
    }
    } // end settingsContent

    Keyboard {
        id: serverKeyboard
        targetInput: serverInput
        telex: false
    }
}
