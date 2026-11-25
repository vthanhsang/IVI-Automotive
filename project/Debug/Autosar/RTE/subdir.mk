################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/RTE/Rte.c 

OBJS += \
./Autosar/RTE/Rte.o 

C_DEPS += \
./Autosar/RTE/Rte.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/RTE/%.o Autosar/RTE/%.su Autosar/RTE/%.cyclo: ../Autosar/RTE/%.c Autosar/RTE/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Autosar/Config -I../Autosar/Common -I../Autosar/ECUAL -I../Autosar/RTE -I../Autosar/Services -I../Autosar/MCAL -I../App -I../Core/Inc -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-RTE

clean-Autosar-2f-RTE:
	-$(RM) ./Autosar/RTE/Rte.cyclo ./Autosar/RTE/Rte.d ./Autosar/RTE/Rte.o ./Autosar/RTE/Rte.su

.PHONY: clean-Autosar-2f-RTE

