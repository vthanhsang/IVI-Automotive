/**
 * @file    Swc_BodyComm.c
 * @layer   Application (SWC)
 * @brief   Packing / unpacking of the body ECU CAN frames.
 *
 * Frame layout (see CanIf_Cfg.h for CAN IDs):
 *   COMMAND (RX 0x210): [0]=door request, [1]=light request
 *                       (0/1 = set, 0xFF = no change)
 *   STATUS  (TX 0x211): [0]=door state, [1]=light state, [2]=door angle
 */
#include "Swc_BodyComm.h"
#include "Rte.h"

/* Runnable 10 ms: turn a received command frame into requests */
void Swc_BodyComm_Run10ms(void)
{
    uint8 data[8];
    uint8 len;

    if (Rte_Read_CanIn_Command(data, &len) == E_OK)
    {
        if (len >= 2u)
        {
            /* Hand the requests to the control SWC through the RTE.
             * Invalid values (such as 0xFF) are ignored there. */
            Rte_Write_BodyReqOut_Door(data[0]);
            Rte_Write_BodyReqOut_Light(data[1]);
        }
    }
}

/* Runnable 100 ms: send the current state of the body ECU */
void Swc_BodyComm_Run100ms(void)
{
    uint8 txData[3];

    txData[0] = Rte_Read_BodyStatusIn_Door();    /* 0 = closed, 1 = open     */
    txData[1] = Rte_Read_BodyStatusIn_Light();   /* 0 = off, 1 = on          */
    txData[2] = Rte_Read_BodyStatusIn_Angle();   /* Current servo angle      */

    /* Result ignored on purpose: the next cycle sends fresh data anyway */
    (void)Rte_Call_CanTxPort_SendBodyStatus(txData, 3u);
}

/* Runnable 1000 ms: copy CAN error counters into RTE signals so they can be
 * watched in Live Expressions (Rte_CanTec, Rte_CanBusOff, ...) */
void Swc_BodyComm_Run1000ms(void)
{
    uint8 tec;
    uint8 rec;
    uint8 lec;
    uint8 busOff;

    Rte_Call_CanDiagPort_Get(&tec, &rec, &lec, &busOff);
    Rte_Write_CanDiagOut(tec, rec, lec, busOff);
}
