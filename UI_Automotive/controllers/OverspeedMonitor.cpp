#include "OverspeedMonitor.h"
#include "VehicleController.h"

OverspeedMonitor::OverspeedMonitor(VehicleController *vehicle, QObject *parent)
    : QObject(parent), m_vehicle(vehicle)
{
    m_timer.setSingleShot(true);
    connect(&m_timer, &QTimer::timeout, this, &OverspeedMonitor::remind);
    // Mất ECU thì VehicleController đặt speed = 0 và bắn changed -> tự reset
    connect(m_vehicle, &VehicleController::changed, this, &OverspeedMonitor::update);
    connect(m_vehicle, &VehicleController::changed, this, &OverspeedMonitor::updateBattery);

    m_batTimer.setSingleShot(true);
    m_batTimer.setInterval(2000);
    connect(&m_batTimer, &QTimer::timeout, this, [this] {
        m_batSaid = m_batPending;
        emit alert(QStringLiteral("battery"), m_vehicle->potPercent());
    });
}

void OverspeedMonitor::update()
{
    const int speed = m_vehicle->speed();
    const int level = speed > LIMIT ? 2 : speed >= RESET ? 1 : 0;

    if (level != m_level) {
        m_level = level;
        emit levelChanged();
    }

    if (speed < RESET) {
        m_active = false;
        m_timer.stop();
    } else if (speed > LIMIT && !m_active) {
        m_active = true;
        m_timer.start(FIRST_MS);
        emit alert(QStringLiteral("overspeed"), m_vehicle->speed());
    }
}

void OverspeedMonitor::remind()
{
    // Ở vùng 115–120 thì im lặng nhưng vẫn giữ nhịp, chưa reset
    if (m_vehicle->speed() > LIMIT)
        emit alert(QStringLiteral("overspeed"), m_vehicle->speed());
    m_timer.start(REPEAT_MS);
}

void OverspeedMonitor::updateBattery()
{
    if (!m_vehicle->online()) {
        m_batTimer.stop();
        return;
    }
    const int pct = m_vehicle->potPercent();

    // Trễ 5 % để giá trị dao động quanh ngưỡng không báo lặp
    if (pct > 25)
        m_batSaid = 0;
    else if (pct > 15 && m_batSaid == 2)
        m_batSaid = 1;

    const int level = pct <= 10 ? 2 : pct <= 20 ? 1 : 0;
    if (level <= m_batSaid) {
        m_batTimer.stop();
    } else if (!m_batTimer.isActive() || level != m_batPending) {
        m_batPending = level;
        m_batTimer.start();
    }
}
