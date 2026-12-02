################################################################################
# Automatically-generated file. Do not edit!
# Toolchain: GNU Tools for STM32 (12.3.rel1)
################################################################################

# Add inputs and outputs from these tool invocations to the build variables 
C_SRCS += \
../Autosar/Config/Button_Cfg.c \
../Autosar/Config/CanIf_Cfg.c \
../Autosar/Config/Can_Cfg.c \
../Autosar/Config/Dio_Cfg.c \
../Autosar/Config/Os_Cfg.c \
../Autosar/Config/Port_Cfg.c \
../Autosar/Config/Pwm_Cfg.c 

OBJS += \
./Autosar/Config/Button_Cfg.o \
./Autosar/Config/CanIf_Cfg.o \
./Autosar/Config/Can_Cfg.o \
./Autosar/Config/Dio_Cfg.o \
./Autosar/Config/Os_Cfg.o \
./Autosar/Config/Port_Cfg.o \
./Autosar/Config/Pwm_Cfg.o 

C_DEPS += \
./Autosar/Config/Button_Cfg.d \
./Autosar/Config/CanIf_Cfg.d \
./Autosar/Config/Can_Cfg.d \
./Autosar/Config/Dio_Cfg.d \
./Autosar/Config/Os_Cfg.d \
./Autosar/Config/Port_Cfg.d \
./Autosar/Config/Pwm_Cfg.d 


# Each subdirectory must supply rules for building sources it contributes
Autosar/Config/%.o Autosar/Config/%.su Autosar/Config/%.cyclo: ../Autosar/Config/%.c Autosar/Config/subdir.mk
	arm-none-eabi-gcc "$<" -mcpu=cortex-m3 -std=gnu11 -g3 -DDEBUG -DUSE_HAL_DRIVER -DSTM32F103xB -c -I../Core/Inc -I../Autosar/Services -I../Autosar/Common -I../Autosar/Config -I../Autosar/ECUAL -I../App -I../Autosar/MCAL -I../Autosar/RTE -I../Drivers/STM32F1xx_HAL_Driver/Inc/Legacy -I../Drivers/STM32F1xx_HAL_Driver/Inc -I../Drivers/CMSIS/Device/ST/STM32F1xx/Include -I../Drivers/CMSIS/Include -O0 -ffunction-sections -fdata-sections -Wall -fstack-usage -fcyclomatic-complexity -MMD -MP -MF"$(@:%.o=%.d)" -MT"$@" --specs=nano.specs -mfloat-abi=soft -mthumb -o "$@"

clean: clean-Autosar-2f-Config

clean-Autosar-2f-Config:
	-$(RM) ./Autosar/Config/Button_Cfg.cyclo ./Autosar/Config/Button_Cfg.d ./Autosar/Config/Button_Cfg.o ./Autosar/Config/Button_Cfg.su ./Autosar/Config/CanIf_Cfg.cyclo ./Autosar/Config/CanIf_Cfg.d ./Autosar/Config/CanIf_Cfg.o ./Autosar/Config/CanIf_Cfg.su ./Autosar/Config/Can_Cfg.cyclo ./Autosar/Config/Can_Cfg.d ./Autosar/Config/Can_Cfg.o ./Autosar/Config/Can_Cfg.su ./Autosar/Config/Dio_Cfg.cyclo ./Autosar/Config/Dio_Cfg.d ./Autosar/Config/Dio_Cfg.o ./Autosar/Config/Dio_Cfg.su ./Autosar/Config/Os_Cfg.cyclo ./Autosar/Config/Os_Cfg.d ./Autosar/Config/Os_Cfg.o ./Autosar/Config/Os_Cfg.su ./Autosar/Config/Port_Cfg.cyclo ./Autosar/Config/Port_Cfg.d ./Autosar/Config/Port_Cfg.o ./Autosar/Config/Port_Cfg.su ./Autosar/Config/Pwm_Cfg.cyclo ./Autosar/Config/Pwm_Cfg.d ./Autosar/Config/Pwm_Cfg.o ./Autosar/Config/Pwm_Cfg.su

.PHONY: clean-Autosar-2f-Config

