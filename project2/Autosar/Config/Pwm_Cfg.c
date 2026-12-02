/**
 * @file    Pwm_Cfg.c
 * @layer   Config (MCAL Pwm)
 * @brief   Logical PWM channel -> TIM2 hardware channel mapping.
 */
#include "Pwm_Cfg.h"
#include "stm32f1xx_hal.h"

const uint32 Pwm_HwChannelCfg[PWM_NUM_CHANNELS] =
{
    /* PWM_CH_SERVO */ TIM_CHANNEL_2    /* TIM2_CH2 = PA1 */
};
