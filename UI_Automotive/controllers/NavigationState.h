#pragma once

#include <QObject>
#include <QString>

// Trạng thái dẫn đường dùng chung giữa các page (NavigationPage ghi, HomePage đọc).
// Đăng ký là context property "navigationState" (cùng chỗ với weatherController).
class NavigationState : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY changed)
    Q_PROPERTY(QString maneuverIcon READ maneuverIcon NOTIFY changed)
    Q_PROPERTY(QString maneuverLabel READ maneuverLabel NOTIFY changed)
    Q_PROPERTY(QString maneuverDistance READ maneuverDistance NOTIFY changed)
    Q_PROPERTY(QString remainingDistance READ remainingDistance NOTIFY changed)
    Q_PROPERTY(QString remainingTime READ remainingTime NOTIFY changed)

public:
    explicit NavigationState(QObject *parent = nullptr) : QObject(parent) {}

    bool active() const { return m_active; }
    QString maneuverIcon() const { return m_icon; }
    QString maneuverLabel() const { return m_label; }
    QString maneuverDistance() const { return m_distance; }
    QString remainingDistance() const { return m_remDistance; }
    QString remainingTime() const { return m_remTime; }

    // Chỉ emit khi có giá trị thật sự đổi (NavigationPage gọi mỗi frame)
    Q_INVOKABLE void setGuidance(bool active,
                                 const QString &icon,
                                 const QString &label,
                                 const QString &distance,
                                 const QString &remainingDistance,
                                 const QString &remainingTime);

    Q_INVOKABLE void reset();

signals:
    void changed();

private:
    bool m_active = false;
    QString m_icon;
    QString m_label;
    QString m_distance;
    QString m_remDistance;
    QString m_remTime;
};
