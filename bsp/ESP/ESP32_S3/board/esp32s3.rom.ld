/* SPDX-License-Identifier: Apache-2.0 */

/* ROM entry points from ESP-IDF's ESP32-S3 ROM linker scripts. */
PROVIDE(esp_rom_printf = 0x400005d0);
PROVIDE(esp_rom_get_cpu_ticks_per_us = 0x40001a40);
PROVIDE(memset = 0x400011e8);
