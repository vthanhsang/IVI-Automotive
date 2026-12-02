#ifndef MOTOR_H
#define MOTOR_H
#include "Std_Types.h"

#define MOTOR_1          0u
#define MOTOR_2          1u
#define MOTOR_SPEED_MAX  180u    /* cùng thang với Speed_Read() */
#define MOTOR_DIR_FWD    0u
#define MOTOR_DIR_REV    1u

void Motor_Init(void);
/* speed 0..180, dir MOTOR_DIR_FWD / MOTOR_DIR_REV */
Std_ReturnType Motor_Set(uint8 motorId, uint8 speed, uint8 dir);
#endif
