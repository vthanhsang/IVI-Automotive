/**
 * @file    Mcu.h
 * @layer   MCAL
 * @brief   MCU driver: time base services (ms tick, cycle counter, us delay).
 */
#ifndef MCU_H
#define MCU_H

#include "Std_Types.h"

void   Mcu_Init(void);                      /* Enable the DWT cycle counter     */
uint32 Mcu_GetTickMs(void);                 /* Milliseconds since start-up      */
uint32 Mcu_GetCycleCount(void);             /* Raw CPU cycle counter value      */
uint32 Mcu_ElapsedUs(uint32 startCycles);   /* Microseconds since startCycles   */
void   Mcu_DelayUs(uint32 us);              /* Busy-wait delay in microseconds  */

#endif /* MCU_H */
