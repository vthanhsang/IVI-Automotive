#ifndef SYSTEMMONITOR_H
#define SYSTEMMONITOR_H

#include <QObject>
#include <QTimer>

class SystemMonitor : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double cpuTemperature
                   READ cpuTemperature
                       NOTIFY cpuTemperatureChanged)

public:
    explicit SystemMonitor(QObject *parent = nullptr);

    double cpuTemperature() const;

signals:
    void cpuTemperatureChanged();

private slots:
    void updateCpuTemperature();

private:
    double m_cpuTemperature;
    QTimer *m_timer;
};

#endif // SYSTEMMONITOR_H