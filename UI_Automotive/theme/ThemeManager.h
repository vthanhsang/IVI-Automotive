#ifndef THEMEMANAGER_H
#define THEMEMANAGER_H

#include <QObject>
#include <QString>

class ThemeManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString mode READ mode NOTIFY modeChanged)

public:
    explicit ThemeManager(QObject *parent = nullptr);

    QString mode() const;

    Q_INVOKABLE void setMode(const QString &mode);

signals:
    void modeChanged();

private:
    QString m_mode;
};

#endif
