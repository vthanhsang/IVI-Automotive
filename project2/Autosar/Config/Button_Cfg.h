/**
 * @file    Button_Cfg.h
 * @layer   Config (ECUAL Button)
 * @brief   Button IDs and debounce time.
 */
#ifndef BUTTON_CFG_H
#define BUTTON_CFG_H

#include "Std_Types.h"

/* Logical button IDs = index into Button_Cfg[] */
#define BUTTON_DOOR     0u
#define BUTTON_LIGHT    1u
#define BUTTON_NUM      2u

/* A new level must be stable for this many Button_MainFunction() calls
 * (called every 10 ms) before it is accepted: 3 x 10 ms = 30 ms. */
#define BUTTON_DEBOUNCE_TICKS   3u

typedef struct
{
    uint8 dioChannel;   /* DIO channel the button is wired to              */
    uint8 activeLevel;  /* Pin level when the button is pressed (STD_LOW)  */
} Button_CfgType;

extern const Button_CfgType Button_Cfg[BUTTON_NUM];

#endif /* BUTTON_CFG_H */
