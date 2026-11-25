/**
 * @file    Led.h
 * @layer   ECUAL
 * @brief   Onboard LED (PC13) abstraction.
 */
#ifndef LED_H
#define LED_H

#include "Std_Types.h"

void Led_Set(uint8 on);   /* on != 0 -> LED lit, on == 0 -> LED off */

#endif /* LED_H */
