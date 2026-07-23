#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p ../build
iverilog -g2012 -Wall -o ../build/async_fifo_regression.vvp -f filelist_regression.f
vvp ../build/async_fifo_regression.vvp | tee ../build/async_fifo_regression.log
