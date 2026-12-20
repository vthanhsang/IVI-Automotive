#pragma once

#include <QObject>
#include <QPointer>
#include <QTimer>
#include <QUrl>
#include <QWebSocket>
#include <QVariantMap>
#include <QJsonObject>

class VehicleController;
class LanguageManager;
class ThemeManager;

// Lớp bọc QWebSocket: auto-reconnect, parse protocol của server /ws/audio.
class AIWebSocketClient : public QObject
{
    Q_OBJECT
public:
    explicit AIWebSocketClient(QObject *parent = nullptr);

    void setUrl(const QUrl &url) { m_url = url; }
    QUrl url() const { return m_url; }
    bool isConnected() const { return m_connected; }

    void setAutoReconnect(bool enable);
    void sendJson(const QJsonObject &obj);

    // Nối VehicleController để điều khiển đèn qua CAN theo lệnh giọng nói
    void setVehicle(VehicleController *v);
    void setLanguageManager(LanguageManager *lm);
    void setThemeManager(ThemeManager *tm);
    void sendAlert(const QString &kind, int value, const QString &lang);

public slots:
    void open();
    void close();
    void reconnectNow();
    void sendAudio(const QByteArray &pcmInt16);   // chỉ gửi binary

signals:
    void connectedChanged(bool connected);
    void modeChanged(const QString &mode);
    void ttsText(const QString &text);
    void audioReceived(const QByteArray &pcm);    // chunk PCM từ TTS
    void replyFinished();                         // binary rỗng từ server
    void errorOccurred(const QString &message);
    void musicCommand(const QVariantMap &cmd);
    void controlMessage(const QJsonObject &obj);

private slots:
    void onConnected();
    void onDisconnected();
    void onTextMessage(const QString &message);
    void onBinaryMessage(const QByteArray &data);
    void onSocketError();

private:
    void scheduleReconnect();
    void sendVehicleState();
    void sendDoorState();
    void sendUiState();
    void handleDoorCommand(const QJsonObject &obj);
    void handleVehicleCommand(const QJsonObject &obj);
    void handleUiCommand(const QJsonObject &obj);

    QWebSocket m_socket;
    QUrl       m_url;
    QTimer     m_reconnectTimer;
    bool       m_connected          = false;
    bool       m_userClosed         = false;
    bool       m_autoReconnect      = true;
    bool       m_reopenOnDisconnect = false;
    int        m_backoffStep        = 0;

    QPointer<VehicleController> m_vehicle;
    QPointer<LanguageManager>   m_language;
    QPointer<ThemeManager>      m_theme;
    bool       m_lastLed       = false;
    bool       m_lastOnline    = false;

    bool m_lastDoorOpen   = false;
    bool m_lastBodyOnline = false;
};