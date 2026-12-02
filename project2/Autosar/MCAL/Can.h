/**
 * @file    Can.h
 * @layer   MCAL
 * @brief   CAN driver for the bxCAN controller (CAN1, PB8/PB9).
 *
 * Only this driver talks to the HAL CAN functions. The upper layer is the
 * CAN Interface (CanIf), which hides CAN IDs/mailboxes from the rest.
 */
#ifndef CAN_H
#define CAN_H

#include "Std_Types.h"

typedef uint32 Can_IdType;        /* 11-bit standard CAN identifier        */
typedef uint8  Can_HwHandleType;  /* Hardware transmit object (unused: HAL
                                   * manages the 3 mailboxes itself)       */

/* Extra return value of Can_Write(): all TX mailboxes are full */
#define CAN_BUSY    ((Std_ReturnType)0x02u)

/* One CAN message handed to the driver */
typedef struct
{
    Can_IdType   id;       /* CAN identifier        */
    uint8        length;   /* DLC, 0..8             */
    const uint8 *sdu;      /* Pointer to payload    */
} Can_PduType;

/* Controller health information read from the ESR register */
typedef struct
{
    uint8 tec;          /* Transmit error counter              */
    uint8 rec;          /* Receive error counter               */
    uint8 lec;          /* Last error code (0 = no error)      */
    uint8 busOff;       /* 1 = controller is bus-off           */
    uint8 errPassive;   /* 1 = error passive state             */
    uint8 errWarning;   /* 1 = error warning (counter >= 96)   */
} Can_StatusType;

Std_ReturnType Can_Init(void);
Std_ReturnType Can_Write(Can_HwHandleType hth, const Can_PduType *pduInfo);
void           Can_MainFunction_Read(void);
void           Can_GetStatus(Can_StatusType *status);

#endif /* CAN_H */
