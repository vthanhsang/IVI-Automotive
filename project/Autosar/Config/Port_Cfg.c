/**
 * @file    Port_Cfg.c
 * @layer   Config (MCAL Port)
 * @brief   Pin configuration used by Port_Init().
 *
 * Note: CAN pins (PB8/PB9) are configured by HAL_CAN_MspInit() in
 * Core/Src/stm32f1xx_hal_msp.c, which is called from HAL_CAN_Init().
 */
#include "Port_Cfg.h"

const Port_PinCfgType Port_PinCfg[PORT_NUM_PINS] =
{
    /* PA5 : potentiometer wiper -> ADC1_IN5, must be analog input */
    { GPIOA, GPIO_PIN_5,  GPIO_MODE_ANALOG,    GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_LOW  },

    /* PA4 : speed potentiometer wiper -> ADC1_IN4, must be analog input */
    { GPIOA, GPIO_PIN_4,  GPIO_MODE_ANALOG,    GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_LOW  },

    /* PA6 : DHT11 data line. Open-drain + pull-up so the same pin can
     *       drive LOW (start signal) and be read back. Idle level = HIGH. */
    { GPIOA, GPIO_PIN_6,  GPIO_MODE_OUTPUT_OD, GPIO_PULLUP, GPIO_SPEED_FREQ_HIGH, STD_HIGH },

    /* PC13: onboard LED of the Blue Pill, active LOW -> HIGH = LED off */
    { GPIOC, GPIO_PIN_13, GPIO_MODE_OUTPUT_PP, GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_HIGH },

	/* PA8 : AIN1, TIM1_CH1 PWM motor 1 */
	{ GPIOA, GPIO_PIN_8,  GPIO_MODE_AF_PP,     GPIO_NOPULL, GPIO_SPEED_FREQ_HIGH, STD_LOW },

	/* PB0 : AIN2, chiều motor 1 */
	{ GPIOB, GPIO_PIN_0,  GPIO_MODE_OUTPUT_PP, GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_LOW },

	/* PB1 : BIN1, TIM3_CH4 PWM motor 2 */
	{ GPIOB, GPIO_PIN_1,  GPIO_MODE_AF_PP,     GPIO_NOPULL, GPIO_SPEED_FREQ_HIGH, STD_LOW },

	/* PB10: BIN2, chiều motor 2 */
	{ GPIOB, GPIO_PIN_10, GPIO_MODE_OUTPUT_PP, GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_LOW }


};
