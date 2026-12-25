#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>
#include <QDir>
#include <QLocalServer>
#include <QLocalSocket>
#include <QStandardPaths>
#include <QThread>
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

    // Đảm bảo chỉ có MỘT tiến trình UI_Automotive chạy cùng lúc
    // (tránh phát nhạc chồng / giành mic / giành WebSocket khi mở đè bản cũ).
    const QString kInstanceServerName = QStringLiteral("ivi_automotive_single_instance");
    {
        QLocalSocket probe;
        probe.connectToServer(kInstanceServerName);
        if (probe.waitForConnected(250)) {
            qInfo() << "[APP] Existing instance detected, requesting it to quit...";
            probe.write("quit\n");
            probe.flush();
            probe.waitForBytesWritten(250);
            probe.disconnectFromServer();

            for (int i = 0; i < 15; ++i) {
                QThread::msleep(100);
                QLocalSocket check;
                check.connectToServer(kInstanceServerName);
                if (!check.waitForConnected(100))
                    break;
                check.disconnectFromServer();
            }
        }
    }
    QLocalServer::removeServer(kInstanceServerName);
    QLocalServer instanceServer;
    if (!instanceServer.listen(kInstanceServerName)) {
        qWarning() << "[APP] Failed to start single-instance server:"
                   << instanceServer.errorString();
    }
    QObject::connect(&instanceServer, &QLocalServer::newConnection, &app, [&instanceServer] {
        while (QLocalSocket *sock = instanceServer.nextPendingConnection()) {
            QObject::connect(sock, &QLocalSocket::readyRead, sock, [sock] {
                const QByteArray msg = sock->readAll();
                if (msg.contains("quit")) {
                    qInfo() << "[APP] Replaced by a newer instance, exiting";
                    QCoreApplication::quit();
                }
            });
            QObject::connect(sock, &QLocalSocket::disconnected, sock, &QObject::deleteLater);
        }
    });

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

    QObject::connect(&app, &QCoreApplication::aboutToQuit, [&] {
        musicController.stop();
        aiAssistant.disconnectFromServer();
        instanceServer.close();
        QLocalServer::removeServer(kInstanceServerName);
    });

    const QString osmCacheDir =
        QStandardPaths::writableLocation(QStandardPaths::CacheLocation)
        + QStringLiteral("/osm_tiles");
    QDir().mkpath(osmCacheDir);
    engine.rootContext()->setContextProperty("osmCacheDir", osmCacheDir);

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}