/**
 * @file    CanIf.h
 * @layer   ECUAL
 * @brief   CAN Interface: maps logical PDU IDs to CAN IDs.
 *
 * Upper layers (RTE) send/receive by PDU ID only. CanIf looks up the CAN
 * identifier in its configuration tables and uses the Can driver below.
 */
#ifndef CANIF_H
#define CANIF_H

#include "Std_Types.h"
#include "ComStack_Types.h"
#include "CanIf_Cfg.h"

/* Controller status exposed to upper layers (copy of the Can driver data) */
typedef struct
{
    uint8 tec;      /* Transmit error counter */
    uint8 rec;      /* Receive error counter  */
    uint8 lec;      /* Last error code        */
    uint8 busOff;   /* 1 = bus-off            */
} CanIf_ControllerStatusType;

void           CanIf_Init(void);
Std_ReturnType CanIf_Transmit(PduIdType txPduId, const PduInfoType *pduInfo);
void           CanIf_RxIndication(uint32 canId, uint8 dlc, const uint8 *data);
void           CanIf_GetControllerStatus(CanIf_ControllerStatusType *status);

#endif /* CANIF_H */
