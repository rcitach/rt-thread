import os
import shutil
import subprocess
import sys

ARCH = 'xtensa'
CPU = 'esp32s3'
CROSS_TOOL = os.getenv('RTT_CC') or 'gcc'
RTT_ROOT = os.getenv('RTT_ROOT') or os.path.abspath(
    os.path.join(os.path.dirname(__file__), '../../..'))

if CROSS_TOOL != 'gcc':
    raise ValueError('The ESP32-S3 BSP requires the Xtensa GCC toolchain.')

PLATFORM = 'gcc'
PREFIX = os.getenv('RTT_CC_PREFIX') or 'xtensa-esp32s3-elf-'
CC = PREFIX + 'gcc'
CXX = PREFIX + 'g++'
AS = CC
AR = PREFIX + 'ar'
LINK = CC
EXEC_PATH = os.getenv('RTT_EXEC_PATH') or os.path.dirname(shutil.which(CC) or '')
TARGET_EXT = 'elf'

DEVICE = '-mlongcalls'
CFLAGS = DEVICE + ' -Os -g -ffreestanding -ffunction-sections -fdata-sections'
CXXFLAGS = CFLAGS
AFLAGS = DEVICE + ' -g'
LFLAGS = DEVICE + ' -nostdlib -Wl,-Map,rtthread.map -T link.lds'
POST_ACTION = ''


def elf_to_image(target, source, env):
    return subprocess.call([sys.executable, '-m', 'esptool', '--chip', CPU,
                            'elf2image', '--flash-mode', 'dio', '--flash-freq', '40m',
                            '--flash-size', '4MB', '--output', str(target[0]), str(source[0])])
