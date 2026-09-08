import QtQuick
import QtQuick.Controls

Rectangle {
    id: keyBtn

    // ── Props ─────────────────────────────────────────────
    property string label:  ""
    property bool   accent: false   // true = nút Go (xanh)
    property bool   dark:   false   // true = nút Shift/Backspace/123 (tối hơn)

    signal tapped()

    // ── Size ──────────────────────────────────────────────
    // Width được set từ ngoài (Keyboard.qml tính toán)
    height: 52
    radius: 10

    // ── Color ─────────────────────────────────────────────
    color: {
        if (tapHandler.pressed) {
            if (accent) return "#1a5bb8"
            if (dark)   return "#0a0d16"
            return "#2a3148"
        }
        if (accent) return "#2F80ED"
        if (dark)   return "#0f1220"
        return "#141928"
    }

    border.color: accent ? "#2F80ED55" : "#1e2535"
    border.width: 1

    Behavior on color {
        ColorAnimation { duration: 60 }
    }

    // ── Label ─────────────────────────────────────────────
    Text {
        anchors.centerIn: parent
        text:       keyBtn.label
        color:      keyBtn.accent ? "#ffffff" : "#c8d0de"
        font.pixelSize: {
            // Ký tự đặc biệt / chữ dài → nhỏ hơn
            if (keyBtn.label.length > 3) return 12
            if (keyBtn.label.length > 1) return 14
            return 22
        }
        font.bold: keyBtn.dark || keyBtn.accent
        font.family: "sans-serif"
    }

    // ── Press handler ─────────────────────────────────────
    TapHandler {
        id: tapHandler
        onTapped: keyBtn.tapped()
    }
}
