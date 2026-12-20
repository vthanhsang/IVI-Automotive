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
#include "controllers/ServerConfig.h"
#include "controllers/PhotonGeocoder.h"
#include "controllers/NavigationState.h"
#include "controllers/CanManager.h"
#include "controllers/VehicleController.h"
#include "ota/OtaUpdater.h"
#include "controllers/OverspeedMonitor.h"
int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);

    // navigation guidance (NavigationPage ghi, HomePage đọc, AI điều khiển bằng giọng nói)
    NavigationState navigationState;



    ServerConfig &serverConfig = ServerConfig::instance();

    LanguageManager languageManager;
    ThemeManager themeManager;

    AIAssistantController aiAssistant;
    aiAssistant.setNavigationState(&navigationState);                 // ← nối AI ↔ navigation
    aiAssistant.setServerConfig(&serverConfig);
    aiAssistant.setLanguageManager(&languageManager);
    aiAssistant.setThemeManager(&themeManager);
    aiAssistant.connectToServer();

    CanManager canManager;
    VehicleController vehicleController(&canManager);
    OverspeedMonitor overspeed(&vehicleController);
    QObject::connect(&overspeed, &OverspeedMonitor::alert, &aiAssistant,
                     [&](const QString &kind, int value) {
                         aiAssistant.sendAlert(kind, value, languageManager.currentLanguage());
                     });

    SystemMonitor systemMonitor;
    MusicController musicController;
    WeatherController weatherController;
    OtaUpdater ota;
    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("serverConfig", &serverConfig);
    engine.rootContext()->setContextProperty("aiAssistant", &aiAssistant);
    engine.rootContext()->setContextProperty("vehicleController", &vehicleController);
    engine.rootContext()->setContextProperty("navigationState", &navigationState);   // đăng ký 1 lần
    engine.rootContext()->setContextProperty("overspeed", &overspeed);

    canManager.start("can0");

    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/Theme.qml")),
        "theme", 1, 0, "Theme");
    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/DisplaySettings.qml")),
        "theme", 1, 0, "DisplaySettings");

    engine.rootContext()->setContextProperty("languageManager", &languageManager);
    engine.rootContext()->setContextProperty("themeManager", &themeManager);
    QObject::connect(&languageManager, &LanguageManager::languageChanged,
                     &engine, &QQmlApplicationEngine::retranslate);

    qmlRegisterType<PhotonGeocoder>("IVI.Services", 1, 0, "PhotonGeocoder");

    engine.rootContext()->setContextProperty("systemMonitor", &systemMonitor);
    engine.rootContext()->setContextProperty("musicController", &musicController);
    engine.rootContext()->setContextProperty("weatherController", &weatherController);
    qmlRegisterUncreatableType<OtaUpdater>("ota", 1, 0, "OtaUpdater", "enum only");
    engine.rootContext()->setContextProperty("ota", &ota);

#if defined(Q_PROCESSOR_ARM)
    const bool defaultFullscreen = true;
#else
    const bool defaultFullscreen = false;
#endif
    const bool isFullscreen = qEnvironmentVariableIsSet("IVI_FULLSCREEN")
                                  ? (qEnvironmentVariableIntValue("IVI_FULLSCREEN") != 0)
                                  : defaultFullscreen;
    engine.rootContext()->setContextProperty("isFullscreen", isFullscreen);

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}