BUILD_DIR = bin
TARGET_NAME = led_blink

DEBUG = 1
DEPENDENCY = 1
OPT = -Og

CODE_DIRS = ./core ./core/ds1852

include ./Scripts/STM32G4xx.mk
include ./Scripts/make.mk
include ./Scripts/flash.mk
include ./Scripts/setup.mk

#add mkdir
all: $(BUILD_DIR)/$(TARGET_NAME).elf

clean:
	@rm -fR $(BUILD_DIR)

flash: all f_lash

setup: s_etup