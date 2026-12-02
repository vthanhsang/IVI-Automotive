/**
 * @file    Servo.h
 * @layer   ECUAL
 * @brief   Hobby servo (SG90) with smooth movement, angle 0..180 degrees.
 */
#ifndef SERVO_H
#define SERVO_H

#include "Std_Types.h"

#define SERVO_ANGLE_MAX   180u   /* Highest accepted angle */

void  Servo_Init(void);                    /* Move to the start angle (0 deg)           */
void  Servo_SetTarget(uint8 angle);        /* Set the angle to move to (clamped 0..180) */
uint8 Servo_GetAngle(void);                /* Current angle (changes while moving)      */
void  Servo_MainFunction(void);            /* Call every 20 ms (scheduled by the OS)    */

#endif /* SERVO_H */
