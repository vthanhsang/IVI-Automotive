/**
 * @file    CanIf_Cfg.c
 * @layer   Config (ECUAL CanIf)
 * @brief   TX/RX PDU tables: which CAN ID belongs to which logical PDU.
 */
#include "CanIf_Cfg.h"
#include "Rte.h"        /* Rte_CanIfRxIndication() is the upper-layer callback */

/* CAN identifiers used on the bus */
#define CANID_POT       0x101u   /* Potentiometer frame */
#define CANID_CLIMATE   0x102u   /* DHT11 frame         */
#define CANID_SPEED     0x103u   /* Speed frame         */
#define CANID_CMD       0x200u   /* Command frame (RX)  */

/* TX table: index = CANIF_TXPDU_xxx */
const CanIf_TxPduCfgType CanIf_TxPduCfg[CANIF_NUM_TXPDU] =
{
    /* CANIF_TXPDU_POT     */ { CANID_POT,     3u },
    /* CANIF_TXPDU_CLIMATE */ { CANID_CLIMATE, 3u },
    /* CANIF_TXPDU_SPEED   */ { CANID_SPEED,   3u }
};

/* RX table: index = CANIF_RXPDU_xxx */
const CanIf_RxPduCfgType CanIf_RxPduCfg[CANIF_NUM_RXPDU] =
{
    /* CANIF_RXPDU_CMD */ { CANID_CMD, 1u, Rte_CanIfRxIndication }
};
