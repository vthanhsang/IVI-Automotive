/**
 * @file    Swc_BodyComm.h
 * @layer   Application (SWC)
 * @brief   Software component: CAN communication of the body ECU.
 */
#ifndef SWC_BODYCOMM_H
#define SWC_BODYCOMM_H

void Swc_BodyComm_Run10ms(void);     /* RX: decode the command frame     */
void Swc_BodyComm_Run100ms(void);    /* TX: send the status frame        */
void Swc_BodyComm_Run1000ms(void);   /* CAN error counters for debugging */

#endif /* SWC_BODYCOMM_H */
