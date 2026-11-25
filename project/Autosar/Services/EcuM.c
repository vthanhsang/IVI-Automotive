/**
 * @file    EcuM.c
 * @layer   Services
 * @brief   Start-up sequence: lower layers first, upper layers last.
 */
#include "EcuM.h"
#include "Mcu.h"
#include "Port.h"
#include "Adc.h"
#include "Can.h"
#include "Dht11.h"
#include "CanIf.h"
#include "Os.h"
#include "Rte.h"

/**
 * Call once from main() after HAL_Init() and SystemClock_Config().
 * Order matters: a layer must be initialised before the layers above it.
 */
void EcuM_Init(void)
{
    /* ---- MCAL: drivers that touch the hardware ---- */
    Mcu_Init();          /* Cycle counter for microsecond timing        */
    Port_Init();         /* Pin modes (DHT11, LED, ADC pin)             */
    (void)Adc_Init();    /* ADC1 clock, calibration                     */
    (void)Can_Init();    /* CAN1 bit timing, filter, start              */

    /* ---- ECUAL: ECU-level abstractions ---- */
    Dht11_Init();        /* DHT11 line idle HIGH                        */
    CanIf_Init();        /* CAN interface state                         */

    /* ---- RTE and OS ---- */
    Rte_Start();         /* Clear signal buffers                        */
    Os_Init();           /* Start task timers                           */
}
