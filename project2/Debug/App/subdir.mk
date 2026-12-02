################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../App/Swc_BodyComm.c \
../App/Swc_BodyControl.c 

OBJS += \
./App/Swc_BodyComm.o \
./App/Swc_BodyControl.o 

C_DEPS += \
./App/Swc_BodyComm.d \
./App/Swc_BodyControl.d 


# Each subdirectory must supply rules for building sources it contributes
App/%.o App/%.su App/%.cyclo: ../App/%.c App/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Core/Inc -I../Autosar/Services -I../Autosar/Common -I../Autosar/Config -I../Autosar/ECUAL -I../App -I../Autosar/MCAL -I../Autosar/RTE -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-App

clean-App:
	-$(RM) ./App/Swc_BodyComm.cyclo ./App/Swc_BodyComm.d ./App/Swc_BodyComm.o ./App/Swc_BodyComm.su ./App/Swc_BodyControl.cyclo ./App/Swc_BodyControl.d ./App/Swc_BodyControl.o ./App/Swc_BodyControl.su

.PHONY: clean-App

