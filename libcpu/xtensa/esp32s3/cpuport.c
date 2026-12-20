/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <rtthread.h>
#include <rthw.h>
#include "xtensa_rtos.h"

/* Space for a full interrupt frame plus alignment and ABI call overhead.
 * The BSP/application must also budget for each thread's own call depth.
 */
#define ESP32S3_STACK_MIN (XT_STK_FRMSZ + RT_XT_FP_FRAME_SIZE + 80)

#ifdef IDLE_THREAD_STACK_SIZE
_Static_assert(IDLE_THREAD_STACK_SIZE >= ESP32S3_STACK_MIN, "ESP32-S3 idle stack is too small");
#else
#error "Set IDLE_THREAD_STACK_SIZE in the ESP32-S3 BSP configuration"
#endif
#ifdef SYSTEM_THREAD_STACK_SIZE
_Static_assert(SYSTEM_THREAD_STACK_SIZE >= ESP32S3_STACK_MIN, "ESP32-S3 system stack is too small");
#endif
#ifdef RT_USING_TIMER_SOFT
_Static_assert(RT_TIMER_THREAD_STACK_SIZE >= ESP32S3_STACK_MIN, "ESP32-S3 timer stack is too small");
#endif
#ifdef RT_USING_USER_MAIN
_Static_assert(RT_MAIN_THREAD_STACK_SIZE >= ESP32S3_STACK_MIN, "ESP32-S3 main stack is too small");
#endif

/* Accessed by interrupt exit with RTOS-aware interrupts masked. */
rt_ubase_t rt_xtensa_irq_from;
rt_ubase_t rt_xtensa_irq_to;

extern void _xt_user_exit(void);
extern void _WindowOverflow4(void);

void rt_hw_interrupt_init(void)
{
    /* The BSP must link the IDF vector sections at their Xtensa offsets,
     * with .WindowVectors.text at the 1 KiB-aligned VECBASE.
     */
    rt_ubase_t vecbase = (rt_ubase_t)_WindowOverflow4;

    __asm__ volatile ("wsr.vecbase %0; rsync" :: "a"(vecbase) : "memory");
}

static void _thread_entry(void (*entry)(void *), void *parameter, void (*exit)(void))
{
    entry(parameter);
    exit();
    for (;;)
    {
    }
}

rt_uint8_t *rt_hw_stack_init(void *entry, void *parameter, rt_uint8_t *stack_addr, void *exit)
{
    rt_ubase_t top = RT_ALIGN_DOWN((rt_ubase_t)stack_addr + sizeof(rt_ubase_t), 16);
    XtExcFrame *frame = (XtExcFrame *)(top - XT_STK_FRMSZ);
    rt_uint32_t *fp = (rt_uint32_t *)((rt_uint8_t *)frame - RT_XT_FP_FRAME_SIZE);

    rt_memset(fp, 0, RT_XT_FP_FRAME_SIZE + XT_STK_FRMSZ);
    fp[RT_XT_FP_MARKER / sizeof(*fp)] = 1;
    fp[RT_XT_FP_CPENABLE / sizeof(*fp)] = 1;
    frame->exit = (rt_ubase_t)_xt_user_exit;
    frame->pc = (rt_ubase_t)_thread_entry;
    frame->ps = PS_UM | PS_EXCM | PS_WOE | PS_CALLINC(1);
    frame->a1 = top;
    /* Simulate call4 so ENTRY sees these arguments as a2-a4. */
    frame->a6 = (rt_ubase_t)entry;
    frame->a7 = (rt_ubase_t)parameter;
    frame->a8 = (rt_ubase_t)exit;

    return (rt_uint8_t *)fp;
}

void rt_hw_context_switch_interrupt(rt_ubase_t from, rt_ubase_t to,
                                    rt_thread_t from_thread, rt_thread_t to_thread)
{
    RT_UNUSED(from_thread);
    RT_UNUSED(to_thread);

    /* Several ISRs can schedule before the original thread's SP is saved. */
    if (rt_xtensa_irq_from == 0)
    {
        rt_xtensa_irq_from = from;
    }
    rt_xtensa_irq_to = to;
}

rt_bool_t rt_hw_interrupt_is_disabled(void)
{
    rt_ubase_t ps;

    __asm__ volatile ("rsr.ps %0" : "=a"(ps));
    return (ps & PS_EXCM) || (ps & PS_INTLEVEL_MASK) >= XCHAL_EXCM_LEVEL;
}
