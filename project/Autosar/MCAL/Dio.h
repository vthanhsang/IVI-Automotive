/**
 * @file    Dio.h
 * @layer   MCAL
 * @brief   Digital I/O driver: read/write a pin by logical channel ID.
 */
#ifndef DIO_H
#define DIO_H

#include "Std_Types.h"
#include "Dio_Cfg.h"

typedef uint8 Dio_ChannelType;   /* Logical channel ID (DIO_CH_xxx) */
typedef uint8 Dio_LevelType;     /* STD_HIGH or STD_LOW             */

Dio_LevelType Dio_ReadChannel(Dio_ChannelType channelId);
void          Dio_WriteChannel(Dio_ChannelType channelId, Dio_LevelType level);

#endif /* DIO_H */
