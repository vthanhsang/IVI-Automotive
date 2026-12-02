/**
 * @file    Dio.c
 * @layer   MCAL
 * @brief   Digital I/O driver (wraps the HAL GPIO functions).
 */
#include "Dio.h"

/**
 * Read the current level of a channel.
 * Returns STD_LOW for an invalid channel ID.
 */
Dio_LevelType Dio_ReadChannel(Dio_ChannelType channelId)
{
    Dio_LevelType level = STD_LOW;

    if (channelId < DIO_NUM_CHANNELS)
    {
        level = (HAL_GPIO_ReadPin(Dio_ChannelCfg[channelId].port,
                                  Dio_ChannelCfg[channelId].pin) == GPIO_PIN_SET)
                ? STD_HIGH : STD_LOW;
    }
    return level;
}

/**
 * Drive a channel to STD_HIGH or STD_LOW.
 * For an open-drain pin, STD_HIGH releases the line (pull-up makes it high).
 */
void Dio_WriteChannel(Dio_ChannelType channelId, Dio_LevelType level)
{
    if (channelId < DIO_NUM_CHANNELS)
    {
        HAL_GPIO_WritePin(Dio_ChannelCfg[channelId].port,
                          Dio_ChannelCfg[channelId].pin,
                          (level == STD_HIGH) ? GPIO_PIN_SET : GPIO_PIN_RESET);
    }
}
