#ifndef WEATHERCONTROLLER_H
#define WEATHERCONTROLLER_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QTimer>

class WeatherController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString temperatureText
                   READ temperatureText
                       NOTIFY weatherChanged)

    Q_PROPERTY(QString locationText
                   READ locationText
                       CONSTANT)

    Q_PROPERTY(bool loading
                   READ loading
                       NOTIFY loadingChanged)

public:
    explicit WeatherController(QObject *parent = nullptr);

    QString temperatureText() const;
    QString locationText() const;
    bool loading() const;

    Q_INVOKABLE void refreshWeather();

signals:
    void weatherChanged();
    void loadingChanged();

private slots:
    void handleWeatherReply();
    void updateWeather();

private:
    QNetworkAccessManager m_networkManager;
    QTimer m_updateTimer;

    QString m_temperatureText;
    QString m_locationText;

    bool m_loading = false;
    bool m_hasWeatherData = false;
};

#endif // WEATHERCONTROLLER_H