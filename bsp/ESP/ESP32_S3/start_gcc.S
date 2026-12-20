/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <xtensa/config/core.h>
#include <xtensa/corebits.h>

    .section .text.startup,"ax"
    .literal_position
    .align  4
    .global call_user_start
    .type   call_user_start, @function
call_user_start:
    movi    a0, 0
    wsr     a0, INTENABLE
    wsr     a0, CPENABLE
    wsr     a0, WINDOWBASE
    rsync
    movi    a0, 1
    wsr     a0, WINDOWSTART
    movi    sp, __boot_stack_top
    movi    a0, _WindowOverflow4
    wsr     a0, VECBASE
    movi    a0, PS_UM | PS_WOE | PS_INTLEVEL(XCHAL_EXCM_LEVEL)
    wsr     a0, PS
    rsync

    movi    a2, __bss_start
    movi    a3, __bss_end
    movi    a4, 0
    j       .Lbss_test
.Lbss_clear:
    s32i    a4, a2, 0
    addi    a2, a2, 4
.Lbss_test:
    bltu    a2, a3, .Lbss_clear

    /* The bootstrap frame has no caller. */
    movi    a0, 0
    call4   rtthread_startup
.Lhalt:
    j       .Lhalt

    .align  4
    .global _xt_panic
    .type   _xt_panic, @function
_xt_panic:
    /* Exception entry can arrive with an unusable SP or register window. */
    movi    a0, 0
    wsr     a0, INTENABLE
    wsr     a0, WINDOWBASE
    rsync
    movi    a0, 1
    wsr     a0, WINDOWSTART
    movi    sp, __boot_stack_top
    movi    a0, PS_UM | PS_WOE | PS_INTLEVEL(XCHAL_EXCM_LEVEL)
    wsr     a0, PS
    rsync
    rsr     a6, EXCCAUSE
    rsr     a7, EPC1
    rsr     a8, EXCVADDR
    movi    a0, 0
    call4   esp32s3_panic
    j       .Lhalt
