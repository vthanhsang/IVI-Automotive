// components/Keyboard.qml
// Qt 6.8.2

import QtQuick
import QtQuick.Controls

Item {
    id: root

    // ── Public API ────────────────────────────────────────
    property var targetInput: null

    function show() { _show() }
    function hide()  { _hide()  }

    // ── Geometry ──────────────────────────────────────────
    anchors.fill: parent
    z: 1000

    // Theo dõi focus của targetInput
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
    property bool   _visible: false
    property string kbMode:   "alpha"  // "alpha" | "alpha_shift" | "numeric"

    function _show() {
        root._visible = true
        kbPanel.visible = true
        slideIn.restart()
    }

    function _hide() {
        slideOut.restart()
    }

    // ── Backdrop ──────────────────────────────────────────
    // QUAN TRỌNG: backdrop KHÔNG fill toàn bộ màn hình.
    // Nó chỉ bao phủ vùng TRÊN keyboard panel (từ y=0 đến y = panel top).
    // Keyboard panel hoàn toàn NGOÀI vùng backdrop → không bị intercept.
    MouseArea {
        id: backdrop
        x:      0
        y:      0
        width:  parent.width
        // height = phần trên panel, cập nhật theo animation
        height: kbPanel.y
        enabled: root._visible
        onClicked: function() {
            if (root.targetInput) root.targetInput.focus = false
            root._hide()
        }
    }

    // ── Keyboard panel ────────────────────────────────────
    Rectangle {
        id: kbPanel

        width:  parent.width
        height: keyColumn.implicitHeight + 14
        y:      parent.height   // ẩn bên dưới lúc đầu

        anchors.left: parent.left
        visible: false

        color: "#0a0d16"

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
            width:             parent.width
            anchors.top:       parent.top
            anchors.topMargin: 8
            spacing: 5

            readonly property real screenW: root.parent ? root.parent.width : 1024
            readonly property real keyW:    Math.floor((screenW - 20 - 5 * 9) / 10)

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
                               ? modelData.toUpperCase() : modelData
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
                               ? modelData.toUpperCase() : modelData
                        onTapped: root._insertChar(label)
                    }
                }
            }

            // ── Row 3: Shift + keys + Backspace ───────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                readonly property real wideW: Math.floor(keyColumn.keyW * 1.5)

                // Shift / #+=
                KeyButton {
                    width:  parent.wideW
                    label:  root.kbMode === "numeric" ? "#+=" : "⇧"
                    dark:   true
                    accent: root.kbMode === "alpha_shift"
                    onTapped: {
                        if (root.kbMode === "alpha")
                            root.kbMode = "alpha_shift"
                        else if (root.kbMode === "alpha_shift")
                            root.kbMode = "alpha"
                    }
                }

                Repeater {
                    model: root.kbMode === "numeric"
                           ? [".","," ,"?","!","'"]
                           : ["z","x","c","v","b","n","m"]
                    KeyButton {
                        width: keyColumn.keyW
                        label: root.kbMode === "alpha_shift"
                               ? modelData.toUpperCase() : modelData
                        onTapped: root._insertChar(label)
                    }
                }

                // ── Backspace ──────────────────────────────
                // Rectangle độc lập với MouseArea riêng — không liên quan backdrop
                Rectangle {
                    id: bspKey
                    width:  parent.wideW
                    height: 52
                    radius: 10
                    color:  bspMa.pressed ? "#0a0d16" : "#0f1220"
                    border.color: "#1e2535"
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 60 } }

                    Text {
                        anchors.centerIn: parent
                        text:           "⌫"
                        color:          "#c8d0de"
                        font.pixelSize: 22
                        font.bold:      true
                    }

                    MouseArea {
                        id: bspMa
                        anchors.fill:    parent
                        onClicked:       root._doBackspace()
                        onPressAndHold:  bspRepeat.start()
                        onReleased:      bspRepeat.stop()
                    }

                    Timer {
                        id: bspRepeat
                        interval:  80
                        repeat:    true
                        onTriggered: root._doBackspace()
                    }
                }
            }

            // ── Row 4: 123/ABC + Space + Go ───────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                readonly property real wideW: Math.floor(keyColumn.keyW * 1.5)
                readonly property real spaceW: {
                    var row1W = keyColumn.keyW * 10 + 5 * 9
                    return row1W - wideW * 2 - 5 * 2
                }

                KeyButton {
                    width: parent.wideW
                    label: root.kbMode === "numeric" ? "ABC" : "123"
                    dark:  true
                    onTapped: {
                        root.kbMode = (root.kbMode === "numeric")
                                      ? "alpha" : "numeric"
                    }
                }

                KeyButton {
                    width: parent.spaceW
                    label: "space"
                    onTapped: root._insertChar(" ")
                }

                KeyButton {
                    width:  parent.wideW
                    label:  "Go"
                    accent: true
                    onTapped: {
                        if (root.targetInput) root.targetInput.accepted()
                        root._hide()
                    }
                }
            }

            Item { width: 1; height: 4 }
        }
    }

    // ── Animations ────────────────────────────────────────
    NumberAnimation {
        id: slideIn
        target:      kbPanel
        property:    "y"
        from:        parent.height
        to:          parent.height - kbPanel.height
        duration:    220
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: slideOut
        target:      kbPanel
        property:    "y"
        from:        parent.height - kbPanel.height
        to:          parent.height
        duration:    180
        easing.type: Easing.InCubic
        onStopped: {
            kbPanel.visible = false
            root._visible   = false
        }
    }

    // ── Helpers ───────────────────────────────────────────
    function _insertChar(ch) {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        t.text  = t.text.substring(0, pos) + ch + t.text.substring(pos)
        t.cursorPosition = pos + ch.length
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
