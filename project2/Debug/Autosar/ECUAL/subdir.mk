################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/ECUAL/Button.c \
../Autosar/ECUAL/CanIf.c \
../Autosar/ECUAL/Light.c \
../Autosar/ECUAL/Servo.c 

OBJS += \
./Autosar/ECUAL/Button.o \
./Autosar/ECUAL/CanIf.o \
./Autosar/ECUAL/Light.o \
./Autosar/ECUAL/Servo.o 

C_DEPS += \
./Autosar/ECUAL/Button.d \
./Autosar/ECUAL/CanIf.d \
./Autosar/ECUAL/Light.d \
./Autosar/ECUAL/Servo.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/ECUAL/%.o Autosar/ECUAL/%.su Autosar/ECUAL/%.cyclo: ../Autosar/ECUAL/%.c Autosar/ECUAL/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Core/Inc -I../Autosar/Services -I../Autosar/Common -I../Autosar/Config -I../Autosar/ECUAL -I../App -I../Autosar/MCAL -I../Autosar/RTE -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-ECUAL

clean-Autosar-2f-ECUAL:
	-$(RM) ./Autosar/ECUAL/Button.cyclo ./Autosar/ECUAL/Button.d ./Autosar/ECUAL/Button.o ./Autosar/ECUAL/Button.su ./Autosar/ECUAL/CanIf.cyclo ./Autosar/ECUAL/CanIf.d ./Autosar/ECUAL/CanIf.o ./Autosar/ECUAL/CanIf.su ./Autosar/ECUAL/Light.cyclo ./Autosar/ECUAL/Light.d ./Autosar/ECUAL/Light.o ./Autosar/ECUAL/Light.su ./Autosar/ECUAL/Servo.cyclo ./Autosar/ECUAL/Servo.d ./Autosar/ECUAL/Servo.o ./Autosar/ECUAL/Servo.su

.PHONY: clean-Autosar-2f-ECUAL

