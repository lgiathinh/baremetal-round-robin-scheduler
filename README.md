# Bare-Metal Round-Robin Scheduler (STM32F407)

A small round-robin task scheduler for ARM Cortex-M4.

![4 LEDs blinking at different rates](demo.gif)

## Features

- Round-robin scheduling of 4 user tasks plus an idle task
- Context switching in `PendSV`, driven by a 1 ms `SysTick`
- Separate stacks: PSP for tasks, MSP for the scheduler and exception handlers
- Blocking delay (`task_delay`) based on a global tick count
- Custom startup code (vector table, `.data` copy, `.bss` zeroing)
- Custom linker script and Makefile


## How it works

1. `SysTick` fires every 1 ms, increments the tick count, unblocks tasks whose delay has expired and pends `PendSV`.
2. `PendSV` saves R4–R11 of the current task on its stack, picks the next ready task, and restores that task's registers. The hardware saves and restores R0–R3, R12, LR, PC and xPSR.
3. `task_delay()` marks the current task as blocked and pends `PendSV` to give up the CPU.
4. When no user task is ready, the idle task runs.

Each task has a Task Control Block holding its stack pointer, wake-up tick, state and entry function.


## Build and flash

Requirements: `arm-none-eabi-gcc`, `make`, OpenOCD.

Task messages are printed through semihosting.

```bash
make clean
make semi          
make load        
```

In a second terminal:

```bash
arm-none-eabi-gdb final_sh.elf
```

Putty 
Telnet, Port 4444
(gdb) arm semihosting enable

```
target remote localhost:3333
monitor reset halt
load
monitor arm semihosting enable
monitor reset run
```
