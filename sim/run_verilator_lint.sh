#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p ../build/verilator_lint
verilator --lint-only -sv --timing -Wall -Wno-fatal \
  --top-module async_fifo_regression_tb \
  -f filelist_regression.f \
  2>&1 | tee ../build/verilator_lint/lint.log
