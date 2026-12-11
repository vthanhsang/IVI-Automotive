#include "VehicleController.h"
#include "CanManager.h"

namespace {
// ECU 1 - Powertrain
constexpr quint32 ID_POT         = 0x101;  // [0..1]=raw LE, [2]=percent
constexpr quint32 ID_CLIMATE     = 0x102;  // [0]=temp, [1]=hum, [2]=status (0=OK)
constexpr quint32 ID_SPEED       = 0x103;

// ECU 2 - Body Control
constexpr quint32 ID_BODY_CMD    = 0x210;  // TX: [0]=door, [1]=light (0/1, 0xFF = no change)
constexpr quint32 ID_BODY_STATUS = 0x211;  // RX: [0]=door, [1]=light, [2]=door angle 0..180
constexpr quint8  BODY_NO_CHANGE = 0xFF;

constexpr int DHT_FAIL_LIMIT   = 5;     // lỗi liên tiếp >= 5 lần (~5 s) mới coi là mất cảm biến
constexpr int OFFLINE_MS       = 1500;
constexpr int CMD_HOLDOFF_MS   = 400;   // bỏ qua status ngay sau lệnh (status chu kỳ 100 ms, ECU chạy 10 ms)
}

VehicleController::VehicleController(CanManager *can, QObject *parent)
    : QObject(parent), m_can(can)
{
    connect(m_can, &CanManager::frameReceived, this, &VehicleController::onFrame);
    m_watchdog.setInterval(500);
    connect(&m_watchdog, &QTimer::timeout, this, &VehicleController::checkTimeout);
    m_watchdog.start();
}

void VehicleController::onFrame(quint32 id, const QByteArray &d)
{
    bool dirty = false;
    auto upd = [&](auto &field, auto val) { if (field != val) { field = val; dirty = true; } };

    // ── Body ECU status: xử lý riêng, không ảnh hưởng online của ECU 1
    if (id == ID_BODY_STATUS) {
        if (d.size() < 3) return;

        if (!m_lastDoorCmd.isValid() || m_lastDoorCmd.elapsed() > CMD_HOLDOFF_MS)
            upd(m_doorOpen, quint8(d[0]) != 0);
        if (!m_lastLightCmd.isValid() || m_lastLightCmd.elapsed() > CMD_HOLDOFF_MS)
            upd(m_led, quint8(d[1]) != 0);
        upd(m_doorAngle, qBound(0, int(quint8(d[2])), 180));

        m_lastBodyRx.restart();
        setBodyOnline(true);
        if (dirty) emit changed();
        return;
    }

    // ── ECU 1 signals
    if (id == ID_POT && d.size() >= 3) {
        upd(m_potRaw, int(quint8(d[0])) | (int(quint8(d[1])) << 8));
        upd(m_potPct, qBound(0, int(quint8(d[2])), 100));
    } else if (id == ID_SPEED && d.size() >= 3) {
        upd(m_speed,    qBound(0, int(quint8(d[0])), 180));
        upd(m_speedRaw, int(quint8(d[1])) | (int(quint8(d[2])) << 8));
    } else if (id == ID_CLIMATE && d.size() >= 3) {
        // Khi status != 0, ECU giữ giá trị tốt gần nhất -> vẫn cập nhật bình thường
        upd(m_temp, int(quint8(d[0])));
        upd(m_hum,  int(quint8(d[1])));
        m_dhtFailStreak = (quint8(d[2]) == 0) ? 0 : m_dhtFailStreak + 1;
        upd(m_climateValid, m_dhtFailStreak < DHT_FAIL_LIMIT);
    } else {
        return;
    }

    m_lastRx.restart();
    setOnline(true);
    if (dirty) emit changed();
}

void VehicleController::checkTimeout()
{
    bool dirty = false;

    if (m_online && (!m_lastRx.isValid() || m_lastRx.elapsed() > OFFLINE_MS)) {
        setOnline(false);
        m_speed = 0;
        dirty = true;
    }
    if (m_bodyOnline && (!m_lastBodyRx.isValid() || m_lastBodyRx.elapsed() > OFFLINE_MS)) {
        setBodyOnline(false);
        dirty = true;
    }
    if (dirty) emit changed();
}

void VehicleController::setOnline(bool v)
{
    if (m_online == v) return;
    m_online = v;
    emit onlineChanged();
}

void VehicleController::setBodyOnline(bool v)
{
    if (m_bodyOnline == v) return;
    m_bodyOnline = v;
    emit bodyOnlineChanged();
}

bool VehicleController::sendBodyCmd(quint8 door, quint8 light)
{
    // SocketCAN send vẫn "thành công" khi ECU không có mặt, nên kiểm tra thêm bodyOnline
    if (!m_bodyOnline) return false;
    QByteArray payload(2, char(0));
    payload[0] = char(door);
    payload[1] = char(light);
    return m_can->send(ID_BODY_CMD, payload);
}

bool VehicleController::setLed(bool on)
{
    if (!sendBodyCmd(BODY_NO_CHANGE, on ? 1 : 0)) return false;
    m_led = on;                    // optimistic, ECU sẽ xác nhận lại qua 0x211
    m_lastLightCmd.restart();
    emit changed();
    return true;
}

bool VehicleController::setDoor(bool open)
{
    if (!sendBodyCmd(open ? 1 : 0, BODY_NO_CHANGE)) return false;
    m_doorOpen = open;
    m_lastDoorCmd.restart();
    emit changed();
    return true;
}