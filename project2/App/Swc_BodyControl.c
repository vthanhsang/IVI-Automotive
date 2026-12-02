/**
 * @file    Swc_BodyControl.c
 * @layer   Application (SWC)
 * @brief   Door (servo) and cabin light logic.
 *
 * Inputs : door button, light button (toggle), CAN requests (set explicitly)
 * Outputs: servo target angle, light output, status signals
 *
 * If a button press and a CAN request arrive in the same 10 ms cycle,
 * the CAN request is applied last and therefore wins.
 */
#include "Swc_BodyControl.h"
#include "Rte.h"

#define DOOR_ANGLE_CLOSED   0u    /* Servo angle when the door is closed */
#define DOOR_ANGLE_OPEN     90u   /* Servo angle when the door is open   */

static uint8 Swc_DoorState  = DOOR_CLOSED;   /* Current door target */
static uint8 Swc_LightState = LIGHT_OFF;     /* Current light state */

/* Runnable: executed every 10 ms by Rte_Task_10ms() */
void Swc_BodyControl_Run10ms(void)
{
    uint8 request;

    /* ---- 1. Push buttons: each press toggles the state ---- */
    if (Rte_Call_DoorButtonPort_WasPressed() != 0u)
    {
        Swc_DoorState = (Swc_DoorState == DOOR_CLOSED) ? DOOR_OPEN : DOOR_CLOSED;
    }

    if (Rte_Call_LightButtonPort_WasPressed() != 0u)
    {
        Swc_LightState = (Swc_LightState == LIGHT_OFF) ? LIGHT_ON : LIGHT_OFF;
    }

    /* ---- 2. CAN requests: set the state explicitly ---- */
    if (Rte_Read_BodyReqIn_Door(&request) == E_OK)
    {
        /* Ignore BODY_REQ_NONE (0xFF) and any other invalid value */
        if ((request == DOOR_CLOSED) || (request == DOOR_OPEN))
        {
            Swc_DoorState = request;
        }
    }

    if (Rte_Read_BodyReqIn_Light(&request) == E_OK)
    {
        if ((request == LIGHT_OFF) || (request == LIGHT_ON))
        {
            Swc_LightState = request;
        }
    }

    /* ---- 3. Drive the outputs through the RTE ---- */
    Rte_Call_DoorServoPort_SetTarget((Swc_DoorState == DOOR_OPEN) ? DOOR_ANGLE_OPEN
                                                                  : DOOR_ANGLE_CLOSED);
    Rte_Call_LightPort_Set(Swc_LightState);

    /* ---- 4. Publish the status for the CAN transmit runnable ---- */
    Rte_Write_BodyStatusOut_Door(Swc_DoorState);
    Rte_Write_BodyStatusOut_Light(Swc_LightState);
    Rte_Write_BodyStatusOut_Angle(Rte_Call_DoorServoPort_GetAngle());
}
