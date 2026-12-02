/**
* @file    Pwm.c
* @layer   MCAL
* @brief   PWM driver (TIM1_CH1, TIM3_CH4) @ 20 kHz.
*          Port_Init() must run first (pins are AF_PP in Port_Cfg.c).
*/
#include "Pwm.h"

static TIM_HandleTypeDef Pwm_Handle[PWM_NUM_CHANNELS];

Std_ReturnType Pwm_Init(void)
{
    uint8 i;
    TIM_OC_InitTypeDef oc = {0};

    __HAL_RCC_TIM1_CLK_ENABLE();
    __HAL_RCC_TIM3_CLK_ENABLE();

    oc.OCMode     = TIM_OCMODE_PWM1;
    oc.Pulse      = 0u;                    /* start with motor stopped */
    oc.OCPolarity = TIM_OCPOLARITY_HIGH;
    oc.OCFastMode = TIM_OCFAST_DISABLE;
    oc.OCNPolarity  = TIM_OCNPOLARITY_HIGH;
    oc.OCIdleState  = TIM_OCIDLESTATE_RESET;
    oc.OCNIdleState = TIM_OCNIDLESTATE_RESET;

    for (i = 0u; i < PWM_NUM_CHANNELS; i++)
    {
        TIM_HandleTypeDef *h = &Pwm_Handle[i];

        h->Instance               = Pwm_ChannelCfg[i].timer;
        h->Init.Prescaler         = PWM_PRESCALER;
        h->Init.CounterMode       = TIM_COUNTERMODE_UP;
        h->Init.Period            = PWM_PERIOD_TICKS - 1u;
        h->Init.ClockDivision     = TIM_CLOCKDIVISION_DIV1;
        h->Init.RepetitionCounter = 0u;
        h->Init.AutoReloadPreload = TIM_AUTORELOAD_PRELOAD_ENABLE;

        if (HAL_TIM_PWM_Init(h) != HAL_OK) { return E_NOT_OK; }
        if (HAL_TIM_PWM_ConfigChannel(h, &oc, Pwm_ChannelCfg[i].channel) != HAL_OK)
        {
            return E_NOT_OK;
        }
        /* For TIM1 this also sets MOE (main output enable) */
        if (HAL_TIM_PWM_Start(h, Pwm_ChannelCfg[i].channel) != HAL_OK)
        {
            return E_NOT_OK;
        }
    }
    return E_OK;
}

void Pwm_SetDuty(uint8 channel, uint16 ticks)
{
    if (channel >= PWM_NUM_CHANNELS) { return; }
    if (ticks > PWM_PERIOD_TICKS)    { ticks = PWM_PERIOD_TICKS; }
    __HAL_TIM_SET_COMPARE(&Pwm_Handle[channel], Pwm_ChannelCfg[channel].channel, ticks);
}
