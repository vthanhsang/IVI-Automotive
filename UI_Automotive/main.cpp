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
#include "controllers/PhotonGeocoder.h"
#include "controllers/NavigationState.h"
#include "controllers/CanManager.h"
#include "controllers/VehicleController.h"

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

    CanManager canManager;
    VehicleController vehicleController(&canManager);

    //monitor
    SystemMonitor systemMonitor;

    //music
    MusicController musicController;

    WeatherController weatherController;

    //navigation guidance (NavigationPage ghi, HomePage đọc)
    NavigationState navigationState;


    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("aiAssistant", &aiAssistant);
    engine.rootContext()->setContextProperty("vehicleController", &vehicleController);
    canManager.start("can0");


    // Đăng ký Theme.qml là singleton với tên "Theme"
    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/Theme.qml")),
        "theme", 1, 0, "Theme"
        );
    // Đăng ký DisplaySettings.qml là singleton với tên "DisplaySettings"
    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/DisplaySettings.qml")),
        "theme", 1, 0, "DisplaySettings"
        );

    engine.rootContext()->setContextProperty(
        "languageManager",
        &languageManager
        );

    engine.rootContext()->setContextProperty(
        "themeManager",
        &themeManager
        );

    qmlRegisterType<PhotonGeocoder>("IVI.Services", 1, 0, "PhotonGeocoder");


    engine.rootContext()->setContextProperty(
        "systemMonitor",
        &systemMonitor
        );

    engine.rootContext()->setContextProperty("musicController", &musicController);
    engine.rootContext()->setContextProperty(
        "weatherController",
        &weatherController
        );

    engine.rootContext()->setContextProperty(
        "navigationState",
        &navigationState
        );


    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}