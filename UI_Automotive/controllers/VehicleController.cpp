#include "VehicleController.h"
#include "CanManager.h"

namespace {
constexpr quint32 ID_POT     = 0x101;  // [0..1]=raw LE, [2]=percent
constexpr quint32 ID_CLIMATE = 0x102;  // [0]=temp, [1]=hum, [2]=status (0=OK)
constexpr quint32 ID_SPEED   = 0x103;
constexpr quint32 ID_LED_CMD = 0x200;  // [0]=LED on/off
constexpr int     DHT_FAIL_LIMIT = 5;  // lỗi liên tiếp >= 5 lần (~5 s) mới coi là mất cảm biến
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
    if (m_online && (!m_lastRx.isValid() || m_lastRx.elapsed() > 1500))
        setOnline(false);
        m_speed = 0;
        emit changed();

}

void VehicleController::setOnline(bool v)
{
    if (m_online == v) return;
    m_online = v;
    emit onlineChanged();
}

void VehicleController::setLed(bool on)
{
    if (m_can->send(ID_LED_CMD, QByteArray(1, on ? 0x01 : 0x00))) {
        m_led = on;
        emit changed();
    }
}