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

void Rte_Start(void);

/* ---- Task bodies, called periodically by the OS ---- */
void Rte_Task_100ms(void);
void Rte_Task_1000ms(void);

/* ---- Client/Server: sensors ---- */
Std_ReturnType Rte_Call_PotPort_Read(uint16 *raw, uint8 *percent);
Std_ReturnType Rte_Call_DhtPort_Read(uint8 *temperature, uint8 *humidity);

/* ---- Client/Server: speed potentiometer (value scaled 0..180) ---- */
Std_ReturnType Rte_Call_SpeedPort_Read(uint16 *raw, uint8 *speed);

/* ---- Client/Server: motor ---- */
Std_ReturnType Rte_Call_MotorPort_Set(uint8 motorId, uint8 speed, uint8 dir);

/* ---- Sender/Receiver: motor direction (from CAN command byte 1) ---- */
void  Rte_Write_MotorCmd_Dir(uint8 dir);
uint8 Rte_Read_MotorCmd_Dir(void);

/* ---- Client/Server: LED ---- */
void Rte_Call_LedPort_Set(uint8 on);

/* ---- Client/Server: CAN transmit / diagnostics ---- */
Std_ReturnType Rte_Call_CanTxPort_SendPot(const uint8 *data, uint8 length);
Std_ReturnType Rte_Call_CanTxPort_SendClimate(const uint8 *data, uint8 length);
Std_ReturnType Rte_Call_CanTxPort_SendSpeed(const uint8 *data, uint8 length);
void           Rte_Call_CanDiagPort_Get(uint8 *tec, uint8 *rec, uint8 *lec, uint8 *busOff);

/* ---- Callback from CanIf when the command frame is received ---- */
void Rte_CanIfRxIndication(PduIdType rxPduId, const PduInfoType *pduInfo);

/* ---- Sender/Receiver: potentiometer signals ---- */
void   Rte_Write_PotOut_Raw(uint16 value);
void   Rte_Write_PotOut_Percent(uint8 value);
uint16 Rte_Read_PotIn_Raw(void);
uint8  Rte_Read_PotIn_Percent(void);

/* ---- Sender/Receiver: speed signals ---- */
void   Rte_Write_SpeedOut_Raw(uint16 value);
void   Rte_Write_SpeedOut_Value(uint8 value);
uint16 Rte_Read_SpeedIn_Raw(void);
uint8  Rte_Read_SpeedIn_Value(void);

/* ---- Sender/Receiver: climate signals ---- */
void           Rte_Write_ClimateOut_Temperature(uint8 value);
void           Rte_Write_ClimateOut_Humidity(uint8 value);
void           Rte_Write_ClimateOut_Status(Std_ReturnType status);
uint8          Rte_Read_ClimateIn_Temperature(void);
uint8          Rte_Read_ClimateIn_Humidity(void);
Std_ReturnType Rte_Read_ClimateIn_Status(void);

/* ---- Sender/Receiver: CAN command (received) and CAN diagnostics ---- */
/* Returns E_OK only if a NEW command arrived since the last read */
Std_ReturnType Rte_Read_CanIn_Command(uint8 *data, uint8 *length);
void           Rte_Write_CanDiagOut(uint8 tec, uint8 rec, uint8 lec, uint8 busOff);

#endif /* RTE_H */
