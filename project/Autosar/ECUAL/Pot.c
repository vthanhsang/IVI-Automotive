/**
 * @file    Pot.c
 * @layer   ECUAL
 * @brief   Potentiometer on ADC channel ADC_CH_POT (PA5).
 */
#include "Pot.h"
#include "Adc.h"

/**
 * Read the potentiometer.
 * @param raw      receives the raw ADC value (0..4095)
 * @param percent  receives the position in percent (0..100, rounded)
 */
Std_ReturnType Pot_Read(uint16 *raw, uint8 *percent)
{
    Adc_ValueType value;

    if ((raw == NULL_PTR) || (percent == NULL_PTR))
    {
        return E_NOT_OK;
    }

    if (Adc_ReadChannel(ADC_CH_POT, &value) != E_OK)
    {
        return E_NOT_OK;
    }

    *raw = value;

    /* percent = value * 100 / 4095, with + 4095/2 added to round to nearest */
    *percent = (uint8)((((uint32)value * 100u) + (POT_ADC_MAX / 2u)) / POT_ADC_MAX);
    return E_OK;
}
