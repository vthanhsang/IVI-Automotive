/**
 * @file    Std_Types.h
 * @layer   Common
 * @brief   AUTOSAR-style standard types shared by every layer.
 *
 * Every module includes this header instead of using <stdint.h> types
 * directly, so the whole code base uses one naming convention.
 */
#ifndef STD_TYPES_H
#define STD_TYPES_H

#include <stdint.h>

/* Platform-independent integer types (AUTOSAR naming) */
typedef uint8_t   uint8;
typedef uint16_t  uint16;
typedef uint32_t  uint32;
typedef int8_t    sint8;
typedef int16_t   sint16;
typedef int32_t   sint32;

/* Standard return type of almost every API: E_OK or E_NOT_OK */
typedef uint8 Std_ReturnType;

#define E_OK        ((Std_ReturnType)0x00u)   /* Operation succeeded */
#define E_NOT_OK    ((Std_ReturnType)0x01u)   /* Operation failed    */

/* Logic levels used by the Dio driver */
#define STD_HIGH    0x01u
#define STD_LOW     0x00u

/* Null pointer constant used for pointer checks */
#define NULL_PTR    ((void *)0)

#endif /* STD_TYPES_H */
