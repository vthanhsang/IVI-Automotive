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
    readonly property string background:       isDark ? "#0A0E14" : "#F3F4F6"
    readonly property string text_color:              isDark ? "#FFFFFF" : "#000000"

    // ── NAV colors ──────────────────────────────────────
    readonly property string navBackground:        isDark ? "#0A0E14" : "#E5E7EB"
    readonly property string navButton:            isDark ? "#0A0E14" : "#E5E7EB"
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
    readonly property string mpAiBgTop: isDark ? "#131B45" : "#DCE8FF"

    // ── Settings page colors ──────────────────────────────
    readonly property string card_status_background:       isDark ? "#182131" : "#FFFFFF"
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
        // ── Music page (glass style) ────────────────────────
        readonly property string mpAccent:        "#2F80ED"
        readonly property string mpAccentLight:   isDark ? "#5AB0FF" : "#4D9BFF"
        readonly property string mpProgressStart: "#1E6BFF"

        // card chính
        readonly property string mpCardTop:       isDark ? "#1C3180" : "#DCE8FF"
        readonly property string mpCardMid:       isDark ? "#121740" : "#F4F6FF"
        readonly property string mpCardBottom:    isDark ? "#3A2380" : "#E6DCFF"
        readonly property string mpCardStroke:    isDark ? "#34429E" : "#C9D3F2"

        // playlist
        readonly property string mpListTop:       isDark ? "#171C4A" : "#FFFFFF"
        readonly property string mpListBottom:    isDark ? "#0E1230" : "#F1F4FC"
        readonly property string mpListStroke:    isDark ? "#262E73" : "#D8DFF2"

        // chữ / icon / thanh
        readonly property string mpTextPrimary:   isDark ? "#FFFFFF" : "#111827"
        readonly property string mpTextSecondary: isDark ? "#9AA5DA" : "#6B7280"
        readonly property string mpIcon:          isDark ? "#FFFFFF" : "#1F2937"
        readonly property string mpTrack:         isDark ? "#24FFFFFF" : "#CBD3E8"

        // nút tròn kiểu kính
        readonly property string mpGlassFill:     isDark ? "#0FFFFFFF" : "#B3FFFFFF"
        readonly property string mpGlassPressed:  isDark ? "#24FFFFFF" : "#DCE4FA"
        readonly property string mpGlassStroke:   isDark ? "#24FFFFFF" : "#CBD3EB"

        // item trong playlist
        readonly property string mpItemBg:             isDark ? "#0AFFFFFF" : "#FFFFFF"
        readonly property string mpItemBgSelected:     isDark ? "#1F2F80ED" : "#1A2F80ED"
        readonly property string mpItemStroke:         isDark ? "#1AFFFFFF" : "#E1E6F3"
        readonly property string mpItemStrokeSelected: "#3B8CFF"
        readonly property string mpItemArtist:         isDark ? "#8A94C8" : "#6B7280"
        readonly property string mpItemTime:           isDark ? "#AEB6E3" : "#6B7280"

}
