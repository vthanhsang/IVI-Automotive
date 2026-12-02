#ifndef PWM_CFG_H
#define PWM_CFG_H
#include "Std_Types.h"
#include "stm32f1xx_hal.h"

#define PWM_CH_MOTOR1     0u   /* PA8 TIM1_CH1 */
#define PWM_CH_MOTOR2     1u   /* PB1 TIM3_CH4 */
#define PWM_NUM_CHANNELS  2u

/* 72 MHz / (PSC+1) / (ARR+1) = 20 kHz */
#define PWM_PRESCALER     0u
#define PWM_PERIOD_TICKS  3600u   /* ARR = 3599, duty 100 % = 3600 */

typedef struct
{
    TIM_TypeDef *timer;
    uint32       channel;
} Pwm_ChannelCfgType;

extern const Pwm_ChannelCfgType Pwm_ChannelCfg[PWM_NUM_CHANNELS];
#endif
