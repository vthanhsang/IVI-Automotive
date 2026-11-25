#include "CanManager.h"
#include <QSocketNotifier>
#include <QDebug>

#include <linux/can.h>
#include <linux/can/raw.h>
#include <net/if.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <fcntl.h>
#include <unistd.h>
#include <cerrno>
#include <cstring>

CanManager::CanManager(QObject *parent) : QObject(parent)
{
    m_retry.setInterval(2000);
    connect(&m_retry, &QTimer::timeout, this, &CanManager::tryOpen);
}

CanManager::~CanManager() { closeSocket(); }

void CanManager::start(const QString &ifaceName)
{
    m_iface = ifaceName;
    tryOpen();
    m_retry.start();            // tự reconnect nếu can0 chưa up / bị rút
}

void CanManager::tryOpen()
{
    if (m_fd >= 0) return;

    int fd = ::socket(PF_CAN, SOCK_RAW, CAN_RAW);
    if (fd < 0) return;

    struct ifreq ifr {};
    std::strncpy(ifr.ifr_name, m_iface.toLocal8Bit().constData(), IFNAMSIZ - 1);
    if (::ioctl(fd, SIOCGIFINDEX, &ifr) < 0) { ::close(fd); return; }

    struct sockaddr_can addr {};
    addr.can_family  = AF_CAN;
    addr.can_ifindex = ifr.ifr_ifindex;
    if (::bind(fd, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)) < 0) {
        ::close(fd);
        return;
    }
    ::fcntl(fd, F_SETFL, ::fcntl(fd, F_GETFL) | O_NONBLOCK);

    m_fd = fd;
    m_notifier = new QSocketNotifier(m_fd, QSocketNotifier::Read, this);
    connect(m_notifier, &QSocketNotifier::activated, this, &CanManager::onReadable);
    qInfo() << "[CAN] opened" << m_iface;
    emit connectedChanged();
}

void CanManager::closeSocket()
{
    if (m_notifier) { m_notifier->setEnabled(false); m_notifier->deleteLater(); m_notifier = nullptr; }
    if (m_fd >= 0) { ::close(m_fd); m_fd = -1; emit connectedChanged(); }
}

void CanManager::onReadable()
{
    struct can_frame f;
    for (;;) {
        ssize_t n = ::read(m_fd, &f, sizeof(f));
        if (n == static_cast<ssize_t>(sizeof(f))) {
            if (f.can_id & (CAN_ERR_FLAG | CAN_RTR_FLAG)) continue;
            emit frameReceived(f.can_id & CAN_EFF_MASK,
                               QByteArray(reinterpret_cast<const char *>(f.data), f.can_dlc));
        } else {
            if (n < 0 && errno != EAGAIN && errno != EWOULDBLOCK) {
                qWarning() << "[CAN] read error" << std::strerror(errno);
                closeSocket();
            }
            break;
        }
    }
}

bool CanManager::send(quint32 id, const QByteArray &data)
{
    if (m_fd < 0 || data.size() > 8) return false;
    struct can_frame f {};
    f.can_id  = id;
    f.can_dlc = static_cast<__u8>(data.size());
    std::memcpy(f.data, data.constData(), data.size());
    return ::write(m_fd, &f, sizeof(f)) == static_cast<ssize_t>(sizeof(f));
}