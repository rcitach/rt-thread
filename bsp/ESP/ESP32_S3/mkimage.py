#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0

import argparse
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description="Convert an ESP32-S3 ELF to a flash image.")
    parser.add_argument("elf", nargs="?", type=Path,
                        default=Path(__file__).with_name("rtthread.elf"))
    parser.add_argument("-o", "--output", type=Path, help="Default: ELF path with a .bin suffix")
    parser.add_argument("--flash-mode", default="dio")
    parser.add_argument("--flash-freq", default="40m")
    parser.add_argument("--flash-size", default="4MB")
    args = parser.parse_args()

    output = args.output or args.elf.with_suffix(".bin")
    if output.resolve() == args.elf.resolve():
        parser.error("the output must be different from the input ELF")

    return subprocess.call([
        sys.executable, "-m", "esptool", "--chip", "esp32s3", "elf2image",
        "--flash-mode", args.flash_mode, "--flash-freq", args.flash_freq,
        "--flash-size", args.flash_size, "-o", str(output), str(args.elf),
    ])


if __name__ == "__main__":
    sys.exit(main())
