/**
 * @file    Os_Cfg.c
 * @layer   Config (Services Os)
 * @brief   Periodic task table: period in ms + function to call.
 *
 * The order of entries with the same period is the order of execution:
 * first the BSW reads its inputs (CAN, buttons), then the RTE task runs
 * the application logic on that fresh data.
 */
#include "Os.h"
#include "Can.h"
#include "Button.h"
#include "Servo.h"
#include "Rte.h"

const Os_TaskCfgType Os_TaskCfg[OS_NUM_TASKS] =
{
    {   10u, Can_MainFunction_Read },  /* Poll CAN RX FIFO                       */
    {   10u, Button_MainFunction   },  /* Sample + debounce the push buttons     */
    {   10u, Rte_Task_10ms         },  /* Body logic: buttons + CAN commands     */
    {   20u, Servo_MainFunction    },  /* Move the servo smoothly to its target  */
    {  100u, Rte_Task_100ms        },  /* Send the CAN status frame              */
    { 1000u, Rte_Task_1000ms       }   /* CAN diagnostics                        */
};
