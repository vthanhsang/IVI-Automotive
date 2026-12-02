/**
 * @file    Os.c
 * @layer   Services
 * @brief   Scheduler implementation based on the millisecond tick.
 *
 * Tasks run one after another in the main loop. A long task (for example
 * the 25 ms DHT11 read) delays the others by the same amount.
 */
#include "Os.h"
#include "Mcu.h"

/* Time (ms) at which each task last ran */
static uint32 Os_LastRunMs[OS_NUM_TASKS];

/* Set all "last run" times to now so the first run happens after one period */
void Os_Init(void)
{
    uint8  i;
    uint32 now = Mcu_GetTickMs();

    for (i = 0u; i < OS_NUM_TASKS; i++)
    {
        Os_LastRunMs[i] = now;
    }
}

/* Run every task whose period has elapsed */
void Os_Schedule(void)
{
    uint8  i;
    uint32 now = Mcu_GetTickMs();

    for (i = 0u; i < OS_NUM_TASKS; i++)
    {
        /* Unsigned subtraction is safe when the tick counter wraps */
        if ((now - Os_LastRunMs[i]) >= Os_TaskCfg[i].periodMs)
        {
            Os_LastRunMs[i] = now;
            Os_TaskCfg[i].task();
        }
    }
}
