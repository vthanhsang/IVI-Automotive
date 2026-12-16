import QtQuick
import theme 1.0

Rectangle {
    id: alert
    readonly property int level: overspeed.level
    readonly property color accent: level === 2 ? "#EF4444" : "#FBBF24"

    visible: level > 0
    width: row.implicitWidth + 40
    height: 48
    radius: 24
    color: level === 2 ? accent : Theme.homePanelBackground
    border.width: 2
    border.color: accent

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Text {
            text: "⚠"
            font.pixelSize: 22
            color: alert.level === 2 ? "white" : alert.accent
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                const en = languageManager.currentLanguage.startsWith("en")
                if (alert.level === 2)
                    return (en ? "Over speed limit " : "Vượt tốc độ ") + overspeed.limit + " km/h"
                return (en ? "Approaching " : "Sắp vượt ngưỡng ") + overspeed.limit + " km/h"
            }
            font.pixelSize: 18
            font.bold: alert.level === 2
            color: alert.level === 2 ? "white" : Theme.homeTextPrimary
        }
    }
}
