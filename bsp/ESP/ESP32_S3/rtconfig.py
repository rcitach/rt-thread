import os
import shutil

ARCH = 'xtensa'
CPU = 'esp32s3'
CROSS_TOOL = PLATFORM = 'gcc'
PREFIX = os.getenv('RTT_CC_PREFIX', 'xtensa-esp32s3-elf-')
EXEC_PATH = os.getenv('RTT_EXEC_PATH', os.path.dirname(shutil.which(PREFIX + 'gcc') or ''))

CC = PREFIX + 'gcc'
AS = LINK = CC
CXX = PREFIX + 'g++'
AR = PREFIX + 'ar'
DEVICE = '-mlongcalls'

CFLAGS = DEVICE + ' -Os -g -ffreestanding -ffunction-sections -fdata-sections'
AFLAGS = DEVICE + ' -g'
LFLAGS = DEVICE + ' -nostdlib -Wl,-Map,rtthread.map'
POST_ACTION = ''
