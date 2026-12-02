/**
 * @file    Port_Cfg.c
 * @layer   Config (MCAL Port)
 * @brief   Pin configuration used by Port_Init() on ECU 2 (Body Control).
 *
 * Pin map of this ECU:
 *   PA1  servo signal (TIM2_CH2 PWM)       PB0  cabin light output
 *   PB12 door button (to GND)              PB13 light button (to GND)
 *   PB8/PB9 CAN RX/TX (configured by the Can driver itself)
 */
#include "Port_Cfg.h"

const Port_PinCfgType Port_PinCfg[PORT_NUM_PINS] =
{
    /* PA1 : servo PWM output, controlled by timer TIM2 channel 2 */
    { GPIOA, GPIO_PIN_1,  GPIO_MODE_AF_PP,     GPIO_NOPULL, GPIO_SPEED_FREQ_HIGH, STD_LOW },

    /* PB0 : cabin light (LED through a resistor, or a MOSFET gate), active HIGH */
    { GPIOB, GPIO_PIN_0,  GPIO_MODE_OUTPUT_PP, GPIO_NOPULL, GPIO_SPEED_FREQ_LOW,  STD_LOW },

    /* PB12: door push button. Internal pull-up: released = HIGH, pressed = LOW */
    { GPIOB, GPIO_PIN_12, GPIO_MODE_INPUT,     GPIO_PULLUP, GPIO_SPEED_FREQ_LOW,  STD_HIGH },

    /* PB13: light push button. Internal pull-up: released = HIGH, pressed = LOW */
    { GPIOB, GPIO_PIN_13, GPIO_MODE_INPUT,     GPIO_PULLUP, GPIO_SPEED_FREQ_LOW,  STD_HIGH }
};
