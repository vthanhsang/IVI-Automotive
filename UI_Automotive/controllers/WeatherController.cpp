#include "WeatherController.h"

#include <QNetworkRequest>
#include <QJsonDocument>
#include <QJsonObject>
#include <QUrl>
#include <QDebug>
#include <QScopedPointer>
#include <QTimer>

WeatherController::WeatherController(QObject *parent)
    : QObject(parent),
    m_temperatureText("--°C"),
    m_locationText("Da Nang, Viet Nam")
{
    // Cập nhật thời tiết lần đầu khi khởi tạo.
    QTimer::singleShot(0, this, &WeatherController::refreshWeather);

    // Tự động cập nhật sau mỗi 15 phút.
    m_updateTimer.setInterval(15 * 60 * 1000);

    connect(&m_updateTimer,
            &QTimer::timeout,
            this,
            &WeatherController::updateWeather);

    m_updateTimer.start();
}

QString WeatherController::temperatureText() const
{
    return m_temperatureText;
}

QString WeatherController::locationText() const
{
    return m_locationText;
}

bool WeatherController::loading() const
{
    return m_loading;
}

void WeatherController::refreshWeather()
{
    // Không gửi thêm request nếu đang có request chưa hoàn thành.
    if (m_loading) {
        return;
    }

    const QUrl url(
        "https://api.open-meteo.com/v1/forecast"
        "?latitude=16.0544"
        "&longitude=108.2022"
        "&current=temperature_2m"
        "&timezone=Asia%2FBangkok"
        );

    QNetworkRequest request(url);

    request.setHeader(
        QNetworkRequest::UserAgentHeader,
        "IVI-Automotive/1.0"
        );

    m_loading = true;
    emit loadingChanged();

    QNetworkReply *reply = m_networkManager.get(request);

    // Tránh để request treo quá lâu khi mạng gặp sự cố.
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);

    connect(timeoutTimer, &QTimer::timeout,
            reply, [reply]() {
                if (reply->isRunning()) {
                    reply->abort();
                }
            });

    connect(reply, &QNetworkReply::finished,
            timeoutTimer, &QObject::deleteLater);

    timeoutTimer->start(10000);

    connect(reply,
            &QNetworkReply::finished,
            this,
            &WeatherController::handleWeatherReply);
}

void WeatherController::updateWeather()
{
    refreshWeather();
}

void WeatherController::handleWeatherReply()
{
    QNetworkReply *reply =
        qobject_cast<QNetworkReply *>(sender());

    if (!reply) {
        return;
    }

    m_loading = false;
    emit loadingChanged();

    // Lỗi mạng hoặc HTTP: giữ nguyên dữ liệu hiện tại.
    if (reply->error() != QNetworkReply::NoError) {
        qWarning() << "Weather API error:"
                   << reply->errorString();

        reply->deleteLater();
        return;
    }

    // Phân tích JSON.
    const QByteArray responseData = reply->readAll();
    reply->deleteLater();

    QJsonParseError parseError;

    const QJsonDocument document =
        QJsonDocument::fromJson(responseData, &parseError);

    if (parseError.error != QJsonParseError::NoError
        || !document.isObject()) {
        qWarning() << "Invalid weather JSON:"
                   << parseError.errorString();
        return;
    }

    const QJsonObject root = document.object();
    const QJsonObject current = root.value("current").toObject();

    const QJsonValue temperatureValue =
        current.value("temperature_2m");

    if (!temperatureValue.isDouble()) {
        qWarning() << "Temperature data is missing.";
        return;
    }

    const double temperature = temperatureValue.toDouble();

    // Chỉ cập nhật giao diện khi dữ liệu mới hợp lệ.
    const QString newTemperature =
        QString::number(qRound(temperature)) + QChar(0x00B0) + "C";

    if (!m_hasWeatherData || m_temperatureText != newTemperature) {
        m_temperatureText = newTemperature;
        m_hasWeatherData = true;

        emit weatherChanged();
    }

    qDebug() << "Weather updated:" << m_temperatureText;
}