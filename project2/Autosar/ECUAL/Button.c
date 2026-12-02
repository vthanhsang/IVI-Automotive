/**
 * @file    Button.c
 * @layer   ECUAL
 * @brief   Debounce state machine for the push buttons.
 *
 * Mechanical buttons bounce for a few milliseconds when pressed. A new level
 * is only accepted after it has been stable for BUTTON_DEBOUNCE_TICKS
 * samples. One accepted press produces exactly ONE event.
 */
#include "Button.h"
#include "Dio.h"

static uint8 Button_Stable[BUTTON_NUM];    /* Debounced state: 1 = pressed          */
static uint8 Button_Counter[BUTTON_NUM];   /* Samples the new level has been seen   */
static uint8 Button_Event[BUTTON_NUM];     /* 1 = press not yet consumed            */

/* Start with "released" and no pending events */
void Button_Init(void)
{
    uint8 i;

    for (i = 0u; i < BUTTON_NUM; i++)
    {
        Button_Stable[i]  = 0u;
        Button_Counter[i] = 0u;
        Button_Event[i]   = 0u;
    }
}

/* Sample every button once. Scheduled every 10 ms. */
void Button_MainFunction(void)
{
    uint8 i;
    uint8 pressedNow;

    for (i = 0u; i < BUTTON_NUM; i++)
    {
        /* Is the pin at its "pressed" level right now? */
        pressedNow = (Dio_ReadChannel(Button_Cfg[i].dioChannel) == Button_Cfg[i].activeLevel)
                     ? 1u : 0u;

        if (pressedNow == Button_Stable[i])
        {
            Button_Counter[i] = 0u;            /* Same as accepted state: nothing to do */
        }
        else
        {
            Button_Counter[i]++;               /* Different level: count how long it lasts */

            if (Button_Counter[i] >= BUTTON_DEBOUNCE_TICKS)
            {
                Button_Stable[i]  = pressedNow;   /* Level accepted */
                Button_Counter[i] = 0u;

                if (pressedNow == 1u)
                {
                    Button_Event[i] = 1u;         /* Falling edge -> one press event */
                }
            }
        }
    }
}

/**
 * Returns 1 if the button was pressed since the last call, otherwise 0.
 * The event is cleared by reading it.
 */
uint8 Button_GetPressEvent(Button_IdType buttonId)
{
    uint8 event = 0u;

    if (buttonId < BUTTON_NUM)
    {
        event = Button_Event[buttonId];
        Button_Event[buttonId] = 0u;
    }
    return event;
}
