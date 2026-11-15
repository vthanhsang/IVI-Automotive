#pragma once

#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QVariantList>
#include <QtNumeric>

// Geocoder dùng Photon API (https://photon.komoot.io) qua QNetworkAccessManager.
// Kết quả trả về QML là QVariantList các map: { mainText, subText, lat, lon }
class PhotonGeocoder : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString baseUrl READ baseUrl WRITE setBaseUrl NOTIFY baseUrlChanged)
    Q_PROPERTY(int limit READ limit WRITE setLimit NOTIFY limitChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit PhotonGeocoder(QObject *parent = nullptr);

    QString baseUrl() const { return m_baseUrl; }
    void setBaseUrl(const QString &url);

    int limit() const { return m_limit; }
    void setLimit(int limit);

    bool busy() const { return m_busy; }

    // biasLat/biasLon (tuỳ chọn): ưu tiên kết quả gần vị trí này
    Q_INVOKABLE void search(const QString &query,
                            double biasLat = qQNaN(),
                            double biasLon = qQNaN());
    Q_INVOKABLE void cancel();

signals:
    void resultsReady(const QVariantList &results);
    void searchFailed(const QString &message);
    void baseUrlChanged();
    void limitChanged();
    void busyChanged();

private:
    void onFinished(QNetworkReply *reply);
    QString describeError(QNetworkReply *reply) const;
    void setBusy(bool busy);

    QNetworkAccessManager m_nam;
    QPointer<QNetworkReply> m_reply;
    QString m_baseUrl;
    int m_limit = 5;
    bool m_busy = false;
};