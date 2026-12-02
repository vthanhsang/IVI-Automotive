/**
 * @file    Light.h
 * @layer   ECUAL
 * @brief   Cabin light abstraction.
 */
#ifndef LIGHT_H
#define LIGHT_H

#include "Std_Types.h"

void  Light_Set(uint8 on);   /* on != 0 -> light on, on == 0 -> light off */
uint8 Light_Get(void);       /* Last commanded state (1 = on)             */

#endif /* LIGHT_H */
