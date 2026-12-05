help:
	@echo "Usage: docker compose run --rm [build|clean|enter]"
	@echo "This Makefile need to be run inside a Docker container."

ifndef DOCKER_ENV
%:
	@$(MAKE) help
	@exit 1
else

# Build
TARGET = rav3ntos
BUILD_DIR = build

###### TO CHANGE DEPENDING ON TARGET PLATFORM ######
# Output file extension
EXTENSION = elf
# Output file
OUTPUT = $(TARGET).$(EXTENSION)

# Architecture directory
ARCH_DIR = arch/arm/cortex-m33
ARCH_INCLUDE_DIR = $(ARCH_DIR)/include
ARCH_SRC_DIR = $(ARCH_DIR)/src

# Board support package directory
BSP_DIR = bsp/stm32h533
BSP_INCLUDE_DIR = $(BSP_DIR)/include
BSP_SRC_DIR = $(BSP_DIR)/src

# Compiler
# CC = gcc
CC = arm-none-eabi-gcc

# Linker
# LD = gcc
LD = arm-none-eabi-gcc

# Added flags depending on target architecture
ADD_CFLAGS = -g -ffreestanding -nostdlib -mcpu=cortex-m33 -mthumb 
ADD_LDFLAGS = -nostdlib -T $(BSP_SRC_DIR)/linker.ld -mcpu=cortex-m33 -mthumb
# ADD_CFLAGS =
# ADD_LDFLAGS =
# ADD_CFLAGS = -fsanitize=address -fno-omit-frame-pointer -g
# ADD_LDFLAGS = -fsanitize=address

# Default flags
CFLAGS = -O0 $(ADD_CFLAGS) $(INCLUDES)
LDFLAGS = $(ADD_LDFLAGS)
######

# Sources files
SRCS = \
	kernel/main.c \
	kernel/config.c \
	kernel/printf.c \
	\
	kernel/clock.c \
	\
	$(ARCH_SRC_DIR)/arch_timer.c \
	$(ARCH_SRC_DIR)/systick.c \
	$(ARCH_SRC_DIR)/startup.s \
	\
	$(BSP_SRC_DIR)/putchar.c \
	$(BSP_SRC_DIR)/platform.c \
	$(BSP_SRC_DIR)/usart.c \
	\
	services/log/log.c

# Includes
INCLUDES = \
	-Iincludes \
	-Iincludes/cmsis/core \
	-Iincludes/cmsis/device \
	-I$(BSP_INCLUDE_DIR) \
	-I$(ARCH_INCLUDE_DIR) \
	-Idrivers/usart/ \
	-Ikernel

# Default target
.DEFAULT_GOAL := compile

# Objects files
OBJS = $(SRCS:%.c=$(BUILD_DIR)/%.o)
OBJS := $(OBJS:%.s=$(BUILD_DIR)/%.o)

.PHONY: compile
# Compilation
compile: $(BUILD_DIR)/$(OUTPUT)
	@echo "> Compilation OK"

$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.s
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/$(OUTPUT): $(OBJS)
	$(LD) $(OBJS) $(LDFLAGS) -o $@
	@echo "> Link OK"

.PHONY: build
# Build
build: misra compile
	@echo "ok"


CPPCHECK_SRCS := $(filter %.c,$(SRCS))
CPPCHECK_INCLUDES := $(filter-out -Iincludes/cmsis -Iincludes/cmsis/%,$(INCLUDES))

.PHONY: misra
# MISRA check
misra:
	@echo "> MISRA C Check is executing..."
	@cppcheck --addon=./scripts/misra.json --enable=all --inline-suppr \
		$(CPPCHECK_INCLUDES) \
		--suppress='*:includes/cmsis/*' \
		--template='{severity} | {id} | {file} : {line} | {message}\n' \
		$(CPPCHECK_SRCS) \
		> ./scripts/misra_report.txt 2>&1 \
		|| { cat misra_report.txt; echo "cppcheck aborted"; exit 1; }
	@if grep -E '^(warning|error) \|' ./scripts/misra_report.txt; then \
		echo "MISRA: warning(s)/error(s) detected"; exit 1; \
	fi
	@rm ./scripts/misra_report.txt
	@echo "> MISRA C Check OK"

.PHONY: clean
# Clean build dir
clean:
	@rm -rf $(BUILD_DIR)
	@rm ./scripts/misra_report.txt
	@echo "> Clean OK"

endif