import os

ARCH = 'xtensa'
CPU = 'esp32s3'
CROSS_TOOL  = 'gcc'
PLATFORM    = 'gcc'
EXEC_PATH   = os.getenv('RTT_EXEC_PATH') or '/home/rain/qemu/tools/xtensa-esp-elf/bin'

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
    LFLAGS = DEVICE + ' -nostdlib -Wl,--gc-sections,-Map,rtthread.map -T link.lds'

POST_ACTION = 'python ./mkimage.py "$TARGET"'


def dist_handle(_bsp_root, dist_dir):
    import shutil

    # The S3 BSP builds from board/ without RT-Thread packages.
    packages = os.path.join(dist_dir, 'packages')
    if os.path.isdir(packages):
        shutil.rmtree(packages)
