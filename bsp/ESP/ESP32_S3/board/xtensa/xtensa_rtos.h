/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#ifndef RT_XTENSA_RTOS_H
#define RT_XTENSA_RTOS_H

#include <rtconfig.h>
#include <xtensa/config/core.h>
#include <xtensa/config/system.h>
#include <xtensa/corebits.h>
#include <xtensa_context.h>

#if defined(RT_USING_SMP) || defined(__XTENSA_CALL0_ABI__)
#error "The Xtensa port requires a single RT-Thread core and the windowed ABI"
#endif
#if !XCHAL_HAVE_XEA2 || !XCHAL_HAVE_THREADPTR || !XCHAL_HAVE_CP || !XCHAL_HAVE_FP || XCHAL_CP0_SA_SIZE != 72
#error "The Xtensa port requires XEA2, THREADPTR and the single-precision CP0 FPU"
#endif

#define XT_RTOS_INT_ENTER   rt_xtensa_irq_enter
#define XT_RTOS_INT_EXIT    rt_xtensa_irq_exit
#define XT_RTOS_CP_EXC_HOOK rt_xtensa_coproc_unsupported
#define XT_RTOS_CP_STATE    rt_xtensa_coproc_unsupported

/* Save CP0 (FPU) eagerly. Other coprocessors are disabled. */
#define RT_XT_FPU_MASK       1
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
