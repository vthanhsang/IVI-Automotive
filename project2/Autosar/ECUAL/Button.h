/**
 * @file    Button.h
 * @layer   ECUAL
 * @brief   Push buttons: debouncing and "pressed" events.
 */
#ifndef BUTTON_H
#define BUTTON_H

#include "Std_Types.h"
#include "Button_Cfg.h"

typedef uint8 Button_IdType;   /* BUTTON_DOOR, BUTTON_LIGHT */

void  Button_Init(void);
void  Button_MainFunction(void);                      /* Call every 10 ms (scheduled by the OS) */
uint8 Button_GetPressEvent(Button_IdType buttonId);   /* 1 once per press, then cleared         */

#endif /* BUTTON_H */
