# CC: Cross compile
CC=arm-none-eabi-gcc

# MACH: Machine
MACH=cortex-m4

# CFLAGS : Compiler flags
CFLAGS= -c -mcpu=$(MACH) -mthumb -mfloat-abi=soft -std=gnu11 -Wall -O0

# LDFLAGS : Linker flags
#LDFLAGS= -mcpu=$(MACH) -mthumb -mfloat-abi=soft --specs=nano.specs -T stm32_ls.ld -Wl,-Map=final.map
LDFLAGS_SH= -mcpu=$(MACH) -mthumb -mfloat-abi=soft --specs=rdimon.specs -T stm32_ls.ld -Wl,-Map=final.map

all:main.o led.o stm32_startup.o syscall.o final.elf

semi::main.o led.o stm32_startup.o syscall.o final_sh.elf
# $^ : denotes dependency
# $@ : denotes target
main.o:main.c
	$(CC) $(CFLAGS) -o $@ $^
led.o:led.c
	$(CC) $(CFLAGS) -o $@ $^
stm32_startup.o:stm32_startup.c
	$(CC) $(CFLAGS) -o $@ $^
syscall.o:syscall.c
	$(CC) $(CFLAGS) -o $@ $^
final.elf:main.o led.o stm32_startup.o syscall.o
	$(CC) $(LDFLAGS) -o $@ $^
final_sh.elf:main.o led.o stm32_startup.o 
	$(CC) $(LDFLAGS_SH) -o $@ $^
clean:
	rm -rf *.o *.elf
load:
	openocd -f board/stm32f4discovery.cfg -c "tcl port disabled"
