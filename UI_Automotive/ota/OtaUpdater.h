#pragma once
#include <QObject>
#include <QNetworkAccessManager>
#include <QCryptographicHash>
#include <QElapsedTimer>
#include <QFile>
#include <QUrl>

class QNetworkReply;
class QNetworkRequest;

class OtaUpdater : public QObject
{
    Q_OBJECT
    Q_PROPERTY(State state READ state NOTIFY stateChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY stateChanged)
    Q_PROPERTY(QString currentVersion READ currentVersion CONSTANT)
    Q_PROPERTY(QString latestVersion READ latestVersion NOTIFY releaseChanged)
    Q_PROPERTY(QString releaseNotes READ releaseNotes NOTIFY releaseChanged)
    Q_PROPERTY(qreal progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(int etaSeconds READ etaSeconds NOTIFY progressChanged)
    Q_PROPERTY(QString errorText READ errorText NOTIFY stateChanged)
    Q_PROPERTY(QString lastChecked READ lastChecked NOTIFY lastCheckedChanged)

public:
    enum State {
        Idle, Checking, UpToDate, UpdateAvailable,
        Downloading, Verifying, Installing, ReadyToRestart, Error
    };
    Q_ENUM(State)

    explicit OtaUpdater(QObject *parent = nullptr);

    State state() const { return m_state; }
    bool busy() const {
        return m_state == Checking || m_state == Downloading
               || m_state == Verifying || m_state == Installing;
    }
    QString currentVersion() const { return m_currentVersion; }
    QString latestVersion() const { return m_latestVersion; }
    QString releaseNotes() const { return m_releaseNotes; }
    qreal progress() const { return m_progress; }
    int etaSeconds() const { return m_eta; }
    QString errorText() const { return m_error; }
    QString lastChecked() const;

    Q_INVOKABLE void checkForUpdates();
    Q_INVOKABLE void startUpdate();
    Q_INVOKABLE void restartApp();
    Q_INVOKABLE void dismiss();

signals:
    void stateChanged();
    void releaseChanged();
    void progressChanged();
    void lastCheckedChanged();

private:
    void setState(State s);
    void setProgress(qreal p);
    void fail(const QString &msg);
    QNetworkRequest makeRequest(const QUrl &url) const;
    void onCheckFinished(QNetworkReply *reply);
    void downloadPackage();
    void extractAndInstall();
    bool installBinary(const QString &src, QString *err);

    QNetworkAccessManager m_nam;
    State m_state = Idle;
    QString m_currentVersion, m_latestVersion, m_releaseNotes, m_error, m_lastChecked;
    qreal m_progress = 0;
    int m_eta = 0;

    QUrl m_assetUrl, m_sumsUrl;
    QString m_assetName, m_expectedSha;
    QString m_workDir, m_pkgPath, m_exePath;
    QFile m_file;
    QCryptographicHash m_hash{QCryptographicHash::Sha256};
    QElapsedTimer m_timer;
};