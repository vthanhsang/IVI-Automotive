#pragma once
#include <QObject>
#include <QByteArray>
#include <QTimer>

class QSocketNotifier;

class CanManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool connected READ connected NOTIFY connectedChanged)
public:
    explicit CanManager(QObject *parent = nullptr);
    ~CanManager() override;

    void start(const QString &ifaceName = QStringLiteral("can0"));
    bool connected() const { return m_fd >= 0; }
    bool send(quint32 id, const QByteArray &data);

signals:
    void frameReceived(quint32 id, const QByteArray &data);
    void connectedChanged();

private slots:
    void onReadable();
    void tryOpen();

private:
    void closeSocket();

    QString m_iface;
    int m_fd = -1;
    QSocketNotifier *m_notifier = nullptr;
    QTimer m_retry;
};