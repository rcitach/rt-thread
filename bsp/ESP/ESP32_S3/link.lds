/* SPDX-License-Identifier: Apache-2.0 */

ENTRY(_start)
INCLUDE board/esp32s3.rom.ld

MEMORY
{
    iram (rx) : ORIGIN = 0x40380000, LENGTH = 64K
    dram (rw) : ORIGIN = 0x3fcc0000, LENGTH = 64K
}

SECTIONS
{
    .vectors : ALIGN(1024)
    {
        KEEP(*(.WindowVectors.text))
        . = 0x180; KEEP(*(.Level2InterruptVector.text))
        . = 0x1c0; KEEP(*(.Level3InterruptVector.text))
        . = 0x200; KEEP(*(.Level4InterruptVector.text))
        . = 0x240; KEEP(*(.Level5InterruptVector.text))
        . = 0x280; KEEP(*(.DebugExceptionVector.text))
        . = 0x2c0; KEEP(*(.NMIExceptionVector.text))
        . = 0x300; KEEP(*(.KernelExceptionVector.text))
        . = 0x340; KEEP(*(.UserExceptionVector.text))
        . = 0x3c0; KEEP(*(.DoubleExceptionVector.text))
    } > iram

    .text : ALIGN(4)
    {
        *(.iram1.literal .iram1.*.literal)
        *(.iram1 .iram1.*)
        *(.literal .literal.* .text .text.*)
        *(.UserEnter.text)
        . = ALIGN(4);
    } > iram

    .data : ALIGN(4)
    {
        *(.data .data.* .sdata .sdata.* .rodata .rodata.* .srodata .srodata.*)
        . = ALIGN(4);
        KEEP(*(SORT(.rti_fn*)))
        . = ALIGN(4);
    } > dram

    .bss (NOLOAD) : ALIGN(16)
    {
        __bss_start = .;
        *(.bss .bss.* .sbss .sbss.* COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > dram

    .boot_stack (NOLOAD) : ALIGN(16)
    {
        . += 4096;
        __boot_stack_top = .;
    } > dram

    __heap_start = ALIGN(16);
    __heap_end = ORIGIN(dram) + LENGTH(dram);
}
