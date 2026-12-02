################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/ECUAL/CanIf.c \
../Autosar/ECUAL/Dht11.c \
../Autosar/ECUAL/Led.c \
../Autosar/ECUAL/Motor.c \
../Autosar/ECUAL/Pot.c \
../Autosar/ECUAL/Speed.c 

OBJS += \
./Autosar/ECUAL/CanIf.o \
./Autosar/ECUAL/Dht11.o \
./Autosar/ECUAL/Led.o \
./Autosar/ECUAL/Motor.o \
./Autosar/ECUAL/Pot.o \
./Autosar/ECUAL/Speed.o 

C_DEPS += \
./Autosar/ECUAL/CanIf.d \
./Autosar/ECUAL/Dht11.d \
./Autosar/ECUAL/Led.d \
./Autosar/ECUAL/Motor.d \
./Autosar/ECUAL/Pot.d \
./Autosar/ECUAL/Speed.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/ECUAL/%.o Autosar/ECUAL/%.su Autosar/ECUAL/%.cyclo: ../Autosar/ECUAL/%.c Autosar/ECUAL/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Autosar/Config -I../Autosar/Common -I../Autosar/ECUAL -I../Autosar/RTE -I../Autosar/Services -I../Autosar/MCAL -I../App -I../Core/Inc -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-ECUAL

clean-Autosar-2f-ECUAL:
	-$(RM) ./Autosar/ECUAL/CanIf.cyclo ./Autosar/ECUAL/CanIf.d ./Autosar/ECUAL/CanIf.o ./Autosar/ECUAL/CanIf.su ./Autosar/ECUAL/Dht11.cyclo ./Autosar/ECUAL/Dht11.d ./Autosar/ECUAL/Dht11.o ./Autosar/ECUAL/Dht11.su ./Autosar/ECUAL/Led.cyclo ./Autosar/ECUAL/Led.d ./Autosar/ECUAL/Led.o ./Autosar/ECUAL/Led.su ./Autosar/ECUAL/Motor.cyclo ./Autosar/ECUAL/Motor.d ./Autosar/ECUAL/Motor.o ./Autosar/ECUAL/Motor.su ./Autosar/ECUAL/Pot.cyclo ./Autosar/ECUAL/Pot.d ./Autosar/ECUAL/Pot.o ./Autosar/ECUAL/Pot.su ./Autosar/ECUAL/Speed.cyclo ./Autosar/ECUAL/Speed.d ./Autosar/ECUAL/Speed.o ./Autosar/ECUAL/Speed.su

.PHONY: clean-Autosar-2f-ECUAL

