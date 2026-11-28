#include "AIWebSocketClient.h"

#include <QJsonDocument>
#include <QJsonObject>
#include <QDebug>

AIWebSocketClient::AIWebSocketClient(QObject *parent)
    : QObject(parent)
{
    connect(&m_socket, &QWebSocket::connected,
            this, &AIWebSocketClient::onConnected);
    connect(&m_socket, &QWebSocket::disconnected,
            this, &AIWebSocketClient::onDisconnected);
    connect(&m_socket, &QWebSocket::textMessageReceived,
            this, &AIWebSocketClient::onTextMessage);
    connect(&m_socket, &QWebSocket::binaryMessageReceived,
            this, &AIWebSocketClient::onBinaryMessage);
    connect(&m_socket, &QWebSocket::errorOccurred,
            this, &AIWebSocketClient::onSocketError);

    m_reconnectTimer.setSingleShot(true);
    connect(&m_reconnectTimer, &QTimer::timeout, this, &AIWebSocketClient::open);
}

void AIWebSocketClient::setAutoReconnect(bool enable, int intervalMs)
{
    m_autoReconnect = enable;
    m_reconnectMs   = intervalMs;
    if (!enable)
        m_reconnectTimer.stop();
}

void AIWebSocketClient::open()
{
    m_userClosed = false;
    if (m_socket.state() != QAbstractSocket::UnconnectedState)
        return;
    if (!m_url.isValid() || m_url.isEmpty()) {
        emit errorOccurred(QStringLiteral("Server URL không hợp lệ"));
        return;
    }
    qInfo() << "[AI-WS] Connecting to" << m_url;
    m_socket.open(m_url);
}

void AIWebSocketClient::close()
{
    m_userClosed = true;
    m_reconnectTimer.stop();
    m_socket.close();
}

void AIWebSocketClient::sendAudio(const QByteArray &pcmInt16)
{
    // Server dùng receive_bytes(): CHỈ được gửi binary, và độ dài phải chẵn.
    if (!m_connected || pcmInt16.isEmpty() || (pcmInt16.size() % 2) != 0)
        return;
    m_socket.sendBinaryMessage(pcmInt16);
}

void AIWebSocketClient::onConnected()
{
    qInfo() << "[AI-WS] Connected";
    m_connected = true;
    m_reconnectTimer.stop();
    emit connectedChanged(true);
}

void AIWebSocketClient::onDisconnected()
{
    qInfo() << "[AI-WS] Disconnected";
    if (m_connected) {
        m_connected = false;
        emit connectedChanged(false);
    }
    scheduleReconnect();
}

void AIWebSocketClient::onSocketError()
{
    emit errorOccurred(m_socket.errorString());
    // Kết nối thất bại thì có thể không có tín hiệu disconnected
    if (m_socket.state() == QAbstractSocket::UnconnectedState) {
        if (m_connected) {
            m_connected = false;
            emit connectedChanged(false);
        }
        scheduleReconnect();
    }
}

void AIWebSocketClient::scheduleReconnect()
{
    if (m_userClosed || !m_autoReconnect || m_reconnectTimer.isActive())
        return;
    m_reconnectTimer.start(m_reconnectMs);
}

void AIWebSocketClient::onTextMessage(const QString &message)
{
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(message.toUtf8(), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        qWarning() << "[AI-WS] Bad JSON:" << message;
        return;
    }

    const QJsonObject obj = doc.object();
    const QString type = obj.value(QStringLiteral("type")).toString();

    if (type == QLatin1String("tts_text")) {
        emit ttsText(obj.value(QStringLiteral("data")).toString());
    } else if (type == QLatin1String("mode_change")) {
        emit modeChanged(obj.value(QStringLiteral("mode")).toString());
    } else if (type == QLatin1String("music_cmd")) {
        QVariantMap cmd = obj.toVariantMap();
        cmd.remove(QStringLiteral("type"));
        emit musicCommand(cmd);
    } else {
        qWarning() << "[AI-WS] Unknown message type:" << type;
    }
}

void AIWebSocketClient::onBinaryMessage(const QByteArray &data)
{
    // Binary rỗng = server báo hết lượt trả lời (_send_end)
    if (data.isEmpty())
        emit replyFinished();
    else
        emit audioReceived(data);
}