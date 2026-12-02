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
#include "Pot.h"
#include "Speed.h"
#include "Dht11.h"
#include "Led.h"
#include "CanIf.h"
#include "Motor.h"
#include "Swc_Pot.h"
#include "Swc_Speed.h"
#include "Swc_Motor.h"
#include "Swc_Climate.h"
#include "Swc_CanComm.h"

/* ------------------------------------------------------------------
 * Signal buffers.
 * They are global + volatile ON PURPOSE so they can be added to the
 * "Live Expressions" window of CubeIDE while debugging.
 * ------------------------------------------------------------------ */
volatile uint16         Rte_PotRaw        = 0u;       /* Pot raw ADC value 0..4095    */
volatile uint8          Rte_PotPercent    = 0u;       /* Pot position 0..100 %        */
volatile uint16         Rte_SpeedRaw      = 0u;       /* Speed pot raw ADC 0..4095    */
volatile uint8          Rte_Speed         = 0u;       /* Speed value 0..180           */
volatile uint8          Rte_Temperature   = 0u;       /* DHT11 temperature [degC]     */
volatile uint8          Rte_Humidity      = 0u;       /* DHT11 humidity [%RH]         */
volatile Std_ReturnType Rte_ClimateStatus = E_NOT_OK; /* E_OK = last DHT11 read good  */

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

    Rte_PotRaw        = 0u;
    Rte_PotPercent    = 0u;
    Rte_SpeedRaw      = 0u;
    Rte_Speed         = 0u;
    Rte_Temperature   = 0u;
    Rte_Humidity      = 0u;
    Rte_ClimateStatus = E_NOT_OK;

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
 * of execution (sensor first, then the runnable that uses its value).
 * ------------------------------------------------------------------ */
void Rte_Task_100ms(void)
{
    Swc_Pot_Run100ms();         /* 1. Read the potentiometer              */
    Swc_Speed_Run100ms();       /* 2. Read the speed potentiometer        */
    Swc_Motor_Run100ms();       /* 3. Speed -> motor PWM                  */
    Swc_CanComm_Run100ms();     /* 4. Send on CAN, handle RX command      */
}

void Rte_Task_1000ms(void)
{
    Swc_Climate_Run1000ms();    /* 1. Read the DHT11                      */
    Swc_CanComm_Run1000ms();    /* 2. Send it on CAN, read CAN diagnostics*/
}

/* ------------------------------------------------------------------
 * Client/Server calls
 * ------------------------------------------------------------------ */
Std_ReturnType Rte_Call_PotPort_Read(uint16 *raw, uint8 *percent)
{
    return Pot_Read(raw, percent);
}

Std_ReturnType Rte_Call_SpeedPort_Read(uint16 *raw, uint8 *speed)
{
    return Speed_Read(raw, speed);
}

Std_ReturnType Rte_Call_MotorPort_Set(uint8 motorId, uint8 speed, uint8 dir)
{
    return Motor_Set(motorId, speed, dir);
}

Std_ReturnType Rte_Call_DhtPort_Read(uint8 *temperature, uint8 *humidity)
{
    Dht11_DataType d;
    Std_ReturnType ret = Dht11_Read(&d);

    if (ret == E_OK)
    {
        *temperature = d.temperature;
        *humidity    = d.humidity;
    }
    return ret;
}

void Rte_Call_LedPort_Set(uint8 on)
{
    Led_Set(on);
}

/* Build a PduInfoType and hand it to CanIf together with the PDU ID */
Std_ReturnType Rte_Call_CanTxPort_SendPot(const uint8 *data, uint8 length)
{
    PduInfoType pdu;

    pdu.SduDataPtr = data;
    pdu.SduLength  = length;
    return CanIf_Transmit(CANIF_TXPDU_POT, &pdu);
}

Std_ReturnType Rte_Call_CanTxPort_SendSpeed(const uint8 *data, uint8 length)
{
    PduInfoType pdu;

    pdu.SduDataPtr = data;
    pdu.SduLength  = length;
    return CanIf_Transmit(CANIF_TXPDU_SPEED, &pdu);
}

Std_ReturnType Rte_Call_CanTxPort_SendClimate(const uint8 *data, uint8 length)
{
    PduInfoType pdu;

    pdu.SduDataPtr = data;
    pdu.SduLength  = length;
    return CanIf_Transmit(CANIF_TXPDU_CLIMATE, &pdu);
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

    if ((rxPduId == CANIF_RXPDU_CMD) && (pduInfo != NULL_PTR))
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
void   Rte_Write_PotOut_Raw(uint16 value)     { Rte_PotRaw = value; }
void   Rte_Write_PotOut_Percent(uint8 value)  { Rte_PotPercent = value; }
uint16 Rte_Read_PotIn_Raw(void)               { return Rte_PotRaw; }
uint8  Rte_Read_PotIn_Percent(void)           { return Rte_PotPercent; }

void   Rte_Write_SpeedOut_Raw(uint16 value)   { Rte_SpeedRaw = value; }
void   Rte_Write_SpeedOut_Value(uint8 value)  { Rte_Speed = value; }
uint16 Rte_Read_SpeedIn_Raw(void)             { return Rte_SpeedRaw; }
uint8  Rte_Read_SpeedIn_Value(void)           { return Rte_Speed; }

void           Rte_Write_ClimateOut_Temperature(uint8 value)      { Rte_Temperature = value; }
void           Rte_Write_ClimateOut_Humidity(uint8 value)         { Rte_Humidity = value; }
void           Rte_Write_ClimateOut_Status(Std_ReturnType status) { Rte_ClimateStatus = status; }
uint8          Rte_Read_ClimateIn_Temperature(void)               { return Rte_Temperature; }
uint8          Rte_Read_ClimateIn_Humidity(void)                  { return Rte_Humidity; }
Std_ReturnType Rte_Read_ClimateIn_Status(void)                    { return Rte_ClimateStatus; }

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
