#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // Đăng ký Theme.qml là singleton với tên "Theme"
    qmlRegisterSingletonType(
        QUrl(QStringLiteral("qrc:/theme/Theme.qml")),
        "theme", 1, 0, "Theme"
    );

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
