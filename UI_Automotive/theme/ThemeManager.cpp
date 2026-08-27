#include "ThemeManager.h"

#include <QSettings>

ThemeManager::ThemeManager(QObject *parent)
    : QObject(parent)
{
    QSettings settings("YourCompany", "YourIVI");

    m_mode = settings.value(
        "theme/mode",
        "dark"
    ).toString();

    // Kiểm tra mode hợp lệ
    if (m_mode != "dark" &&
        m_mode != "light" &&
        m_mode != "auto") {
        m_mode = "dark";
    }
}

QString ThemeManager::mode() const
{
    return m_mode;
}

void ThemeManager::setMode(const QString &mode)
{
    if (mode != "dark" &&
        mode != "light" &&
        mode != "auto") {
        return;
    }

    if (m_mode == mode)
        return;

    m_mode = mode;

    QSettings settings("YourCompany", "YourIVI");

    settings.setValue(
        "theme/mode",
        m_mode
    );

    settings.sync();

    emit modeChanged();
}
