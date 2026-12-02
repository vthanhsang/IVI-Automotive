/**
 * @file    Port.c
 * @layer   MCAL
 * @brief   Port driver implementation (reads Port_PinCfg[]).
 */
#include "Port.h"

/**
 * Enable the GPIO clocks and configure every pin listed in Port_PinCfg[].
 * Dio_xxx() can only be used after this function has been called.
 */
void Port_Init(void)
{
    uint8 i;
    GPIO_InitTypeDef gpio;

    /* GPIO clocks must be on before touching the registers */
    __HAL_RCC_GPIOA_CLK_ENABLE();
    __HAL_RCC_GPIOB_CLK_ENABLE();
    __HAL_RCC_GPIOC_CLK_ENABLE();
    __HAL_RCC_GPIOD_CLK_ENABLE();

    for (i = 0u; i < PORT_NUM_PINS; i++)
    {
        const Port_PinCfgType *cfg = &Port_PinCfg[i];

        /* Set the output level first so the pin never glitches to a wrong
         * level when it becomes an output */
        if ((cfg->mode == GPIO_MODE_OUTPUT_PP) || (cfg->mode == GPIO_MODE_OUTPUT_OD))
        {
            HAL_GPIO_WritePin(cfg->port, cfg->pin,
                              (cfg->initLevel == STD_HIGH) ? GPIO_PIN_SET : GPIO_PIN_RESET);
        }

        gpio.Pin   = cfg->pin;
        gpio.Mode  = cfg->mode;
        gpio.Pull  = cfg->pull;
        gpio.Speed = cfg->speed;
        HAL_GPIO_Init(cfg->port, &gpio);
    }
}
