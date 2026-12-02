#include "Pwm_Cfg.h"

const Pwm_ChannelCfgType Pwm_ChannelCfg[PWM_NUM_CHANNELS] =
{
    /* PWM_CH_MOTOR1 */ { TIM1, TIM_CHANNEL_1 },
    /* PWM_CH_MOTOR2 */ { TIM3, TIM_CHANNEL_4 }
};
