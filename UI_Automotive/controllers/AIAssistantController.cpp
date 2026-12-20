#include "AIAssistantController.h"
#include "AIWebSocketClient.h"
#include "ServerConfig.h"

#include <QAudioSink>
#include <QAudioSource>
#include <QMediaDevices>
#include <QAudioDevice>
#include <QDebug>
#include <QJsonDocument>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include "NavigationState.h"
#include <QJsonArray>
#include <QJsonObject>
namespace {
constexpr int kSampleRate   = 16000;                 // khớp SAMPLE_RATE server
constexpr int kFrameMs      = 20;
constexpr int kFrameBytes   = kSampleRate * 2 * kFrameMs / 1000;   // 640 B
constexpr int kPrerollFrames   = 15;   // 300 ms trước khi phát hiện giọng
constexpr int kStartFrames     = 3;    // 60 ms liên tục mới coi là bắt đầu nói
constexpr int kHangoverFrames  = 18;   // 360 ms im lặng thì coi là hết câu
constexpr int kCalibFrames     = 15;   // 300 ms đầu khi mở mic: học nền nhiễu trước khi kích hoạt
constexpr int kMaxUtterFrames  = 750;  // 15 s: ép kết thúc
constexpr int kThinkingTimeoutMs = 45000;
constexpr int kMicTailMs       = 300;  // chờ tiếng vang tắt trước khi mở lại mic
constexpr qint64 kBytesPerMs   = kSampleRate * 2 / 1000;           // 32
constexpr qreal kMusicVoiceRatio  = 2.2;   // giọng phải to gấp 2.2 lần mức nhạc trung bình
constexpr int   kMusicStartFrames = 5;     // 100 ms liên tục mới coi là bắt đầu nói
constexpr int   kMusicWarmupFrames = 75;   // 1.5 s đầu khi nhạc bắt đầu: chỉ học
}

AIAssistantController::AIAssistantController(QObject *parent)
    : QObject(parent)
    , m_client(new AIWebSocketClient(this))
{
    m_format.setSampleRate(kSampleRate);
    m_format.setChannelCount(1);
    m_format.setSampleFormat(QAudioFormat::Int16);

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

void AIAssistantController::updateIdleState()
{
    if (!m_client->isConnected())
        setState(Disconnected);
    else if (m_wantListening && m_source)
        setState(Listening);
    else
        setState(Idle);
}

// ── Public slots ──────────────────────────────────────────────────
void AIAssistantController::connectToServer()    { m_client->open(); }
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
    stopMic();
    resetVad();
    updateIdleState();
}

void AIAssistantController::toggleListening()
{
    m_wantListening ? stopListening() : startListening();
}
void AIAssistantController::pressToTalk()
{
    if (!m_client->isConnected()) {
        setError(QStringLiteral("Chưa kết nối server"));
        return;
    }
    // Chỉ cho ghi khi đang rảnh hoặc đang nghe tự động
    if (m_state != Idle && m_state != Listening)
        return;

    if (!m_source && !startMic())
        return;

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
        endUtterance();          // → Thinking, ngừng gửi, server tự xử lý sau 0.8 s
    if (!m_wantListening)
        stopMic();               // không ở chế độ auto thì tắt mic luôn
    qInfo() << "[AI] Push-to-talk: released";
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
        // Mất kết nối: session phía server đã mất (mode/history reset)
        abortPlayback();
        resetVad();
        m_thinkingTimer.stop();
        m_tailTimer.stop();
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
    qInfo() << "[AI] Mic started:" << dev.description();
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
}

void AIAssistantController::resetVad()
{
    m_manual = false;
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

    // Chỉ xử lý khi đang Listening/Recording. Các state khác: bỏ frame
    // (tránh thu lại tiếng loa và tránh gửi lên server khi chưa tới lượt).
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
        // Chỉ học mức nhạc ở trạng thái Listening (khi Recording thì đóng băng)
        if (m_state == Listening)
            m_musicFloor = (m_musicFloor == 0.0) ? rms : 0.98 * m_musicFloor + 0.02 * rms;
        const qreal musicThr = m_musicFloor * kMusicVoiceRatio;
        startThr = std::max(startThr, musicThr);
        stopThr  = std::max(stopThr, musicThr);
    }

    // Log mỗi giây để thấy mic đang ở mức nào
    if (m_state == Listening && (++m_dbgFrames % 50) == 0)
        qInfo().nospace() << "[AI] rms=" << rms << " thr=" << startThr
                          << " floor=" << m_noiseFloor << " music=" << m_musicFloor;

    if (m_state == Listening) {
        m_preroll.append(frame);
        if (m_preroll.size() > kPrerollFrames)
            m_preroll.removeFirst();

        // 300 ms đầu khi mới bật mic: đo thẳng nhiễu nền để tránh kẹt VAD
        if (m_calibFrames > 0) {
            const qreal clamped = std::min<qreal>(0.05, rms);
            m_noiseFloor = (m_calibFrames == kCalibFrames)
                               ? clamped
                               : (0.85 * m_noiseFloor + 0.15 * clamped);
            --m_calibFrames;
            m_voiceRun = 0;
            return;
        }

        if (m_musicWarmup > 0) {          // nhạc vừa bắt đầu: chưa tin được ngưỡng
            --m_musicWarmup;
            m_voiceRun = 0;
            return;
        }

        // Đang có nhạc: không tự bắt đầu thu, chỉ nhận nhấn-giữ-để-nói
        if (m_musicPlaying && !m_autoListenWhileMusic) {
            m_voiceRun = 0;
            return;
        }

        const int need = m_musicPlaying ? kMusicStartFrames : kStartFrames;
        if (rms > startThr) {
            if (++m_voiceRun >= need)
                beginUtterance();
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
        // Nếu chạm trần 15 s (nhiễu nền tăng đột ngột), nâng noiseFloor để tự phục hồi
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
    // Gửi preroll (đã gồm các frame vừa phát hiện giọng) để không mất âm đầu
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
    // Báo server chốt câu ngay (không phải chờ thêm SILENCE_TIMEOUT_S = 0.8 s)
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
    // Không có audio nào (câu bị skip/STT rỗng) → quay lại nghe ngay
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
    // GIẢ ĐỊNH: PCM TTS của server là 16 kHz mono Int16 (giống ESP32 phát).
    // Nếu TTS trả sample rate khác, sửa m_format cho sink tại đây.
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

    // Đẩy dữ liệu vào sink theo dung lượng còn trống (tránh mất dữ liệu)
    if (!m_playQueue.isEmpty()) {
        qint64 n = std::min<qint64>(m_sink->bytesFree(), m_playQueue.size());
        n &= ~qint64(1);   // giữ căn chỉnh 16-bit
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

    // Đã ghi hết + server đã báo kết thúc → chờ sink phát xong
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
    // Đợi một chút cho tiếng vang tắt rồi mới mở lại mic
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
    updateIdleState();
    flushMusicCommands();      // AI nói xong rồi mới bật/chuyển nhạc
}
QByteArray AIAssistantController::preprocessFrame(QByteArray frame)
{
    // 2nd-order Butterworth high-pass @ 80 Hz, fs = 16000 Hz, Q = 1/sqrt(2)
    // Loại bỏ nhiễu rền tần số thấp (~11 Hz / 50 Hz) của USB mic mà vẫn giữ âm trầm giọng nói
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
    const double gain = double(m_inputGain);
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
    // Server không đọc TTS (now) hoặc dừng nhạc/âm lượng: chạy ngay. Còn lại đợi AI nói xong.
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
}
void AIAssistantController::setNavigationState(NavigationState *nav)
{
    m_nav = nav;
    if (!m_nav)
        return;

    // IVI → server: báo kết quả tìm được để server đọc TTS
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