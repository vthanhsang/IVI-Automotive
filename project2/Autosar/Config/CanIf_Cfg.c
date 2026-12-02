/**
 * @file    CanIf_Cfg.c
 * @layer   Config (ECUAL CanIf)
 * @brief   TX/RX PDU tables: which CAN ID belongs to which logical PDU.
 */
#include "CanIf_Cfg.h"
#include "Rte.h"        /* Rte_CanIfRxIndication() is the upper-layer callback */

/* CAN identifiers used on the bus */
#define CANID_BODY_CMD      0x210u   /* Command frame (RX) */
#define CANID_BODY_STATUS   0x211u   /* Status frame  (TX) */

/* TX table: index = CANIF_TXPDU_xxx */
const CanIf_TxPduCfgType CanIf_TxPduCfg[CANIF_NUM_TXPDU] =
{
    /* CANIF_TXPDU_BODY_STATUS */ { CANID_BODY_STATUS, 3u }
};

/* RX table: index = CANIF_RXPDU_xxx */
const CanIf_RxPduCfgType CanIf_RxPduCfg[CANIF_NUM_RXPDU] =
{
    /* CANIF_RXPDU_BODY_CMD */ { CANID_BODY_CMD, 2u, Rte_CanIfRxIndication }
};
