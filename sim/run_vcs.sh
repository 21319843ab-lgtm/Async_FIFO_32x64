#!/usr/bin/env bash
set -euo pipefail
vcs -full64 -sverilog -debug_access+all -f filelist_smoke.f -l compile.log
./simv -l sim.log
