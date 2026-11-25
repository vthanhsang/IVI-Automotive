/**
 * @file    Can_Cfg.h
 * @layer   Config (MCAL Can)
 * @brief   Bit-timing configuration type for the CAN controller.
 */
#ifndef CAN_CFG_H
#define CAN_CFG_H

#include "Std_Types.h"
#include "stm32f1xx_hal.h"

typedef struct
{
    uint32 prescaler;       /* Baud rate prescaler (1..1024)        */
    uint32 syncJumpWidth;   /* Resynchronisation jump width (SJW)   */
    uint32 timeSeg1;        /* Time segment 1 (BS1)                 */
    uint32 timeSeg2;        /* Time segment 2 (BS2)                 */
    uint32 mode;            /* CAN_MODE_NORMAL / LOOPBACK / SILENT  */
} Can_ControllerCfgType;

extern const Can_ControllerCfgType Can_ControllerCfg;

#endif /* CAN_CFG_H */
