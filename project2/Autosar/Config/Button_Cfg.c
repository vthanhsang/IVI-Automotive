/**
 * @file    Button_Cfg.c
 * @layer   Config (ECUAL Button)
 * @brief   Buttons are wired between the pin and GND with the internal
 *          pull-up, so "pressed" = LOW.
 */
#include "Button_Cfg.h"
#include "Dio_Cfg.h"

const Button_CfgType Button_Cfg[BUTTON_NUM] =
{
    /* BUTTON_DOOR  */ { DIO_CH_BTN_DOOR,  STD_LOW },
    /* BUTTON_LIGHT */ { DIO_CH_BTN_LIGHT, STD_LOW }
};
