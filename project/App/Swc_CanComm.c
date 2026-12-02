/**
 * @file    Swc_CanComm.c
 * @layer   Application (SWC)
 * @brief   Signal packing / unpacking for the CAN frames.
 *
 * Frame layout (see CanIf_Cfg.h for CAN IDs):
 *   POT     (TX): [0]=raw low, [1]=raw high, [2]=percent
 *   SPEED   (TX): [0]=speed 0..180, [1]=raw low, [2]=raw high
 *   CLIMATE (TX): [0]=temperature, [1]=humidity, [2]=status (0 = OK)
 *   COMMAND (RX): [0]=LED on/off
 */
#include "Swc_CanComm.h"
#include "Rte.h"

/* Runnable 100 ms: send potentiometer + speed frames, then process RX command */
void Swc_CanComm_Run100ms(void)
{
    uint8  potData[3];
    uint8  speedData[3];
    uint8  rxData[8];
    uint8  rxLen;
    uint16 raw;

    /* ---- TX: potentiometer frame (little endian raw value) ---- */
    raw         = Rte_Read_PotIn_Raw();
    potData[0]  = (uint8)(raw & 0xFFu);         /* Raw value, low byte  */
    potData[1]  = (uint8)((raw >> 8) & 0xFFu);  /* Raw value, high byte */
    potData[2]  = Rte_Read_PotIn_Percent();     /* Percent 0..100       */

    /* Results are ignored on purpose: if the bus is busy, the next cycle
     * (100 ms later) sends a fresh value anyway. */
    (void)Rte_Call_CanTxPort_SendPot(potData, 3u);

    /* ---- TX: speed frame ---- */
    raw           = Rte_Read_SpeedIn_Raw();
    speedData[0]  = Rte_Read_SpeedIn_Value();       /* Speed 0..180         */
    speedData[1]  = (uint8)(raw & 0xFFu);           /* Raw value, low byte  */
    speedData[2]  = (uint8)((raw >> 8) & 0xFFu);    /* Raw value, high byte */

    (void)Rte_Call_CanTxPort_SendSpeed(speedData, 3u);

    /* ---- RX: a new command frame sets the LED ---- */
    if (Rte_Read_CanIn_Command(rxData, &rxLen) == E_OK)
       {
           if (rxLen >= 1u)
           {
               Rte_Call_LedPort_Set((rxData[0] != 0u) ? 1u : 0u);
           }
       }
}

/* Runnable 1000 ms: send the climate frame and refresh CAN diagnostics */
void Swc_CanComm_Run1000ms(void)
{
    uint8 txData[3];
    uint8 tec;
    uint8 rec;
    uint8 lec;
    uint8 busOff;

    /* ---- TX: pack the latest climate signals ---- */
    txData[0] = Rte_Read_ClimateIn_Temperature();
    txData[1] = Rte_Read_ClimateIn_Humidity();
    txData[2] = (uint8)Rte_Read_ClimateIn_Status();   /* 0 = E_OK, 1 = E_NOT_OK */

    (void)Rte_Call_CanTxPort_SendClimate(txData, 3u);

    /* ---- Diagnostics: copy CAN error counters into RTE signals so they
     * can be watched in Live Expressions (Rte_CanTec, Rte_CanBusOff, ...) ---- */
    Rte_Call_CanDiagPort_Get(&tec, &rec, &lec, &busOff);
    Rte_Write_CanDiagOut(tec, rec, lec, busOff);
}
