/**
 * @file    Can_Cfg.c
 * @layer   Config (MCAL Can)
 * @brief   CAN bit timing: 125 kbit/s.
 *
 * Bit rate calculation (APB1 = 36 MHz on STM32F103 @ 72 MHz SYSCLK):
 *   1 bit = 1 (sync) + BS1 (15) + BS2 (2) = 18 time quanta
 *   Bit rate = 36 MHz / prescaler (16) / 18 tq = 125 kbit/s
 *   Sample point = (1 + 15) / 18 = 88.9 %
 *
 * IMPORTANT: every node on the bus (the other STM32 and the Raspberry Pi
 * can0 interface) must use the same 125000 bit/s.
 */
#include "Can_Cfg.h"

const Can_ControllerCfgType Can_ControllerCfg =
{
    16u,              /* prescaler     */
    CAN_SJW_1TQ,      /* syncJumpWidth */
    CAN_BS1_15TQ,     /* timeSeg1      */
    CAN_BS2_2TQ,      /* timeSeg2      */
    CAN_MODE_NORMAL   /* mode          */
};
