################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/MCAL/Adc.c \
../Autosar/MCAL/Can.c \
../Autosar/MCAL/Dio.c \
../Autosar/MCAL/Mcu.c \
../Autosar/MCAL/Port.c \
../Autosar/MCAL/Pwm.c 

OBJS += \
./Autosar/MCAL/Adc.o \
./Autosar/MCAL/Can.o \
./Autosar/MCAL/Dio.o \
./Autosar/MCAL/Mcu.o \
./Autosar/MCAL/Port.o \
./Autosar/MCAL/Pwm.o 

C_DEPS += \
./Autosar/MCAL/Adc.d \
./Autosar/MCAL/Can.d \
./Autosar/MCAL/Dio.d \
./Autosar/MCAL/Mcu.d \
./Autosar/MCAL/Port.d \
./Autosar/MCAL/Pwm.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/MCAL/%.o Autosar/MCAL/%.su Autosar/MCAL/%.cyclo: ../Autosar/MCAL/%.c Autosar/MCAL/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Autosar/Config -I../Autosar/Common -I../Autosar/ECUAL -I../Autosar/RTE -I../Autosar/Services -I../Autosar/MCAL -I../App -I../Core/Inc -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-MCAL

clean-Autosar-2f-MCAL:
	-$(RM) ./Autosar/MCAL/Adc.cyclo ./Autosar/MCAL/Adc.d ./Autosar/MCAL/Adc.o ./Autosar/MCAL/Adc.su ./Autosar/MCAL/Can.cyclo ./Autosar/MCAL/Can.d ./Autosar/MCAL/Can.o ./Autosar/MCAL/Can.su ./Autosar/MCAL/Dio.cyclo ./Autosar/MCAL/Dio.d ./Autosar/MCAL/Dio.o ./Autosar/MCAL/Dio.su ./Autosar/MCAL/Mcu.cyclo ./Autosar/MCAL/Mcu.d ./Autosar/MCAL/Mcu.o ./Autosar/MCAL/Mcu.su ./Autosar/MCAL/Port.cyclo ./Autosar/MCAL/Port.d ./Autosar/MCAL/Port.o ./Autosar/MCAL/Port.su ./Autosar/MCAL/Pwm.cyclo ./Autosar/MCAL/Pwm.d ./Autosar/MCAL/Pwm.o ./Autosar/MCAL/Pwm.su

.PHONY: clean-Autosar-2f-MCAL

