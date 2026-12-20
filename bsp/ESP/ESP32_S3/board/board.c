/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <rtthread.h>
#include <rthw.h>
#include <esp_rom_sys.h>
#include <xtensa_api.h>

#define RTC_WDT_CONFIG0_REG      0x60008098U
#define RTC_WDT_WRITE_PROTECT    0x600080b0U
#define RTC_WDT_ENABLE           (1U << 31)
#define RTC_WDT_WRITE_KEY        0x50d83aa1U

extern char __heap_start[];
extern char __heap_end[];

static rt_uint32_t cycles_per_tick;
static rt_uint32_t tick_deadline;

static rt_uint32_t cpu_cycle_count(void)
{
    rt_uint32_t cycle;

    __asm__ volatile ("rsr.ccount %0" : "=a"(cycle));
    return cycle;
}

static void tick_set_deadline(rt_uint32_t deadline)
{
    __asm__ volatile ("wsr.ccompare0 %0; rsync" :: "a"(deadline) : "memory");
}

static void tick_isr(void *parameter)
{
    rt_tick_t elapsed = 0;

    RT_UNUSED(parameter);

    do
    {
        tick_deadline += cycles_per_tick;
        elapsed++;
        tick_set_deadline(tick_deadline);
    } while ((rt_int32_t)(cpu_cycle_count() - tick_deadline) >= 0);

    rt_tick_increase_tick(elapsed);
}

void rt_hw_board_init(void)
{
    HWREG32(RTC_WDT_WRITE_PROTECT) = RTC_WDT_WRITE_KEY;
    HWREG32(RTC_WDT_CONFIG0_REG) &= ~RTC_WDT_ENABLE;
    HWREG32(RTC_WDT_WRITE_PROTECT) = 0;

#ifdef RT_USING_HEAP
    rt_system_heap_init(__heap_start, __heap_end);
#endif

    /* The ROM configures the CPU clock. This BSP leaves it at that rate. */
    cycles_per_tick = esp_rom_get_cpu_ticks_per_us() * 1000000U / RT_TICK_PER_SECOND;
    RT_ASSERT(cycles_per_tick > 0);
    xt_set_interrupt_handler(XCHAL_TIMER0_INTERRUPT, tick_isr, RT_NULL);
    tick_deadline = cpu_cycle_count() + cycles_per_tick;
    tick_set_deadline(tick_deadline);
    xt_ints_on(1U << XCHAL_TIMER0_INTERRUPT);

#ifdef RT_USING_COMPONENTS_INIT
    rt_components_board_init();
#endif
}

void rt_hw_console_output(const char *str)
{
    esp_rom_printf("%s", str);
}

void esp32s3_panic(unsigned int cause, unsigned int pc, unsigned int address)
{
    rt_hw_interrupt_disable();
    esp_rom_printf("ESP32-S3 exception: cause=%u pc=%08x address=%08x\n", cause, pc, address);
    for (;;)
    {
    }
}

void xt_unhandled_exception(XtExcFrame *frame)
{
    esp32s3_panic(frame->exccause, frame->pc, frame->excvaddr);
}
