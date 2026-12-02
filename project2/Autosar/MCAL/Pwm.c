/**
 * @file    Pwm.c
 * @layer   MCAL
 * @brief   PWM driver on top of HAL TIM (timer TIM2, all channels share
 *          the same period).
 */
#include "Pwm.h"
#include "stm32f1xx_hal.h"

/* Private timer handle (no dependency on CubeMX's "htim2") */
static TIM_HandleTypeDef Pwm_Handle;

/* Debug variable for "Live Expressions":
 *   0 = Pwm_Init() never ran, 1 = HAL_TIM_PWM_Init failed,
 *   2 = ConfigChannel failed, 3 = Start failed, 99 = OK */
volatile uint8 Pwm_DbgInitStep = 0u;

/**
 * Configure TIM2 for PWM and start every channel with 0 % duty.
 * Port_Init() must have been called before, so the pin is already in
 * alternate-function mode.
 */
Std_ReturnType Pwm_Init(void)
{
    TIM_OC_InitTypeDef oc = {0};
    uint8 i;

    __HAL_RCC_TIM2_CLK_ENABLE();

    /* Time base: 1 MHz tick, period = PWM_PERIOD_US ticks */
    Pwm_Handle.Instance               = TIM2;
    Pwm_Handle.Init.Prescaler         = PWM_PRESCALER;
    Pwm_Handle.Init.CounterMode       = TIM_COUNTERMODE_UP;
    Pwm_Handle.Init.Period            = PWM_PERIOD_US - 1u;
    Pwm_Handle.Init.ClockDivision     = TIM_CLOCKDIVISION_DIV1;

    if (HAL_TIM_PWM_Init(&Pwm_Handle) != HAL_OK)
    {
        Pwm_DbgInitStep = 1u;
        return E_NOT_OK;
    }

    /* Output compare: PWM mode 1 (output HIGH while counter < pulse) */
    oc.OCMode     = TIM_OCMODE_PWM1;
    oc.Pulse      = 0u;                    /* Start with no pulse */
    oc.OCPolarity = TIM_OCPOLARITY_HIGH;
    oc.OCFastMode = TIM_OCFAST_DISABLE;

    for (i = 0u; i < PWM_NUM_CHANNELS; i++)
    {
        if (HAL_TIM_PWM_ConfigChannel(&Pwm_Handle, &oc, Pwm_HwChannelCfg[i]) != HAL_OK)
        {
            Pwm_DbgInitStep = 2u;
            return E_NOT_OK;
        }
        if (HAL_TIM_PWM_Start(&Pwm_Handle, Pwm_HwChannelCfg[i]) != HAL_OK)
        {
            Pwm_DbgInitStep = 3u;
            return E_NOT_OK;
        }
    }

    Pwm_DbgInitStep = 99u;   /* Everything OK */
    return E_OK;
}

/**
 * Set the duty cycle of a channel.
 * @param dutyCycle  0x0000 (0 %) .. 0x8000 (100 %)
 */
void Pwm_SetDutyCycle(Pwm_ChannelType channelId, uint16 dutyCycle)
{
    uint32 compare;

    if (channelId >= PWM_NUM_CHANNELS)
    {
        return;
    }
    if (dutyCycle > PWM_DUTY_MAX)
    {
        dutyCycle = PWM_DUTY_MAX;   /* Clamp to 100 % */
    }

    /* compare value = duty * period / 100 %  (1 tick = 1 us) */
    compare = ((uint32)dutyCycle * PWM_PERIOD_US) / PWM_DUTY_MAX;
    __HAL_TIM_SET_COMPARE(&Pwm_Handle, Pwm_HwChannelCfg[channelId], compare);
}
