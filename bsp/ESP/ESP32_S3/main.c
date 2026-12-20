/*
 * Copyright (c) 2006-2026, RT-Thread Development Team
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include <rtthread.h>

int main(void)
{
    rt_thread_mdelay(10);
    rt_kprintf("ESP32-S3 BSP ready\n");
    return 0;
}
