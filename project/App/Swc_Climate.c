/**
 * @file    Swc_Climate.c
 * @layer   Application (SWC)
 * @brief   Reads the DHT11 and publishes temperature / humidity / status.
 */
#include "Swc_Climate.h"
#include "Rte.h"

/* Runnable: executed every 1000 ms (DHT11 needs >= 1 s between reads) */
void Swc_Climate_Run1000ms(void)
{
    uint8 temperature;
    uint8 humidity;

    if (Rte_Call_DhtPort_Read(&temperature, &humidity) == E_OK)
    {
        Rte_Write_ClimateOut_Temperature(temperature);
        Rte_Write_ClimateOut_Humidity(humidity);
        Rte_Write_ClimateOut_Status(E_OK);        /* Data is valid          */
    }
    else
    {
        /* Keep the last good values, only flag that this read failed */
        Rte_Write_ClimateOut_Status(E_NOT_OK);
    }
}
