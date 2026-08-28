pragma Singleton
import QtQuick

QtObject {
    id: theme

       // THEME MODE
        property string mode: "dark"

        Component.onCompleted: {
            mode = themeManager.mode
        }

        function setMode(newMode) {
            if (newMode !== "dark" &&
                newMode !== "light" &&
                newMode !== "auto") {
                return
            }

            themeManager.setMode(newMode)
            mode = themeManager.mode
        }


       // Dùng để trigger QML tính lại isDark mỗi phút
       property int timeTick: 0

       // AUTO THEME
       readonly property bool autoIsDark: {
           // dependency để expression được reevaluate
           timeTick
           var hour = new Date().getHours()

           // 18:00 -> 05:59 = Dark
           // 06:00 -> 17:59 = Light
           return hour >= 18 || hour < 6
       }

       // FINAL THEME STATE
       readonly property bool isDark: {
           if (mode === "dark")
               return true

           if (mode === "light")
               return false

           // mode === "auto"
           return autoIsDark
       }

       // SET MODE

        function toggle() {
            setMode(isDark ? "light" : "dark")
        }

       // TIMER
       property Timer autoThemeTimer: Timer {
           interval: 60000
           repeat: true
           running: theme.mode === "auto"

           onTriggered: {
               theme.timeTick++
           }
       }


    // ── GLOBAL ─────────────────────────────────────────
    readonly property string background:       isDark ? "#000000" : "#F3F4F6"
    readonly property string text_color:              isDark ? "#FFFFFF" : "#000000"

    // ── NAV colors ──────────────────────────────────────
    readonly property string navBackground:        isDark ? "#110E15" : "#E5E7EB"
    readonly property string navButton:            isDark ? "#110E15" : "#E5E7EB"
    readonly property string navButtonSelected:    "#2F80ED"          // giữ nguyên cả 2 theme
    readonly property string navIcon:              isDark ? "#8A94A6" : "#6B7280"
    readonly property string navIconSelected:      "#FFFFFF"
    readonly property string navText:              isDark ? "#FFFFFF" : "#111827"
    readonly property string navTextSelected:      isDark ? "#FFFFFF" : "#FFFFFF"
    readonly property string navTextUnselected:    isDark ? "#8A94A6" : "#6B7280"

    // ── CARD colors ─────────────────────────────────────
    readonly property string cardBackground:       isDark ? "#0C101B" : "#FFFFFF"
    readonly property string cardBorder:           isDark ? "#1C2436" : "#C9C9C9"
    readonly property string cardTextTitle:        isDark ? "#8E9AA8" : "#000000"
    readonly property string cardTextValue:        isDark ? "#FFFFFF" : "#000000"

    // ── HOME page colors ────────────────────────────────
    readonly property string homePanelBackground:  isDark ? "#0C101B" : "#FFFFFF"
    readonly property string homePanelBorder:      isDark ? "#1C2436" : "#C9C9C9"
    readonly property string homeTextPrimary:      isDark ? "#FFFFFF" : "#000000"
    readonly property string homeTextSecondary:    isDark ? "#8E9AA8" : "#000000"
    readonly property string homeRoadLine:         isDark ?  "#00D9F2" : "#000000"

    // ── AI page colors ──────────────────────────────
    readonly property string aiBackgroundCard:  isDark ? "#14111B" : "#FFFFFF"
    readonly property string aiStrokeCard:  isDark ? "#2A2636" : "#D2D6DC"
    readonly property string aiBackgroundimg:  isDark ? "#2A2636" : "#EDF1F5"

    // ── Settings page colors ──────────────────────────────
    readonly property string card_status_background:       isDark ? "#14111B" : "#FFFFFF"
    readonly property string card_status_stroke:       isDark ? "#2A2636" : "#E5E7EB"
    readonly property string button_selected:       "#2F80ED" //both
    readonly property string button_normal_stroke:       isDark? "#2A2636" : "#E5E7EB"
    readonly property string button_normal_text:       isDark? "#8A8795" : "#6B7280"
    readonly property string brightnessTrack:
           isDark ? "#969696" : "#969696"
    readonly property string languagecolor:
              isDark ? "#2F80ED" : "#FFFFFF"
    readonly property string color_cpu:
                 isDark ? "#1C1924" : "#FFFFFF"


    // ── Bluetooth colors ────────────────────────────────
    readonly property string color_ble_rec:
                    isDark ? "#1C1924" : "#F3F4F6"
    readonly property string color_ble_stroke:
                       isDark ? "#2A2636" : "#E5E7EB"

    // ── Music Card colors ────────────────────────────────
    //backgroundmainmusic
    readonly property string backgroundmusic:
              isDark ? "#121622" : "#FFFFFF"
    //stroke
    readonly property string strokemusic:
                 isDark ? "#1E2538" : "#E5E7EB"
    //color buttons
    readonly property string buttonmusic:
                    isDark ? "#1E2538" : "#F3F4F6"
    // Card
    readonly property string musicCardBackground:
           isDark ? "#1B2234" : "#FFFFFF"

    readonly property string musicCardBorder:
           isDark ? "#959595" : "#959595"

    // Selected border
    readonly property string musicCardBorderSelected:
           "#2F80ED"

    // Song name
    readonly property string musicCardTitle:
           isDark ? "#FFFFFF" : "#1A1A2E"

    // Artist
    readonly property string musicCardArtist:
           isDark ? "#8A94A6" : "#6B7280"

    // Time
    readonly property string musicCardTime:
           isDark ? "#8A94A6" : "#6B7280"

    // Music image
    readonly property string musicCardImage:
           "../assets/images/music_icon/music_icon.png"

    readonly property string musicProgressFill: "#2F80ED"

    readonly property string musicProgressTrack:
           isDark ? "#1E2538" : "#E5E7EB"

}
