#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p ../build/verilator_cov
rm -f coverage.dat ../build/verilator_cov/coverage.dat
verilator -sv --timing --coverage --binary \
  --top-module async_fifo_regression_tb \
  -Mdir ../build/verilator_cov/obj_dir \
  -f filelist_regression.f
../build/verilator_cov/obj_dir/Vasync_fifo_regression_tb | tee ../build/verilator_cov/run.log

COV_DAT="../build/verilator_cov/coverage.dat"
if [ -f coverage.dat ]; then
  mv coverage.dat "$COV_DAT"
elif [ -f ../build/verilator_cov/obj_dir/coverage.dat ]; then
  cp ../build/verilator_cov/obj_dir/coverage.dat "$COV_DAT"
else
  echo "WARNING: coverage.dat was not generated. If your Verilator version requires a custom C++ harness, add VerilatedCov::write()."
  exit 0
fi

verilator_coverage --annotate ../build/verilator_cov/annotated "$COV_DAT" || true
verilator_coverage "$COV_DAT" | tee ../build/verilator_cov/coverage_summary.txt || true
