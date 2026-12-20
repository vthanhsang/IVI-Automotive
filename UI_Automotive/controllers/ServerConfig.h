#pragma once

#include <QElapsedTimer>
#include <QNetworkAccessManager>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QUrl>

class QNetworkReply;

class ServerConfig : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString serverUrl     READ serverUrl     NOTIFY serverUrlChanged)
    Q_PROPERTY(QString httpBaseUrl   READ httpBaseUrl   NOTIFY serverUrlChanged)
    Q_PROPERTY(QUrl    wsAudioUrl    READ wsAudioUrl    NOTIFY serverUrlChanged)
    Q_PROPERTY(QString source        READ source        NOTIFY serverUrlChanged)
    Q_PROPERTY(bool    envOverridden READ envOverridden NOTIFY serverUrlChanged)
    Q_PROPERTY(bool    serverOnline  READ serverOnline  NOTIFY serverOnlineChanged)
    Q_PROPERTY(bool    testing       READ testing       NOTIFY testStateChanged)
    Q_PROPERTY(QString testStatus    READ testStatus    NOTIFY testStateChanged)
    Q_PROPERTY(int     testLatencyMs READ testLatencyMs NOTIFY testStateChanged)
    Q_PROPERTY(QString testMessage   READ testMessage   NOTIFY testStateChanged)
    Q_PROPERTY(QString saveWarning   READ saveWarning   NOTIFY saveWarningChanged)

public:
    // Hằng số duy nhất cho địa chỉ mặc định của PC server (MagicDNS Tailscale)
    static constexpr const char *kDefaultTailscaleHost = "sang-pc";
    static constexpr int         kDefaultPort          = 8000;
    static constexpr const char *kDefaultWsPath        = "/ws/audio";
    static constexpr const char *kEnvVarName           = "IVI_SERVER_URL";
    static constexpr const char *kConfigFilePath       = "/etc/ivi/config.ini";
    static constexpr const char *kConfigKey            = "server/url";

    static ServerConfig &instance();

    explicit ServerConfig(const QString &configPath = QString::fromLatin1(kConfigFilePath),
                          QObject *parent = nullptr);

    QString serverUrl() const { return m_serverUrl; }
    QString httpBaseUrl() const;
    QUrl    wsAudioUrl() const;
    QString source() const { return m_source; }
    bool    envOverridden() const { return m_source == QLatin1String("env"); }
    bool    serverOnline() const { return m_wsConnected || m_lastHealthOk; }
    bool    testing() const { return m_testing; }
    QString testStatus() const { return m_testStatus; }
    int     testLatencyMs() const { return m_testLatencyMs; }
    QString testMessage() const { return m_testMessage; }
    QString saveWarning() const { return m_saveWarning; }

    // Non-QML helper called by AIAssistantController when WebSocket state changes
    void setWsConnected(bool connected);

    Q_INVOKABLE bool setServerUrl(const QString &url);
    Q_INVOKABLE void resetToDefault();
    Q_INVOKABLE void reload();
    Q_INVOKABLE void testConnection(const QString &urlOverride = QString(),
                                    int timeoutMs = 4500);
    Q_INVOKABLE void checkBootHealth(int timeoutMs = 4000);

    static QString defaultServerUrl();
    static QString normalizeBaseUrl(const QString &raw);
    static QString toHttpBaseUrl(const QString &wsBaseUrl);

signals:
    void serverUrlChanged();
    void serverOnlineChanged();
    void testStateChanged();
    void testFinished(bool ok, int latencyMs, const QString &message);
    void bootHealthFinished(bool ok, int latencyMs);
    void saveWarningChanged();

private:
    void setSaveWarning(const QString &warning);
    void setTestState(bool testing, const QString &status,
                      int latencyMs, const QString &message);
    void updateHealthOnline(bool ok);

    QString m_configPath;
    QString m_serverUrl;
    QString m_source;          // "env" | "config" | "default"
    QString m_saveWarning;

    bool    m_wsConnected  = false;
    bool    m_lastHealthOk = false;

    bool    m_testing       = false;
    QString m_testStatus;      // "" | "testing" | "ok" | "fail"
    int     m_testLatencyMs = -1;
    QString m_testMessage;

    QNetworkAccessManager   m_nam;
    QPointer<QNetworkReply> m_testReply;
    QPointer<QNetworkReply> m_bootReply;
    QElapsedTimer           m_testTimer;
    QElapsedTimer           m_bootTimer;
};
