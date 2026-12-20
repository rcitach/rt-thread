import os

ARCH = 'xtensa'
CPU = 'esp32s3'
CROSS_TOOL  = 'gcc'
PLATFORM    = 'gcc'
EXEC_PATH   = os.getenv('RTT_EXEC_PATH') or '/usr/bin'

BUILD = 'debug'

if PLATFORM == 'gcc':
    PREFIX = os.getenv('RTT_CC_PREFIX') or 'xtensa-esp32s3-elf-'
    CC = PREFIX + 'gcc'
    CXX = PREFIX + 'g++'
    AR = PREFIX + 'ar'
    AS = CC
    LINK = CC
    TARGET_EXT = 'elf'

    DEVICE = '-mlongcalls'
    CFLAGS = DEVICE + ' -ffreestanding -ffunction-sections -fdata-sections'
    AFLAGS = DEVICE
    
    if BUILD == 'debug':
        CFLAGS += ' -Og -g3'
        AFLAGS += ' -g3'
    else:
        CFLAGS += ' -Os -g0'
        AFLAGS += ' -g0'

    CXXFLAGS = CFLAGS
    LFLAGS = DEVICE + ' -nostdlib -Wl,-Map,rtthread.map -T link.lds'

DUMP_ACTION = ''
POST_ACTION = ''

