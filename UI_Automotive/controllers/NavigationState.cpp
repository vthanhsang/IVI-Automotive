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
