/**
 * @file    Pwm_Cfg.h
 * @layer   Config (MCAL Pwm)
 * @brief   PWM timing configuration (50 Hz for a hobby servo).
 *
 * Timer TIM2 is clocked at 72 MHz (APB1 = 36 MHz, and the timer clock is
 * doubled because the APB1 prescaler is not 1).
 *   prescaler 71  -> counter tick = 72 MHz / 72 = 1 MHz = 1 us
 *   period 20000  -> 20 ms = 50 Hz (standard servo frame)
 */
#ifndef PWM_CFG_H
#define PWM_CFG_H

#include "Std_Types.h"

#define PWM_CH_SERVO        0u       /* Logical PWM channel IDs */
#define PWM_NUM_CHANNELS    1u

#define PWM_PRESCALER       71u      /* Divides the 72 MHz timer clock to 1 MHz */
#define PWM_PERIOD_US       20000u   /* PWM period in microseconds (= ticks)    */

/* Hardware timer channel used by each logical channel (TIM_CHANNEL_x) */
extern const uint32 Pwm_HwChannelCfg[PWM_NUM_CHANNELS];

#endif /* PWM_CFG_H */
