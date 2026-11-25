/**
 * @file    Speed.c
 * @layer   ECUAL
 * @brief   Speed potentiometer on ADC channel ADC_CH_SPEED (PA4).
 */
#include "Speed.h"
#include "Adc.h"

/**
 * Read the speed potentiometer.
 * @param raw    receives the raw ADC value (0..4095)
 * @param speed  receives the scaled value 0..180 (rounded to nearest)
 */
Std_ReturnType Speed_Read(uint16 *raw, uint8 *speed)
{
    Adc_ValueType value;

    if ((raw == NULL_PTR) || (speed == NULL_PTR))
    {
        return E_NOT_OK;
    }

    if (Adc_ReadChannel(ADC_CH_SPEED, &value) != E_OK)
    {
        return E_NOT_OK;
    }

    *raw = value;

    /* speed = value * 180 / 4095, with + 4095/2 added to round to nearest.
     * Result is always 0..180, so it fits in a uint8. */
    *speed = (uint8)((((uint32)value * SPEED_MAX) + (SPEED_ADC_MAX / 2u)) / SPEED_ADC_MAX);
    return E_OK;
}
