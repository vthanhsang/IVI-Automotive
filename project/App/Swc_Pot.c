/**
 * @file    Swc_Pot.c
 * @layer   Application (SWC)
 * @brief   Reads the potentiometer and publishes it as RTE signals.
 *
 * SWCs include only Rte.h: they never call drivers or HAL directly.
 */
#include "Swc_Pot.h"
#include "Rte.h"

/* Runnable: executed every 100 ms by Rte_Task_100ms() */
void Swc_Pot_Run100ms(void)
{
    uint16 raw;
    uint8  percent;

    /* Ask the lower layers for a fresh reading (via RTE) */
    if (Rte_Call_PotPort_Read(&raw, &percent) == E_OK)
    {
        /* Publish the result so other runnables can use it */
        Rte_Write_PotOut_Raw(raw);
        Rte_Write_PotOut_Percent(percent);
    }
    /* On error keep the previous value instead of publishing garbage */
}
