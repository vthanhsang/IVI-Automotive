#ifndef PWM_H
#define PWM_H
#include "Pwm_Cfg.h"

Std_ReturnType Pwm_Init(void);
/* duty tính bằng tick: 0 .. PWM_PERIOD_TICKS (3600 = 100 %) */
void Pwm_SetDuty(uint8 channel, uint16 ticks);
#endif
