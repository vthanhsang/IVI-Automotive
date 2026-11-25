/**
 * @file    Dht11.h
 * @layer   ECUAL
 * @brief   DHT11 temperature/humidity sensor driver (single-wire protocol).
 */
#ifndef DHT11_H
#define DHT11_H

#include "Std_Types.h"

typedef struct
{
    uint8 humidity;      /* Relative humidity in %RH (integer part) */
    uint8 temperature;   /* Temperature in degC (integer part)      */
} Dht11_DataType;

void           Dht11_Init(void);
Std_ReturnType Dht11_Read(Dht11_DataType *data);

#endif /* DHT11_H */
