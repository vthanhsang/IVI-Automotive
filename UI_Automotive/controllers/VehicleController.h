#pragma once
#include <QObject>
#include <QTimer>
#include <QElapsedTimer>

class CanManager;

class VehicleController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int  speed        READ speed        NOTIFY changed)   // 0..180 km/h (CAN 0x103)
    Q_PROPERTY(int  speedRaw     READ speedRaw     NOTIFY changed)   // ADC raw 0..4095
    Q_PROPERTY(int  temperature  READ temperature  NOTIFY changed)
    Q_PROPERTY(int  humidity     READ humidity     NOTIFY changed)
    Q_PROPERTY(bool climateValid READ climateValid NOTIFY changed)
    Q_PROPERTY(int  potPercent   READ potPercent   NOTIFY changed)
    Q_PROPERTY(int  potRaw       READ potRaw       NOTIFY changed)
    Q_PROPERTY(bool ledOn        READ ledOn        NOTIFY changed)
    Q_PROPERTY(bool online       READ online       NOTIFY onlineChanged)
public:
    explicit VehicleController(CanManager *can, QObject *parent = nullptr);

    int  speed() const        { return m_speed; }
    int  speedRaw() const     { return m_speedRaw; }
    int  temperature() const  { return m_temp; }
    int  humidity() const     { return m_hum; }
    bool climateValid() const { return m_climateValid; }
    int  potPercent() const   { return m_potPct; }
    int  potRaw() const       { return m_potRaw; }
    bool ledOn() const       { return m_led; }
    bool online() const       { return m_online; }

    Q_INVOKABLE void setLed(bool on);

signals:
    void changed();
    void onlineChanged();

private slots:
    void onFrame(quint32 id, const QByteArray &d);
    void checkTimeout();

private:
    void setOnline(bool v);

    CanManager *m_can;
    int  m_speed = 0, m_speedRaw = 0;
    int  m_temp = 0, m_hum = 0, m_potRaw = 0, m_potPct = 0;
    int  m_dhtFailStreak = 0;
    bool m_climateValid = false;
    bool m_led = false;          // trạng thái đã gửi lệnh (ECU chưa phản hồi lại)
    bool m_online = false;
    QElapsedTimer m_lastRx;
    QTimer m_watchdog;
};