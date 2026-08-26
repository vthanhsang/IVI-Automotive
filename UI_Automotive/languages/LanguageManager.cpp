#include "LanguageManager.h"

#include <QCoreApplication>
#include <QSettings>

LanguageManager::LanguageManager(QObject *parent)
    : QObject(parent)
{
    QSettings settings;

    QString language =
        settings.value("language", "en").toString();

    // Đảm bảo setLanguage() luôn load translator
    // ngay lần khởi tạo LanguageManager.
    m_currentLanguage.clear();

    setLanguage(language);
}

void LanguageManager::setLanguage(const QString &language)
{
    // Nếu đang dùng đúng ngôn ngữ hiện tại thì không cần load lại.
    if (language == m_currentLanguage)
        return;

    // Gỡ translator hiện tại trước khi load translator mới.
    QCoreApplication::removeTranslator(&m_translator);

    QString file;

    if (language == "vi") {
        file = ":/translations/app_vi.qm";
    } else {
        file = ":/translations/app_en.qm";
    }

    // Load translator mới.
    if (m_translator.load(file)) {

        // Cài translator vào ứng dụng.
        QCoreApplication::installTranslator(&m_translator);

        // Lưu ngôn ngữ hiện tại.
        m_currentLanguage = language;

        // Lưu vào QSettings để lần sau mở app vẫn giữ ngôn ngữ.
        QSettings settings;
        settings.setValue("language", language);

        // Thông báo cho QML rằng ngôn ngữ đã thay đổi.
        emit languageChanged();
    }
}

QString LanguageManager::currentLanguage() const
{
    return m_currentLanguage;
}
