/**
 * @file    CanIf_Cfg.h
 * @layer   Config (ECUAL CanIf)
 * @brief   PDU tables of the CAN Interface.
 *
 * CAN frame map of this ECU (all standard 11-bit IDs, 125 kbit/s):
 *
 *  Dir | CAN ID | DLC | Payload
 *  ----+--------+-----+--------------------------------------------------
 *  TX  | 0x101  |  3  | [0]=pot raw low byte, [1]=pot raw high byte,
 *      |        |     | [2]=pot percent (0..100)
 *  TX  | 0x102  |  3  | [0]=temperature degC, [1]=humidity %RH,
 *      |        |     | [2]=status (0 = DHT11 OK, 1 = read error)
 *  TX  | 0x103  |  3  | [0]=speed 0..180, [1]=raw low byte, [2]=raw high byte
 *  RX  | 0x200  | >=1 | [0]=LED command (0 = off, non-zero = on)
 */
#ifndef CANIF_CFG_H
#define CANIF_CFG_H

#include "Std_Types.h"
#include "ComStack_Types.h"

/* ---- Transmit PDUs: logical ID = index into CanIf_TxPduCfg[] ---- */
#define CANIF_TXPDU_POT        0u
#define CANIF_TXPDU_CLIMATE    1u
#define CANIF_TXPDU_SPEED      2u
#define CANIF_NUM_TXPDU        3u

/* ---- Receive PDUs: logical ID = index into CanIf_RxPduCfg[] ---- */
#define CANIF_RXPDU_CMD        0u
#define CANIF_NUM_RXPDU        1u

/* Static configuration of one TX PDU */
typedef struct
{
    uint32 canId;   /* 11-bit CAN identifier */
    uint8  dlc;     /* Fixed payload length  */
} CanIf_TxPduCfgType;

/* Callback type used to notify the upper layer (RTE) of a received PDU */
typedef void (*CanIf_RxIndicationFctType)(PduIdType rxPduId, const PduInfoType *pduInfo);

/* Static configuration of one RX PDU */
typedef struct
{
    uint32                    canId;          /* CAN ID to accept                   */
    uint8                     minDlc;         /* Frames shorter than this are drop. */
    CanIf_RxIndicationFctType upperLayerCbk;  /* Called when the frame is received  */
} CanIf_RxPduCfgType;

extern const CanIf_TxPduCfgType CanIf_TxPduCfg[CANIF_NUM_TXPDU];
extern const CanIf_RxPduCfgType CanIf_RxPduCfg[CANIF_NUM_RXPDU];

#endif /* CANIF_CFG_H */
