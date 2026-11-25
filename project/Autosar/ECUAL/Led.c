/**
 * @file    Led.c
 * @layer   ECUAL
 * @brief   Hides the LED polarity from the upper layers.
 */
#include "Led.h"
#include "Dio.h"

/* The Blue Pill LED is wired to 3.3V, so it is ACTIVE LOW:
 * pin LOW = LED lit, pin HIGH = LED off. */
void Led_Set(uint8 on)
{
    Dio_WriteChannel(DIO_CH_LED, (on != 0u) ? STD_LOW : STD_HIGH);
}
