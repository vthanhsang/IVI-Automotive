/**
 * @file    Pwm.h
 * @layer   MCAL
 * @brief   PWM driver (TIM2). Duty cycle uses the AUTOSAR scale:
 *          0x0000 = 0 %, 0x8000 = 100 %.
 */
#ifndef PWM_H
#define PWM_H

#include "Std_Types.h"
#include "Pwm_Cfg.h"

#define PWM_DUTY_MAX    0x8000u   /* AUTOSAR duty cycle for 100 % */

typedef uint8 Pwm_ChannelType;    /* Logical channel ID (PWM_CH_xxx) */

Std_ReturnType Pwm_Init(void);
void           Pwm_SetDutyCycle(Pwm_ChannelType channelId, uint16 dutyCycle);

#endif /* PWM_H */
