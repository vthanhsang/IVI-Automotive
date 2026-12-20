#include "ServerConfig.h"

#include <QDebug>
#include <QDir>
#include <QFileInfo>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QSettings>

ServerConfig &ServerConfig::instance()
{
    static ServerConfig s_instance(QString::fromLatin1(kConfigFilePath));
    return s_instance;
}

ServerConfig::ServerConfig(const QString &configPath, QObject *parent)
    : QObject(parent)
    , m_configPath(configPath)
{
    reload();
}

QString ServerConfig::defaultServerUrl()
{
    return QStringLiteral("ws://%1:%2")
        .arg(QString::fromLatin1(kDefaultTailscaleHost))
        .arg(kDefaultPort);
}

QString ServerConfig::normalizeBaseUrl(const QString &raw)
{
    QString s = raw.trimmed();
    if (s.isEmpty())
        return {};

    const bool hadScheme = s.contains(QStringLiteral("://"));
    if (!hadScheme)
        s.prepend(QStringLiteral("ws://"));

    QUrl u(s, QUrl::StrictMode);
    if (!u.isValid() || u.host().isEmpty())
        return {};

    QString scheme = u.scheme().toLower();
    if (scheme == QLatin1String("http"))
        scheme = QStringLiteral("ws");
    else if (scheme == QLatin1String("https"))
        scheme = QStringLiteral("wss");
    else if (scheme != QLatin1String("ws") && scheme != QLatin1String("wss"))
        return {};

    u.setScheme(scheme);

    if (!hadScheme && u.port() == -1)
        u.setPort(kDefaultPort);

    QString path = u.path();
    const QString wsSuffix = QString::fromLatin1(kDefaultWsPath);
    if (path.endsWith(wsSuffix, Qt::CaseInsensitive))
        path.chop(wsSuffix.size());
    while (path.endsWith(QLatin1Char('/')))
        path.chop(1);
    u.setPath(path);

    return u.toString(QUrl::RemoveFragment | QUrl::RemoveQuery);
}

QString ServerConfig::toHttpBaseUrl(const QString &wsBaseUrl)
{
    QUrl u(wsBaseUrl);
    if (!u.isValid() || u.host().isEmpty())
        return {};

    const QString scheme = u.scheme().toLower();
    if (scheme == QLatin1String("wss"))
        u.setScheme(QStringLiteral("https"));
    else if (scheme == QLatin1String("ws"))
        u.setScheme(QStringLiteral("http"));
    else if (scheme != QLatin1String("http") && scheme != QLatin1String("https"))
        return {};

    return u.toString(QUrl::RemoveFragment | QUrl::RemoveQuery);
}

QString ServerConfig::httpBaseUrl() const
{
    return toHttpBaseUrl(m_serverUrl);
}

QUrl ServerConfig::wsAudioUrl() const
{
    QUrl u(m_serverUrl);
    if (!u.isValid() || u.host().isEmpty())
        return {};

    QString path = u.path();
    while (path.endsWith(QLatin1Char('/')))
        path.chop(1);
    u.setPath(path + QString::fromLatin1(kDefaultWsPath));
    return u;
}

void ServerConfig::reload()
{
    const QString oldUrl    = m_serverUrl;
    const QString oldSource = m_source;

    QString chosenUrl;
    QString chosenSource;

    // 1. Biến môi trường IVI_SERVER_URL
    const QString envRaw = qEnvironmentVariable(kEnvVarName).trimmed();
    if (!envRaw.isEmpty()) {
        const QString norm = normalizeBaseUrl(envRaw);
        if (!norm.isEmpty()) {
            chosenUrl = norm;
            chosenSource = QStringLiteral("env");
        } else {
            qWarning() << "[ServerConfig] Invalid" << kEnvVarName << ":" << envRaw;
        }
    }

    // 2. File cấu hình INI (/etc/ivi/config.ini), key server/url
    if (chosenUrl.isEmpty() && QFileInfo::exists(m_configPath)) {
        QSettings settings(m_configPath, QSettings::IniFormat);
        const QString cfgRaw = settings.value(QString::fromLatin1(kConfigKey)).toString().trimmed();
        if (!cfgRaw.isEmpty()) {
            const QString norm = normalizeBaseUrl(cfgRaw);
            if (!norm.isEmpty()) {
                chosenUrl = norm;
                chosenSource = QStringLiteral("config");
            } else {
                qWarning() << "[ServerConfig] Invalid" << kConfigKey << "in"
                           << m_configPath << ":" << cfgRaw;
            }
        }
    }

    // 3. Mặc định MagicDNS hostname của PC server
    if (chosenUrl.isEmpty()) {
        chosenUrl = defaultServerUrl();
        chosenSource = QStringLiteral("default");
    }

    m_serverUrl = chosenUrl;
    m_source = chosenSource;

    qInfo().noquote() << "[ServerConfig] Active URL:" << m_serverUrl
                      << "(source:" << m_source << ")";

    if (m_serverUrl != oldUrl || m_source != oldSource)
        emit serverUrlChanged();
}

bool ServerConfig::setServerUrl(const QString &url)
{
    const QString norm = normalizeBaseUrl(url);
    if (norm.isEmpty()) {
        setTestState(false, QStringLiteral("fail"), -1, tr("Invalid server URL"));
        return false;
    }

    setSaveWarning(QString());

    // Đảm bảo thư mục cha tồn tại (nếu có quyền ghi)
    const QFileInfo fi(m_configPath);
    QDir().mkpath(fi.absolutePath());

    QSettings settings(m_configPath, QSettings::IniFormat);
    settings.setValue(QString::fromLatin1(kConfigKey), norm);
    settings.sync();

    if (settings.status() != QSettings::NoError) {
        const QString warn = tr("Saved in memory only (cannot write %1)").arg(m_configPath);
        qWarning().noquote() << "[ServerConfig]" << warn;
        setSaveWarning(warn);
    } else {
        qInfo().noquote() << "[ServerConfig] Saved" << norm << "to" << m_configPath;
    }

    const bool changed = (m_serverUrl != norm) || (m_source != QLatin1String("config"));
    m_serverUrl = norm;
    m_source = QStringLiteral("config");
    if (changed) {
        // Khi đổi sang URL mới, reset trạng thái health cũ
        updateHealthOnline(false);
        emit serverUrlChanged();
    }
    return true;
}

void ServerConfig::resetToDefault()
{
    setSaveWarning(QString());
    if (QFileInfo::exists(m_configPath)) {
        QSettings settings(m_configPath, QSettings::IniFormat);
        settings.remove(QString::fromLatin1(kConfigKey));
        settings.sync();
        if (settings.status() != QSettings::NoError) {
            const QString warn = tr("Cannot update %1").arg(m_configPath);
            qWarning().noquote() << "[ServerConfig]" << warn;
            setSaveWarning(warn);
        }
    }
    reload();
}

void ServerConfig::setWsConnected(bool connected)
{
    const bool wasOnline = serverOnline();
    m_wsConnected = connected;
    if (!connected)
        m_lastHealthOk = false;

    if (serverOnline() != wasOnline)
        emit serverOnlineChanged();
}

void ServerConfig::updateHealthOnline(bool ok)
{
    const bool wasOnline = serverOnline();
    m_lastHealthOk = ok;
    if (serverOnline() != wasOnline)
        emit serverOnlineChanged();
}

void ServerConfig::setSaveWarning(const QString &warning)
{
    if (m_saveWarning == warning)
        return;
    m_saveWarning = warning;
    emit saveWarningChanged();
}

void ServerConfig::setTestState(bool testing, const QString &status,
                                int latencyMs, const QString &message)
{
    m_testing = testing;
    m_testStatus = status;
    m_testLatencyMs = latencyMs;
    m_testMessage = message;
    emit testStateChanged();
}

void ServerConfig::testConnection(const QString &urlOverride, int timeoutMs)
{
    if (m_testReply) {
        m_testReply->abort();
        m_testReply->deleteLater();
        m_testReply = nullptr;
    }

    const QString targetWs = urlOverride.trimmed().isEmpty()
                                 ? m_serverUrl
                                 : normalizeBaseUrl(urlOverride);
    const QString targetHttp = toHttpBaseUrl(targetWs);
    if (targetHttp.isEmpty()) {
        const QString msg = tr("Invalid URL");
        setTestState(false, QStringLiteral("fail"), -1, msg);
        emit testFinished(false, -1, msg);
        return;
    }

    const bool isActiveTarget = (targetWs == m_serverUrl);
    const QUrl healthUrl(targetHttp + QStringLiteral("/health"));

    QNetworkRequest req(healthUrl);
    req.setTransferTimeout(timeoutMs);

    setTestState(true, QStringLiteral("testing"), -1, tr("Checking..."));
    m_testTimer.start();

    QNetworkReply *reply = m_nam.get(req);
    m_testReply = reply;

    connect(reply, &QNetworkReply::finished, this, [this, reply, isActiveTarget] {
        reply->deleteLater();
        if (reply != m_testReply)
            return;
        m_testReply = nullptr;

        const int elapsed = static_cast<int>(m_testTimer.elapsed());
        const int httpCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

        if (reply->error() == QNetworkReply::NoError && httpCode >= 200 && httpCode < 300) {
            const QString msg = tr("OK (%1 ms)").arg(elapsed);
            setTestState(false, QStringLiteral("ok"), elapsed, msg);
            if (isActiveTarget)
                updateHealthOnline(true);
            emit testFinished(true, elapsed, msg);
        } else {
            const QString err = (httpCode > 0)
                                    ? tr("HTTP %1").arg(httpCode)
                                    : reply->errorString();
            setTestState(false, QStringLiteral("fail"), -1, err);
            if (isActiveTarget && !m_wsConnected)
                updateHealthOnline(false);
            emit testFinished(false, -1, err);
        }
    });
}

void ServerConfig::checkBootHealth(int timeoutMs)
{
    if (m_bootReply) {
        m_bootReply->abort();
        m_bootReply->deleteLater();
        m_bootReply = nullptr;
    }

    const QString httpBase = httpBaseUrl();
    if (httpBase.isEmpty()) {
        updateHealthOnline(false);
        emit bootHealthFinished(false, -1);
        return;
    }

    QNetworkRequest req(QUrl(httpBase + QStringLiteral("/health")));
    req.setTransferTimeout(timeoutMs);

    m_bootTimer.start();
    QNetworkReply *reply = m_nam.get(req);
    m_bootReply = reply;

    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply != m_bootReply)
            return;
        m_bootReply = nullptr;

        const int elapsed = static_cast<int>(m_bootTimer.elapsed());
        const int httpCode = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const bool ok = (reply->error() == QNetworkReply::NoError && httpCode >= 200 && httpCode < 300);

        if (ok)
            updateHealthOnline(true);
        else if (!m_wsConnected)
            updateHealthOnline(false);

        qInfo().noquote() << "[ServerConfig] Boot health:"
                          << (ok ? QStringLiteral("OK") : QStringLiteral("OFFLINE"))
                          << elapsed << "ms";
        emit bootHealthFinished(ok, ok ? elapsed : -1);
    });
}
