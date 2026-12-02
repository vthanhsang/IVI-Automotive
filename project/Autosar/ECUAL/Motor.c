/**
* @file    Motor.c
* @layer   ECUAL
* @brief   DRV8833 H-bridge: xIN1 = PWM, xIN2 = direction.
*
*   FWD: IN2 = 0, IN1 = PWM(d)        -> drive d, coast the rest
*   REV: IN2 = 1, IN1 = PWM(1 - d)    -> IN1=0 is reverse, IN1=1 is brake,
*                                        so the duty must be inverted
*   speed 0 -> coast (both inputs low)
*/
#include "Motor.h"
#include "Pwm.h"
#include "Dio.h"
#include "Dio_Cfg.h"

/* 3600 ticks / 180 = 20 ticks per speed step */
#define MOTOR_TICKS_PER_STEP  (PWM_PERIOD_TICKS / MOTOR_SPEED_MAX)

static const uint8 Motor_PwmCh[2] = { PWM_CH_MOTOR1,     PWM_CH_MOTOR2     };
static const uint8 Motor_DirCh[2] = { DIO_CH_MOTOR1_DIR, DIO_CH_MOTOR2_DIR };

void Motor_Init(void)
{
    (void)Motor_Set(MOTOR_1, 0u, MOTOR_DIR_FWD);
    (void)Motor_Set(MOTOR_2, 0u, MOTOR_DIR_FWD);
}

Std_ReturnType Motor_Set(uint8 motorId, uint8 speed, uint8 dir)
{
    uint16 duty;

    if (motorId > MOTOR_2) { return E_NOT_OK; }
    if (speed > MOTOR_SPEED_MAX) { speed = MOTOR_SPEED_MAX; }

    duty = (uint16)((uint16)speed * MOTOR_TICKS_PER_STEP);

    if ((speed == 0u) || (dir == MOTOR_DIR_FWD))
    {
        Dio_WriteChannel(Motor_DirCh[motorId], STD_LOW);
        Pwm_SetDuty(Motor_PwmCh[motorId], duty);                    /* 0 = coast */
    }
    else
    {
        Dio_WriteChannel(Motor_DirCh[motorId], STD_HIGH);
        Pwm_SetDuty(Motor_PwmCh[motorId], (uint16)(PWM_PERIOD_TICKS - duty));
    }
    return E_OK;
}
