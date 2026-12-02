/**
 * @file    CanIf_Cfg.h
 * @layer   Config (ECUAL CanIf)
 * @brief   PDU tables of the CAN Interface (ECU 2 - Body Control).
 *
 * CAN frame map of this ECU (standard 11-bit IDs, 125 kbit/s):
 *
 *  Dir | CAN ID | DLC | Payload
 *  ----+--------+-----+----------------------------------------------------
 *  RX  | 0x210  | >=2 | COMMAND (sent by the Raspberry Pi / Qt):
 *      |        |     |  [0] door  : 0 = close, 1 = open, 0xFF = no change
 *      |        |     |  [1] light : 0 = off,   1 = on,   0xFF = no change
 *  TX  | 0x211  |  3  | STATUS (every 100 ms):
 *      |        |     |  [0] door state  : 0 = closed, 1 = open (target)
 *      |        |     |  [1] light state : 0 = off,    1 = on
 *      |        |     |  [2] door angle  : current servo angle 0..180
 *
 * IDs do not collide with ECU 1 (0x101..0x103 TX, 0x200 RX).
 */
#ifndef CANIF_CFG_H
#define CANIF_CFG_H

#include "Std_Types.h"
#include "ComStack_Types.h"

/* ---- Transmit PDUs: logical ID = index into CanIf_TxPduCfg[] ---- */
#define CANIF_TXPDU_BODY_STATUS   0u
#define CANIF_NUM_TXPDU           1u

/* ---- Receive PDUs: logical ID = index into CanIf_RxPduCfg[] ---- */
#define CANIF_RXPDU_BODY_CMD      0u
#define CANIF_NUM_RXPDU           1u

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
    uint8                     minDlc;         /* Shorter frames are dropped         */
    CanIf_RxIndicationFctType upperLayerCbk;  /* Called when the frame is received  */
} CanIf_RxPduCfgType;

extern const CanIf_TxPduCfgType CanIf_TxPduCfg[CANIF_NUM_TXPDU];
extern const CanIf_RxPduCfgType CanIf_RxPduCfg[CANIF_NUM_RXPDU];

#endif /* CANIF_CFG_H */
