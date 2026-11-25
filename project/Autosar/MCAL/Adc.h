/**
 * @file    Adc.h
 * @layer   MCAL
 * @brief   ADC driver: blocking single conversion of a logical channel.
 */
#ifndef ADC_H
#define ADC_H

#include "Std_Types.h"
#include "Adc_Cfg.h"

typedef uint8  Adc_ChannelType;   /* Logical channel ID (ADC_CH_xxx) */
typedef uint16 Adc_ValueType;     /* 12-bit result, 0..4095          */

Std_ReturnType Adc_Init(void);
Std_ReturnType Adc_ReadChannel(Adc_ChannelType channelId, Adc_ValueType *value);

#endif /* ADC_H */
