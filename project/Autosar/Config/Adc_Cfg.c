/**
 * @file    Adc_Cfg.c
 * @layer   Config (MCAL Adc)
 * @brief   Logical channel -> hardware ADC1 channel mapping.
 */
#include "Adc_Cfg.h"
#include "stm32f1xx_hal.h"

const uint32 Adc_HwChannelCfg[ADC_NUM_CHANNELS] =
{
    /* ADC_CH_POT   */ ADC_CHANNEL_5,   /* PA5 = ADC1_IN5 */
    /* ADC_CH_SPEED */ ADC_CHANNEL_4    /* PA4 = ADC1_IN4 */
};
