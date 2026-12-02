/**
 * @file    Dio_Cfg.c
 * @layer   Config (MCAL Dio)
 * @brief   Mapping from logical DIO channel to physical pin (ECU 2).
 */
#include "Dio_Cfg.h"

const Dio_ChannelCfgType Dio_ChannelCfg[DIO_NUM_CHANNELS] =
{
    /* DIO_CH_LIGHT     */ { GPIOB, GPIO_PIN_0  },
    /* DIO_CH_BTN_DOOR  */ { GPIOB, GPIO_PIN_12 },
    /* DIO_CH_BTN_LIGHT */ { GPIOB, GPIO_PIN_13 }
};
