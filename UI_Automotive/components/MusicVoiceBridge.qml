import QtQuick

Item {
    id: bridge
    visible: false

    property var assistant: null          // AIAssistantController
    readonly property string baseUrl:
        assistant ? String(assistant.serverUrl)
                        .replace(/^ws/, "http").replace(/\/ws\/.*$/, "")
                  : ""

    function snapshot() {
        var list = []
        var src = musicController.tracks
        for (var i = 0; i < src.length; ++i)
            list.push({ title: src[i].title, artist: src[i].artist })
        return { tracks: list,
                 index: musicController.currentIndex,
                 playing: musicController.playing }
    }

    function pushState() {
        if (baseUrl === "")
            return
        var xhr = new XMLHttpRequest()
        xhr.open("POST", baseUrl + "/music/state")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.send(JSON.stringify(snapshot()))   // lỗi mạng thì bỏ qua, lần đổi sau gửi lại
    }

    function execute(cmd) {
        switch (cmd.action) {
        case "play":
            if (!musicController.playing) musicController.togglePlay()
            break
        case "pause":
            if (musicController.playing) musicController.togglePlay()
            break
        case "next":
            musicController.next()
            break
        case "previous":
            musicController.previous()
            break
        case "replay":
            musicController.seek(0)
            if (!musicController.playing) musicController.togglePlay()
            break
        case "play_track":
            if (cmd.index >= 0 && cmd.index < musicController.tracks.length)
                musicController.playIndex(cmd.index)
            break
        case "volume":
            var v = (cmd.value !== undefined) ? cmd.value
                                              : musicController.volume + cmd.delta
            musicController.volume = Math.max(0, Math.min(1, v))
            break
        }
    }

    Timer {
        id: debounce
        interval: 250
        onTriggered: bridge.pushState()
    }

    Connections {
        target: musicController
        function onCurrentIndexChanged() { debounce.restart() }
        function onPlayingChanged()      { debounce.restart() }
        function onTracksChanged()       { debounce.restart() }
    }

    Connections {
        target: bridge.assistant
        function onMusicCommand(cmd) { bridge.execute(cmd) }
        function onConnectedChanged() {
            if (bridge.assistant.connected) bridge.pushState()
        }
    }

    Component.onCompleted: pushState()
}