#include "AIAssistantController.h"
#include "AIWebSocketClient.h"
#include "NavigationState.h"
#include "ServerConfig.h"

#include <QAudioDevice>
#include <QAudioSink>
#include <QAudioSource>
#include <QDebug>
#include <QHostAddress>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QSettings>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <utility>

namespace {
constexpr int kSampleRate        = 16000;                          // khớp SAMPLE_RATE server
constexpr int kFrameMs           = 20;
constexpr int kFrameBytes        = kSampleRate * 2 * kFrameMs / 1000; // 640 B
constexpr int kPrerollFrames     = 15;                             // 300 ms trước khi phát hiện giọng
constexpr int kStartFrames       = 3;                              // 60 ms liên tục mới coi là bắt đầu nói
constexpr int kHangoverFrames    = 18;                             // 360 ms im lặng thì coi là hết câu
constexpr int kCalibFrames       = 15;                             // 300 ms đầu khi mở mic: học nền nhiễu
constexpr int kMaxUtterFrames    = 750;                            // 15 s: ép kết thúc
constexpr int kThinkingTimeoutMs = 45000;
constexpr int kMicTailMs         = 300;                            // chờ tiếng vang tắt trước khi mở lại mic
constexpr int kWakePingMs        = 4000;
constexpr int kWakePongTimeoutMs = 12000;
constexpr int kWakeSettleMs      = 180;                            // chờ tiếng nhạc/chime tắt trước khi bật VAD
constexpr int kCommandTimeoutMs  = 7000;                           // chờ nói lệnh sau wake/tap
constexpr int kFollowUpTimeoutMs = 9000;                           // cửa sổ hỏi tiếp sau khi Sory trả lời
constexpr qint64 kBytesPerMs     = kSampleRate * 2 / 1000;         // 32
constexpr qreal kMusicVoiceRatio = 2.2;
constexpr int   kMusicStartFrames = 5;
constexpr int   kMusicWarmupFrames = 75;
constexpr qreal kAecStandbyGain  = 1.5;                            // khớp WAKE_GAIN=4.5x của daemon wake-word (tổng ~6.75x)
constexpr qreal kAecSpeechGain   = 3.5;                            // tăng độ rõ giọng cho VAD & Whisper STT qua PipeWire AEC
}

AIAssistantController::AIAssistantController(QObject *parent)
    : QObject(parent)
    , m_client(new AIWebSocketClient(this))
{
    m_format.setSampleRate(kSampleRate);
    m_format.setChannelCount(1);
    m_format.setSampleFormat(QAudioFormat::Int16);

    QSettings settings(QStringLiteral("IVI-Automotive"), QStringLiteral("Assistant"));
    m_wakeWordEnabled = settings.value(QStringLiteral("wakeWordEnabled"), true).toBool();

    const int envPort = qEnvironmentVariableIntValue("IVI_WAKEWORD_PORT");
    if (envPort > 0 && envPort <= 65535)
        m_wakePort = static_cast<quint16>(envPort);

    connect(m_client, &AIWebSocketClient::connectedChanged,
            this, &AIAssistantController::onClientConnectedChanged);
    connect(m_client, &AIWebSocketClient::ttsText,
            this, &AIAssistantController::onTtsText);
    connect(m_client, &AIWebSocketClient::audioReceived,
            this, &AIAssistantController::onAudioReceived);
    connect(m_client, &AIWebSocketClient::replyFinished,
            this, &AIAssistantController::onReplyFinished);
    connect(m_client, &AIWebSocketClient::modeChanged,
            this, &AIAssistantController::onServerMode);
    connect(m_client, &AIWebSocketClient::errorOccurred,
            this, &AIAssistantController::onClientError);
    connect(m_client, &AIWebSocketClient::musicCommand,
            this, &AIAssistantController::onMusicCommand);
    connect(m_client, &AIWebSocketClient::controlMessage,
            this, &AIAssistantController::onControlMessage);

    m_pumpTimer.setInterval(15);
    connect(&m_pumpTimer, &QTimer::timeout, this, &AIAssistantController::pumpPlayback);

    m_thinkingTimer.setSingleShot(true);
    m_thinkingTimer.setInterval(kThinkingTimeoutMs);
    connect(&m_thinkingTimer, &QTimer::timeout, this, &AIAssistantController::onThinkingTimeout);

    m_tailTimer.setSingleShot(true);
    m_tailTimer.setInterval(kMicTailMs);
    connect(&m_tailTimer, &QTimer::timeout, this, &AIAssistantController::onTailFinished);

    m_wakeSettleTimer.setSingleShot(true);
    m_wakeSettleTimer.setInterval(kWakeSettleMs);
    connect(&m_wakeSettleTimer, &QTimer::timeout, this, &AIAssistantController::onWakeSettleTimeout);

    m_listenTimeoutTimer.setSingleShot(true);
    connect(&m_listenTimeoutTimer, &QTimer::timeout, this, &AIAssistantController::onListenTimeout);

    m_audioHotplugTimer.setSingleShot(true);
    m_audioHotplugTimer.setInterval(500);
    connect(&m_audioHotplugTimer, &QTimer::timeout, this, &AIAssistantController::onAudioInputsChanged);
    connect(&m_mediaDevices, &QMediaDevices::audioInputsChanged, this, [this] {
        m_audioHotplugTimer.start();
    });

    m_wakeSock.bind(QHostAddress::LocalHost, 0);
    connect(&m_wakeSock, &QUdpSocket::readyRead, this, &AIAssistantController::onWakeDatagram);

    m_wakePingTimer.setInterval(kWakePingMs);
    connect(&m_wakePingTimer, &QTimer::timeout, this, &AIAssistantController::onWakePingTimer);
    m_wakePingTimer.start();
    QTimer::singleShot(150, this, &AIAssistantController::onWakePingTimer);
}

AIAssistantController::~AIAssistantController()
{
    stopMic();
    abortPlayback();
    m_client->close();
}

// ── Property helpers ──────────────────────────────────────────────
QString AIAssistantController::stateName() const
{
    switch (m_state) {
    case Disconnected: return QStringLiteral("disconnected");
    case Idle:         return QStringLiteral("idle");
    case Standby:      return QStringLiteral("standby");
    case Listening:    return QStringLiteral("listening");
    case Recording:    return QStringLiteral("recording");
    case Thinking:     return QStringLiteral("thinking");
    case Speaking:     return QStringLiteral("speaking");
    }
    return {};
}

bool AIAssistantController::connected() const { return m_client->isConnected(); }
QUrl AIAssistantController::serverUrl() const { return m_client->url(); }

void AIAssistantController::setServerUrl(const QUrl &url)
{
    if (m_client->url() == url)
        return;
    m_client->setUrl(url);
    emit serverUrlChanged();
}

void AIAssistantController::setServerConfig(ServerConfig *config)
{
    if (m_config == config)
        return;
    if (m_config)
        disconnect(m_config, nullptr, this, nullptr);

    m_config = config;
    if (!m_config)
        return;

    m_client->setUrl(m_config->wsAudioUrl());
    emit serverUrlChanged();

    connect(m_config, &ServerConfig::serverUrlChanged, this, [this] {
        const QUrl url = m_config->wsAudioUrl();
        qInfo() << "[AI] Server URL changed ->" << url;
        m_client->setUrl(url);
        emit serverUrlChanged();
        m_client->reconnectNow();
    });
}

void AIAssistantController::pushMusicState(const QVariantMap &state)
{
    if (!m_config)
        return;
    const QString httpBase = m_config->httpBaseUrl();
    if (httpBase.isEmpty())
        return;

    QNetworkRequest req(QUrl(httpBase + QStringLiteral("/music/state")));
    req.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/json"));
    req.setTransferTimeout(5000);

    const QByteArray body = QJsonDocument::fromVariant(state).toJson(QJsonDocument::Compact);
    QNetworkReply *reply = m_nam.post(req, body);
    connect(reply, &QNetworkReply::finished, reply, &QObject::deleteLater);
}

void AIAssistantController::setState(State s)
{
    if (m_state == s)
        return;
    m_state = s;
    emit stateChanged();
}

void AIAssistantController::setError(const QString &msg)
{
    if (m_error == msg)
        return;
    m_error = msg;
    emit errorMessageChanged();
}

void AIAssistantController::setWakeWordReady(bool ready)
{
    if (m_wakeWordReady == ready)
        return;
    m_wakeWordReady = ready;
    qInfo() << "[AI] Wake-word service ready =" << ready;
    emit wakeWordReadyChanged();

    if (m_state == Standby || m_state == Listening)
        updateIdleState();
}

void AIAssistantController::sendWakeReset()
{
    m_wakeSock.writeDatagram(QByteArrayLiteral("RESET"), QHostAddress::LocalHost, m_wakePort);
}

void AIAssistantController::beginVoiceSession()
{
    if (m_voiceSessionActive)
        return;
    m_voiceSessionActive = true;
    m_pausedMusicHint = m_musicPlaying;
    qInfo() << "[AI] Voice session started (musicPlaying=" << m_pausedMusicHint << ")";
    emit voiceSessionStarted();
}

void AIAssistantController::endVoiceSession()
{
    if (!m_voiceSessionActive)
        return;
    m_voiceSessionActive = false;
    m_pausedMusicHint = false;
    qInfo() << "[AI] Voice session ended";
    emit voiceSessionEnded();
}

void AIAssistantController::updateIdleState()
{
    m_wakeSettleTimer.stop();
    m_listenTimeoutTimer.stop();
    m_settling = false;

    if (!m_client->isConnected()) {
        endVoiceSession();
        setState(Disconnected);
        return;
    }

    if (m_wantListening && m_source) {
        if (useWakeWord()) {
            sendWakeReset();
            setState(Standby);
        } else {
            setState(Listening);
        }
    } else {
        setState(Idle);
    }
}

// ── Public slots ──────────────────────────────────────────────────
void AIAssistantController::connectToServer()      { m_client->open(); }
void AIAssistantController::disconnectFromServer() { m_client->close(); }

void AIAssistantController::startListening()
{
    if (m_wantListening)
        return;
    m_wantListening = true;
    emit listeningChanged();
    setError(QString());

    if (!m_client->isConnected()) {
        m_client->open();          // mic sẽ mở khi connected
        return;
    }
    if (!startMic()) {
        m_wantListening = false;
        emit listeningChanged();
    }
    updateIdleState();
}

void AIAssistantController::stopListening()
{
    if (!m_wantListening)
        return;
    m_wantListening = false;
    emit listeningChanged();
    m_wakeSettleTimer.stop();
    m_listenTimeoutTimer.stop();
    m_settling = false;
    endVoiceSession();
    stopMic();
    resetVad();
    updateIdleState();
}

void AIAssistantController::toggleListening()
{
    m_wantListening ? stopListening() : startListening();
}

void AIAssistantController::setWakeWordEnabled(bool enabled)
{
    if (m_wakeWordEnabled == enabled)
        return;
    m_wakeWordEnabled = enabled;

    QSettings settings(QStringLiteral("IVI-Automotive"), QStringLiteral("Assistant"));
    settings.setValue(QStringLiteral("wakeWordEnabled"), m_wakeWordEnabled);

    emit wakeWordEnabledChanged();
    qInfo() << "[AI] Wake-word enabled =" << m_wakeWordEnabled;

    if (m_state == Standby || m_state == Listening)
        updateIdleState();
}

void AIAssistantController::toggleWakeWord()
{
    setWakeWordEnabled(!m_wakeWordEnabled);
}

void AIAssistantController::triggerVoiceCommand()
{
    if (!m_client->isConnected()) {
        setError(QStringLiteral("Chưa kết nối server"));
        return;
    }

    if (m_state == Recording) {
        endUtterance();
        return;
    }

    if (m_state == Listening) {
        // Đang mở cửa sổ nghe → chạm lại để hủy và phát nhạc tiếp
        m_listenTimeoutTimer.stop();
        m_wakeSettleTimer.stop();
        m_settling = false;
        resetVad();
        endVoiceSession();
        updateIdleState();
        return;
    }

    if (m_state == Speaking) {
        abortPlayback();
        m_tailTimer.stop();
        activateFromWakeWord(true);
        return;
    }

    if (m_state == Thinking)
        return;

    activateFromWakeWord(true);
}

void AIAssistantController::activateFromWakeWord(bool fromTap)
{
    if (!m_client->isConnected()) {
        setError(QStringLiteral("Chưa kết nối server"));
        return;
    }
    if (!m_source && !startMic())
        return;

    setError(QString());
    m_listenTimeoutTimer.stop();
    m_wakeSettleTimer.stop();

    const bool hadMusic = m_musicPlaying;
    beginVoiceSession();

    m_voiceRun = 0;
    m_hangover = kHangoverFrames;
    m_utterFrames = 0;
    m_preroll.clear();

    setState(Listening);

    if (fromTap || hadMusic) {
        // Có nhạc vừa bị pause hoặc chạm tay → phát tiếng chime và chờ echo tắt 180 ms
        playChime();
        m_settling = true;
        m_wakeSettleTimer.start(kWakeSettleMs);
    } else {
        // Wake-word lúc yên tĩnh → mở VAD ngay để không cắt câu "Hey Sory, bật đèn"
        m_settling = false;
        m_calibFrames = 0;
        m_listenTimeoutTimer.start(kCommandTimeoutMs);
    }
}

void AIAssistantController::playChime()
{
    const QAudioDevice dev = QMediaDevices::defaultAudioOutput();
    if (dev.isNull())
        return;

    constexpr int kMs = 75;
    constexpr int kSamples = kSampleRate * kMs / 1000;
    constexpr double kPi = 3.14159265358979323846;

    QByteArray pcm;
    pcm.resize(kSamples * 2);
    auto *out = reinterpret_cast<int16_t *>(pcm.data());
    double phase = 0.0;
    for (int i = 0; i < kSamples; ++i) {
        const double t = double(i) / double(kSamples);
        const double freq = (t < 0.45) ? 880.0 : 1320.0;
        phase += 2.0 * kPi * freq / double(kSampleRate);
        const double env = std::min(1.0, std::min(t / 0.08, (1.0 - t) / 0.25));
        out[i] = static_cast<int16_t>(std::sin(phase) * env * 0.22 * 32767.0);
    }

    auto *sink = new QAudioSink(dev, m_format, this);
    sink->setBufferSize(pcm.size() + 1024);
    if (QIODevice *io = sink->start())
        io->write(pcm);

    QTimer::singleShot(140, sink, [sink] {
        sink->stop();
        sink->deleteLater();
    });
}

void AIAssistantController::pressToTalk()
{
    if (!m_client->isConnected()) {
        setError(QStringLiteral("Chưa kết nối server"));
        return;
    }
    if (m_state != Idle && m_state != Standby && m_state != Listening)
        return;

    if (!m_source && !startMic())
        return;

    m_listenTimeoutTimer.stop();
    m_wakeSettleTimer.stop();
    m_settling = false;
    beginVoiceSession();

    m_manual = true;
    m_preroll.clear();
    beginUtterance();            // → state Recording
    qInfo() << "[AI] Push-to-talk: recording";
}

void AIAssistantController::releaseToTalk()
{
    if (!m_manual)
        return;
    m_manual = false;
    if (m_state == Recording)
        endUtterance();          // → Thinking
    if (!m_wantListening)
        stopMic();
    qInfo() << "[AI] Push-to-talk: released";
}

// ── Wake-word UDP IPC ─────────────────────────────────────────────
void AIAssistantController::onWakePingTimer()
{
    m_wakeSock.writeDatagram(QByteArrayLiteral("PING"), QHostAddress::LocalHost, m_wakePort);
    if (m_wakeWordReady && (!m_lastWakePong.isValid() || m_lastWakePong.elapsed() > kWakePongTimeoutMs))
        setWakeWordReady(false);
}

void AIAssistantController::onWakeDatagram()
{
    while (m_wakeSock.hasPendingDatagrams()) {
        QByteArray buf;
        buf.resize(static_cast<int>(m_wakeSock.pendingDatagramSize()));
        m_wakeSock.readDatagram(buf.data(), buf.size());

        QJsonParseError err;
        const QJsonDocument doc = QJsonDocument::fromJson(buf, &err);
        if (err.error != QJsonParseError::NoError || !doc.isObject())
            continue;

        const QJsonObject obj = doc.object();
        const QString ev = obj.value(QStringLiteral("event")).toString();

        if (ev == QLatin1String("pong")) {
            m_lastWakePong.restart();
            setWakeWordReady(true);
        } else if (ev == QLatin1String("wake")) {
            m_lastWakePong.restart();
            setWakeWordReady(true);
            if (m_state == Standby && m_wakeWordEnabled && m_client->isConnected()) {
                qInfo() << "[AI] Wake-word triggered:" << obj.value(QStringLiteral("keyword")).toString();
                activateFromWakeWord(false);
            }
        }
    }
}

void AIAssistantController::onWakeSettleTimeout()
{
    if (m_state != Listening)
        return;
    m_settling = false;
    m_calibFrames = 5;
    m_voiceRun = 0;
    m_listenTimeoutTimer.start(kCommandTimeoutMs);
}

void AIAssistantController::onListenTimeout()
{
    if (m_state != Listening)
        return;
    qInfo() << "[AI] Listen window timed out";
    resetVad();
    endVoiceSession();
    updateIdleState();
}

void AIAssistantController::onAudioInputsChanged()
{
    if (!m_wantListening || !m_client->isConnected())
        return;
    if (m_state == Recording || m_state == Thinking || m_state == Speaking)
        return;

    const QAudioDevice dev = QMediaDevices::defaultAudioInput();
    if (dev.isNull())
        return;

    const bool nowAec = dev.description().contains(QStringLiteral("Echo-Cancel"), Qt::CaseInsensitive);
    if (!m_source || (nowAec && !m_usingAecMic)) {
        qInfo() << "[AI] Audio input updated -> restarting mic on" << dev.description();
        stopMic();
        if (startMic())
            updateIdleState();
        else
            m_audioHotplugTimer.start(1500);
    }
}

// ── Client events ─────────────────────────────────────────────────
void AIAssistantController::onClientConnectedChanged(bool connected)
{
    if (m_config)
        m_config->setWsConnected(connected);
    emit connectedChanged();
    if (connected) {
        setError(QString());
        if (m_wantListening && !m_source && !startMic()) {
            m_wantListening = false;
            emit listeningChanged();
        }
    } else {
        abortPlayback();
        resetVad();
        m_thinkingTimer.stop();
        m_tailTimer.stop();
        m_wakeSettleTimer.stop();
        m_listenTimeoutTimer.stop();
        endVoiceSession();
        m_mode = QStringLiteral("normal");
        m_pendingMusic.clear();
        emit modeChanged();
    }
    updateIdleState();
}

void AIAssistantController::onServerMode(const QString &mode)
{
    m_mode = mode;
    emit modeChanged();
}

void AIAssistantController::onClientError(const QString &msg)
{
    qWarning() << "[AI] error:" << msg;
    setError(msg);
}

void AIAssistantController::onThinkingTimeout()
{
    setError(QStringLiteral("Server không phản hồi"));
    resetVad();
    endVoiceSession();
    updateIdleState();
}

// ── Microphone + VAD ──────────────────────────────────────────────
bool AIAssistantController::startMic()
{
    if (m_source)
        return true;

    const QAudioDevice dev = QMediaDevices::defaultAudioInput();
    if (dev.isNull()) {
        setError(QStringLiteral("Không tìm thấy microphone"));
        return false;
    }
    if (!dev.isFormatSupported(m_format)) {
        setError(QStringLiteral("Mic không hỗ trợ 16 kHz mono Int16"));
        qWarning() << "[AI] Mic:" << dev.description()
                   << "preferred:" << dev.preferredFormat();
        return false;
    }

    m_usingAecMic = dev.description().contains(QStringLiteral("Echo-Cancel"), Qt::CaseInsensitive);
    m_source = std::make_unique<QAudioSource>(dev, m_format);
    m_micIo = m_source->start();
    if (!m_micIo) {
        setError(QStringLiteral("Không mở được microphone"));
        m_source.reset();
        return false;
    }
    connect(m_micIo, &QIODevice::readyRead, this, &AIAssistantController::onMicReadyRead);
    m_micBuf.clear();
    m_hpX1 = m_hpX2 = m_hpY1 = m_hpY2 = 0.0;
    m_calibFrames = kCalibFrames;
    resetVad();
    qInfo() << "[AI] Mic started:" << dev.description() << "| AEC=" << m_usingAecMic;
    return true;
}

void AIAssistantController::stopMic()
{
    if (!m_source)
        return;
    if (m_micIo)
        disconnect(m_micIo, nullptr, this, nullptr);
    m_source->stop();
    m_source.reset();
    m_micIo = nullptr;
    m_micBuf.clear();
    m_hpX1 = m_hpX2 = m_hpY1 = m_hpY2 = 0.0;
    m_usingAecMic = false;
}

void AIAssistantController::resetVad()
{
    m_manual = false;
    m_settling = false;
    m_preroll.clear();
    m_micBuf.clear();
    m_voiceRun = m_hangover = m_utterFrames = 0;
    m_recMinRms = 1.0;
    if (m_level != 0.0) { m_level = 0.0; emit levelChanged(); }
}

void AIAssistantController::onMicReadyRead()
{
    if (!m_micIo)
        return;
    m_micBuf.append(m_micIo->readAll());
    while (m_micBuf.size() >= kFrameBytes) {
        const QByteArray frame = preprocessFrame(m_micBuf.left(kFrameBytes));
        m_micBuf.remove(0, kFrameBytes);
        processFrame(frame);
    }
}

void AIAssistantController::processFrame(const QByteArray &frame)
{
    const auto *s = reinterpret_cast<const int16_t *>(frame.constData());
    const int n = frame.size() / 2;
    double sum = 0.0;
    for (int i = 0; i < n; ++i)
        sum += double(s[i]) * double(s[i]);
    const qreal rms = std::sqrt(sum / n) / 32768.0;

    // Mic level cho UI (làm mượt, rơi dần)
    const qreal lvl = std::min<qreal>(1.0, rms * 8.0);
    m_level = std::max(lvl, m_level * 0.85);
    emit levelChanged();

    // Chế độ Standby: chỉ đẩy frame xuống daemon wake-word cục bộ, KHÔNG gửi lên server
    if (m_state == Standby) {
        m_wakeSock.writeDatagram(frame, QHostAddress::LocalHost, m_wakePort);
        return;
    }

    // Chỉ xử lý tiếp khi đang Listening/Recording
    if (m_state != Listening && m_state != Recording)
        return;

    // Push-to-talk: gửi mọi frame, không dùng VAD, kết thúc khi nhả nút
    if (m_state == Recording && m_manual) {
        m_client->sendAudio(frame);
        if (++m_utterFrames >= kMaxUtterFrames)   // trần 15 s
            endUtterance();
        return;
    }

    qreal startThr = std::max(m_vadThreshold, m_noiseFloor * 2.5);
    qreal stopThr  = std::max(m_vadThreshold * 0.7, m_noiseFloor * 1.8);
    if (m_musicPlaying) {
        if (m_state == Listening)
            m_musicFloor = (m_musicFloor == 0.0) ? rms : 0.98 * m_musicFloor + 0.02 * rms;
        const qreal musicThr = m_musicFloor * kMusicVoiceRatio;
        startThr = std::max(startThr, musicThr);
        stopThr  = std::max(stopThr, musicThr);
    }

    if (m_state == Listening && (++m_dbgFrames % 50) == 0)
        qInfo().nospace() << "[AI] rms=" << rms << " thr=" << startThr
                          << " floor=" << m_noiseFloor << " music=" << m_musicFloor;

    if (m_state == Listening) {
        if (m_settling)
            return;

        m_preroll.append(frame);
        if (m_preroll.size() > kPrerollFrames)
            m_preroll.removeFirst();

        if (m_calibFrames > 0) {
            const qreal clamped = std::min<qreal>(0.05, rms);
            m_noiseFloor = (m_calibFrames == kCalibFrames)
                               ? clamped
                               : (0.85 * m_noiseFloor + 0.15 * clamped);
            --m_calibFrames;
            m_voiceRun = 0;
            return;
        }

        if (m_musicWarmup > 0) {
            --m_musicWarmup;
            m_voiceRun = 0;
            return;
        }

        // Nếu không ở phiên wake/tap mà đang phát nhạc thì không tự bắt đầu thu
        if (m_musicPlaying && !m_autoListenWhileMusic && !m_voiceSessionActive) {
            m_voiceRun = 0;
            return;
        }

        const int need = m_musicPlaying ? kMusicStartFrames : kStartFrames;
        if (rms > startThr) {
            if (++m_voiceRun >= need) {
                m_listenTimeoutTimer.stop();
                beginUtterance();
            }
        } else {
            m_voiceRun = 0;
            m_noiseFloor = std::min<qreal>(0.05, 0.96 * m_noiseFloor + 0.04 * rms);
        }
        return;
    }

    // Recording
    m_client->sendAudio(frame);
    ++m_utterFrames;
    m_recMinRms = std::min(m_recMinRms, rms);

    if (rms > stopThr) {
        m_hangover = kHangoverFrames;
    } else if (--m_hangover <= 0) {
        endUtterance();
        return;
    }
    if (m_utterFrames >= kMaxUtterFrames) {
        m_noiseFloor = std::min<qreal>(0.05, std::max(m_noiseFloor, m_recMinRms));
        endUtterance();
    }
}

void AIAssistantController::beginUtterance()
{
    setState(Recording);
    m_hangover    = kHangoverFrames;
    m_utterFrames = 0;
    m_recMinRms   = 1.0;
    for (const QByteArray &f : std::as_const(m_preroll)) {
        m_client->sendAudio(f);
        ++m_utterFrames;
    }
    m_preroll.clear();
    qInfo() << "[AI] Utterance start";
}

void AIAssistantController::endUtterance()
{
    qInfo() << "[AI] Utterance end," << m_utterFrames * kFrameMs << "ms";
    m_voiceRun = m_hangover = m_utterFrames = 0;
    m_preroll.clear();
    m_client->sendJson({{QStringLiteral("type"), QStringLiteral("utterance_end")}});
    setState(Thinking);
    m_thinkingTimer.start();
}

// ── Reply: text + audio ───────────────────────────────────────────
void AIAssistantController::onTtsText(const QString &text)
{
    m_lastReply = text;
    emit lastReplyChanged();
    m_thinkingTimer.stop();
    setState(Speaking);
}

void AIAssistantController::onAudioReceived(const QByteArray &pcm)
{
    m_thinkingTimer.stop();
    m_tailTimer.stop();
    setState(Speaking);
    ensureSink();
    if (!m_sinkIo)
        return;
    m_playQueue.append(pcm);
    m_playTotalBytes += pcm.size();
    if (!m_pumpTimer.isActive())
        m_pumpTimer.start();
}

void AIAssistantController::onReplyFinished()
{
    m_thinkingTimer.stop();
    m_replyEnded = true;
    if (!m_sinkIo && m_playQueue.isEmpty()) {
        finishPlayback();
        return;
    }
    if (!m_pumpTimer.isActive())
        m_pumpTimer.start();
}

void AIAssistantController::ensureSink()
{
    if (m_sink)
        return;

    const QAudioDevice dev = QMediaDevices::defaultAudioOutput();
    if (dev.isNull()) {
        setError(QStringLiteral("Không tìm thấy loa"));
        return;
    }
    m_sink = std::make_unique<QAudioSink>(dev, m_format);
    m_sink->setBufferSize(kSampleRate * 2 * 2);   // 2 giây
    m_sinkIo = m_sink->start();
    if (!m_sinkIo) {
        setError(QStringLiteral("Không mở được loa"));
        m_sink.reset();
    }
    m_playTotalBytes = 0;
    m_lastWrite.start();
}

void AIAssistantController::pumpPlayback()
{
    if (!m_sink || !m_sinkIo) {
        m_pumpTimer.stop();
        return;
    }

    if (!m_playQueue.isEmpty()) {
        qint64 n = std::min<qint64>(m_sink->bytesFree(), m_playQueue.size());
        n &= ~qint64(1);
        if (n > 0) {
            const qint64 w = m_sinkIo->write(m_playQueue.constData(), n);
            if (w > 0) {
                m_playQueue.remove(0, int(w));
                m_lastWrite.restart();
            }
        }
        return;
    }

    if (!m_replyEnded)
        return;

    const qint64 targetUs  = (m_playTotalBytes / kBytesPerMs) * 1000;
    const bool playedAll   = m_sink->processedUSecs() >= targetUs - 40000;
    const bool idleFallback = m_sink->state() == QAudio::IdleState
                              && m_lastWrite.elapsed() > 300;
    if (playedAll || idleFallback)
        finishPlayback();
}

void AIAssistantController::finishPlayback()
{
    m_pumpTimer.stop();
    if (m_sink) {
        m_sink->stop();
        m_sink.reset();
    }
    m_sinkIo = nullptr;
    m_playQueue.clear();
    m_playTotalBytes = 0;
    m_replyEnded = false;

    // Nếu sắp thực thi lệnh bật/chuyển nhạc thì đánh dấu trước khi flush
    // để onTailFinished() quay về Standby ngay thay vì mở cửa sổ follow-up 9s
    for (const QVariant &v : std::as_const(m_pendingMusic)) {
        const QString a = v.toMap().value(QStringLiteral("action")).toString();
        if (a == QLatin1String("play") || a == QLatin1String("next")
            || a == QLatin1String("previous") || a == QLatin1String("replay")
            || a == QLatin1String("play_track")) {
            m_pausedMusicHint = true;
            break;
        }
    }

    flushMusicCommands();      // Chạy lệnh nhạc ngay khi TTS vừa dứt, không chờ thêm tail 300 ms
    m_tailTimer.start();
}

void AIAssistantController::abortPlayback()
{
    m_pumpTimer.stop();
    if (m_sink) {
        m_sink->stop();
        m_sink.reset();
    }
    m_sinkIo = nullptr;
    m_playQueue.clear();
    m_playTotalBytes = 0;
    m_replyEnded = false;
}

void AIAssistantController::onTailFinished()
{
    resetVad();

    // Kiểm tra xem có lệnh bật/chuyển nhạc sắp chạy không để tránh mở cửa sổ follow-up làm nhạc kẹt VAD
    bool startingMusic = false;
    for (const QVariant &v : std::as_const(m_pendingMusic)) {
        const QString a = v.toMap().value(QStringLiteral("action")).toString();
        if (a == QLatin1String("play") || a == QLatin1String("next")
            || a == QLatin1String("previous") || a == QLatin1String("replay")
            || a == QLatin1String("play_track")) {
            startingMusic = true;
            break;
        }
    }

    flushMusicCommands();      // Thực thi lệnh nhạc trước khi quyết định resume nhạc

    if (!m_client->isConnected()) {
        updateIdleState();
        return;
    }

    if (useWakeWord()) {
        if (m_pausedMusicHint || startingMusic || m_musicPlaying) {
            // Đang/sắp phát nhạc → phát tiếp ngay, quay về Standby chờ "Hey Sory"
            endVoiceSession();
            updateIdleState();
        } else {
            // Không có nhạc → mở cửa sổ hội thoại liên tiếp 9 s (không cần gọi lại "Hey Sory")
            m_calibFrames = 5;
            setState(Listening);
            m_listenTimeoutTimer.start(kFollowUpTimeoutMs);
        }
        return;
    }

    endVoiceSession();
    updateIdleState();
}

QByteArray AIAssistantController::preprocessFrame(QByteArray frame)
{
    struct HpCoeffs {
        double b0, b1, b2, a1, a2;
        HpCoeffs() {
            constexpr double kPi = 3.14159265358979323846;
            const double w0    = 2.0 * kPi * 80.0 / double(kSampleRate);
            const double cw    = std::cos(w0);
            const double sw    = std::sin(w0);
            const double alpha = sw / (2.0 * 0.7071067811865476);
            const double a0    = 1.0 + alpha;
            b0 =  (1.0 + cw) * 0.5 / a0;
            b1 = -(1.0 + cw) / a0;
            b2 =  (1.0 + cw) * 0.5 / a0;
            a1 = (-2.0 * cw) / a0;
            a2 =  (1.0 - alpha) / a0;
        }
    };
    static const HpCoeffs c;

    auto *s = reinterpret_cast<int16_t *>(frame.data());
    const int n = frame.size() / 2;
    const double gain = m_usingAecMic
                            ? ((m_state == Standby) ? double(kAecStandbyGain) : double(kAecSpeechGain))
                            : double(m_inputGain);
    for (int i = 0; i < n; ++i) {
        const double x = double(s[i]);
        const double y = c.b0 * x + c.b1 * m_hpX1 + c.b2 * m_hpX2
                         - c.a1 * m_hpY1 - c.a2 * m_hpY2;
        m_hpX2 = m_hpX1;
        m_hpX1 = x;
        m_hpY2 = m_hpY1;
        m_hpY1 = y;
        const double v = y * gain;
        s[i] = int16_t(std::clamp(v, -32768.0, 32767.0));
    }
    return frame;
}

void AIAssistantController::onMusicCommand(const QVariantMap &cmd)
{
    const QString a = cmd.value(QStringLiteral("action")).toString();
    const bool now = cmd.value(QStringLiteral("now")).toBool();
    if (now || a == QLatin1String("pause") || a == QLatin1String("volume")) {
        emit musicCommand(cmd);
        return;
    }
    m_pendingMusic.append(cmd);
}

void AIAssistantController::flushMusicCommands()
{
    const QVariantList list = std::exchange(m_pendingMusic, {});
    for (const QVariant &v : list)
        emit musicCommand(v.toMap());
}

void AIAssistantController::setMusicPlaying(bool playing)
{
    if (m_musicPlaying == playing)
        return;
    m_musicPlaying = playing;
    m_musicFloor   = 0.0;
    m_musicWarmup  = playing ? kMusicWarmupFrames : 0;
    m_voiceRun     = 0;
    qInfo() << "[AI] music playing =" << playing;

    // Nếu nhạc vừa bắt đầu trong lúc đang chờ follow-up Listening → chuyển ngay sang Standby chờ "Hey Sory"
    if (playing && useWakeWord() && m_state == Listening && !m_settling) {
        m_listenTimeoutTimer.stop();
        endVoiceSession();
        updateIdleState();
    }
}

void AIAssistantController::setNavigationState(NavigationState *nav)
{
    m_nav = nav;
    if (!m_nav)
        return;

    connect(m_nav, &NavigationState::voiceReport, this, [this](const QVariantMap &info) {
        QJsonObject o = QJsonObject::fromVariantMap(info);
        o[QStringLiteral("type")] = QStringLiteral("nav_report");
        m_client->sendJson(o);
    });
}

void AIAssistantController::onControlMessage(const QJsonObject &o)
{
    if (!m_nav)
        return;

    const QString type = o.value(QStringLiteral("type")).toString();

    if (type == QLatin1String("nav_destination")) {
        QStringList queries;
        for (const QJsonValue &v : o.value(QStringLiteral("queries")).toArray())
            queries << v.toString();
        m_nav->requestDestination(queries,
                                  o.value(QStringLiteral("name")).toString(),
                                  o.value(QStringLiteral("nearest")).toBool());
    } else if (type == QLatin1String("nav_confirm")) {
        m_nav->confirmVoice();
    } else if (type == QLatin1String("nav_cancel")) {
        m_nav->cancelVoice();
    }
}

void AIAssistantController::setLanguageManager(LanguageManager *lm)
{
    m_client->setLanguageManager(lm);
}

void AIAssistantController::setThemeManager(ThemeManager *tm)
{
    m_client->setThemeManager(tm);
}

void AIAssistantController::sendAlert(const QString &kind, int value, const QString &lang)
{
    m_client->sendAlert(kind, value, lang);
}
