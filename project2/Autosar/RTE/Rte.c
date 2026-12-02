/**
 * @file    Rte.c
 * @layer   RTE
 * @brief   Glue between the software components (App) and the BSW.
 *
 * - Holds the signal buffers shared between runnables.
 * - Forwards client/server calls to ECUAL modules.
 * - Hides CanIf PDU IDs from the SWCs.
 */
#include "Rte.h"
#include "Button.h"
#include "Servo.h"
#include "Light.h"
#include "CanIf.h"
#include "Swc_BodyControl.h"
#include "Swc_BodyComm.h"

/* ------------------------------------------------------------------
 * Signal buffers.
 * Global + volatile ON PURPOSE so they can be added to the
 * "Live Expressions" window of CubeIDE while debugging.
 * ------------------------------------------------------------------ */
volatile uint8 Rte_DoorState  = DOOR_CLOSED;   /* Door target state (0 closed, 1 open) */
volatile uint8 Rte_LightState = LIGHT_OFF;     /* Light state (0 off, 1 on)            */
volatile uint8 Rte_DoorAngle  = 0u;            /* Current servo angle 0..180           */

volatile uint8 Rte_DoorReq      = BODY_REQ_NONE;   /* Pending door request from CAN    */
volatile uint8 Rte_DoorReqNew   = 0u;              /* 1 = request not yet consumed     */
volatile uint8 Rte_LightReq     = BODY_REQ_NONE;   /* Pending light request from CAN   */
volatile uint8 Rte_LightReqNew  = 0u;              /* 1 = request not yet consumed     */

volatile uint8 Rte_CmdData[8];          /* Last received command payload     */
volatile uint8 Rte_CmdLen      = 0u;    /* Length of the last command        */
volatile uint8 Rte_CmdNew      = 0u;    /* 1 = command not yet read by SWC   */
volatile uint8 Rte_CmdRxCount  = 0u;    /* Number of commands received       */

volatile uint8 Rte_CanTec    = 0u;      /* CAN transmit error counter        */
volatile uint8 Rte_CanRec    = 0u;      /* CAN receive error counter         */
volatile uint8 Rte_CanLec    = 0u;      /* CAN last error code               */
volatile uint8 Rte_CanBusOff = 0u;      /* 1 = CAN controller bus-off        */

/* Reset every signal to a known value at start-up */
void Rte_Start(void)
{
    uint8 i;

    Rte_DoorState  = DOOR_CLOSED;
    Rte_LightState = LIGHT_OFF;
    Rte_DoorAngle  = 0u;

    Rte_DoorReq     = BODY_REQ_NONE;
    Rte_DoorReqNew  = 0u;
    Rte_LightReq    = BODY_REQ_NONE;
    Rte_LightReqNew = 0u;

    for (i = 0u; i < 8u; i++)
    {
        Rte_CmdData[i] = 0u;
    }
    Rte_CmdLen     = 0u;
    Rte_CmdNew     = 0u;
    Rte_CmdRxCount = 0u;
}

/* ------------------------------------------------------------------
 * Task bodies: the order of the runnables inside a task is the order
 * of execution.
 * ------------------------------------------------------------------ */
void Rte_Task_10ms(void)
{
    Swc_BodyComm_Run10ms();      /* 1. Decode a received CAN command      */
    Swc_BodyControl_Run10ms();   /* 2. Apply buttons + commands to outputs */
}

void Rte_Task_100ms(void)
{
    Swc_BodyComm_Run100ms();     /* Send the status frame                 */
}

void Rte_Task_1000ms(void)
{
    Swc_BodyComm_Run1000ms();    /* Refresh CAN diagnostics               */
}

/* ------------------------------------------------------------------
 * Client/Server calls
 * ------------------------------------------------------------------ */
uint8 Rte_Call_DoorButtonPort_WasPressed(void)
{
    return Button_GetPressEvent(BUTTON_DOOR);
}

uint8 Rte_Call_LightButtonPort_WasPressed(void)
{
    return Button_GetPressEvent(BUTTON_LIGHT);
}

void Rte_Call_DoorServoPort_SetTarget(uint8 angle)
{
    Servo_SetTarget(angle);
}

uint8 Rte_Call_DoorServoPort_GetAngle(void)
{
    return Servo_GetAngle();
}

void Rte_Call_LightPort_Set(uint8 on)
{
    Light_Set(on);
}

/* Build a PduInfoType and hand it to CanIf together with the PDU ID */
Std_ReturnType Rte_Call_CanTxPort_SendBodyStatus(const uint8 *data, uint8 length)
{
    PduInfoType pdu;

    pdu.SduDataPtr = data;
    pdu.SduLength  = length;
    return CanIf_Transmit(CANIF_TXPDU_BODY_STATUS, &pdu);
}

void Rte_Call_CanDiagPort_Get(uint8 *tec, uint8 *rec, uint8 *lec, uint8 *busOff)
{
    CanIf_ControllerStatusType s;

    CanIf_GetControllerStatus(&s);
    *tec    = s.tec;
    *rec    = s.rec;
    *lec    = s.lec;
    *busOff = s.busOff;
}

/* ------------------------------------------------------------------
 * CAN receive path: CanIf -> RTE (runs in the main loop context,
 * called from Can_MainFunction_Read, so no interrupt protection needed)
 * ------------------------------------------------------------------ */
void Rte_CanIfRxIndication(PduIdType rxPduId, const PduInfoType *pduInfo)
{
    uint8 i;
    uint8 len;

    if ((rxPduId == CANIF_RXPDU_BODY_CMD) && (pduInfo != NULL_PTR))
    {
        len = (pduInfo->SduLength > 8u) ? 8u : pduInfo->SduLength;

        for (i = 0u; i < len; i++)
        {
            Rte_CmdData[i] = pduInfo->SduDataPtr[i];
        }
        Rte_CmdLen = len;
        Rte_CmdNew = 1u;        /* Mark as "new data" for the SWC */
        Rte_CmdRxCount++;
    }
}

/* ------------------------------------------------------------------
 * Sender/Receiver accessors
 * ------------------------------------------------------------------ */

/* Returns E_OK only once per received command (like "RTE_E_NO_DATA" otherwise) */
Std_ReturnType Rte_Read_CanIn_Command(uint8 *data, uint8 *length)
{
    uint8 i;

    if (Rte_CmdNew == 0u)
    {
        return E_NOT_OK;        /* Nothing new since the last read */
    }

    for (i = 0u; i < Rte_CmdLen; i++)
    {
        data[i] = Rte_CmdData[i];
    }
    *length    = Rte_CmdLen;
    Rte_CmdNew = 0u;            /* Consume the command */
    return E_OK;
}

void Rte_Write_CanDiagOut(uint8 tec, uint8 rec, uint8 lec, uint8 busOff)
{
    Rte_CanTec    = tec;
    Rte_CanRec    = rec;
    Rte_CanLec    = lec;
    Rte_CanBusOff = busOff;
}

/* ---- Requests (event semantics: each request is delivered once) ---- */
void Rte_Write_BodyReqOut_Door(uint8 request)
{
    Rte_DoorReq    = request;
    Rte_DoorReqNew = 1u;
}

void Rte_Write_BodyReqOut_Light(uint8 request)
{
    Rte_LightReq    = request;
    Rte_LightReqNew = 1u;
}

Std_ReturnType Rte_Read_BodyReqIn_Door(uint8 *request)
{
    if (Rte_DoorReqNew == 0u)
    {
        return E_NOT_OK;
    }
    *request       = Rte_DoorReq;
    Rte_DoorReqNew = 0u;        /* Consume the request */
    return E_OK;
}

Std_ReturnType Rte_Read_BodyReqIn_Light(uint8 *request)
{
    if (Rte_LightReqNew == 0u)
    {
        return E_NOT_OK;
    }
    *request        = Rte_LightReq;
    Rte_LightReqNew = 0u;       /* Consume the request */
    return E_OK;
}

/* ---- Status (last value semantics) ---- */
void  Rte_Write_BodyStatusOut_Door(uint8 state)   { Rte_DoorState  = state; }
void  Rte_Write_BodyStatusOut_Light(uint8 state)  { Rte_LightState = state; }
void  Rte_Write_BodyStatusOut_Angle(uint8 angle)  { Rte_DoorAngle  = angle; }
uint8 Rte_Read_BodyStatusIn_Door(void)            { return Rte_DoorState;  }
uint8 Rte_Read_BodyStatusIn_Light(void)           { return Rte_LightState; }
uint8 Rte_Read_BodyStatusIn_Angle(void)           { return Rte_DoorAngle;  }
