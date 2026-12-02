/**
 * @file    main.c
 * @brief   Application entry point (replaces the previous CAN test code).
 *
 * main() only starts the hardware clock, runs the AUTOSAR-style start-up
 * (EcuM_Init) and then calls the scheduler forever. All application
 * behaviour lives in the layers under Autosar/ and App/.
 */
#include "main.h"
#include "EcuM.h"
#include "Os.h"
CAN_HandleTypeDef hcan;
void SystemClock_Config(void);

int main(void)
{
    /* Reset peripherals, init HAL and SysTick (1 ms tick) */
    HAL_Init();

    /* 8 MHz HSE x 9 (PLL) = 72 MHz SYSCLK */
    SystemClock_Config();

    /* MCAL -> ECUAL -> RTE -> OS initialisation */
    EcuM_Init();

    while (1)
    {
        /* Run periodic tasks: CAN poll, buttons, body logic (10 ms), servo (20 ms), CAN status (100 ms) */
        Os_Schedule();
    }
}

/**
 * @brief System clock configuration: HSE 8 MHz -> PLL x9 -> 72 MHz.
 *        APB1 = 36 MHz (CAN, bit timing depends on this), APB2 = 72 MHz.
 */
void SystemClock_Config(void)
{
    RCC_OscInitTypeDef RCC_OscInitStruct = {0};
    RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};

    RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSE;
    RCC_OscInitStruct.HSEState       = RCC_HSE_ON;
    RCC_OscInitStruct.HSEPredivValue = RCC_HSE_PREDIV_DIV1;
    RCC_OscInitStruct.HSIState       = RCC_HSI_ON;
    RCC_OscInitStruct.PLL.PLLState   = RCC_PLL_ON;
    RCC_OscInitStruct.PLL.PLLSource  = RCC_PLLSOURCE_HSE;
    RCC_OscInitStruct.PLL.PLLMUL     = RCC_PLL_MUL9;

    if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
    {
        Error_Handler();
    }

    RCC_ClkInitStruct.ClockType      = RCC_CLOCKTYPE_HCLK | RCC_CLOCKTYPE_SYSCLK |
                                       RCC_CLOCKTYPE_PCLK1 | RCC_CLOCKTYPE_PCLK2;
    RCC_ClkInitStruct.SYSCLKSource   = RCC_SYSCLKSOURCE_PLLCLK;
    RCC_ClkInitStruct.AHBCLKDivider  = RCC_SYSCLK_DIV1;
    RCC_ClkInitStruct.APB1CLKDivider = RCC_HCLK_DIV2;   /* 36 MHz */
    RCC_ClkInitStruct.APB2CLKDivider = RCC_HCLK_DIV1;   /* 72 MHz */

    if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct, FLASH_LATENCY_2) != HAL_OK)
    {
        Error_Handler();
    }
}

/* Called by HAL on fatal errors: stop everything and spin */
void Error_Handler(void)
{
    __disable_irq();
    while (1)
    {
    }
}

#ifdef USE_FULL_ASSERT
void assert_failed(uint8_t *file, uint32_t line)
{
    (void)file;
    (void)line;
}
#endif
