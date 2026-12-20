/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include "xtensa_rtos.h"

/* The IRQ stack and the suspended threads' stacks must be in internal RAM. */
#if RT_XTENSA_IRQ_STACK_SIZE < 1024 || (RT_XTENSA_IRQ_STACK_SIZE % 16)
#error "RT_XTENSA_IRQ_STACK_SIZE must be at least 1024 bytes and 16-byte aligned"
#endif

#define IRQ_LINK_SIZE   32
#define IRQ_FRAME        0
#define IRQ_RETURN       4

    .section .bss.rt_xtensa_irq_stack,"aw",@nobits
    .align 16
    .space RT_XTENSA_IRQ_STACK_SIZE
irq_stack_top:

    .section .bss.rt_xtensa_irq_depth,"aw",@nobits
    .align 4
irq_depth:
    .space 4

    .section .text.rt_xtensa,"ax"
    .literal_position

    .macro function name
    .align 4
    .global \name
    .type \name, @function
\name:
    .endm

    .macro fp_registers op
    .irp reg,0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
    \op f\reg, sp, RT_XT_FP_REGS + 4 * \reg
    .endr
    .endm

    function rt_xtensa_irq_enter
    /* The vector saved A0/A1/PS/PC and the level-specific return address. */
    s32i    a12, sp, XT_STK_A12
    s32i    a13, sp, XT_STK_A13
    mov     a12, a0
    call0   _xt_context_save

    addi    sp, sp, -RT_XT_FP_FRAME_SIZE
    movi    a2, 1
    s32i    a2, sp, RT_XT_FP_MARKER
    rsr     a3, CPENABLE
    s32i    a3, sp, RT_XT_FP_CPENABLE
    movi    a2, RT_XT_FPU_MASK
    wsr     a2, CPENABLE
    rsync
    rur.fcr a2
    s32i    a2, sp, RT_XT_FP_FCR
    rur.fsr a2
    s32i    a2, sp, RT_XT_FP_FSR
    fp_registers ssi

    mov     a4, sp
    movi    a2, irq_depth
    l32i    a3, a2, 0
    addi    a3, a3, 1
    s32i    a3, a2, 0
    bnei    a3, 1, .Lirq_stack_link
    movi    sp, irq_stack_top
.Lirq_stack_link:
    addi    sp, sp, -IRQ_LINK_SIZE
    s32i    a4, sp, IRQ_FRAME
    s32i    a12, sp, IRQ_RETURN
    /* Give the ABI's window spills valid links across the stack change. */
    l32i    a3, a4, RT_XT_FP_FRAME_SIZE + XT_STK_A0
    s32e    a3, sp, -16
    l32i    a3, a4, RT_XT_FP_FRAME_SIZE + XT_STK_A1
    s32e    a3, sp, -12

    movi    a2, PS_UM | PS_WOE | PS_INTLEVEL(XCHAL_EXCM_LEVEL)
    wsr     a2, PS
    rsync
    call8   rt_interrupt_enter
    l32i    a0, sp, IRQ_RETURN
    /* The vector sets PS to the interrupt's level before dispatch. */
    ret

    function rt_xtensa_irq_exit
    rsil    a2, XCHAL_EXCM_LEVEL
    call8   rt_interrupt_leave

    l32i    sp, sp, IRQ_FRAME
    movi    a2, irq_depth
    l32i    a3, a2, 0
    addi    a3, a3, -1
    s32i    a3, a2, 0
    bnez    a3, .Lrestore_exception

    movi    a2, rt_xtensa_irq_from
    l32i    a3, a2, 0
    beqz    a3, .Lrestore_exception
    s32i    sp, a3, 0
    movi    a3, 0
    s32i    a3, a2, 0
    movi    a2, rt_xtensa_irq_to
    l32i    a2, a2, 0
    l32i    sp, a2, 0
    j       .Ldispatch

    function rt_hw_context_switch
    entry   sp, RT_XT_SOL_SIZE
    rsil    a4, XCHAL_EXCM_LEVEL
    s32i    a4, sp, XT_SOL_PS
    s32i    a0, sp, XT_SOL_PC
    movi    a5, 0
    s32i    a5, sp, XT_SOL_EXIT
    rur.threadptr a5
    s32i    a5, sp, XT_SOL_THREADPTR
    rur.fcr a5
    s32i    a5, sp, RT_XT_SOL_FCR
    rur.fsr a5
    s32i    a5, sp, RT_XT_SOL_FSR
    s32i    sp, a2, 0
    s32i    a3, sp, RT_XT_SOL_TARGET
    /* xthal_window_spill_nw rotates the windows and clobbers a2/a3. */
    rsr     a4, PS
    movi    a5, ~PS_WOE_MASK
    and     a4, a4, a5
    wsr     a4, PS
    rsync
    call0   xthal_window_spill_nw
    rsr     a4, PS
    movi    a5, PS_WOE_MASK
    or      a4, a4, a5
    wsr     a4, PS
    rsync

    l32i    a3, sp, RT_XT_SOL_TARGET
    l32i    sp, a3, 0
    j       .Ldispatch

    function rt_hw_context_switch_to
    entry   sp, 32
    rsil    a3, XCHAL_EXCM_LEVEL
    /* The bootstrap stack is abandoned. Keep only the current window. */
    rsr     a3, WINDOWBASE
    ssl     a3
    movi    a3, 1
    sll     a3, a3
    wsr     a3, WINDOWSTART
    rsync
    l32i    sp, a2, 0

.Ldispatch:
    l32i    a2, sp, 0
    bnez    a2, .Lrestore_exception
    /* A synchronous switch only needs the ABI's callee-saved state. */
    l32i    a2, sp, XT_SOL_THREADPTR
    wur.threadptr a2
    l32i    a2, sp, RT_XT_SOL_FCR
    wur.fcr a2
    l32i    a2, sp, RT_XT_SOL_FSR
    wur.fsr a2
    l32i    a0, sp, XT_SOL_PC
    l32i    a2, sp, XT_SOL_PS
    wsr     a2, PS
    retw

.Lrestore_exception:
    movi    a2, RT_XT_FPU_MASK
    wsr     a2, CPENABLE
    rsync
    l32i    a2, sp, RT_XT_FP_FCR
    wur.fcr a2
    l32i    a2, sp, RT_XT_FP_FSR
    wur.fsr a2
    fp_registers lsi
    l32i    a2, sp, RT_XT_FP_CPENABLE
    wsr     a2, CPENABLE
    addi    sp, sp, RT_XT_FP_FRAME_SIZE
    call0   _xt_context_restore
    l32i    a0, sp, XT_STK_EXIT
    ret

    function rt_hw_interrupt_disable
    entry   sp, 32
    rsil    a2, XCHAL_EXCM_LEVEL
    retw

    function rt_hw_interrupt_enable
    entry   sp, 32
    wsr     a2, PS
    rsync
    retw

    function rt_xtensa_coproc_unsupported
    movi    a15, 0
    ret
