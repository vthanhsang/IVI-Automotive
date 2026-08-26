#ifndef LANGUAGEMANAGER_H
#define LANGUAGEMANAGER_H

#include <QObject>
#include <QTranslator>

class LanguageManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString currentLanguage
               READ currentLanguage
               NOTIFY languageChanged)

public:
    explicit LanguageManager(QObject *parent = nullptr);

    Q_INVOKABLE void setLanguage(const QString &language);

    QString currentLanguage() const;

signals:
    void languageChanged();

private:
    QTranslator m_translator;
    QString m_currentLanguage;
};

#endif // LANGUAGEMANAGER_H
