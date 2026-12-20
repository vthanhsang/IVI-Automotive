#include "AIWebSocketClient.h"
#include "VehicleController.h"

#include <QJsonDocument>
#include <QJsonObject>
#include <QDebug>
#include <algorithm>
#include <array>

namespace {
constexpr std::array<int, 4> kReconnectBackoffMs = {1000, 2000, 5000, 10000};
}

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

void AIWebSocketClient::setAutoReconnect(bool enable)
{
    m_autoReconnect = enable;
    if (!enable)
        m_reconnectTimer.stop();
}

// ── Vehicle (điều khiển đèn + cửa qua CAN, Body ECU) ──────────────
void AIWebSocketClient::setVehicle(VehicleController *v)
{
    if (m_vehicle == v)
        return;
    if (m_vehicle)
        m_vehicle->disconnect(this);

    m_vehicle = v;
    if (!m_vehicle)
        return;

    m_lastLed        = m_vehicle->ledOn();
    m_lastOnline     = m_vehicle->bodyOnline();
    m_lastDoorOpen   = m_vehicle->doorOpen();
    m_lastBodyOnline = m_vehicle->bodyOnline();

    // Body ECU online đổi → báo cả đèn lẫn cửa
    connect(m_vehicle, &VehicleController::bodyOnlineChanged, this, [this] {
        sendVehicleState();
        sendDoorState();
    });

    // changed bắn rất thường xuyên (speed, nhiệt độ...) → chỉ báo khi LED / cửa đổi
    connect(m_vehicle, &VehicleController::changed, this, [this] {
        if (!m_vehicle)
            return;
        if (m_vehicle->ledOn() != m_lastLed)
            sendVehicleState();
        if (m_vehicle->doorOpen() != m_lastDoorOpen)
            sendDoorState();
    });

    if (m_connected) {
        sendVehicleState();
        sendDoorState();
    }
}

void AIWebSocketClient::sendVehicleState()
{
    if (!m_vehicle)
        return;
    m_lastLed    = m_vehicle->ledOn();
    m_lastOnline = m_vehicle->bodyOnline();   // đèn nằm trên Body ECU
    sendJson({
        {QStringLiteral("type"),   QStringLiteral("vehicle_state")},
        {QStringLiteral("led"),    m_lastLed},
        {QStringLiteral("online"), m_lastOnline},
        });
}

void AIWebSocketClient::sendDoorState()
{
    if (!m_vehicle)
        return;
    m_lastDoorOpen   = m_vehicle->doorOpen();
    m_lastBodyOnline = m_vehicle->bodyOnline();
    sendJson({
        {QStringLiteral("type"),   QStringLiteral("door_state")},
        {QStringLiteral("open"),   m_lastDoorOpen},
        {QStringLiteral("online"), m_lastBodyOnline},
        });
}

void AIWebSocketClient::handleVehicleCommand(const QJsonObject &obj)
{
    bool ok = false;
    const QString device = obj.value(QStringLiteral("device")).toString();
    const QString state  = obj.value(QStringLiteral("state")).toString();

    if (m_vehicle && device == QLatin1String("light")
        && (state == QLatin1String("on") || state == QLatin1String("off"))) {
        // setLed trả false nếu Body ECU chưa online hoặc gửi frame thất bại
        ok = m_vehicle->setLed(state == QLatin1String("on"));
    } else {
        qWarning() << "[AI-WS] Bad vehicle_cmd:" << obj;
    }

    qInfo() << "[AI-WS] vehicle_cmd" << device << state << "->" << (ok ? "OK" : "FAIL");

    sendJson({
        {QStringLiteral("type"), QStringLiteral("vehicle_ack")},
        {QStringLiteral("id"),   obj.value(QStringLiteral("id"))},
        {QStringLiteral("ok"),   ok},
        });
}

void AIWebSocketClient::handleDoorCommand(const QJsonObject &obj)
{
    const QJsonValue openVal = obj.value(QStringLiteral("open"));
    const bool open = openVal.toBool();

    bool    ok = false;
    QString reason;

    if (!m_vehicle || !openVal.isBool()) {
        reason = QStringLiteral("send_failed");
    } else if (!m_vehicle->bodyOnline()) {
        reason = QStringLiteral("offline");
    } else if (open && m_vehicle->speed() > 0) {
        // Interlock: không mở cửa khi xe đang chạy (đóng cửa thì luôn cho phép)
        reason = QStringLiteral("moving");
    } else if (!m_vehicle->setDoor(open)) {
        reason = QStringLiteral("send_failed");
    } else {
        ok = true;
    }

    qInfo() << "[AI-WS] door_cmd open=" << open << "->"
            << (ok ? "OK" : reason);

    QJsonObject ack{
        {QStringLiteral("type"), QStringLiteral("door_ack")},
        {QStringLiteral("id"),   obj.value(QStringLiteral("id"))},
        {QStringLiteral("ok"),   ok},
        {QStringLiteral("open"), m_vehicle ? m_vehicle->doorOpen() : false},
        };
    if (!ok)
        ack.insert(QStringLiteral("reason"), reason);
    sendJson(ack);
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
    m_reopenOnDisconnect = false;
    m_reconnectTimer.stop();
    m_socket.close();
}

void AIWebSocketClient::reconnectNow()
{
    m_userClosed = false;
    m_backoffStep = 0;
    m_reconnectTimer.stop();

    if (m_socket.state() != QAbstractSocket::UnconnectedState) {
        m_reopenOnDisconnect = true;
        m_socket.abort();
    } else {
        open();
    }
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
    m_backoffStep = 0;
    m_reopenOnDisconnect = false;
    m_reconnectTimer.stop();
    emit connectedChanged(true);

    // Session mới ở server chưa biết trạng thái đèn / cửa → báo ngay
    sendVehicleState();
    sendDoorState();
}

void AIWebSocketClient::onDisconnected()
{
    qInfo() << "[AI-WS] Disconnected";
    if (m_connected) {
        m_connected = false;
        emit connectedChanged(false);
    }
    if (m_reopenOnDisconnect) {
        m_reopenOnDisconnect = false;
        QTimer::singleShot(0, this, &AIWebSocketClient::open);
        return;
    }
    scheduleReconnect();
}

void AIWebSocketClient::onSocketError()
{
    emit errorOccurred(m_socket.errorString());
    if (m_reopenOnDisconnect || m_userClosed)
        return;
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
    const int idx = std::min(m_backoffStep, static_cast<int>(kReconnectBackoffMs.size()) - 1);
    const int delayMs = kReconnectBackoffMs[static_cast<std::size_t>(idx)];
    if (m_backoffStep < static_cast<int>(kReconnectBackoffMs.size()) - 1)
        ++m_backoffStep;
    qInfo() << "[AI-WS] Reconnecting in" << delayMs << "ms";
    m_reconnectTimer.start(delayMs);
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
    } else if (type == QLatin1String("vehicle_cmd")) {
        handleVehicleCommand(obj);
    } else if (type == QLatin1String("door_cmd")) {
        handleDoorCommand(obj);
    } else if (type.startsWith(QLatin1String("nav_"))) {
        emit controlMessage(obj);
    } else if (type == QLatin1String("stt_text")) {
        // server gửi cho UI hiện câu người dùng nói; chưa dùng thì bỏ qua, khỏi cảnh báo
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

void AIWebSocketClient::sendJson(const QJsonObject &obj)
{
    if (m_socket.state() != QAbstractSocket::ConnectedState)
        return;
    m_socket.sendTextMessage(
        QString::fromUtf8(QJsonDocument(obj).toJson(QJsonDocument::Compact)));
}
void AIWebSocketClient::sendAlert(const QString &kind, int value, const QString &lang)
{
    sendJson({
        {QStringLiteral("type"),  QStringLiteral("vehicle_alert")},
        {QStringLiteral("kind"),  kind},
        {QStringLiteral("value"), value},
        {QStringLiteral("lang"),  lang},
        });
}