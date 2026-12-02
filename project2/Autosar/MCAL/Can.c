/**
 * @file    Can.c
 * @layer   MCAL
 * @brief   CAN driver implementation on top of the STM32 HAL (polling mode).
 */
#include "Can.h"
#include "Can_Cfg.h"
#include "CanIf.h"          /* CanIf_RxIndication(): standard upward callback */
#include "stm32f1xx_hal.h"

/* Private HAL handle (separate from CubeMX's "hcan") */
static CAN_HandleTypeDef Can_Handle;

/* Debug variable for "Live Expressions":
 *   0 = Can_Init() never ran, 1 = HAL_CAN_Init failed,
 *   2 = HAL_CAN_ConfigFilter failed, 3 = HAL_CAN_Start failed, 99 = OK */
volatile uint8 Can_DbgInitStep = 0u;

/**
 * Initialise CAN1, accept every frame into FIFO0 and start the controller.
 * This driver enables the clocks and configures the CAN pins itself
 * (PB8 = RX, PB9 = TX, remap 2), so it does not depend on the
 * HAL_CAN_MspInit() that CubeMX may or may not have generated.
 */
Std_ReturnType Can_Init(void)
{
    CAN_FilterTypeDef filter = {0};
    GPIO_InitTypeDef  gpio   = {0};

    /* ---- Clocks and pins ---- */
    __HAL_RCC_CAN1_CLK_ENABLE();
    __HAL_RCC_GPIOB_CLK_ENABLE();
    __HAL_RCC_AFIO_CLK_ENABLE();

    gpio.Pin  = GPIO_PIN_8;                 /* CAN_RX: floating input */
    gpio.Mode = GPIO_MODE_INPUT;
    gpio.Pull = GPIO_NOPULL;
    HAL_GPIO_Init(GPIOB, &gpio);

    gpio.Pin   = GPIO_PIN_9;                /* CAN_TX: alternate function push-pull */
    gpio.Mode  = GPIO_MODE_AF_PP;
    gpio.Speed = GPIO_SPEED_FREQ_HIGH;
    HAL_GPIO_Init(GPIOB, &gpio);

    __HAL_AFIO_REMAP_CAN1_2();              /* Map CAN1 to PB8/PB9 */

    /* ---- Bit timing and operating options ---- */
    Can_Handle.Instance                  = CAN1;
    Can_Handle.Init.Prescaler            = Can_ControllerCfg.prescaler;
    Can_Handle.Init.Mode                 = Can_ControllerCfg.mode;
    Can_Handle.Init.SyncJumpWidth        = Can_ControllerCfg.syncJumpWidth;
    Can_Handle.Init.TimeSeg1             = Can_ControllerCfg.timeSeg1;
    Can_Handle.Init.TimeSeg2             = Can_ControllerCfg.timeSeg2;
    Can_Handle.Init.TimeTriggeredMode    = DISABLE;
    Can_Handle.Init.AutoBusOff           = ENABLE;   /* Recover from bus-off automatically  */
    Can_Handle.Init.AutoWakeUp           = DISABLE;
    Can_Handle.Init.AutoRetransmission   = ENABLE;   /* Retry until the frame is ACKed      */
    Can_Handle.Init.ReceiveFifoLocked    = DISABLE;  /* New frame overwrites oldest if full */
    Can_Handle.Init.TransmitFifoPriority = DISABLE;  /* Lowest CAN ID is sent first         */

    if (HAL_CAN_Init(&Can_Handle) != HAL_OK)
    {
        Can_DbgInitStep = 1u;
        return E_NOT_OK;
    }

    /* ---- Acceptance filter: mask = 0 means "accept every identifier".
     * Real filtering is done in software by CanIf's RX table. ---- */
    filter.FilterBank           = 0u;
    filter.FilterMode           = CAN_FILTERMODE_IDMASK;
    filter.FilterScale          = CAN_FILTERSCALE_32BIT;
    filter.FilterIdHigh         = 0x0000u;
    filter.FilterIdLow          = 0x0000u;
    filter.FilterMaskIdHigh     = 0x0000u;
    filter.FilterMaskIdLow      = 0x0000u;
    filter.FilterFIFOAssignment = CAN_RX_FIFO0;
    filter.FilterActivation     = ENABLE;

    if (HAL_CAN_ConfigFilter(&Can_Handle, &filter) != HAL_OK)
    {
        Can_DbgInitStep = 2u;
        return E_NOT_OK;
    }

    /* Leave initialisation mode and join the bus */
    if (HAL_CAN_Start(&Can_Handle) != HAL_OK)
    {
        Can_DbgInitStep = 3u;
        return E_NOT_OK;
    }

    Can_DbgInitStep = 99u;   /* Everything OK */
    return E_OK;
}

/**
 * Queue one CAN frame for transmission.
 * @return E_OK      frame accepted into a TX mailbox
 *         CAN_BUSY  all 3 mailboxes are full (e.g. no other node ACKs)
 *         E_NOT_OK  invalid parameters or HAL error
 *
 * Note: E_OK only means "queued", not "received by another node".
 */
Std_ReturnType Can_Write(Can_HwHandleType hth, const Can_PduType *pduInfo)
{
    CAN_TxHeaderTypeDef header;
    uint8               data[8] = {0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u};
    uint32              mailbox;
    uint8               i;

    (void)hth;   /* The HAL picks a free mailbox itself */

    if ((pduInfo == NULL_PTR) || (pduInfo->sdu == NULL_PTR) || (pduInfo->length > 8u))
    {
        return E_NOT_OK;
    }

    /* No free mailbox -> tell the caller to try again later */
    if (HAL_CAN_GetTxMailboxesFreeLevel(&Can_Handle) == 0u)
    {
        return CAN_BUSY;
    }

    /* Copy payload to a local non-const buffer (HAL expects uint8_t *) */
    for (i = 0u; i < pduInfo->length; i++)
    {
        data[i] = pduInfo->sdu[i];
    }

    header.StdId              = pduInfo->id;
    header.ExtId              = 0u;
    header.IDE                = CAN_ID_STD;      /* 11-bit identifier */
    header.RTR                = CAN_RTR_DATA;    /* Data frame        */
    header.DLC                = pduInfo->length;
    header.TransmitGlobalTime = DISABLE;

    if (HAL_CAN_AddTxMessage(&Can_Handle, &header, data, &mailbox) == HAL_OK)
    {
        return E_OK;
    }
    return E_NOT_OK;
}

/**
 * Poll RX FIFO0 and forward every received frame to CanIf.
 * Scheduled by the OS every 10 ms (see Os_Cfg.c).
 * FIFO0 holds 3 frames, so the polling period must stay short.
 */
void Can_MainFunction_Read(void)
{
    CAN_RxHeaderTypeDef header;
    uint8               data[8];

    while (HAL_CAN_GetRxFifoFillLevel(&Can_Handle, CAN_RX_FIFO0) > 0u)
    {
        if (HAL_CAN_GetRxMessage(&Can_Handle, CAN_RX_FIFO0, &header, data) != HAL_OK)
        {
            break;   /* Avoid an endless loop on HAL error */
        }

        /* Only standard data frames are used in this project */
        if ((header.IDE == CAN_ID_STD) && (header.RTR == CAN_RTR_DATA))
        {
            CanIf_RxIndication(header.StdId, (uint8)header.DLC, data);
        }
    }
}

/**
 * Read the controller error status from the ESR register.
 * Useful for debugging: TEC/REC grow when the bus has problems
 * (no ACK, wrong bit rate, missing termination, ...).
 */
void Can_GetStatus(Can_StatusType *status)
{
    uint32 esr;

    if (status == NULL_PTR)
    {
        return;
    }

    esr = Can_Handle.Instance->ESR;

    status->errWarning = (uint8)((esr >> 0) & 0x01u);    /* EWGF */
    status->errPassive = (uint8)((esr >> 1) & 0x01u);    /* EPVF */
    status->busOff     = (uint8)((esr >> 2) & 0x01u);    /* BOFF */
    status->lec        = (uint8)((esr >> 4) & 0x07u);    /* Last error code */
    status->tec        = (uint8)((esr >> 16) & 0xFFu);   /* Transmit error counter */
    status->rec        = (uint8)((esr >> 24) & 0xFFu);   /* Receive error counter  */
}
