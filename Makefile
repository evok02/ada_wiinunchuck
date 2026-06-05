V = 1
ifeq ($(V), 1)
	Q := @
endif

DEVICE          = stm32f103c8t6
OPENCM3_DIR    = ./external/libopencm3
LDSCRIPT       = linkerscript.ld

PREFIX         ?= arm-none-eabi
STFLASH        = st-flash

OPT            = -Os
DEBUG          = -ggdb3
CSTD           = -std=c11

SRC_DIR        	= src
BUILD_DIR 		= build
EXTERNAL_DIR 	= external

COMMON_DIR		= $(SRC_DIR)/common
APP_DIR			= $(SRC_DIR)/app
DRIVERS_DIR		= $(SRC_DIR)/drivers
OBJ_DIR			= $(BUILD_DIR)/obj
BIN_DIR 		= $(BUILD_DIR)/bin

vpath %.c $(APP_DIR) $(SRC_DIR) $(DRIVERS_DIR) $(EXTERNAL_DIR)/printf

TARGET = $(BIN_DIR)/main

DEFS			= $(OPENCM3_DIR)/include $(COMMON_DIR) $(EXTERNAL_DIR)/printf

OBJS           	= $(OBJ_DIR)/main.o $(OBJ_DIR)/system.o $(OBJ_DIR)/printf.o

SRCS			+= $(SRC_DIR)/main.c
SRCS			+= $(APP_DIR)/system.c

include $(OPENCM3_DIR)/mk/genlink-config.mk
include $(OPENCM3_DIR)/mk/gcc-config.mk

CFLAGS         += $(OPT) $(CSTD) $(DEBUG)
CFLAGS         += -Wextra -Wshadow -Wimplicit-function-declaration
CFLAGS         += -Wredundant-decls -Wmissing-prototypes -Wstrict-prototypes
CFLAGS         += -fno-common -ffunction-sections -fdata-sections

CPPFLAGS       += -MD -Wall -Wundef $(addprefix -I, $(DEFS))

LDFLAGS        += --static -nostartfiles
LDFLAGS        += -Wl,-Map=$(TARGET).map -Wl,--cref
LDFLAGS        += -Wl,--gc-sections

LDLIBS         += -Wl,--start-group -lc -lgcc -lnosys -Wl,--end-group

.PHONY: all flash clean rebuild size

all: $(TARGET).elf $(TARGET).bin

$(TARGET).elf: $(OBJS) $(LDSCRIPT) $(LIBDEPS)
	@mkdir -p $(dir $@)
	$(Q)$(LD) $(OBJS) $(LDLIBS) $(LDFLAGS) -T$(LDSCRIPT) $(ARCH_FLAGS) -o $@

$(TARGET).bin: $(TARGET).elf
	@mkdir -p $(dir $@)
	$(Q)$(OBJCOPY) -Obinary $< $@

$(OBJ_DIR)/%.o: %.c 
	@mkdir -p $(dir $@);
	$(Q)$(CC) $(CFLAGS) $(CPPFLAGS) $(ARCH_FLAGS) -o $@ -c $<

flash: $(BIN_DIR)/$(TARGET).bin
	$(Q)$(STFLASH) write $(TARGET).bin 0x08000000

size: $(BIN_DIR)/$(TARGET).elf
	$(Q)$(SIZE) $<

clean:
	$(Q)$(RM) -f $(addprefix $(BIN_DIR)/, $(TARGET).elf $(TARGET).bin)
	$(Q)$(RM) -f $(OBJS) $(OBJS:.o=.d) generated.* $(DEVICE).ld $(OBJ_DIR)/main.map

rebuild: clean all

include $(OPENCM3_DIR)/mk/genlink-rules.mk
include $(OPENCM3_DIR)/mk/gcc-rules.mk
