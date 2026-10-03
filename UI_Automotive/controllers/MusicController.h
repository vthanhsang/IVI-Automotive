#pragma once

#include <QObject>
#include <QList>
#include <QMediaPlayer>
#include <QString>
#include <QVariantList>

class QAudioOutput;

// Offline MP3 player backend for the Music page.
// Scans a local folder for *.mp3, plays them with QMediaPlayer (Qt 6),
// and exposes state to QML. No network / WebEngine involved.
class MusicController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantList tracks READ tracks NOTIFY tracksChanged)
    Q_PROPERTY(bool hasMusic READ hasMusic NOTIFY tracksChanged)
    Q_PROPERTY(QString musicFolder READ musicFolder NOTIFY tracksChanged)
    Q_PROPERTY(int currentIndex READ currentIndex NOTIFY currentIndexChanged)
    Q_PROPERTY(QString currentTitle READ currentTitle NOTIFY currentIndexChanged)
    Q_PROPERTY(QString currentArtist READ currentArtist NOTIFY currentIndexChanged)
    Q_PROPERTY(bool playing READ isPlaying NOTIFY playingChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(qreal volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    explicit MusicController(QObject *parent = nullptr);

    QVariantList tracks() const { return m_trackVariants; }
    bool hasMusic() const { return !m_tracks.isEmpty(); }
    QString musicFolder() const { return m_folder; }
    int currentIndex() const { return m_current; }
    QString currentTitle() const;
    QString currentArtist() const;
    bool isPlaying() const;
    qint64 position() const;
    qint64 duration() const;
    qreal volume() const;
    QString lastError() const { return m_lastError; }

    void setVolume(qreal v);

    Q_INVOKABLE void reload();            // rescan folder
    Q_INVOKABLE void play();
    Q_INVOKABLE void pause();
    Q_INVOKABLE void togglePlay();
    Q_INVOKABLE void stop();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void playIndex(int index);
    Q_INVOKABLE void seek(qint64 positionMs);

signals:
    void tracksChanged();
    void currentIndexChanged();
    void playingChanged();
    void positionChanged();
    void durationChanged();
    void volumeChanged();
    void lastErrorChanged();
    void trackFailed(int index, const QString &message);

private:
    struct Track {
        QString path;
        QString title;
        QString artist;
    };

    QString findMusicFolder() const;
    void loadTrack(int index, bool autoplay);
    void advance(int delta);
    void handleFailure(const QString &message);
    void setLastError(const QString &msg);

    void onMediaStatusChanged(QMediaPlayer::MediaStatus status);
    void onPlaybackStateChanged(QMediaPlayer::PlaybackState state);
    void onError(QMediaPlayer::Error error, const QString &message);

    QMediaPlayer *m_player = nullptr;
    QAudioOutput *m_audio = nullptr;

    QList<Track> m_tracks;
    QVariantList m_trackVariants;
    QString m_folder;
    int m_current = -1;
    int m_failStreak = 0;
    QString m_lastError;
};