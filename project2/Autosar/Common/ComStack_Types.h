/**
 * @file    ComStack_Types.h
 * @layer   Common
 * @brief   Types shared by the communication stack (CanIf, RTE, ...).
 *
 * A "PDU" (Protocol Data Unit) is one message: a pointer to the payload
 * bytes plus its length. Upper layers only know PDU IDs, never CAN IDs.
 */
#ifndef COMSTACK_TYPES_H
#define COMSTACK_TYPES_H

#include "Std_Types.h"

typedef uint8 PduIdType;       /* Logical ID of a PDU (index into a config table) */
typedef uint8 PduLengthType;   /* Payload length in bytes                         */

typedef struct
{
    const uint8   *SduDataPtr; /* Pointer to the payload bytes */
    PduLengthType  SduLength;  /* Number of valid bytes        */
} PduInfoType;

#endif /* COMSTACK_TYPES_H */
