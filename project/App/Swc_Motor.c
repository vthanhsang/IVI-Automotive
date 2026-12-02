/**
* @file    Swc_Motor.c
* @layer   Application (SWC)
* @brief   Drives both motors with the speed potentiometer value (0..180).
*          Speed ramps up/down smoothly for the demo. Forward only.
*/
#include "Swc_Motor.h"
#include "Rte.h"

#define SWC_MOTOR_DEADBAND  5u    /* below this the pot is treated as 0 (ADC noise) */
#define SWC_MOTOR_STEP      10u   /* max change per 100 ms, scale 0..180            */

static uint8 currentSpeed = 0u;

void Swc_Motor_Run100ms(void)
{
    uint8 target = Rte_Read_SpeedIn_Value();

    if (target < SWC_MOTOR_DEADBAND)
    {
        target = 0u;
    }

    if ((uint16)currentSpeed + SWC_MOTOR_STEP < target)
    {
        currentSpeed += SWC_MOTOR_STEP;
    }
    else if (currentSpeed > (uint16)target + SWC_MOTOR_STEP)
    {
        currentSpeed -= SWC_MOTOR_STEP;
    }
    else
    {
        currentSpeed = target;
    }

    (void)Rte_Call_MotorPort_Set(0u, currentSpeed, 0u);   /* motor 1: forward */
    (void)Rte_Call_MotorPort_Set(1u, currentSpeed, 0u);   /* motor 2: forward */
}
