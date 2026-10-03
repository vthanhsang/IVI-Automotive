import QtQuick
import QtQuick.Controls

Item {
    id: root

    // ── Public API ────────────────────────────────────────
    property var    targetInput: null
    property bool   telex:       true   // bật/tắt Telex

    function show() { _show() }
    function hide()  { _hide()  }

    // ── Geometry ──────────────────────────────────────────
    anchors.fill: parent
    z: 1000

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
    property string kbMode:   "alpha"   // "alpha" | "alpha_shift" | "numeric"

    // Telex buffer: lưu vài ký tự cuối để xử lý tổ hợp
    property string _telexBuf: ""

    function _show() {
        root._visible   = true
        root._telexBuf  = ""
        kbPanel.visible = true
        slideIn.restart()
    }
    function _hide() {
        root._telexBuf = ""
        slideOut.restart()
    }

    // ── Backdrop (chỉ phủ vùng TRÊN panel) ───────────────
    MouseArea {
        id: backdrop
        x:       0
        y:       0
        width:   parent.width
        height:  kbPanel.y      // tự cập nhật theo animation
        enabled: root._visible
        onClicked: function() {
            if (root.targetInput) root.targetInput.focus = false
            root._hide()
        }
    }

    // ── Keyboard panel ────────────────────────────────────
    Rectangle {
        id: kbPanel
        width:   parent.width
        height:  keyColumn.implicitHeight + 14
        y:       parent.height
        anchors.left: parent.left
        visible: false
        color:   "#0a0d16"

        Rectangle {
            width: parent.width; height: 1
            color: "#1e2535"
            anchors.top: parent.top
        }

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
                        onTapped: root._handleKey(label.toLowerCase())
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
                        onTapped: root._handleKey(label.toLowerCase())
                    }
                }
            }

            // ── Row 3 ─────────────────────────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                readonly property real wideW: Math.floor(keyColumn.keyW * 1.5)

                KeyButton {
                    width:  parent.wideW
                    label:  root.kbMode === "numeric" ? "#+=" : "⇧"
                    dark:   true
                    accent: root.kbMode === "alpha_shift"
                    onTapped: {
                        if (root.kbMode === "alpha")        root.kbMode = "alpha_shift"
                        else if (root.kbMode === "alpha_shift") root.kbMode = "alpha"
                        root._telexBuf = ""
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
                        onTapped: root._handleKey(label.toLowerCase())
                    }
                }

                // Backspace
                Rectangle {
                    id: bspKey
                    width:  parent.wideW; height: 52; radius: 10
                    color:  bspMa.pressed ? "#0a0d16" : "#0f1220"
                    border.color: "#1e2535"; border.width: 1
                    Behavior on color { ColorAnimation { duration: 60 } }
                    Text {
                        anchors.centerIn: parent
                        text: "⌫"; color: "#c8d0de"
                        font.pixelSize: 22; font.bold: true
                    }
                    MouseArea {
                        id: bspMa
                        anchors.fill:   parent
                        onClicked:      root._doBackspace()
                        onPressAndHold: bspRepeat.start()
                        onReleased:     bspRepeat.stop()
                    }
                    Timer {
                        id: bspRepeat; interval: 80; repeat: true
                        onTriggered: root._doBackspace()
                    }
                }
            }

            // ── Row 4 ─────────────────────────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                readonly property real wideW: Math.floor(keyColumn.keyW * 1.5)
                readonly property real spaceW: {
                    var row1W = keyColumn.keyW * 10 + 5 * 9
                    return row1W - wideW * 2 - 5 * 2
                }

                // 123 / ABC toggle
                KeyButton {
                    width: parent.wideW
                    label: root.kbMode === "numeric" ? "ABC" : "123"
                    dark:  true
                    onTapped: {
                        root.kbMode    = (root.kbMode === "numeric") ? "alpha" : "numeric"
                        root._telexBuf = ""
                    }
                }

                // Space
                KeyButton {
                    width: parent.spaceW; label: "space"
                    onTapped: { root._commitBuf(); root._rawInsert(" ") }
                }

                // Telex ON/OFF toggle (thay chỗ trống)
                Rectangle {
                    width:  Math.floor(keyColumn.keyW * 0.8)
                    height: 52; radius: 10
                    color:  root.telex ? "#0d2240" : "#1a1a1a"
                    border.color: root.telex ? "#2F80ED55" : "#1e2535"
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text:  root.telex ? "VN" : "EN"
                        color: root.telex ? "#2F80ED" : "#555e74"
                        font.pixelSize: 12; font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.telex     = !root.telex
                            root._telexBuf = ""
                        }
                    }
                }

                // Go
                KeyButton {
                    width:  parent.wideW; label: "Go"; accent: true
                    onTapped: {
                        root._commitBuf()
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
        target: kbPanel; property: "y"
        from: parent.height; to: parent.height - kbPanel.height
        duration: 220; easing.type: Easing.OutCubic
    }
    NumberAnimation {
        id: slideOut
        target: kbPanel; property: "y"
        from: parent.height - kbPanel.height; to: parent.height
        duration: 180; easing.type: Easing.InCubic
        onStopped: { kbPanel.visible = false; root._visible = false }
    }

    // ══════════════════════════════════════════════════════
    // TELEX ENGINE
    // ══════════════════════════════════════════════════════
    //
    // Buffer chứa "syllable hiện tại" đang gõ.
    // Mỗi khi gõ phím, engine kiểm tra xem có tổ hợp Telex không:
    //   - Nếu có  → replace ký tự cuối (hoặc thêm dấu) trong text
    //   - Nếu không → insert thẳng
    //
    // Telex rules (subset thực dùng):
    //   Âm:   aa→â  aw→ă  ee→ê  oo→ô  ow/w→ơ  uw/w→ư  dd→đ
    //   Dấu:  s→sắc  f→huyền  r→hỏi  x→ngã  j→nặng  z→bỏ dấu

    // Bảng map âm vị
    readonly property var _vowelMap: ({
        "aa": "â", "aw": "ă",
        "ee": "ê",
        "oo": "ô", "ow": "ơ",
        "uw": "ư",
        "dd": "đ"
    })

    // Dấu thanh cho từng nguyên âm
    // key = base vowel, value = [bằng, sắc, huyền, hỏi, ngã, nặng]
    // index:                      0      1      2     3    4     5
    readonly property var _toneMap: ({
        "a": ["a","á","à","ả","ã","ạ"],
        "ă": ["ă","ắ","ằ","ẳ","ẵ","ặ"],
        "â": ["â","ấ","ầ","ẩ","ẫ","ậ"],
        "e": ["e","é","è","ẻ","ẽ","ẹ"],
        "ê": ["ê","ế","ề","ể","ễ","ệ"],
        "i": ["i","í","ì","ỉ","ĩ","ị"],
        "o": ["o","ó","ò","ỏ","õ","ọ"],
        "ô": ["ô","ố","ồ","ổ","ỗ","ộ"],
        "ơ": ["ơ","ớ","ờ","ở","ỡ","ợ"],
        "u": ["u","ú","ù","ủ","ũ","ụ"],
        "ư": ["ư","ứ","ừ","ử","ữ","ự"],
        "y": ["y","ý","ỳ","ỷ","ỹ","ỵ"]
    })

    // Tone key → index
    readonly property var _toneKey: ({
        "s": 1, "f": 2, "r": 3, "x": 4, "j": 5, "z": 0
    })

    // Tập vowel
    readonly property var _vowelSet:
        ["a","ă","â","e","ê","i","o","ô","ơ","u","ư","y",
         "á","à","ả","ã","ạ","ắ","ằ","ẳ","ẵ","ặ","ấ","ầ","ẩ","ẫ","ậ",
         "é","è","ẻ","ẽ","ẹ","ế","ề","ể","ễ","ệ",
         "í","ì","ỉ","ĩ","ị",
         "ó","ò","ỏ","õ","ọ","ố","ồ","ổ","ỗ","ộ","ớ","ờ","ở","ỡ","ợ",
         "ú","ù","ủ","ũ","ụ","ứ","ừ","ử","ữ","ự",
         "ý","ỳ","ỷ","ỹ","ỵ"]

    // Lấy base vowel (bỏ dấu thanh)
    function _baseVowel(ch) {
        for (var base in root._toneMap) {
            var arr = root._toneMap[base]
            for (var i = 0; i < arr.length; i++) {
                if (arr[i] === ch) return base
            }
        }
        return ""
    }

    // Tìm tone index hiện tại của ký tự
    function _currentTone(ch) {
        for (var base in root._toneMap) {
            var arr = root._toneMap[base]
            for (var i = 0; i < arr.length; i++) {
                if (arr[i] === ch) return i
            }
        }
        return -1
    }

    // Xử lý phím chính
    function _handleKey(raw) {
        if (!root.telex || root.kbMode === "numeric") {
            // Không Telex: insert thẳng (uppercase nếu shift)
            root._rawInsert(root.kbMode === "alpha_shift" ? raw.toUpperCase() : raw)
            return
        }

        var ch = root.kbMode === "alpha_shift" ? raw.toUpperCase() : raw
        var lo = raw.toLowerCase()

        // ── 1. Kiểm tra âm đặc biệt: dd, aa, aw, ee, oo, ow, uw ──
        if (root._telexBuf.length > 0) {
            var last = root._telexBuf[root._telexBuf.length - 1].toLowerCase()
            var combo = last + lo

            if (combo in root._vowelMap) {
                // Replace ký tự cuối trong input bằng âm mới
                var repl = root._vowelMap[combo]
                if (root.kbMode === "alpha_shift") repl = repl.toUpperCase()
                root._replaceLastChar(repl)
                // Cập nhật buffer: bỏ last, thêm repl
                root._telexBuf = root._telexBuf.substring(0, root._telexBuf.length - 1) + repl
                return
            }

            // ── 2. Xử lý w đứng một mình (ow → ơ, uw → ư, w sau phụ âm → ư) ──
            if (lo === "w") {
                // Thử thêm dấu vào nguyên âm cuối trong buffer
                var applied = root._applyW()
                if (applied) return
                // Không apply được → insert w bình thường
                root._rawInsert(ch)
                root._telexBuf += ch
                return
            }

            // ── 3. Xử lý dấu thanh: s f r x j z ──
            if (lo in root._toneKey) {
                var toneIdx = root._toneKey[lo]
                var toneApplied = root._applyTone(toneIdx)
                if (toneApplied) return
                // Không có vowel nào để đánh dấu → insert bình thường
                root._rawInsert(ch)
                root._telexBuf += ch
                return
            }
        } else {
            // Buffer rỗng, phím w đứng đầu → insert thẳng
            if (lo === "w") {
                root._rawInsert(ch)
                root._telexBuf = ch
                return
            }
        }

        // ── 4. Phím thường → insert và cộng vào buffer ──────────
        // Nếu gặp phím không phải chữ cái → commit và reset buffer
        var isAlpha = (lo >= "a" && lo <= "z")
        if (!isAlpha) {
            root._telexBuf = ""
            root._rawInsert(ch)
            return
        }

        root._rawInsert(ch)
        root._telexBuf += ch
    }

    // Apply dấu thanh lên nguyên âm chính trong buffer
    function _applyTone(toneIdx) {
        if (!root.targetInput) return false
        var t   = root.targetInput
        var txt = t.text
        var pos = t.cursorPosition

        // Tìm nguyên âm từ phải sang trái trong vùng cursor-bufLen..cursor
        var bufLen = root._telexBuf.length
        var start  = Math.max(0, pos - bufLen)
        var seg    = txt.substring(start, pos)

        // Tìm nguyên âm cuối cùng trong đoạn
        for (var i = seg.length - 1; i >= 0; i--) {
            var c    = seg[i]
            var base = root._baseVowel(c)
            if (base !== "") {
                // Replace c bằng vowel mang dấu mới
                var newVowel = root._toneMap[base][toneIdx]
                if (c === c.toUpperCase() && c !== c.toLowerCase())
                    newVowel = newVowel.toUpperCase()
                var absIdx = start + i
                t.text = txt.substring(0, absIdx) + newVowel + txt.substring(absIdx + 1)
                t.cursorPosition = pos   // giữ vị trí cursor
                // Cập nhật buffer (replace ký tự tương ứng)
                var bufIdx = i
                root._telexBuf =
                    root._telexBuf.substring(0, bufIdx) + newVowel +
                    root._telexBuf.substring(bufIdx + 1)
                return true
            }
        }
        return false
    }

    // Apply w lên nguyên âm o/u cuối trong buffer → ơ/ư
    function _applyW() {
        if (!root.targetInput) return false
        var t      = root.targetInput
        var txt    = t.text
        var pos    = t.cursorPosition
        var bufLen = root._telexBuf.length
        var start  = Math.max(0, pos - bufLen)
        var seg    = txt.substring(start, pos)

        for (var i = seg.length - 1; i >= 0; i--) {
            var c  = seg[i].toLowerCase()
            var replacement = ""
            if      (c === "o" || c === "ô") replacement = "ơ"
            else if (c === "u" || c === "ư") replacement = "ư"
            else if (c === "a")              replacement = "ă"

            if (replacement !== "") {
                if (seg[i] === seg[i].toUpperCase() && seg[i] !== seg[i].toLowerCase())
                    replacement = replacement.toUpperCase()
                var absIdx = start + i
                t.text = txt.substring(0, absIdx) + replacement + txt.substring(absIdx + 1)
                t.cursorPosition = pos
                root._telexBuf =
                    root._telexBuf.substring(0, i) + replacement +
                    root._telexBuf.substring(i + 1)
                return true
            }
        }
        return false
    }

    // Thay ký tự cuối trước cursor
    function _replaceLastChar(newCh) {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        if (pos === 0) return
        t.text = t.text.substring(0, pos - 1) + newCh + t.text.substring(pos)
        t.cursorPosition = pos  // độ dài thay đổi 0 (1→1 char)
    }

    // Insert thẳng không qua Telex
    function _rawInsert(ch) {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        t.text  = t.text.substring(0, pos) + ch + t.text.substring(pos)
        t.cursorPosition = pos + ch.length
    }

    // Commit buffer (gọi trước space/Go)
    function _commitBuf() {
        root._telexBuf = ""
    }

    // Backspace
    function _doBackspace() {
        if (!root.targetInput) return
        var t   = root.targetInput
        var pos = t.cursorPosition
        if (pos === 0) return
        t.text = t.text.substring(0, pos - 1) + t.text.substring(pos)
        t.cursorPosition = pos - 1
        // Cắt buffer
        if (root._telexBuf.length > 0)
            root._telexBuf = root._telexBuf.substring(0, root._telexBuf.length - 1)
    }
}