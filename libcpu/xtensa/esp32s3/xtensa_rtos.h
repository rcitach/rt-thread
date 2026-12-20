/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#ifndef RT_XTENSA_RTOS_H
#define RT_XTENSA_RTOS_H

#include <rtconfig.h>
#include <sdkconfig.h>
#include <xtensa/config/core.h>
#include <xtensa/config/system.h>
#include <xtensa/corebits.h>
#include <xtensa_context.h>

#if defined(RT_USING_SMP) || defined(__XTENSA_CALL0_ABI__)
#error "The ESP32-S3 port requires a single RT-Thread core and the windowed ABI"
#endif
#if CONFIG_FREERTOS_PORT || CONFIG_FREERTOS_FPU_IN_ISR
#error "Build the ESP-IDF Xtensa component with the RT-Thread hooks only"
#endif

#define XT_RTOS_INT_ENTER   rt_xtensa_irq_enter
#define XT_RTOS_INT_EXIT    rt_xtensa_irq_exit
#define XT_RTOS_CP_EXC_HOOK rt_xtensa_coproc_unsupported
#define XT_RTOS_CP_STATE    rt_xtensa_coproc_unsupported

/* The BSP registers its tick ISR with xt_set_interrupt_handler. The ISR
 * acknowledges/rearms its interrupt source and calls rt_tick_increase().
 */

/* CP0 (FPU) is saved eagerly. CP3 instructions are outside this port's ABI. */
#define RT_XT_FP_FRAME_SIZE  80
#define RT_XT_FP_MARKER      0
#define RT_XT_FP_FCR         4
#define RT_XT_FP_FSR         8
#define RT_XT_FP_REGS        12
#define RT_XT_FP_CPENABLE    76

/* Extra space precedes the windowed ABI's 16-byte base save area. */
#define RT_XT_SOL_SIZE       (XT_SOL_FRMSZ + 16)
#define RT_XT_SOL_FCR        16
#define RT_XT_SOL_FSR        20
#define RT_XT_SOL_TARGET     24

#ifndef RT_XTENSA_IRQ_STACK_SIZE
#define RT_XTENSA_IRQ_STACK_SIZE 2048
#endif

#endif
