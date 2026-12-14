import QtQuick
import QtQuick.Controls
import theme 1.0
import ota 1.0

Popup {
    id: dlg

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 420
    height: 320
    padding: 0
    modal: true
    closePolicy: ota.busy ? Popup.NoAutoClose
                          : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)

    readonly property color textMain: Theme.isDark ? "#FFFFFF" : "#0F172A"
    readonly property color textSub:  Theme.isDark ? "#A8B3C7" : "#475569"
    readonly property color okColor:  "#22D3A0"
    readonly property color errColor: "#FF5A5F"

    readonly property bool showProgress:
        ota.state === OtaUpdater.Downloading ||
        ota.state === OtaUpdater.Verifying ||
        ota.state === OtaUpdater.Installing

    onClosed: ota.dismiss()

    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150 } }
    exit:  Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 120 } }
    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, 0.55) }

    background: Rectangle {
        radius: 24
        color: Theme.isDark ? "#F2141B29" : "#F2FFFFFF"
        border.width: 1
        border.color: Theme.mpGlassStroke
    }

    // ---------- component nhỏ dùng lại ----------
    component DlgButton: Item {
        id: btn
        property string text
        property bool primary: false
        signal clicked()
        implicitWidth: 150
        implicitHeight: 46
        scale: ma.pressed ? 0.97 : 1.0
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {
            anchors.fill: parent
            radius: 14
            border.width: 1
            border.color: btn.primary ? Qt.rgba(1, 1, 1, 0.3) : Theme.mpGlassStroke
            gradient: Gradient {
                GradientStop { position: 0.0; color: btn.primary ? "#4FA3FF" : (Theme.isDark ? "#26FFFFFF" : "#0F000000") }
                GradientStop { position: 1.0; color: btn.primary ? "#1F63E8" : (Theme.isDark ? "#14FFFFFF" : "#08000000") }
            }
        }
        Text {
            anchors.centerIn: parent
            text: btn.text
            font.pixelSize: 14
            font.weight: Font.Medium
            color: btn.primary ? "#FFFFFF" : dlg.textMain
        }
        MouseArea { id: ma; anchors.fill: parent; onClicked: btn.clicked() }
    }

    component StatusIcon: Canvas {
        property color tone: dlg.okColor
        property bool good: true
        width: 72; height: 72
        onToneChanged: requestPaint()
        onGoodChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.lineWidth = 4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.strokeStyle = tone
            ctx.beginPath(); ctx.arc(36, 36, 32, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath()
            if (good) { ctx.moveTo(22, 37); ctx.lineTo(32, 47); ctx.lineTo(51, 26) }
            else      { ctx.moveTo(25, 25); ctx.lineTo(47, 47); ctx.moveTo(47, 25); ctx.lineTo(25, 47) }
            ctx.stroke()
        }
    }

    contentItem: Item {

        // ===== Checking =====
        Item {
            anchors.fill: parent
            visible: ota.state === OtaUpdater.Checking
            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 90; width: 64; height: 64
                running: parent.visible
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 175
                text: qsTr("Checking for updates...")
                font.pixelSize: 16
                color: dlg.textSub
            }
        }

        // ===== Update available =====
        Item {
            anchors.fill: parent
            visible: ota.state === OtaUpdater.UpdateAvailable

            Text {
                id: avTitle
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                text: qsTr("System Update")
                font.pixelSize: 20; font.weight: Font.DemiBold
                color: dlg.textMain
            }
            Text {
                id: avSub
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: avTitle.bottom; anchors.topMargin: 6
                text: qsTr("New version available!")
                font.pixelSize: 14
                color: Theme.mpAccent
            }
            Column {
                id: avVer
                anchors.left: parent.left; anchors.leftMargin: 32
                anchors.top: avSub.bottom; anchors.topMargin: 14
                spacing: 4
                Text { text: qsTr("Current version: ") + ota.currentVersion; font.pixelSize: 14; color: dlg.textSub }
                Text { text: qsTr("Latest version:  ") + ota.latestVersion;  font.pixelSize: 14; color: dlg.textMain; font.weight: Font.Medium }
            }
            Text {
                id: avWhats
                anchors.left: parent.left; anchors.leftMargin: 32
                anchors.top: avVer.bottom; anchors.topMargin: 12
                text: qsTr("What's New:")
                font.pixelSize: 13; font.weight: Font.Medium
                color: dlg.textMain
            }
            Flickable {
                anchors.left: parent.left; anchors.leftMargin: 32
                anchors.right: parent.right; anchors.rightMargin: 32
                anchors.top: avWhats.bottom; anchors.topMargin: 4
                height: 70
                clip: true
                contentWidth: width
                contentHeight: notes.implicitHeight
                Text {
                    id: notes
                    width: parent.width
                    wrapMode: Text.Wrap
                    textFormat: Text.MarkdownText
                    text: ota.releaseNotes.length > 0 ? ota.releaseNotes : qsTr("Bug fixes and improvements")
                    font.pixelSize: 12
                    color: dlg.textSub
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                spacing: 16
                DlgButton { text: qsTr("Later");  onClicked: dlg.close() }
                DlgButton { text: qsTr("Update"); primary: true; onClicked: ota.startUpdate() }
            }
        }

        // ===== Up to date =====
        Item {
            anchors.fill: parent
            visible: ota.state === OtaUpdater.UpToDate

            StatusIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 36 }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 128
                text: qsTr("Your system is up to date")
                font.pixelSize: 18; font.weight: Font.DemiBold
                color: dlg.textMain
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 162
                text: qsTr("Version ") + ota.currentVersion
                font.pixelSize: 14
                color: dlg.textSub
            }
            DlgButton {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                text: qsTr("OK"); primary: true
                onClicked: dlg.close()
            }
        }

        // ===== Downloading / Verifying / Installing =====
        Item {
            anchors.fill: parent
            visible: dlg.showProgress

            Item {
                id: ring
                width: 120; height: 120
                anchors.horizontalCenter: parent.horizontalCenter
                y: 28
                property real shown: ota.progress
                Behavior on shown { NumberAnimation { duration: 250 } }

                Canvas {
                    anchors.fill: parent
                    property real value: ring.shown
                    onValueChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        var c = width / 2, r = c - 8
                        ctx.lineWidth = 8
                        ctx.lineCap = "round"
                        ctx.strokeStyle = Theme.mpGlassStroke
                        ctx.beginPath(); ctx.arc(c, c, r, 0, 2 * Math.PI); ctx.stroke()
                        if (value > 0.005) {
                            ctx.strokeStyle = dlg.okColor
                            ctx.beginPath()
                            ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * value)
                            ctx.stroke()
                        }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    text: Math.round(ota.progress * 100) + "%"
                    font.pixelSize: 26; font.weight: Font.DemiBold
                    color: dlg.textMain
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 166
                text: ota.state === OtaUpdater.Downloading ? qsTr("Downloading update...")
                    : ota.state === OtaUpdater.Verifying   ? qsTr("Verifying package...")
                    :                                        qsTr("Installing...")
                font.pixelSize: 16
                color: dlg.textMain
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 196
                visible: ota.state === OtaUpdater.Downloading && ota.etaSeconds > 0
                text: qsTr("Remaining Time: %1 sec").arg(ota.etaSeconds)
                font.pixelSize: 14
                color: dlg.textSub
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                text: qsTr("Please do not power off the system")
                font.pixelSize: 12
                color: dlg.textSub
            }
        }

        // ===== Ready to restart =====
        Item {
            anchors.fill: parent
            visible: ota.state === OtaUpdater.ReadyToRestart

            StatusIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 36 }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 128
                text: qsTr("Update installed")
                font.pixelSize: 18; font.weight: Font.DemiBold
                color: dlg.textMain
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 162
                width: parent.width - 64
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: qsTr("Version %1 is ready. Restart to apply the update.").arg(ota.latestVersion)
                font.pixelSize: 14
                color: dlg.textSub
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                spacing: 16
                DlgButton { text: qsTr("Later");   onClicked: dlg.close() }
                DlgButton { text: qsTr("Restart"); primary: true; onClicked: ota.restartApp() }
            }
        }

        // ===== Error =====
        Item {
            anchors.fill: parent
            visible: ota.state === OtaUpdater.Error

            StatusIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 36; good: false; tone: dlg.errColor }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 128
                text: qsTr("Update failed")
                font.pixelSize: 18; font.weight: Font.DemiBold
                color: dlg.textMain
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 160
                width: parent.width - 64
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                text: ota.errorText
                font.pixelSize: 13
                color: dlg.textSub
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                spacing: 16
                DlgButton { text: qsTr("Close"); onClicked: dlg.close() }
                DlgButton { text: qsTr("Retry"); primary: true; onClicked: ota.checkForUpdates() }
            }
        }
    }
}