/**
 * @file    Port_Cfg.h
 * @layer   Config (MCAL Port)
 * @brief   Pin configuration table type for the Port driver.
 */
#ifndef PORT_CFG_H
#define PORT_CFG_H

#include "Std_Types.h"
#include "stm32f1xx_hal.h"

#define PORT_NUM_PINS   4u   /* Number of entries in Port_PinCfg[] */

/* One entry = full configuration of one pin */
typedef struct
{
    GPIO_TypeDef *port;        /* GPIO port (GPIOA, GPIOB, ...)              */
    uint16        pin;         /* Pin mask (GPIO_PIN_x)                      */
    uint32        mode;        /* GPIO mode (analog, output OD/PP, ...)      */
    uint32        pull;        /* Pull-up / pull-down / none                 */
    uint32        speed;       /* Output speed                               */
    uint8         initLevel;   /* Initial level, only used for output modes  */
} Port_PinCfgType;

extern const Port_PinCfgType Port_PinCfg[PORT_NUM_PINS];

#endif /* PORT_CFG_H */
