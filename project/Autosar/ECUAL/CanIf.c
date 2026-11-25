/**
 * @file    CanIf.c
 * @layer   ECUAL
 * @brief   CAN Interface implementation.
 */
#include "CanIf.h"
#include "Can.h"

/* Nothing to initialise yet; kept so EcuM can follow the standard
 * init sequence and so state (e.g. controller modes) can be added later. */
void CanIf_Init(void)
{
}

/**
 * Transmit the PDU identified by @p txPduId.
 * The CAN ID and the expected length come from CanIf_TxPduCfg[].
 * @return E_OK if the frame was queued, E_NOT_OK otherwise
 *         (invalid ID, wrong length, or driver busy).
 */
Std_ReturnType CanIf_Transmit(PduIdType txPduId, const PduInfoType *pduInfo)
{
    Can_PduType    canPdu;
    Std_ReturnType ret;

    if ((txPduId >= CANIF_NUM_TXPDU) || (pduInfo == NULL_PTR) ||
        (pduInfo->SduDataPtr == NULL_PTR))
    {
        return E_NOT_OK;
    }

    /* Reject frames whose length differs from the configured DLC */
    if (pduInfo->SduLength != CanIf_TxPduCfg[txPduId].dlc)
    {
        return E_NOT_OK;
    }

    /* Translate PDU -> CAN frame */
    canPdu.id     = CanIf_TxPduCfg[txPduId].canId;
    canPdu.length = pduInfo->SduLength;
    canPdu.sdu    = pduInfo->SduDataPtr;

    ret = Can_Write(0u, &canPdu);

    /* CAN_BUSY and E_NOT_OK are both reported as E_NOT_OK upwards */
    return (ret == E_OK) ? E_OK : E_NOT_OK;
}

/**
 * Called by the Can driver for every received frame.
 * Searches the RX table for the CAN ID; if found and long enough, the
 * configured upper-layer callback is invoked with the PDU ID.
 * Frames with unknown IDs are silently dropped.
 */
void CanIf_RxIndication(uint32 canId, uint8 dlc, const uint8 *data)
{
    uint8       i;
    PduInfoType pdu;

    for (i = 0u; i < CANIF_NUM_RXPDU; i++)
    {
        const CanIf_RxPduCfgType *cfg = &CanIf_RxPduCfg[i];

        if ((cfg->canId == canId) && (dlc >= cfg->minDlc))
        {
            pdu.SduDataPtr = data;
            pdu.SduLength  = dlc;

            if (cfg->upperLayerCbk != NULL_PTR)
            {
                cfg->upperLayerCbk((PduIdType)i, &pdu);
            }
            break;   /* IDs are unique, stop searching */
        }
    }
}

/* Pass the controller diagnostics from the driver to the upper layer */
void CanIf_GetControllerStatus(CanIf_ControllerStatusType *status)
{
    Can_StatusType s;

    if (status == NULL_PTR)
    {
        return;
    }

    Can_GetStatus(&s);
    status->tec    = s.tec;
    status->rec    = s.rec;
    status->lec    = s.lec;
    status->busOff = s.busOff;
}
