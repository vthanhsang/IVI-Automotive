/**
 * @file    Speed.h
 * @layer   ECUAL
 * @brief   Speed potentiometer: converts the ADC value to a 0..180 scale.
 */
#ifndef SPEED_H
#define SPEED_H

#include "Std_Types.h"

#define SPEED_ADC_MAX   4095u   /* Full-scale value of the 12-bit ADC */
#define SPEED_MAX       180u    /* Top of the speed scale             */

/* raw: 0..4095, speed: 0..180 */
Std_ReturnType Speed_Read(uint16 *raw, uint8 *speed);

#endif /* SPEED_H */
