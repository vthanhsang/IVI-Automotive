/**
 * @file    EcuM.c
 * @layer   Services
 * @brief   Start-up sequence: lower layers first, upper layers last.
 */
#include "EcuM.h"
#include "Mcu.h"
#include "Port.h"
#include "Pwm.h"
#include "Can.h"
#include "Button.h"
#include "Servo.h"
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
    Mcu_Init();          /* Cycle counter / time base                   */
    Port_Init();         /* Pin modes (servo, light, buttons)           */
    (void)Pwm_Init();    /* TIM2 50 Hz PWM for the servo                */
    (void)Can_Init();    /* CAN1 bit timing, pins, filter, start        */

    /* ---- ECUAL: ECU-level abstractions ---- */
    Button_Init();       /* Clear debounce state                        */
    Servo_Init();        /* Servo to the closed position (0 deg)        */
    CanIf_Init();        /* CAN interface state                         */

    /* ---- RTE and OS ---- */
    Rte_Start();         /* Reset signal buffers                        */
    Os_Init();           /* Start task timers                           */
}
