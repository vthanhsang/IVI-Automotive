/**
 * @file    Adc.c
 * @layer   MCAL
 * @brief   ADC1 driver (polling, software trigger) with debug variables.
 */
#include "Adc.h"
#include "stm32f1xx_hal.h"

/* Private handle. Named differently from CubeMX's "hadc1" to avoid a
 * duplicate-symbol error if CubeMX regenerates MX_ADC1_Init(). */
static ADC_HandleTypeDef Adc_Handle;

/* ------------------------------------------------------------------
 * Debug variables: add them to "Live Expressions" in CubeIDE.
 *   Adc_DbgInitStep : 0 = Adc_Init() never ran
 *                     1 = HAL_RCCEx_PeriphCLKConfig failed
 *                     2 = HAL_ADC_Init failed
 *                     3 = HAL_ADCEx_Calibration_Start failed
 *                     99 = init OK
 *   Adc_DbgReadStep : 0 = last conversion OK
 *                     1 = HAL_ADC_ConfigChannel failed
 *                     2 = HAL_ADC_Start failed
 *                     3 = HAL_ADC_PollForConversion timeout/failed
 *   Adc_DbgHalError : HAL ErrorCode of the handle at the last failure
 *   Adc_DbgLastRaw  : last raw 12-bit conversion result
 * ------------------------------------------------------------------ */
volatile uint8  Adc_DbgInitStep = 0u;
volatile uint8  Adc_DbgReadStep = 0u;
volatile uint32 Adc_DbgHalError = 0u;
volatile uint16 Adc_DbgLastRaw  = 0u;

/**
 * Enable clocks, configure the ADC clock, initialise ADC1 and calibrate.
 * The MCAL enables the ADC1/GPIOA clocks itself, so it does not depend on
 * CubeMX having generated HAL_ADC_MspInit() in stm32f1xx_hal_msp.c.
 */
Std_ReturnType Adc_Init(void)
{
    RCC_PeriphCLKInitTypeDef clk = {0};

    /* Clocks for the ADC peripheral and the GPIO port of PA5 */
    __HAL_RCC_GPIOA_CLK_ENABLE();
    __HAL_RCC_ADC1_CLK_ENABLE();

    /* The ADC must not exceed 14 MHz: PCLK2 (72 MHz) / 6 = 12 MHz.
     * The reset default (/2 = 36 MHz) is out of specification. */
    clk.PeriphClockSelection = RCC_PERIPHCLK_ADC;
    clk.AdcClockSelection    = RCC_ADCPCLK2_DIV6;
    if (HAL_RCCEx_PeriphCLKConfig(&clk) != HAL_OK)
    {
        Adc_DbgInitStep = 1u;
        return E_NOT_OK;
    }

    Adc_Handle.Instance                   = ADC1;
    Adc_Handle.Init.ScanConvMode          = ADC_SCAN_DISABLE;       /* One channel only      */
    Adc_Handle.Init.ContinuousConvMode    = DISABLE;                /* Single conversion     */
    Adc_Handle.Init.DiscontinuousConvMode = DISABLE;
    Adc_Handle.Init.ExternalTrigConv      = ADC_SOFTWARE_START;     /* Started by software   */
    Adc_Handle.Init.DataAlign             = ADC_DATAALIGN_RIGHT;    /* 12-bit right aligned  */
    Adc_Handle.Init.NbrOfConversion       = 1u;

    if (HAL_ADC_Init(&Adc_Handle) != HAL_OK)
    {
        Adc_DbgInitStep = 2u;
        Adc_DbgHalError = Adc_Handle.ErrorCode;
        return E_NOT_OK;
    }

    /* Calibration removes the internal offset error (recommended on F1) */
    if (HAL_ADCEx_Calibration_Start(&Adc_Handle) != HAL_OK)
    {
        Adc_DbgInitStep = 3u;
        Adc_DbgHalError = Adc_Handle.ErrorCode;
        return E_NOT_OK;
    }

    Adc_DbgInitStep = 99u;   /* Everything OK */
    return E_OK;
}

/**
 * Convert one logical channel and return the raw 12-bit value.
 * Blocks for a few microseconds (polling).
 */
Std_ReturnType Adc_ReadChannel(Adc_ChannelType channelId, Adc_ValueType *value)
{
    ADC_ChannelConfTypeDef cfg = {0};
    Std_ReturnType ret = E_NOT_OK;

    if ((channelId >= ADC_NUM_CHANNELS) || (value == NULL_PTR))
    {
        return E_NOT_OK;
    }

    cfg.Channel      = Adc_HwChannelCfg[channelId];       /* Logical -> hardware channel */
    cfg.Rank         = ADC_REGULAR_RANK_1;
    cfg.SamplingTime = ADC_SAMPLETIME_55CYCLES_5;         /* Long sampling = stable pot reading */

    if (HAL_ADC_ConfigChannel(&Adc_Handle, &cfg) != HAL_OK)
    {
        Adc_DbgReadStep = 1u;
        Adc_DbgHalError = Adc_Handle.ErrorCode;
    }
    else if (HAL_ADC_Start(&Adc_Handle) != HAL_OK)
    {
        Adc_DbgReadStep = 2u;
        Adc_DbgHalError = Adc_Handle.ErrorCode;
    }
    else
    {
        if (HAL_ADC_PollForConversion(&Adc_Handle, 10u) == HAL_OK)   /* 10 ms timeout */
        {
            *value          = (Adc_ValueType)HAL_ADC_GetValue(&Adc_Handle);
            Adc_DbgLastRaw  = *value;
            Adc_DbgReadStep = 0u;
            ret = E_OK;
        }
        else
        {
            Adc_DbgReadStep = 3u;
            Adc_DbgHalError = Adc_Handle.ErrorCode;
        }
        (void)HAL_ADC_Stop(&Adc_Handle);
    }
    return ret;
}
