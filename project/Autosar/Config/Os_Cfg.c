/**
 * @file    Os_Cfg.c
 * @layer   Config (Services Os)
 * @brief   Periodic task table: period in ms + function to call.
 *
 * Like in real AUTOSAR, the OS schedules both BSW main functions
 * (Can_MainFunction_Read) and RTE task bodies (Rte_Task_xxx).
 */
#include "Os.h"
#include "Can.h"
#include "Rte.h"

const Os_TaskCfgType Os_TaskCfg[OS_NUM_TASKS] =
{
    {   10u, Can_MainFunction_Read },  /* Poll CAN RX FIFO every 10 ms          */
    {  100u, Rte_Task_100ms        },  /* Potentiometer read + CAN TX + CAN RX  */
    { 1000u, Rte_Task_1000ms       }   /* DHT11 read + CAN TX + diagnostics     */
};
