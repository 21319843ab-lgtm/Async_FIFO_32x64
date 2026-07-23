#!/usr/bin/env bash
set -e

echo "[CLEAN] removing simulation generated files..."

rm -rf build
rm -rf obj_dir
rm -rf annotated
rm -rf reports
rm -rf cov_work
rm -f *.vcd
rm -f *.fst
rm -f *.vvp
rm -f *.log
rm -f *.jou
rm -f *.wdb
rm -f *.pb
rm -f coverage.dat
rm -f coverage_summary.txt
rm -f transcript

echo "[CLEAN] done."
