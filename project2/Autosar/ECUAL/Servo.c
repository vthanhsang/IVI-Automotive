/**
 * @file    Servo.c
 * @layer   ECUAL
 * @brief   Servo control on top of the Pwm driver.
 *
 * A hobby servo reads the pulse width of a 50 Hz signal:
 *   SERVO_MIN_PULSE_US -> 0 degrees,  SERVO_MAX_PULSE_US -> 180 degrees.
 * If your servo buzzes at the end stops, narrow the pulse range
 * (for example 600..2300 us).
 *
 * The servo does not jump to the new angle. It moves SERVO_STEP_DEG every
 * 20 ms, which limits the current peak and the mechanical shock:
 * 3 deg / 20 ms = 150 deg/s, so a 90 degree door takes about 0.6 s.
 */
#include "Servo.h"
#include "Pwm.h"

#define SERVO_MIN_PULSE_US   500u    /* Pulse width for 0 degrees   */
#define SERVO_MAX_PULSE_US   2400u   /* Pulse width for 180 degrees */
#define SERVO_STEP_DEG       3u      /* Maximum movement per 20 ms  */
#define SERVO_START_ANGLE    0u      /* Angle at power-up           */

static uint8 Servo_Current = SERVO_START_ANGLE;   /* Angle the servo is being driven to now */
static uint8 Servo_Target  = SERVO_START_ANGLE;   /* Angle it should reach                  */

/* Convert an angle to a pulse width and hand it to the PWM driver */
static void Servo_WriteAngle(uint8 angle)
{
    uint32 pulseUs;
    uint32 duty;

    /* Linear mapping: angle 0..180 -> pulse 500..2400 us */
    pulseUs = SERVO_MIN_PULSE_US +
              (((uint32)angle * (SERVO_MAX_PULSE_US - SERVO_MIN_PULSE_US)) / SERVO_ANGLE_MAX);

    /* Pulse width -> AUTOSAR duty cycle (0x8000 = full 20 ms period) */
    duty = (pulseUs * PWM_DUTY_MAX) / PWM_PERIOD_US;

    Pwm_SetDutyCycle(PWM_CH_SERVO, (uint16)duty);
}

/* Drive the servo to its start angle immediately */
void Servo_Init(void)
{
    Servo_Current = SERVO_START_ANGLE;
    Servo_Target  = SERVO_START_ANGLE;
    Servo_WriteAngle(Servo_Current);
}

/* Request a new angle; the movement happens in Servo_MainFunction() */
void Servo_SetTarget(uint8 angle)
{
    if (angle > SERVO_ANGLE_MAX)
    {
        angle = SERVO_ANGLE_MAX;   /* Clamp to the valid range */
    }
    Servo_Target = angle;
}

uint8 Servo_GetAngle(void)
{
    return Servo_Current;
}

/* Move one small step towards the target. Scheduled every 20 ms. */
void Servo_MainFunction(void)
{
    if (Servo_Current < Servo_Target)
    {
        /* Moving up: do not overshoot the target */
        if ((uint32)(Servo_Target - Servo_Current) > SERVO_STEP_DEG)
        {
            Servo_Current += SERVO_STEP_DEG;
        }
        else
        {
            Servo_Current = Servo_Target;
        }
        Servo_WriteAngle(Servo_Current);
    }
    else if (Servo_Current > Servo_Target)
    {
        /* Moving down: do not overshoot the target */
        if ((uint32)(Servo_Current - Servo_Target) > SERVO_STEP_DEG)
        {
            Servo_Current -= SERVO_STEP_DEG;
        }
        else
        {
            Servo_Current = Servo_Target;
        }
        Servo_WriteAngle(Servo_Current);
    }
    else
    {
        /* Already at the target: keep the current PWM, nothing to do */
    }
}
