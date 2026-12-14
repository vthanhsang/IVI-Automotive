#include "OtaUpdater.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QSettings>
#include <QSslSocket>
#include <QVersionNumber>

#ifndef APP_VERSION
#define APP_VERSION "0.0.0"
#endif

namespace {
// TODO: đổi thành owner/repo thật của bạn
const QString kRepo        = QStringLiteral("vthanhsang/IVI-Automotive");
const QString kAssetSuffix = QStringLiteral("_aarch64.tar.gz");
const QString kSumsName    = QStringLiteral("SHA256SUMS");
const QString kBinaryName  = QStringLiteral("UI_Automotive");

QVersionNumber parseVersion(QString v)
{
    if (v.startsWith('v') || v.startsWith('V'))
        v.remove(0, 1);
    return QVersionNumber::fromString(v);   // so sánh đúng: 1.10.0 > 1.2.0
}

QSettings settings() { return QSettings(QStringLiteral("IVI"), QStringLiteral("Automotive")); }
}

OtaUpdater::OtaUpdater(QObject *parent)
    : QObject(parent)
    , m_currentVersion(QStringLiteral(APP_VERSION))
    , m_exePath(QCoreApplication::applicationFilePath())  // lưu sớm: sau khi rename, /proc/self/exe đổi tên
{
    m_lastChecked = settings().value(QStringLiteral("ota/lastChecked")).toString();
}

QString OtaUpdater::lastChecked() const
{
    return m_lastChecked.isEmpty() ? tr("Never") : m_lastChecked;
}

void OtaUpdater::setState(State s)
{
    if (m_state == s) return;
    m_state = s;
    emit stateChanged();
}

void OtaUpdater::setProgress(qreal p)
{
    if (qFuzzyCompare(m_progress + 1, p + 1)) return;
    m_progress = p;
    emit progressChanged();
}

void OtaUpdater::fail(const QString &msg)
{
    if (m_file.isOpen()) m_file.close();
    m_error = msg;
    qWarning() << "[OTA]" << msg;
    setState(Error);
}

QNetworkRequest OtaUpdater::makeRequest(const QUrl &url) const
{
    QNetworkRequest r(url);
    r.setHeader(QNetworkRequest::UserAgentHeader, "IVI-Automotive-OTA");
    r.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                   QNetworkRequest::NoLessSafeRedirectPolicy);   // asset GitHub redirect sang CDN
    r.setTransferTimeout(30000);
    return r;
}

// ---------------------------------------------------------------- check
void OtaUpdater::checkForUpdates()
{
    if (busy() || m_state == ReadyToRestart) return;

    if (!QSslSocket::supportsSsl()) {
        fail(tr("TLS/OpenSSL is not available - cannot reach GitHub (HTTPS)"));
        return;
    }

    setProgress(0);
    setState(Checking);

    QNetworkRequest req = makeRequest(
        QUrl(QStringLiteral("https://api.github.com/repos/%1/releases/latest").arg(kRepo)));
    req.setRawHeader("Accept", "application/vnd.github+json");

    QNetworkReply *reply = m_nam.get(req);
    connect(reply, &QNetworkReply::finished, this, [this, reply] { onCheckFinished(reply); });
}

void OtaUpdater::onCheckFinished(QNetworkReply *reply)
{
    reply->deleteLater();

    if (reply->error() != QNetworkReply::NoError) {
        const int http = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (http == 404)      fail(tr("No release has been published yet"));
        else if (http == 403) fail(tr("GitHub rate limit reached, try again later"));
        else                  fail(tr("Cannot reach update server: %1").arg(reply->errorString()));
        return;
    }

    QJsonParseError pe;
    const QJsonDocument doc = QJsonDocument::fromJson(reply->readAll(), &pe);
    if (pe.error != QJsonParseError::NoError || !doc.isObject()) {
        fail(tr("Invalid response from update server"));
        return;
    }

    const QJsonObject o = doc.object();
    QString tag = o.value("tag_name").toString();           // ví dụ "v1.2.0"
    m_latestVersion = tag.startsWith('v') ? tag.mid(1) : tag;
    m_releaseNotes  = o.value("body").toString().trimmed();

    m_assetUrl.clear(); m_sumsUrl.clear(); m_assetName.clear();
    const QJsonArray assets = o.value("assets").toArray();
    for (const QJsonValue &v : assets) {
        const QJsonObject a = v.toObject();
        const QString name = a.value("name").toString();
        const QUrl url(a.value("browser_download_url").toString());
        if (name.endsWith(kAssetSuffix)) { m_assetUrl = url; m_assetName = name; }
        else if (name == kSumsName)      { m_sumsUrl = url; }
    }
    emit releaseChanged();

    m_lastChecked = QDateTime::currentDateTime().toString(QStringLiteral("dd/MM/yyyy HH:mm"));
    settings().setValue(QStringLiteral("ota/lastChecked"), m_lastChecked);
    emit lastCheckedChanged();

    if (parseVersion(m_latestVersion) <= parseVersion(m_currentVersion)) {
        setState(UpToDate);
        return;
    }
    if (m_assetUrl.isEmpty() || m_sumsUrl.isEmpty()) {
        fail(tr("Release %1 has no installable package").arg(m_latestVersion));
        return;
    }
    setState(UpdateAvailable);
}

// ---------------------------------------------------------------- update
void OtaUpdater::startUpdate()
{
    if (m_state != UpdateAvailable) return;

    setProgress(0);
    m_eta = 0;
    setState(Downloading);

    QNetworkReply *reply = m_nam.get(makeRequest(m_sumsUrl));
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (reply->error() != QNetworkReply::NoError) {
            fail(tr("Cannot download checksum: %1").arg(reply->errorString()));
            return;
        }
        m_expectedSha.clear();
        const QList<QByteArray> lines = reply->readAll().split('\n');
        for (const QByteArray &line : lines) {
            const QList<QByteArray> p = line.simplified().split(' ');
            if (p.size() < 2) continue;
            QString file = QString::fromUtf8(p.at(1));
            if (file.startsWith('*')) file.remove(0, 1);
            if (file == m_assetName)
                m_expectedSha = QString::fromLatin1(p.at(0)).toLower();
        }
        if (m_expectedSha.size() != 64) {
            fail(tr("Checksum not found for package"));
            return;
        }
        downloadPackage();
    });
}

void OtaUpdater::downloadPackage()
{
    m_workDir = QDir::tempPath() + QStringLiteral("/ivi-ota");
    QDir(m_workDir).removeRecursively();
    QDir().mkpath(m_workDir);
    m_pkgPath = m_workDir + QStringLiteral("/package.tar.gz");

    m_file.setFileName(m_pkgPath);
    if (!m_file.open(QIODevice::WriteOnly)) {
        fail(tr("Cannot create temporary file"));
        return;
    }
    m_hash.reset();
    m_timer.start();

    QNetworkReply *reply = m_nam.get(makeRequest(m_assetUrl));

    connect(reply, &QNetworkReply::readyRead, this, [this, reply] {
        const QByteArray chunk = reply->readAll();
        m_hash.addData(chunk);
        m_file.write(chunk);
    });

    connect(reply, &QNetworkReply::downloadProgress, this, [this](qint64 got, qint64 total) {
        if (total <= 0) return;
        const double speed = got / qMax(0.001, m_timer.elapsed() / 1000.0);
        m_eta = speed > 0 ? int((total - got) / speed) + 1 : 0;
        setProgress(0.85 * double(got) / double(total));   // tải = 0..85%
    });

    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        const QByteArray tail = reply->readAll();
        if (!tail.isEmpty()) { m_hash.addData(tail); m_file.write(tail); }
        m_file.close();

        if (reply->error() != QNetworkReply::NoError) {
            fail(tr("Download failed: %1").arg(reply->errorString()));
            return;
        }

        setState(Verifying);
        setProgress(0.88);
        if (QString::fromLatin1(m_hash.result().toHex()) != m_expectedSha) {
            QDir(m_workDir).removeRecursively();
            fail(tr("Checksum mismatch - package rejected"));
            return;
        }
        extractAndInstall();
    });
}

void OtaUpdater::extractAndInstall()
{
    setState(Installing);
    setProgress(0.92);

    const QString stage = m_workDir + QStringLiteral("/stage");
    QDir().mkpath(stage);

    auto *tar = new QProcess(this);
    connect(tar, &QProcess::errorOccurred, this, [this, tar](QProcess::ProcessError) {
        tar->deleteLater();
        fail(tr("Cannot run tar"));
    });
    connect(tar, &QProcess::finished, this,
            [this, tar, stage](int code, QProcess::ExitStatus st) {
                tar->deleteLater();
                if (st != QProcess::NormalExit || code != 0) {
                    fail(tr("Cannot extract package"));
                    return;
                }
                QString err;
                if (!installBinary(stage + QStringLiteral("/ivi-release/") + kBinaryName, &err)) {
                    fail(err);
                    return;
                }
                QDir(m_workDir).removeRecursively();
                setProgress(1.0);
                setState(ReadyToRestart);
            });
    tar->start(QStringLiteral("tar"),
               {QStringLiteral("-xzf"), m_pkgPath, QStringLiteral("--no-same-owner"),
                QStringLiteral("-C"), stage});
}

// Linux cho phép rename đè lên file đang chạy (process cũ giữ inode cũ)
bool OtaUpdater::installBinary(const QString &src, QString *err)
{
    if (!QFileInfo::exists(src)) {
        *err = tr("Package does not contain %1").arg(kBinaryName);
        return false;
    }
    const QString newPath = m_exePath + QStringLiteral(".new");
    const QString bakPath = m_exePath + QStringLiteral(".bak");

    QFile::remove(newPath);
    if (!QFile::copy(src, newPath)) {
        *err = tr("Cannot write to %1 (check permissions)")
        .arg(QFileInfo(m_exePath).absolutePath());
        return false;
    }
    QFile::setPermissions(newPath,
                          QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner |
                              QFileDevice::ReadGroup | QFileDevice::ExeGroup |
                              QFileDevice::ReadOther | QFileDevice::ExeOther);

    QFile::remove(bakPath);
    if (!QFile::rename(m_exePath, bakPath)) {
        QFile::remove(newPath);
        *err = tr("Cannot back up current version");
        return false;
    }
    if (!QFile::rename(newPath, m_exePath)) {
        QFile::rename(bakPath, m_exePath);          // rollback
        *err = tr("Cannot install new version");
        return false;
    }
    return true;                                     // bản cũ còn ở UI_Automotive.bak
}

void OtaUpdater::restartApp()
{
    if (m_state != ReadyToRestart) return;

    if (qEnvironmentVariableIsSet("INVOCATION_ID")) {
        // Đang chạy dưới systemd: thoát, service cần Restart=always
        QCoreApplication::exit(0);
        return;
    }
    QProcess::startDetached(m_exePath, QCoreApplication::arguments().mid(1));
    QCoreApplication::quit();
}

void OtaUpdater::dismiss()
{
    if (m_state == UpToDate || m_state == UpdateAvailable || m_state == Error)
        setState(Idle);
}