/**
 * @file    Dio_Cfg.h
 * @layer   Config (MCAL Dio)
 * @brief   Logical DIO channel IDs and the table type mapping them to pins.
 *
 * Upper layers use the channel IDs below; only Dio_Cfg.c knows which
 * physical pin each ID is.
 */
#ifndef DIO_CFG_H
#define DIO_CFG_H

#include "Std_Types.h"
#include "stm32f1xx_hal.h"

/* Logical channel IDs = index into Dio_ChannelCfg[] */
#define DIO_CH_LIGHT        0u   /* Cabin light output (PB0)      */
#define DIO_CH_BTN_DOOR     1u   /* Door push button input (PB12)  */
#define DIO_CH_BTN_LIGHT    2u   /* Light push button input (PB13) */
#define DIO_NUM_CHANNELS    3u

typedef struct
{
    GPIO_TypeDef *port;   /* GPIO port */
    uint16        pin;    /* Pin mask  */
} Dio_ChannelCfgType;

extern const Dio_ChannelCfgType Dio_ChannelCfg[DIO_NUM_CHANNELS];

#endif /* DIO_CFG_H */
