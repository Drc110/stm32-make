
C_SOURCES = $(CMSIS_SRC_FILES) $(foreach DIR,$(CODE_DIRS),$(wildcard $(DIR)/src/*.c))

ASM_SOURCES = $(ASM)

INCLUDE_DIRS = $(CMSIS_INC_DIRS) $(foreach DIR,$(CODE_DIRS),$(DIR)/inc)
C_INCLUDES = $(foreach DIR,$(INCLUDE_DIRS),-I$(DIR))


PREFIX = arm-none-eabi-
CC = $(PREFIX)gcc
AS = $(PREFIX)gcc -x assembler-with-cpp
CP = $(PREFIX)objcopy
SZ = $(PREFIX)size
HEX = $(CP) -O ihex
BIN = $(CP) -O binary -S

ifneq ($(MFPU), NONE)
	FPU = -mfpu=$(MFPU)
endif
MCU = -mthumb -mcpu=$(MCPU) $(FPU) -mfloat-abi=$(MFLOAT)

CFLAGS = $(MCU) -D$(MCU_DEF_CMSIS) $(C_INCLUDES) $(OPT) -Wall -fdata-sections -ffunction-sections
ifeq ($(DEBUG), 1)
	CFLAGS += -g -gdwarf-2
endif
ifeq ($(DEPENDENCY), 1)
	CFLAGS += -MMD -MP -MF"$(@:%.o=%.d)"
endif

# link script
LDSCRIPT = $(LD) -Wl,--no-warn-rwx-segment # "-Wl,--no-warn-rwx-segment" - отключает вывод предупреждения о том,
#										   # что .elf содержит сегмент LOAD с правами RWX (Read, Write, X)
#										   # Нужно разбораться с этой проблемой  
#										   #
# libraries
LIBS = -lc -lm -lnosys 
LIBDIR = 
LDFLAGS = $(MCU) -specs=nano.specs -T$(LDSCRIPT) $(LIBDIR) $(LIBS) -Wl,-Map=$(BUILD_DIR)/$(TARGET_NAME).map,--cref -Wl,--gc-sections


# list of objects
OBJECTS = $(addprefix $(BUILD_DIR)/,$(notdir $(C_SOURCES:.c=.o)))
vpath %.c $(sort $(dir $(C_SOURCES)))
# list of ASM program objects
OBJECTS += $(addprefix $(BUILD_DIR)/,$(notdir $(ASM_SOURCES:.s=.o)))
vpath %.s $(sort $(dir $(ASM_SOURCES)))

#=================================
#	Targets to build .elf
#=================================
$(BUILD_DIR)/%.o: %.c Makefile | $(BUILD_DIR) 
	$(CC) -c $(CFLAGS) -Wa,-a,-ad,-alms=$(BUILD_DIR)/$(notdir $(<:.c=.lst)) $< -o $@
$(BUILD_DIR)/%.o: %.s Makefile | $(BUILD_DIR) 
	$(AS) -c $(CFLAGS) $< -o $@

$(BUILD_DIR)/$(TARGET_NAME).elf: $(OBJECTS) Makefile | $(BUILD_DIR) 
	@echo "---------------------   SIZE   ----------------------"
	@$(CC) $(OBJECTS) $(LDFLAGS) -o $@  -Wl,--print-memory-usage
	@echo "" 
	@$(SZ) $@
	@echo "-----------------------------------------------------"	
