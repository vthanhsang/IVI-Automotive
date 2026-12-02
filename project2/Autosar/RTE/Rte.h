/**
 * @file    Rte.h
 * @layer   RTE
 * @brief   Runtime Environment: the ONLY interface software components use.
 *
 * Naming follows AUTOSAR:
 *   Rte_Call_<Port>_<Op>     client/server call (SWC -> lower layer)
 *   Rte_Write_<Port>_<Elem>  sender/receiver, write a signal
 *   Rte_Read_<Port>_<Elem>   sender/receiver, read a signal
 */
#ifndef RTE_H
#define RTE_H

#include "Std_Types.h"
#include "ComStack_Types.h"
#include "Rte_Type.h"

void Rte_Start(void);

/* ---- Task bodies, called periodically by the OS ---- */
void Rte_Task_10ms(void);
void Rte_Task_100ms(void);
void Rte_Task_1000ms(void);

/* ---- Client/Server: push buttons (return 1 once per press) ---- */
uint8 Rte_Call_DoorButtonPort_WasPressed(void);
uint8 Rte_Call_LightButtonPort_WasPressed(void);

/* ---- Client/Server: door servo ---- */
void  Rte_Call_DoorServoPort_SetTarget(uint8 angle);
uint8 Rte_Call_DoorServoPort_GetAngle(void);

/* ---- Client/Server: cabin light ---- */
void Rte_Call_LightPort_Set(uint8 on);

/* ---- Client/Server: CAN transmit / diagnostics ---- */
Std_ReturnType Rte_Call_CanTxPort_SendBodyStatus(const uint8 *data, uint8 length);
void           Rte_Call_CanDiagPort_Get(uint8 *tec, uint8 *rec, uint8 *lec, uint8 *busOff);

/* ---- Callback from CanIf when the command frame is received ---- */
void Rte_CanIfRxIndication(PduIdType rxPduId, const PduInfoType *pduInfo);

/* ---- Sender/Receiver: raw CAN command and CAN diagnostics ---- */
/* Returns E_OK only if a NEW command arrived since the last read */
Std_ReturnType Rte_Read_CanIn_Command(uint8 *data, uint8 *length);
void           Rte_Write_CanDiagOut(uint8 tec, uint8 rec, uint8 lec, uint8 busOff);

/* ---- Sender/Receiver: requests decoded from CAN (BodyComm -> BodyControl) ----
 * Rte_Write sets a pending request; Rte_Read returns E_OK once per request. */
void           Rte_Write_BodyReqOut_Door(uint8 request);
void           Rte_Write_BodyReqOut_Light(uint8 request);
Std_ReturnType Rte_Read_BodyReqIn_Door(uint8 *request);
Std_ReturnType Rte_Read_BodyReqIn_Light(uint8 *request);

/* ---- Sender/Receiver: body status (BodyControl -> BodyComm) ---- */
void  Rte_Write_BodyStatusOut_Door(uint8 state);
void  Rte_Write_BodyStatusOut_Light(uint8 state);
void  Rte_Write_BodyStatusOut_Angle(uint8 angle);
uint8 Rte_Read_BodyStatusIn_Door(void);
uint8 Rte_Read_BodyStatusIn_Light(void);
uint8 Rte_Read_BodyStatusIn_Angle(void);

#endif /* RTE_H */
