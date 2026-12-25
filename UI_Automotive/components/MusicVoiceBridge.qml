import QtQuick

Item {
    id: bridge
    visible: false

    property var assistant: null          // AIAssistantController

    // Hạ nhạc khi bạn đang nói / AI đang trả lời (fallback nếu nhạc vẫn đang phát)
    readonly property real duckFactor: 0.15
    property real _savedVolume: -1
    property bool _pausedByVoice: false

    function duck(on) {
        if (on) {
            if (_savedVolume < 0 && musicController.playing) {
                _savedVolume = musicController.volume
                musicController.volume = _savedVolume * duckFactor
            }
        } else if (_savedVolume >= 0) {
            musicController.volume = _savedVolume
            _savedVolume = -1
        }
    }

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
        if (!assistant)
            return
        assistant.setMusicPlaying(musicController.playing)
        assistant.pushMusicState(snapshot())
    }

    function execute(cmd) {
        switch (cmd.action) {
        case "play":
            bridge._pausedByVoice = false
            if (!musicController.playing) {
                if (musicController.duration > 0)
                    musicController.togglePlay()
                else
                    musicController.playIndex(Math.max(0, musicController.currentIndex))
            }
            break
        case "pause":
            bridge._pausedByVoice = false
            if (musicController.playing) musicController.togglePlay()
            break
        case "next":
            bridge._pausedByVoice = false
            musicController.next()
            break
        case "previous":
            bridge._pausedByVoice = false
            musicController.previous()
            break
        case "replay":
            bridge._pausedByVoice = false
            musicController.seek(0)
            if (!musicController.playing) musicController.togglePlay()
            break
        case "play_track":
            bridge._pausedByVoice = false
            if (cmd.index >= 0 && cmd.index < musicController.tracks.length)
                musicController.playIndex(cmd.index)
            break
        case "volume":
            // đang bị hạ tạm thì chỉnh trên mức gốc, áp dụng khi hết hạ
            var ducked = bridge._savedVolume >= 0
            var base = ducked ? bridge._savedVolume : musicController.volume
            var v = (cmd.value !== undefined) ? cmd.value : base + cmd.delta
            v = Math.max(0, Math.min(1, v))
            if (ducked) bridge._savedVolume = v
            else musicController.volume = v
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
        function onVoiceSessionStarted() {
            if (musicController.playing) {
                bridge._pausedByVoice = true
                musicController.pause()
                debounce.stop()
                bridge.pushState()
            }
        }
        function onVoiceSessionEnded() {
            if (bridge._pausedByVoice) {
                bridge._pausedByVoice = false
                musicController.play()
                debounce.restart()
            }
        }
        function onStateChanged() {
            var s = bridge.assistant.stateName
            if (!bridge._pausedByVoice)
                bridge.duck(s === "recording" || s === "thinking" || s === "speaking")
        }
    }

    Connections {
        target: serverConfig
        function onServerUrlChanged() { debounce.restart() }
    }

    Component.onCompleted: pushState()
}