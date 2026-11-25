/**
 * @file    Swc_Speed.c
 * @layer   Application (SWC)
 * @brief   Reads the speed potentiometer and publishes it as RTE signals.
 */
#include "Swc_Speed.h"
#include "Rte.h"

/* Runnable: executed every 100 ms by Rte_Task_100ms() */
void Swc_Speed_Run100ms(void)
{
    uint16 raw;
    uint8  speed;

    if (Rte_Call_SpeedPort_Read(&raw, &speed) == E_OK)
    {
        Rte_Write_SpeedOut_Raw(raw);
        Rte_Write_SpeedOut_Value(speed);   /* 0..180 */
    }
    /* On error keep the previous value instead of publishing garbage */
}
