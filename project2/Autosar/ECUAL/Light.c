/**
 * @file    Light.c
 * @layer   ECUAL
 * @brief   Cabin light on DIO_CH_LIGHT (PB0).
 */
#include "Light.h"
#include "Dio.h"

static uint8 Light_State = 0u;   /* Remember the last commanded state */

/* The output is active HIGH. If your LED module is active LOW,
 * swap STD_HIGH and STD_LOW here; no other layer needs to change. */
void Light_Set(uint8 on)
{
    Light_State = (on != 0u) ? 1u : 0u;
    Dio_WriteChannel(DIO_CH_LIGHT, (Light_State == 1u) ? STD_HIGH : STD_LOW);
}

uint8 Light_Get(void)
{
    return Light_State;
}
