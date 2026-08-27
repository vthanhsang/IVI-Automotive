#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "languages/LanguageManager.h"
#include "theme/ThemeManager.h"
//#include <qtwebengineglobal.h>

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);

    // Language Manager
    LanguageManager languageManager;

    //theme manager
    ThemeManager themeManager;

//    QtWebEngine::initialize();

    QQmlApplicationEngine engine;

    // Đăng ký Theme.qml là singleton với tên "Theme"
    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/Theme.qml")),
        "theme", 1, 0, "Theme"
    );

    engine.rootContext()->setContextProperty(
        "languageManager",
        &languageManager
    );

    engine.rootContext()->setContextProperty(
        "themeManager",
        &themeManager
    );

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
