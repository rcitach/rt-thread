/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <xtensa/config/core.h>
#include <xtensa/corebits.h>

    .section .text.esp32s3_panic,"ax"
    .literal_position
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
.Lhalt:
    j       .Lhalt
    .size   _xt_panic, . - _xt_panic
