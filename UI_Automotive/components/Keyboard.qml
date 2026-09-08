import QtQuick
import QtQuick.Controls

Item {
    id: root

    // ── Public API ────────────────────────────────────────
    property var targetInput: null

    function show() { _show() }
    function hide() { _hide() }

    // ── Geometry ──────────────────────────────────────────
    // Bao phủ toàn bộ parent để backdrop bắt click ra ngoài
    anchors.fill: parent
    z: 1000

    // Keyboard hiện/ẩn theo focus của targetInput
    Connections {
        target: root.targetInput
        function onActiveFocusChanged() {
            if (root.targetInput && root.targetInput.activeFocus)
                _show()
            else
                _hide()
        }
    }

    // ── Internal state ────────────────────────────────────
    property bool _visible: false
    // "alpha" | "alpha_shift" | "numeric"
    property string kbMode: "alpha"

    function _show() {
        root._visible = true
        slideIn.restart()
    }

    function _hide() {
        slideOut.restart()
    }

    // ── Backdrop: bấm ngoài keyboard để dismiss ───────────
    MouseArea {
        anchors.fill: parent
        enabled:      root._visible
        // Chỉ bắt vùng TRÊN keyboard panel
        // Panel nằm ở đáy, MouseArea này fill toàn bộ
        // nhưng panel có z cao hơn nên click vào panel không trigger
        onClicked: function() {
            if (root.targetInput) root.targetInput.focus = false
            root._hide()
        }

    }

    // ── Keyboard panel ────────────────────────────────────
    Rectangle {
        id: kbPanel

        width:  parent.width
        // Height tính: 4 row * (52 + 5) + padding trên/dưới
        height: 4 * 52 + 3 * 5 + 14 + bottomPad.height
        y:      parent.height   // bắt đầu ẩn bên dưới

        anchors.left: parent.left

        color: "#0a0d16"
        visible: false

        // Top border
        Rectangle {
            width:  parent.width
            height: 1
            color:  "#1e2535"
            anchors.top: parent.top
        }

        // ── Key rows ──────────────────────────────────────
        Column {
            id: keyColumn
            width:           parent.width
            anchors.top:     parent.top
            anchors.topMargin: 8
            spacing: 5

            // ─ Tính keyW: chia đều 10 phím hàng 1 ────────
            // screenW - (padding trái phải 10px mỗi bên) - (gap 5px * 9)
            readonly property real screenW: root.parent ? root.parent.width : 1024
            readonly property real keyW:    Math.floor((screenW - 20 - 5 * 9) / 10)
            readonly property real padX:    Math.floor((screenW - keyW * 10 - 5 * 9) / 2)

            // ── Row 1 ─────────────────────────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5

                Repeater {
                    model: root.kbMode === "numeric"
                           ? ["1","2","3","4","5","6","7","8","9","0"]
                           : ["q","w","e","r","t","y","u","i","o","p"]

                    KeyButton {
                        width: keyColumn.keyW
                        label: root.kbMode === "alpha_shift"
                               ? modelData.toUpperCase()
                               : modelData
                        onTapped: root._insertChar(label)
                    }
                }
            }

            // ── Row 2 ─────────────────────────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5

                Repeater {
                    model: root.kbMode === "numeric"
                           ? ["-","/",":",";","(",")","\$","&","@","\""]
                           : ["a","s","d","f","g","h","j","k","l"]

                    KeyButton {
                        width: keyColumn.keyW
                        label: root.kbMode === "alpha_shift"
                               ? modelData.toUpperCase()
                               : modelData
                        onTapped: root._insertChar(label)
                    }
                }
            }

            // ── Row 3: Shift + letters/symbols + Backspace ─
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5

                // Nút Shift / #+= (rộng 1.5x)
                KeyButton {
                    width:  Math.floor(keyColumn.keyW * 1.5)
                    label:  root.kbMode === "numeric" ? "#+=" : "⇧"
                    dark:   true
                    accent: root.kbMode === "alpha_shift"
                    onTapped: {
                        if (root.kbMode === "alpha")
                            root.kbMode = "alpha_shift"
                        else if (root.kbMode === "alpha_shift")
                            root.kbMode = "alpha"
                        // numeric mode: #+= reserved, giữ nguyên
                    }
                }

                Repeater {
                    model: root.kbMode === "numeric"
                           ? [".","," ,"?","!","'"]
                           : ["z","x","c","v","b","n","m"]

                    KeyButton {
                        width: keyColumn.keyW
                        label: root.kbMode === "alpha_shift"
                               ? modelData.toUpperCase()
                               : modelData
                        onTapped: root._insertChar(label)
                    }
                }

                // Nút Backspace (rộng 1.5x)
                KeyButton {
                    width: Math.floor(keyColumn.keyW * 1.5)
                    label: "⌫"
                    dark:  true
                    onTapped: root._doBackspace()

                    // Giữ backspace để xóa liên tục
                    TapHandler {
                        id: bspLongPress
                        longPressThreshold: 0.5
                        onLongPressed: bspRepeat.start()
                    }
                    Timer {
                        id: bspRepeat
                        interval: 80
                        repeat:   true
                        onTriggered: root._doBackspace()
                    }
                    // Dừng khi nhả
                    MouseArea {
                        anchors.fill: parent
                        onReleased: bspRepeat.stop()
                        // Không consume click (TapHandler xử lý)
                        propagateComposedEvents: true
                        onClicked: function(mouse) { mouse.accepted = false }
                    }
                }
            }

            // ── Row 4: 123/ABC + Space + Go ───────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5

                // Nút mode toggle: 123 ↔ ABC
                readonly property real wideW: Math.floor(keyColumn.keyW * 1.5)
                readonly property real spaceW: {
                    // Space = tổng width row1 - 2 wide - 2 gap
                    var row1W = keyColumn.keyW * 10 + 5 * 9
                    return row1W - wideW * 2 - 5 * 2
                }

                KeyButton {
                    width: parent.wideW
                    label: root.kbMode === "numeric" ? "ABC" : "123"
                    dark:  true
                    onTapped: {
                        root.kbMode = (root.kbMode === "numeric")
                                      ? "alpha"
                                      : "numeric"
                    }
                }

                // Space bar
                KeyButton {
                    width: parent.spaceW
                    label: "space"
                    onTapped: root._insertChar(" ")
                }

                // Go — accent blue, trigger search
                KeyButton {
                    width:  parent.wideW
                    label:  "Go"
                    accent: true
                    onTapped: {
                        if (root.targetInput)
                            root.targetInput.accepted()
                        root._hide()
                    }
                }
            }

            // Safe area dưới
            Item { width: 1; height: 2 }
        }

        // Bottom safe area (cho màn hình có notch / navigation bar)
        Item {
            id: bottomPad
            width:  parent.width
            height: 4
            anchors.bottom: parent.bottom
        }
    }

    // ── Slide animations ──────────────────────────────────
    NumberAnimation {
        id: slideIn
        target:   kbPanel
        property: "y"
        from:     parent.height
        to:       parent.height - kbPanel.height
        duration: 220
        easing.type: Easing.OutCubic
        onStarted: kbPanel.visible = true
    }

    NumberAnimation {
        id: slideOut
        target:   kbPanel
        property: "y"
        from:     parent.height - kbPanel.height
        to:       parent.height
        duration: 180
        easing.type: Easing.InCubic
        onStopped: {
            kbPanel.visible  = false
            root._visible    = false
        }
    }

    // ── Helper functions ──────────────────────────────────
    function _insertChar(ch) {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        t.text  = t.text.substring(0, pos) + ch + t.text.substring(pos)
        t.cursorPosition = pos + ch.length
        // Auto-reset shift sau mỗi ký tự
        if (root.kbMode === "alpha_shift") root.kbMode = "alpha"
    }

    function _doBackspace() {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        if (pos === 0) return
        t.text = t.text.substring(0, pos - 1) + t.text.substring(pos)
        t.cursorPosition = pos - 1
    }
}
