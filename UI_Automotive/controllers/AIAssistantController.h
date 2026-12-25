#pragma once

#include <QAudioFormat>
#include <QByteArray>
#include <QElapsedTimer>
#include <QJsonObject>
#include <QList>
#include <QMediaDevices>
#include <QNetworkAccessManager>
#include <QObject>
#include <QTimer>
#include <QUdpSocket>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <memory>

class AIWebSocketClient;
class QAudioSource;
class QAudioSink;
class QIODevice;
class NavigationState;
class ServerConfig;
class LanguageManager;
class ThemeManager;

class AIAssistantController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(State   state           READ state           NOTIFY stateChanged)
    Q_PROPERTY(QString stateName       READ stateName       NOTIFY stateChanged)
    Q_PROPERTY(bool    connected       READ connected       NOTIFY connectedChanged)
    Q_PROPERTY(bool    listening       READ listening       NOTIFY listeningChanged)
    Q_PROPERTY(bool    wakeWordEnabled READ wakeWordEnabled WRITE setWakeWordEnabled NOTIFY wakeWordEnabledChanged)
    Q_PROPERTY(bool    wakeWordReady   READ wakeWordReady   NOTIFY wakeWordReadyChanged)
    Q_PROPERTY(QString mode            READ mode            NOTIFY modeChanged)
    Q_PROPERTY(QString lastReply       READ lastReply       NOTIFY lastReplyChanged)
    Q_PROPERTY(QString errorMessage    READ errorMessage    NOTIFY errorMessageChanged)
    Q_PROPERTY(qreal   level           READ level           NOTIFY levelChanged)   // 0..1 mic level
    Q_PROPERTY(QUrl    serverUrl       READ serverUrl       WRITE setServerUrl NOTIFY serverUrlChanged)

public:
    enum State {
        Disconnected,   // chưa nối server
        Idle,           // đã nối, mic tắt
        Standby,        // mic mở local chờ wake-word "Hey Sory" (không gửi lên server)
        Listening,      // đang mở cửa sổ thu lệnh (có VAD)
        Recording,      // đang phát hiện giọng nói và gửi lên server
        Thinking,       // đã gửi xong, chờ server (STT + LLM + TTS)
        Speaking        // đang phát TTS
    };
    Q_ENUM(State)

    explicit AIAssistantController(QObject *parent = nullptr);
    ~AIAssistantController() override;

    State   state() const { return m_state; }
    QString stateName() const;
    bool    connected() const;
    bool    listening() const { return m_wantListening; }
    bool    wakeWordEnabled() const { return m_wakeWordEnabled; }
    bool    wakeWordReady() const { return m_wakeWordReady; }
    QString mode() const { return m_mode; }
    QString lastReply() const { return m_lastReply; }
    QString errorMessage() const { return m_error; }
    qreal   level() const { return m_level; }
    QUrl    serverUrl() const;
    void    setServerUrl(const QUrl &url);
    void    setServerConfig(ServerConfig *config);
    void    setLanguageManager(LanguageManager *lm);
    void    setThemeManager(ThemeManager *tm);
    void    setNavigationState(NavigationState *nav);
    void    sendAlert(const QString &kind, int value, const QString &lang);

    // Gửi trạng thái nhạc lên server qua C++ (tránh gọi mạng trực tiếp từ QML)
    Q_INVOKABLE void pushMusicState(const QVariantMap &state);
    Q_INVOKABLE void toggleWakeWord();
    Q_INVOKABLE void triggerVoiceCommand();  // Tap-to-Talk toàn cục (1 chạm)

    // Tinh chỉnh VAD (RMS chuẩn hoá 0..1)
    Q_INVOKABLE void setVadThreshold(qreal rms) { m_vadThreshold = rms; }
    Q_INVOKABLE void setInputGain(qreal gain) { m_inputGain = gain; }

public slots:
    void connectToServer();
    void disconnectFromServer();
    void startListening();
    void stopListening();
    void toggleListening();
    void setWakeWordEnabled(bool enabled);
    void pressToTalk();      // nhấn giữ: bắt đầu ghi, bỏ qua VAD
    void releaseToTalk();    // nhả: kết thúc và gửi
    void setMusicPlaying(bool playing);

signals:
    void stateChanged();
    void connectedChanged();
    void listeningChanged();
    void wakeWordEnabledChanged();
    void wakeWordReadyChanged();
    void voiceSessionStarted();
    void voiceSessionEnded();
    void modeChanged();
    void lastReplyChanged();
    void errorMessageChanged();
    void levelChanged();
    void serverUrlChanged();
    void musicCommand(const QVariantMap &cmd);

private slots:
    void onClientConnectedChanged(bool connected);
    void onMicReadyRead();
    void onTtsText(const QString &text);
    void onAudioReceived(const QByteArray &pcm);
    void onReplyFinished();
    void onServerMode(const QString &mode);
    void onClientError(const QString &msg);
    void onThinkingTimeout();
    void pumpPlayback();
    void onTailFinished();
    void onMusicCommand(const QVariantMap &cmd);
    void flushMusicCommands();
    void onControlMessage(const QJsonObject &o);
    void onWakePingTimer();
    void onWakeDatagram();
    void onWakeSettleTimeout();
    void onListenTimeout();
    void onAudioInputsChanged();

private:
    bool useWakeWord() const { return m_wakeWordEnabled && m_wakeWordReady; }
    void setState(State s);
    void setError(const QString &msg);
    void setWakeWordReady(bool ready);
    void sendWakeReset();
    void beginVoiceSession();
    void endVoiceSession();
    void activateFromWakeWord(bool fromTap);
    void playChime();
    void updateIdleState();
    bool startMic();
    void stopMic();
    void processFrame(const QByteArray &frame);
    void beginUtterance();
    void endUtterance();
    void resetVad();
    void ensureSink();
    void finishPlayback();
    void abortPlayback();
    QByteArray preprocessFrame(QByteArray frame);

    bool  m_manual = false;         // đang ghi thủ công (push-to-talk)
    bool  m_musicPlaying = false;
    qreal m_musicFloor   = 0.0;     // mức nhạc lọt vào mic (trung bình trượt)
    int   m_musicWarmup  = 0;       // số frame đầu chỉ học mức nhạc, chưa cho kích hoạt

    // Wake-word & voice session
    bool  m_wakeWordEnabled = true;
    bool  m_wakeWordReady   = false;
    bool  m_voiceSessionActive = false;
    bool  m_pausedMusicHint    = false;
    bool  m_settling           = false;
    bool  m_usingAecMic        = false;
    quint16 m_wakePort         = 18765;
    QUdpSocket m_wakeSock;
    QElapsedTimer m_lastWakePong;
    QTimer m_wakePingTimer;
    QTimer m_wakeSettleTimer;
    QTimer m_listenTimeoutTimer;
    QTimer m_audioHotplugTimer;
    QMediaDevices m_mediaDevices;

    AIWebSocketClient *m_client = nullptr;
    ServerConfig *m_config = nullptr;
    NavigationState *m_nav = nullptr;
    QNetworkAccessManager m_nam;
    QVariantList m_pendingMusic;

    // State
    State   m_state = Disconnected;
    QString m_mode = QStringLiteral("normal");
    QString m_lastReply;
    QString m_error;
    qreal   m_level = 0.0;
    bool    m_wantListening = true;
    bool    m_autoListenWhileMusic = false;

    // Mic + VAD
    QAudioFormat m_format;
    std::unique_ptr<QAudioSource> m_source;
    QIODevice  *m_micIo = nullptr;
    QByteArray  m_micBuf;
    QList<QByteArray> m_preroll;
    qreal m_vadThreshold = 0.015;  // sàn tối thiểu
    qreal m_noiseFloor   = 0.005;  // tự thích nghi
    int   m_voiceRun     = 0;
    int   m_hangover     = 0;
    int   m_utterFrames  = 0;
    int   m_calibFrames  = 0;
    qreal m_recMinRms    = 1.0;

    // 2nd-order Butterworth 80 Hz high-pass filter state (cắt nhiễu nền 11 Hz/50 Hz, giữ nguyên giọng nói)
    double m_hpX1 = 0.0;
    double m_hpX2 = 0.0;
    double m_hpY1 = 0.0;
    double m_hpY2 = 0.0;

    qreal m_inputGain = 8.0; // chỉnh gain khi không qua PipeWire AEC
    int   m_dbgFrames = 0;

    // Playback
    std::unique_ptr<QAudioSink> m_sink;
    QIODevice  *m_sinkIo = nullptr;
    QByteArray  m_playQueue;
    qint64      m_playTotalBytes = 0;
    bool        m_replyEnded = false;
    QElapsedTimer m_lastWrite;
    QTimer      m_pumpTimer;
    QTimer      m_thinkingTimer;
    QTimer      m_tailTimer;
};
