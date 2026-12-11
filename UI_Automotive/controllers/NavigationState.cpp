#include "NavigationState.h"

void NavigationState::setGuidance(bool active,
                                  const QString &icon,
                                  const QString &label,
                                  const QString &distance,
                                  const QString &remainingDistance,
                                  const QString &remainingTime)
{
    if (active == m_active
        && icon == m_icon
        && label == m_label
        && distance == m_distance
        && remainingDistance == m_remDistance
        && remainingTime == m_remTime)
        return;

    m_active = active;
    m_icon = icon;
    m_label = label;
    m_distance = distance;
    m_remDistance = remainingDistance;
    m_remTime = remainingTime;

    emit changed();
}

void NavigationState::reset()
{
    setGuidance(false, QString(), QString(), QString(), QString(), QString());
}
void NavigationState::requestDestination(const QStringList &queries, const QString &name, bool nearest)
{
    if (queries.isEmpty())
        return;

    m_pendingQueries = queries;
    m_pendingName = name;
    m_pendingNearest = nearest;
    emit destinationRequested();
}

QVariantMap NavigationState::takePendingRequest()
{
    QVariantMap m;
    if (!m_pendingQueries.isEmpty()) {
        m[QStringLiteral("queries")] = m_pendingQueries;
        m[QStringLiteral("name")] = m_pendingName;
        m[QStringLiteral("nearest")] = m_pendingNearest;
    }
    m_pendingQueries.clear();
    m_pendingName.clear();
    m_pendingNearest = false;
    return m;
}

void NavigationState::confirmVoice() { emit voiceConfirmed(); }
void NavigationState::cancelVoice()  { emit voiceCancelled(); }
void NavigationState::pickVoice(int index, int step) { emit voicePick(index, step); }
void NavigationState::reportVoice(const QVariantMap &info) { emit voiceReport(info); }