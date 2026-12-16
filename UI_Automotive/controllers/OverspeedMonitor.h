#pragma once
#include <QObject>
#include <QTimer>

class VehicleController;

class OverspeedMonitor : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int level READ level NOTIFY levelChanged)   // 0 bình thường, 1 sắp vượt, 2 vượt
    Q_PROPERTY(int limit READ limit CONSTANT)
public:
    explicit OverspeedMonitor(VehicleController *vehicle, QObject *parent = nullptr);

    int level() const { return m_level; }
    int limit() const { return LIMIT; }

signals:
    void levelChanged();
    void alert(const QString &kind, int value);   // "overspeed" | "battery"

private:
    static constexpr int LIMIT     = 120;    // > LIMIT: vượt tốc độ
    static constexpr int RESET     = 115;    // < RESET: reset đợt cảnh báo
    static constexpr int FIRST_MS  = 10000;
    static constexpr int REPEAT_MS = 30000;

    void update();
    void remind();
    void updateBattery();

    VehicleController *m_vehicle;
    QTimer m_timer;
    QTimer m_batTimer;       // chờ giá trị pin ổn định 2 s rồi mới báo
    int  m_batSaid = 0;      // mức đã báo: 0 chưa, 1 = 20 %, 2 = 10 %
    int  m_batPending = 0;
    int  m_level = 0;
    bool m_active = false;   // đang trong một đợt vượt tốc độ
};
