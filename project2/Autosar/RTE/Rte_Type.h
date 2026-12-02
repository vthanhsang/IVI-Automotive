/**
 * @file    Rte_Type.h
 * @layer   RTE
 * @brief   Application data types / constants shared by the SWCs.
 */
#ifndef RTE_TYPE_H
#define RTE_TYPE_H

/* Door state (also used in the CAN frames) */
#define DOOR_CLOSED     0u
#define DOOR_OPEN       1u

/* Light state (also used in the CAN frames) */
#define LIGHT_OFF       0u
#define LIGHT_ON        1u

/* Value in a CAN command byte meaning "do not change this output" */
#define BODY_REQ_NONE   0xFFu

#endif /* RTE_TYPE_H */
