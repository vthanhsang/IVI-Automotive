#include "PhotonGeocoder.h"

#include <QDebug>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QNetworkRequest>
#include <QSslSocket>
#include <QUrl>
#include <QUrlQuery>
#include <cmath>

namespace {

QString field(const QJsonObject &o, const char *key)
{
    return o.value(QLatin1String(key)).toString().trimmed();
}

} // namespace

PhotonGeocoder::PhotonGeocoder(QObject *parent)
    : QObject(parent)
    , m_baseUrl(QSslSocket::supportsSsl()
                    ? QStringLiteral("https://photon.komoot.io")
                    : QStringLiteral("http://photon.komoot.io"))
{
    qInfo() << "PhotonGeocoder: SSL supported =" << QSslSocket::supportsSsl()
            << "| baseUrl =" << m_baseUrl;
}

void PhotonGeocoder::setBaseUrl(const QString &url)
{
    QString u = url.trimmed();
    while (u.endsWith(QLatin1Char('/')))
        u.chop(1);

    if (u == m_baseUrl)
        return;

    m_baseUrl = u;
    emit baseUrlChanged();
}

void PhotonGeocoder::setLimit(int limit)
{
    limit = qBound(1, limit, 20);

    if (limit == m_limit)
        return;

    m_limit = limit;
    emit limitChanged();
}

void PhotonGeocoder::setBusy(bool busy)
{
    if (busy == m_busy)
        return;

    m_busy = busy;
    emit busyChanged();
}

void PhotonGeocoder::cancel()
{
    if (!m_reply)
        return;

    QNetworkReply *r = m_reply;
    m_reply = nullptr;

    r->disconnect(this);   // không nhận finished của request đã huỷ
    r->abort();
    r->deleteLater();

    setBusy(false);
}

void PhotonGeocoder::search(const QString &query, double biasLat, double biasLon)
{
    const QString q = query.trimmed();

    if (q.isEmpty())
        return;

    cancel();   // chỉ giữ 1 request tại một thời điểm

    QUrlQuery params;
    params.addQueryItem(QStringLiteral("q"), q);
    params.addQueryItem(QStringLiteral("limit"), QString::number(m_limit));

    if (std::isfinite(biasLat) && std::isfinite(biasLon)) {
        params.addQueryItem(QStringLiteral("lat"), QString::number(biasLat, 'f', 6));
        params.addQueryItem(QStringLiteral("lon"), QString::number(biasLon, 'f', 6));
    }

    QUrl url(m_baseUrl + QStringLiteral("/api"));
    url.setQuery(params);

    QNetworkRequest req(url);
    req.setHeader(QNetworkRequest::UserAgentHeader,
                  QStringLiteral("IVIScreen/1.0 (Qt Automotive IVI)"));
    req.setRawHeader("Accept", "application/json");
    req.setTransferTimeout(8000);

    // Không có SSL: không cho redirect http → https (sẽ báo lỗi rõ ràng thay vì treo)
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                     QSslSocket::supportsSsl()
                         ? QNetworkRequest::NoLessSafeRedirectPolicy
                         : QNetworkRequest::SameOriginRedirectPolicy);

    QNetworkReply *reply = m_nam.get(req);
    m_reply = reply;
    setBusy(true);

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onFinished(reply);
    });
}

void PhotonGeocoder::onFinished(QNetworkReply *reply)
{
    reply->deleteLater();

    if (reply != m_reply)   // request cũ đã bị thay thế/huỷ
        return;

    m_reply = nullptr;
    setBusy(false);

    if (reply->error() != QNetworkReply::NoError) {
        qWarning() << "PhotonGeocoder:" << reply->url().toString()
                   << reply->error() << reply->errorString();
        emit searchFailed(describeError(reply));
        return;
    }

    QJsonParseError pe;
    const QJsonDocument doc = QJsonDocument::fromJson(reply->readAll(), &pe);

    if (pe.error != QJsonParseError::NoError || !doc.isObject()) {
        qWarning() << "PhotonGeocoder: invalid JSON:" << pe.errorString();
        emit searchFailed(QStringLiteral("Invalid response from Photon"));
        return;
    }

    // Photon trả GeoJSON FeatureCollection:
    //   features[].geometry.coordinates = [lon, lat]
    //   features[].properties = { name, street, housenumber, district, city, state, country, ... }
    const QJsonArray features = doc.object().value(QStringLiteral("features")).toArray();

    QVariantList results;

    for (const QJsonValue &fv : features) {
        const QJsonObject feature = fv.toObject();

        const QJsonArray coords = feature.value(QStringLiteral("geometry"))
                                      .toObject()
                                      .value(QStringLiteral("coordinates"))
                                      .toArray();
        if (coords.size() < 2)
            continue;

        const double lon = coords.at(0).toDouble();
        const double lat = coords.at(1).toDouble();

        const QJsonObject p = feature.value(QStringLiteral("properties")).toObject();

        const QString name = field(p, "name");
        const QString street = field(p, "street");
        const QString house = field(p, "housenumber");

        QString streetLine = street;
        if (!street.isEmpty() && !house.isEmpty())
            streetLine = house + QLatin1Char(' ') + street;

        QString mainText = name;
        if (mainText.isEmpty())
            mainText = streetLine;
        if (mainText.isEmpty())
            mainText = field(p, "city");
        if (mainText.isEmpty())
            mainText = field(p, "state");
        if (mainText.isEmpty())
            continue;

        // Địa chỉ: street → quận → thành phố → tỉnh → mã bưu → quốc gia (bỏ trùng với tên)
        const QStringList candidates = {
            streetLine,
            field(p, "district"),
            field(p, "locality"),
            field(p, "city"),
            field(p, "county"),
            field(p, "state"),
            field(p, "postcode"),
            field(p, "country")
        };

        QStringList parts;
        for (const QString &c : candidates) {
            if (c.isEmpty() || c == mainText || parts.contains(c))
                continue;
            parts << c;
        }

        QVariantMap item;
        item[QStringLiteral("mainText")] = mainText;
        item[QStringLiteral("subText")]  = parts.join(QStringLiteral(", "));
        item[QStringLiteral("lat")]      = lat;
        item[QStringLiteral("lon")]      = lon;

        results.append(item);
    }

    emit resultsReady(results);
}

QString PhotonGeocoder::describeError(QNetworkReply *reply) const
{
    const int status =
        reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

    switch (reply->error()) {
    case QNetworkReply::InsecureRedirectError:
        return QStringLiteral("Photon redirects to HTTPS (no SSL on device)");
    case QNetworkReply::TimeoutError:
        return QStringLiteral("Search timed out");
    case QNetworkReply::HostNotFoundError:
    case QNetworkReply::TemporaryNetworkFailureError:
    case QNetworkReply::NetworkSessionFailedError:
        return QStringLiteral("No network connection");
    case QNetworkReply::SslHandshakeFailedError:
        return QStringLiteral("SSL handshake failed");
    default:
        break;
    }

    if (status == 429)
        return QStringLiteral("Photon rate limit, try again later");

    if (reply->url().scheme() == QLatin1String("https") && !QSslSocket::supportsSsl())
        return QStringLiteral("HTTPS unavailable (no SSL support)");

    if (status > 0)
        return QStringLiteral("Photon error: HTTP %1").arg(status);

    return QStringLiteral("Search error: ") + reply->errorString();
}