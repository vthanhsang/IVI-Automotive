#include "main.h"
//receiver
/* Private variables ---------------------------------------------------------*/
CAN_HandleTypeDef hcan;

CAN_RxHeaderTypeDef RxHeader;
uint8_t RxData[8];

/* USER CODE BEGIN PV */

/* CAN Receive Debug */
volatile uint32_t rx_counter = 0;
volatile uint32_t rx_id = 0;

volatile uint8_t rx_data0 = 0;
volatile uint8_t rx_data1 = 0;
volatile uint8_t rx_dlc = 0;

volatile uint32_t rx_hal_status = 0;

/* CAN Error Debug */
volatile uint32_t dbg_esr = 0;
volatile uint8_t dbg_lec = 0;
volatile uint8_t dbg_tec = 0;
volatile uint8_t dbg_rec = 0;
volatile uint8_t dbg_boff = 0;

/* CAN State Debug */
volatile uint32_t dbg_state = 0;
volatile uint32_t dbg_rf0r = 0;

/* Transceiver Loop Test */
volatile uint8_t rx_when_tx_low = 0xFF;
volatile uint8_t rx_when_tx_high = 0xFF;

/* Count PB8 low samples */
volatile uint32_t rx_low_count = 0;

/* USER CODE END PV */

/* Private function prototypes -----------------------------------------------*/
void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_CAN_Init(void);
static void CAN_Filter_Config(void);
static void Loop_Test(void);

/* USER CODE BEGIN 0 */

/**
  * @brief Test SN65HVD230 local TXD -> RXD path.
  *        This is not a CAN bus communication test.
  */
static void Loop_Test(void)
{
    GPIO_InitTypeDef t = {0};

    __HAL_RCC_GPIOB_CLK_ENABLE();

    /* PB9 - TXD */
    t.Pin = GPIO_PIN_9;
    t.Mode = GPIO_MODE_OUTPUT_PP;
    t.Pull = GPIO_NOPULL;
    t.Speed = GPIO_SPEED_FREQ_HIGH;
    HAL_GPIO_Init(GPIOB, &t);

    /* PB8 - RXD */
    t.Pin = GPIO_PIN_8;
    t.Mode = GPIO_MODE_INPUT;
    t.Pull = GPIO_PULLUP;
    HAL_GPIO_Init(GPIOB, &t);

    /* TXD LOW -> CAN dominant -> RXD LOW */
    HAL_GPIO_WritePin(GPIOB, GPIO_PIN_9, GPIO_PIN_RESET);
    HAL_Delay(5);
    rx_when_tx_low = HAL_GPIO_ReadPin(GPIOB, GPIO_PIN_8);

    /* TXD HIGH -> CAN recessive -> RXD HIGH */
    HAL_GPIO_WritePin(GPIOB, GPIO_PIN_9, GPIO_PIN_SET);
    HAL_Delay(5);
    rx_when_tx_high = HAL_GPIO_ReadPin(GPIOB, GPIO_PIN_8);

    /* Release PB8/PB9 for CAN peripheral */
    HAL_GPIO_DeInit(GPIOB, GPIO_PIN_8 | GPIO_PIN_9);
}

/* USER CODE END 0 */

/**
  * @brief Application entry point.
  */
int main(void)
{
    HAL_Init();

    SystemClock_Config();

    MX_GPIO_Init();

    /* Run only for isolated transceiver test.
       After checking, comment this line out. */
    // Loop_Test();

    MX_CAN_Init();

    CAN_Filter_Config();

    if (HAL_CAN_Start(&hcan) != HAL_OK)
    {
        Error_Handler();
    }

    while (1)
    {
        /* Count PB8 low samples.
           This is NOT a CAN frame counter. */
        if (HAL_GPIO_ReadPin(GPIOB, GPIO_PIN_8) == GPIO_PIN_RESET)
        {
            rx_low_count++;
        }

        /* Check FIFO0 */
        if (HAL_CAN_GetRxFifoFillLevel(&hcan, CAN_RX_FIFO0) > 0U)
        {
            rx_hal_status = HAL_CAN_GetRxMessage(
                &hcan,
                CAN_RX_FIFO0,
                &RxHeader,
                RxData
            );

            if (rx_hal_status == HAL_OK)
            {
                rx_id = RxHeader.StdId;
                rx_dlc = RxHeader.DLC;

                if ((RxHeader.IDE == CAN_ID_STD) &&
                    (RxHeader.RTR == CAN_RTR_DATA) &&
                    (RxHeader.StdId == 0x123) &&
                    (RxHeader.DLC >= 2))
                {
                    rx_data0 = RxData[0];
                    rx_data1 = RxData[1];

                    rx_counter++;

                    /* Toggle onboard LED */
                    HAL_GPIO_TogglePin(GPIOC, GPIO_PIN_13);
                }
            }
        }

        /* CAN State Debug */
        dbg_state = hcan.State;
        dbg_rf0r = hcan.Instance->RF0R;

        /* CAN Error Debug */
        dbg_esr = hcan.Instance->ESR;

        dbg_lec = (dbg_esr >> 4) & 0x07;
        dbg_boff = (dbg_esr >> 2) & 0x01;
        dbg_tec = (dbg_esr >> 16) & 0xFF;
        dbg_rec = (dbg_esr >> 24) & 0xFF;
    }
}

/**
  * @brief System Clock Configuration
  */
void SystemClock_Config(void)
{
    RCC_OscInitTypeDef RCC_OscInitStruct = {0};
    RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};

    RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSE;
    RCC_OscInitStruct.HSEState = RCC_HSE_ON;
    RCC_OscInitStruct.HSEPredivValue = RCC_HSE_PREDIV_DIV1;
    RCC_OscInitStruct.HSIState = RCC_HSI_ON;

    RCC_OscInitStruct.PLL.PLLState = RCC_PLL_ON;
    RCC_OscInitStruct.PLL.PLLSource = RCC_PLLSOURCE_HSE;
    RCC_OscInitStruct.PLL.PLLMUL = RCC_PLL_MUL9;

    if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
    {
        Error_Handler();
    }

    RCC_ClkInitTypeDef RCC_ClkInitStruct2 = {0};

    RCC_ClkInitStruct2.ClockType =
        RCC_CLOCKTYPE_HCLK |
        RCC_CLOCKTYPE_SYSCLK |
        RCC_CLOCKTYPE_PCLK1 |
        RCC_CLOCKTYPE_PCLK2;

    RCC_ClkInitStruct2.SYSCLKSource = RCC_SYSCLKSOURCE_PLLCLK;
    RCC_ClkInitStruct2.AHBCLKDivider = RCC_SYSCLK_DIV1;
    RCC_ClkInitTypeDef RCC_ClkInitStruct3 = {0};

    RCC_ClkInitStruct2.APB1CLKDivider = RCC_HCLK_DIV2;
    RCC_ClkInitStruct2.APB2CLKDivider = RCC_HCLK_DIV1;

    if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct2, FLASH_LATENCY_2) != HAL_OK)
    {
        Error_Handler();
    }
}

/**
  * @brief CAN Initialization Function
  */
static void MX_CAN_Init(void)
{
    hcan.Instance = CAN1;

    hcan.Init.Prescaler = 16;
    hcan.Init.Mode = CAN_MODE_NORMAL;

    hcan.Init.SyncJumpWidth = CAN_SJW_1TQ;
    hcan.Init.TimeSeg1 = CAN_BS1_15TQ;
    hcan.Init.TimeSeg2 = CAN_BS2_2TQ;

    hcan.Init.TimeTriggeredMode = DISABLE;
    hcan.Init.AutoBusOff = ENABLE;
    hcan.Init.AutoWakeUp = DISABLE;
    hcan.Init.AutoRetransmission = ENABLE;
    hcan.Init.ReceiveFifoLocked = DISABLE;
    hcan.Init.TransmitFifoPriority = DISABLE;

    if (HAL_CAN_Init(&hcan) != HAL_OK)
    {
        Error_Handler();
    }
}

/**
  * @brief Configure CAN filter to accept all IDs into FIFO0.
  */
static void CAN_Filter_Config(void)
{
    CAN_FilterTypeDef filter = {0};

    filter.FilterBank = 0;
    filter.FilterMode = CAN_FILTERMODE_IDMASK;
    filter.FilterScale = CAN_FILTERSCALE_32BIT;

    filter.FilterIdHigh = 0x0000;
    filter.FilterIdLow = 0x0000;

    filter.FilterMaskIdHigh = 0x0000;
    filter.FilterMaskIdLow = 0x0000;

    filter.FilterFIFOAssignment = CAN_RX_FIFO0;
    filter.FilterActivation = ENABLE;

    filter.SlaveStartFilterBank = 14;

    if (HAL_CAN_ConfigFilter(&hcan, &filter) != HAL_OK)
    {
        Error_Handler();
    }
}

/**
  * @brief GPIO Initialization Function
  */
static void MX_GPIO_Init(void)
{
    GPIO_InitTypeDef GPIO_InitStruct = {0};

    __HAL_RCC_GPIOB_CLK_ENABLE();
    __HAL_RCC_GPIOC_CLK_ENABLE();

    /* PC13 onboard LED - active LOW */
    HAL_GPIO_WritePin(GPIOC, GPIO_PIN_13, GPIO_PIN_SET);

    GPIO_InitStruct.Pin = GPIO_PIN_13;
    GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
    GPIO_InitStruct.Pull = GPIO_NOPULL;
    GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;

    HAL_GPIO_Init(GPIOC, &GPIO_InitStruct);
}

/**
  * @brief Error Handler
  */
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
}

#endif
