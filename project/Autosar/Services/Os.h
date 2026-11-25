/**
 * @file    Os.h
 * @layer   Services
 * @brief   Minimal cooperative scheduler (periodic tasks, no preemption).
 */
#ifndef OS_H
#define OS_H

#include "Std_Types.h"
#include "Os_Cfg.h"

typedef void (*Os_TaskFctType)(void);   /* A task is a void(void) function */

/* One periodic task */
typedef struct
{
    uint32         periodMs;   /* Call period in milliseconds */
    Os_TaskFctType task;       /* Function to call            */
} Os_TaskCfgType;

extern const Os_TaskCfgType Os_TaskCfg[OS_NUM_TASKS];

void Os_Init(void);       /* Start the task timers                      */
void Os_Schedule(void);   /* Call continuously from main()'s while(1)   */

#endif /* OS_H */
