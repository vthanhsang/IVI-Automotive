################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/Services/EcuM.c \
../Autosar/Services/Os.c 

OBJS += \
./Autosar/Services/EcuM.o \
./Autosar/Services/Os.o 

C_DEPS += \
./Autosar/Services/EcuM.d \
./Autosar/Services/Os.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/Services/%.o Autosar/Services/%.su Autosar/Services/%.cyclo: ../Autosar/Services/%.c Autosar/Services/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Core/Inc -I../Autosar/Services -I../Autosar/Common -I../Autosar/Config -I../Autosar/ECUAL -I../App -I../Autosar/MCAL -I../Autosar/RTE -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-Services

clean-Autosar-2f-Services:
	-$(RM) ./Autosar/Services/EcuM.cyclo ./Autosar/Services/EcuM.d ./Autosar/Services/EcuM.o ./Autosar/Services/EcuM.su ./Autosar/Services/Os.cyclo ./Autosar/Services/Os.d ./Autosar/Services/Os.o ./Autosar/Services/Os.su

.PHONY: clean-Autosar-2f-Services

