################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../App/Swc_CanComm.c \
../App/Swc_Climate.c \
../App/Swc_Motor.c \
../App/Swc_Pot.c \
../App/Swc_Speed.c 

OBJS += \
./App/Swc_CanComm.o \
./App/Swc_Climate.o \
./App/Swc_Motor.o \
./App/Swc_Pot.o \
./App/Swc_Speed.o 

C_DEPS += \
./App/Swc_CanComm.d \
./App/Swc_Climate.d \
./App/Swc_Motor.d \
./App/Swc_Pot.d \
./App/Swc_Speed.d 


# Each subdirectory must supply rules for building sources it contributes
App/%.o App/%.su App/%.cyclo: ../App/%.c App/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Autosar/Config -I../Autosar/Common -I../Autosar/ECUAL -I../Autosar/RTE -I../Autosar/Services -I../Autosar/MCAL -I../App -I../Core/Inc -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-App

clean-App:
	-$(RM) ./App/Swc_CanComm.cyclo ./App/Swc_CanComm.d ./App/Swc_CanComm.o ./App/Swc_CanComm.su ./App/Swc_Climate.cyclo ./App/Swc_Climate.d ./App/Swc_Climate.o ./App/Swc_Climate.su ./App/Swc_Motor.cyclo ./App/Swc_Motor.d ./App/Swc_Motor.o ./App/Swc_Motor.su ./App/Swc_Pot.cyclo ./App/Swc_Pot.d ./App/Swc_Pot.o ./App/Swc_Pot.su ./App/Swc_Speed.cyclo ./App/Swc_Speed.d ./App/Swc_Speed.o ./App/Swc_Speed.su

.PHONY: clean-App

