/**
 * @file    Pot.h
 * @layer   ECUAL
 * @brief   Potentiometer driver: converts the ADC value to a percentage.
 */
#ifndef POT_H
#define POT_H

#include "Std_Types.h"

#define POT_ADC_MAX     4095u   /* Full-scale value of the 12-bit ADC */

/* raw: 0..4095, percent: 0..100 */
Std_ReturnType Pot_Read(uint16 *raw, uint8 *percent);

#endif /* POT_H */
