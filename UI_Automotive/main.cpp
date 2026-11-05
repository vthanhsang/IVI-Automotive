#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "languages/LanguageManager.h"
#include "theme/ThemeManager.h"
// #include "display/DisplayController.h"
#include "sysmonitor/SystemMonitor.h"
#include "controllers/MusicController.h"
#include "controllers/WeatherController.h"
#include "controllers/AIAssistantController.h"

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);

    AIAssistantController aiAssistant;
    aiAssistant.setServerUrl(QUrl("ws://192.168.1.212:8000/ws/audio"));  // IP máy chạy server
    aiAssistant.connectToServer();
    // Language Manager
    LanguageManager languageManager;

    //theme manager
    ThemeManager themeManager;

    //backlight
    // DisplayController displayController;

    //monitor
    SystemMonitor systemMonitor;

    //music
    MusicController musicController;

    WeatherController weatherController;

//    QtWebEngine::initialize();

    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("aiAssistant", &aiAssistant);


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

    // engine.rootContext()->setContextProperty(
    //     "displayController",
    //     &displayController
    //     );

    engine.rootContext()->setContextProperty(
        "systemMonitor",
        &systemMonitor
        );

    engine.rootContext()->setContextProperty("musicController", &musicController);
    engine.rootContext()->setContextProperty(
        "weatherController",
        &weatherController
        );


    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
