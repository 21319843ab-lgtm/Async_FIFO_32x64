#!/usr/bin/env bash
set -euo pipefail
iverilog -g2012 -o async_fifo_smoke.vvp -f filelist_smoke.f
vvp async_fifo_smoke.vvp
