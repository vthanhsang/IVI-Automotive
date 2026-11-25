/**
 * @file    Dht11.c
 * @layer   ECUAL
 * @brief   DHT11 single-wire protocol on top of Dio (pin) and Mcu (us timing).
 *
 * Protocol summary:
 *  1. MCU pulls the line LOW for >= 18 ms (start signal), then releases it.
 *  2. Sensor answers: LOW 80 us, HIGH 80 us.
 *  3. Sensor sends 40 bits. Each bit = LOW ~50 us, then HIGH:
 *        ~26 us -> bit 0,   ~70 us -> bit 1
 *  4. The 40 bits are 5 bytes: humidity int, humidity dec, temperature int,
 *     temperature dec, checksum (= sum of the first 4 bytes).
 */
#include "Dht11.h"
#include "Dio.h"
#include "Mcu.h"

#define DHT11_START_LOW_US      20000u   /* Start signal low time (>= 18 ms)        */
#define DHT11_RELEASE_US        30u      /* Time to wait after releasing the line   */
#define DHT11_TIMEOUT_US        100u     /* Max wait for any edge before giving up  */
#define DHT11_BIT_THRESHOLD_US  40u      /* HIGH longer than this means bit = 1     */

/**
 * Wait until the data line reaches @p level.
 * @param timeoutUs   give up after this many microseconds
 * @param elapsedUs   (optional) receives the time spent waiting
 * @return E_OK if the level was reached, E_NOT_OK on timeout
 */
static Std_ReturnType Dht11_WaitLevel(Dio_LevelType level, uint32 timeoutUs, uint32 *elapsedUs)
{
    uint32 start = Mcu_GetCycleCount();

    while (Dio_ReadChannel(DIO_CH_DHT11) != level)
    {
        if (Mcu_ElapsedUs(start) > timeoutUs)
        {
            return E_NOT_OK;   /* Sensor missing or wiring problem */
        }
    }

    if (elapsedUs != NULL_PTR)
    {
        *elapsedUs = Mcu_ElapsedUs(start);
    }
    return E_OK;
}

/* Run the whole protocol and fill the 5-byte frame (frame[] must be zeroed) */
static Std_ReturnType Dht11_ReadFrame(uint8 frame[5])
{
    uint8  i;
    uint32 highUs = 0u;

    /* ---- Step 1: start signal ---- */
    Dio_WriteChannel(DIO_CH_DHT11, STD_LOW);
    Mcu_DelayUs(DHT11_START_LOW_US);
    Dio_WriteChannel(DIO_CH_DHT11, STD_HIGH);   /* Release the line */
    Mcu_DelayUs(DHT11_RELEASE_US);

    /* ---- Step 2: sensor response (LOW 80us, HIGH 80us, then first bit's LOW) ---- */
    if (Dht11_WaitLevel(STD_LOW,  DHT11_TIMEOUT_US, NULL_PTR) != E_OK) { return E_NOT_OK; }
    if (Dht11_WaitLevel(STD_HIGH, DHT11_TIMEOUT_US, NULL_PTR) != E_OK) { return E_NOT_OK; }
    if (Dht11_WaitLevel(STD_LOW,  DHT11_TIMEOUT_US, NULL_PTR) != E_OK) { return E_NOT_OK; }

    /* ---- Step 3: 40 data bits, MSB first ---- */
    for (i = 0u; i < 40u; i++)
    {
        /* Wait for the end of the ~50us LOW preamble of this bit */
        if (Dht11_WaitLevel(STD_HIGH, DHT11_TIMEOUT_US, NULL_PTR) != E_OK) { return E_NOT_OK; }

        /* Measure how long the line stays HIGH: that width encodes the bit */
        if (Dht11_WaitLevel(STD_LOW,  DHT11_TIMEOUT_US, &highUs)  != E_OK) { return E_NOT_OK; }

        if (highUs > DHT11_BIT_THRESHOLD_US)
        {
            frame[i / 8u] |= (uint8)(1u << (7u - (i % 8u)));   /* Store a '1' bit */
        }
    }
    return E_OK;
}

/* Put the line in its idle state (HIGH) */
void Dht11_Init(void)
{
    Dio_WriteChannel(DIO_CH_DHT11, STD_HIGH);
}

/**
 * Read temperature and humidity.
 * Blocks for about 25 ms. DHT11 needs >= 1 s between two reads.
 * @return E_OK on success, E_NOT_OK on timeout or checksum error
 */
Std_ReturnType Dht11_Read(Dht11_DataType *data)
{
    uint8 frame[5] = {0u, 0u, 0u, 0u, 0u};
    Std_ReturnType ret;

    if (data == NULL_PTR)
    {
        return E_NOT_OK;
    }

    ret = Dht11_ReadFrame(frame);

    /* Always return the line to idle HIGH, even after an error */
    Dio_WriteChannel(DIO_CH_DHT11, STD_HIGH);

    if (ret == E_OK)
    {
        /* Checksum = low 8 bits of the sum of the first four bytes */
        uint8 sum = (uint8)(frame[0] + frame[1] + frame[2] + frame[3]);

        if (sum == frame[4])
        {
            data->humidity    = frame[0];   /* Integer part of humidity    */
            data->temperature = frame[2];   /* Integer part of temperature */
        }
        else
        {
            ret = E_NOT_OK;                 /* Corrupted frame */
        }
    }
    return ret;
}
