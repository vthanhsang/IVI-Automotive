#include "MusicController.h"

#include <QAudioOutput>
#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QTimer>
#include <QUrl>

namespace {

// "chungtacuahientai" cannot be split into words without a dictionary, so
// we only do safe things: _/- -> space, camelCase -> words, capitalise words.
// For exact names put a titles.json next to the mp3 files (see below).
QString prettifyName(const QString &base)
{
    QString s = base;
    s.replace(QLatin1Char('_'), QLatin1Char(' '));
    s.replace(QLatin1Char('-'), QLatin1Char(' '));
    s.replace(QRegularExpression(QStringLiteral("([a-z0-9])([A-Z])")),
              QStringLiteral("\\1 \\2"));

    QStringList words = s.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    for (QString &w : words)
        w[0] = w[0].toUpper();
    const QString out = words.join(QLatin1Char(' '));
    return out.isEmpty() ? base : out;
}

} // namespace

MusicController::MusicController(QObject *parent)
    : QObject(parent)
    , m_player(new QMediaPlayer(this))
    , m_audio(new QAudioOutput(this))
{
    m_player->setAudioOutput(m_audio);
    m_audio->setVolume(0.7f);

    connect(m_player, &QMediaPlayer::positionChanged, this, &MusicController::positionChanged);
    connect(m_player, &QMediaPlayer::durationChanged, this, &MusicController::durationChanged);
    connect(m_player, &QMediaPlayer::playbackStateChanged,
            this, &MusicController::onPlaybackStateChanged);
    connect(m_player, &QMediaPlayer::mediaStatusChanged,
            this, &MusicController::onMediaStatusChanged);
    connect(m_player, &QMediaPlayer::errorOccurred, this, &MusicController::onError);
    connect(m_audio, &QAudioOutput::volumeChanged, this, &MusicController::volumeChanged);

    reload();
}

// ---------------------------------------------------------------- getters

QString MusicController::currentTitle() const
{
    if (m_current >= 0 && m_current < m_tracks.size())
        return m_tracks.at(m_current).title;
    return tr("No music found");
}

QString MusicController::currentArtist() const
{
    if (m_current >= 0 && m_current < m_tracks.size())
        return m_tracks.at(m_current).artist;
    return QString();
}

bool MusicController::isPlaying() const
{
    return m_player->playbackState() == QMediaPlayer::PlayingState;
}

qint64 MusicController::position() const { return m_player->position(); }
qint64 MusicController::duration() const { return m_player->duration(); }
qreal MusicController::volume() const { return m_audio->volume(); }

void MusicController::setVolume(qreal v)
{
    v = qBound<qreal>(0.0, v, 1.0);
    m_audio->setVolume(static_cast<float>(v)); // emits volumeChanged via QAudioOutput
}

// ------------------------------------------------------------ folder scan

QString MusicController::findMusicFolder() const
{
    const QString appDir = QCoreApplication::applicationDirPath();
    QStringList candidates;

    const QByteArray env = qgetenv("IVI_MUSIC_DIR");
    if (!env.isEmpty())
        candidates << QString::fromLocal8Bit(env);

    candidates << QDir::homePath() + QStringLiteral("/IVI-Automotive/UI_Automotive/music")
               << appDir + QStringLiteral("/music")
               << appDir + QStringLiteral("/../music")
               << appDir + QStringLiteral("/../../music")
               << QDir::currentPath() + QStringLiteral("/music");

    for (const QString &c : std::as_const(candidates)) {
        const QFileInfo fi(c);
        if (fi.exists() && fi.isDir())
            return fi.canonicalFilePath();
    }

    qWarning() << "[Music] Music folder not found. Tried:" << candidates;
    return QString();
}

void MusicController::reload()
{
    m_player->stop();
    m_player->setSource(QUrl());
    m_tracks.clear();
    m_trackVariants.clear();
    m_current = -1;
    m_failStreak = 0;
    m_folder = findMusicFolder();

    if (!m_folder.isEmpty()) {
        // Optional titles.json: { "file.mp3": "Title" }  or
        //                       { "file.mp3": { "title": "...", "artist": "..." } }
        QJsonObject overrides;
        QFile jf(m_folder + QStringLiteral("/titles.json"));
        if (jf.open(QIODevice::ReadOnly)) {
            QJsonParseError pe;
            const QJsonDocument doc = QJsonDocument::fromJson(jf.readAll(), &pe);
            if (pe.error == QJsonParseError::NoError && doc.isObject())
                overrides = doc.object();
            else
                qWarning() << "[Music] titles.json invalid:" << pe.errorString();
        }

        const QFileInfoList files = QDir(m_folder).entryInfoList(
            QDir::Files | QDir::Readable, QDir::Name | QDir::IgnoreCase);

        for (const QFileInfo &fi : files) {
            if (fi.suffix().compare(QLatin1String("mp3"), Qt::CaseInsensitive) != 0)
                continue;

            Track t;
            t.path = fi.absoluteFilePath();
            t.artist = tr("Local Music");
            const QString base = fi.completeBaseName();
            const int sep = base.indexOf(QStringLiteral(" - "));
            if (sep > 0) {
                t.artist = base.left(sep).trimmed();
                t.title  = base.mid(sep + 3).trimmed();
            } else {
                t.title = prettifyName(base);
            }

            const QJsonValue ov = overrides.value(fi.fileName());
            if (ov.isString()) {
                t.title = ov.toString();
            } else if (ov.isObject()) {
                const QJsonObject o = ov.toObject();
                if (o.contains(QLatin1String("title")))
                    t.title = o.value(QLatin1String("title")).toString();
                if (o.contains(QLatin1String("artist")))
                    t.artist = o.value(QLatin1String("artist")).toString();
            }

            m_tracks.append(t);

            QVariantMap m;
            m.insert(QStringLiteral("title"), t.title);
            m.insert(QStringLiteral("artist"), t.artist);
            m.insert(QStringLiteral("fileName"), fi.fileName());
            m_trackVariants.append(m);
        }

        if (m_tracks.isEmpty())
            qWarning() << "[Music] No .mp3 files in" << m_folder;
        else
            qInfo() << "[Music] Found" << m_tracks.size() << "track(s) in" << m_folder;
    }

    emit tracksChanged();

    if (!m_tracks.isEmpty()) {
        loadTrack(0, false); // select first track, don't autoplay on boot
    } else {
        setLastError(tr("No music found"));
        emit currentIndexChanged();
    }
}

// -------------------------------------------------------------- transport

void MusicController::loadTrack(int index, bool autoplay)
{
    if (index < 0 || index >= m_tracks.size())
        return;

    m_current = index;
    emit currentIndexChanged();

    const QString path = m_tracks.at(index).path;
    if (!QFileInfo::exists(path)) {
        handleFailure(tr("File missing: %1").arg(QFileInfo(path).fileName()));
        return;
    }

    m_player->setSource(QUrl::fromLocalFile(path));
    if (autoplay)
        m_player->play();
}

void MusicController::play()
{
    if (m_tracks.isEmpty()) {
        qWarning() << "[Music] play() ignored: no tracks";
        return;
    }
    if (m_player->source().isEmpty())
        loadTrack(qMax(m_current, 0), true);
    else
        m_player->play();
}

void MusicController::pause() { m_player->pause(); }

void MusicController::togglePlay()
{
    if (isPlaying())
        pause();
    else
        play();
}

void MusicController::stop() { m_player->stop(); }

void MusicController::advance(int delta)
{
    const int n = m_tracks.size();
    if (n == 0)
        return;
    const int base = (m_current < 0) ? 0 : m_current;
    const int idx = ((base + delta) % n + n) % n; // wraps both directions
    loadTrack(idx, true);
}

void MusicController::next() { advance(+1); }
void MusicController::previous() { advance(-1); }

void MusicController::playIndex(int index)
{
    if (index < 0 || index >= m_tracks.size()) {
        qWarning() << "[Music] playIndex out of range:" << index;
        return;
    }
    m_failStreak = 0;
    // Clicking the current track while it is loaded: just (re)start/resume it.
    if (index == m_current && !m_player->source().isEmpty()) {
        m_player->play();
        return;
    }
    loadTrack(index, true);
}

void MusicController::seek(qint64 positionMs)
{
    const qint64 dur = m_player->duration();
    if (dur <= 0 || !m_player->isSeekable())
        return;
    m_player->setPosition(qBound<qint64>(0, positionMs, dur));
}

// --------------------------------------------------------------- callbacks

void MusicController::onMediaStatusChanged(QMediaPlayer::MediaStatus status)
{
    if (status == QMediaPlayer::EndOfMedia)
        next(); // auto-advance; last track wraps to first
}

void MusicController::onPlaybackStateChanged(QMediaPlayer::PlaybackState state)
{
    if (state == QMediaPlayer::PlayingState) {
        m_failStreak = 0;
        setLastError(QString());
    }
    emit playingChanged();
}

void MusicController::onError(QMediaPlayer::Error, const QString &message)
{
    handleFailure(message);
}

void MusicController::handleFailure(const QString &message)
{
    const QString name = (m_current >= 0 && m_current < m_tracks.size())
    ? QFileInfo(m_tracks.at(m_current).path).fileName()
    : QString();
    const QString full = tr("Cannot play %1: %2").arg(name, message);

    qWarning().noquote() << "[Music]" << full;
    setLastError(full);
    emit trackFailed(m_current, full);

    ++m_failStreak;
    if (m_failStreak >= m_tracks.size()) {
        qWarning() << "[Music] All tracks failed, stopping.";
        m_player->stop();
        return;
    }
    // Skip to the next track (deferred: we may be inside a QMediaPlayer signal).
    QTimer::singleShot(0, this, [this] { advance(+1); });
}

void MusicController::setLastError(const QString &msg)
{
    if (m_lastError == msg)
        return;
    m_lastError = msg;
    emit lastErrorChanged();
}