#include "SystemMonitor.h"

#include <QFile>
#include <QDebug>

SystemMonitor::SystemMonitor(QObject *parent)
    : QObject(parent),
    m_cpuTemperature(0.0),
    m_timer(new QTimer(this))
{
    connect(m_timer, &QTimer::timeout,
            this, &SystemMonitor::updateCpuTemperature);

    // Update immediately
    updateCpuTemperature();

    // Update every 1 second
    m_timer->start(1000);
}

double SystemMonitor::cpuTemperature() const
{
    return m_cpuTemperature;
}

void SystemMonitor::updateCpuTemperature()
{
    QFile file("/sys/class/thermal/thermal_zone0/temp");

    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qWarning() << "Cannot open CPU temperature file";
        return;
    }

    bool ok = false;

    double temperature =
        file.readAll().trimmed().toDouble(&ok) / 1000.0;

    file.close();

    if (!ok) {
        qWarning() << "Invalid CPU temperature";
        return;
    }

    if (!qFuzzyCompare(m_cpuTemperature, temperature)) {
        m_cpuTemperature = temperature;
        emit cpuTemperatureChanged();
    }
}