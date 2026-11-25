/**
 * @file    Swc_CanComm.h
 * @layer   Application (SWC)
 * @brief   Software component: packs signals into CAN frames and
 *          reacts to the received command frame.
 */
#ifndef SWC_CANCOMM_H
#define SWC_CANCOMM_H

void Swc_CanComm_Run100ms(void);    /* TX potentiometer + RX command */
void Swc_CanComm_Run1000ms(void);   /* TX climate + CAN diagnostics  */

#endif /* SWC_CANCOMM_H */
