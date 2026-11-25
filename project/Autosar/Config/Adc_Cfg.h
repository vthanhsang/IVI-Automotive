/**
 * @file    Adc_Cfg.h
 * @layer   Config (MCAL Adc)
 * @brief   Logical ADC channel IDs.
 */
#ifndef ADC_CFG_H
#define ADC_CFG_H

#include "Std_Types.h"

/* Logical channel IDs = index into Adc_HwChannelCfg[] */
#define ADC_CH_POT          0u   /* Potentiometer on PA5 */
#define ADC_CH_SPEED        1u   /* Speed potentiometer on PA4 */
#define ADC_NUM_CHANNELS    2u

/* Hardware ADC1 channel used by each logical channel */
extern const uint32 Adc_HwChannelCfg[ADC_NUM_CHANNELS];

#endif /* ADC_CFG_H */
