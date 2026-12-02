/**
 * @file    Port.h
 * @layer   MCAL
 * @brief   Port driver: configures the mode of every used pin.
 */
#ifndef PORT_H
#define PORT_H

#include "Std_Types.h"
#include "Port_Cfg.h"

void Port_Init(void);   /* Apply Port_PinCfg[] to the hardware */

#endif /* PORT_H */
