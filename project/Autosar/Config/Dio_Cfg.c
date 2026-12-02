/**
 * @file    Dio_Cfg.c
 * @layer   Config (MCAL Dio)
 * @brief   Mapping from logical DIO channel to physical pin.
 */
#include "Dio_Cfg.h"

const Dio_ChannelCfgType Dio_ChannelCfg[DIO_NUM_CHANNELS] =
{
    /* DIO_CH_DHT11 */ { GPIOA, GPIO_PIN_6  },
    /* DIO_CH_LED   */ { GPIOC, GPIO_PIN_13 },
	/* DIO_CH_MOTOR1_DIR */ { GPIOB, GPIO_PIN_0  },
	/* DIO_CH_MOTOR2_DIR */ { GPIOB, GPIO_PIN_10 }
};
