#!/usr/bin/env bash
# Usage: ./run_prof.sh [iterations]           profile the ELF built by the last ./run_coremark.sh run
#        NOMUL=1 ./run_prof.sh [iterations]   same, modelling a hardware multiplier
set -eu
cd "$(dirname "$0")"
ITER=${1:-1}
RTL=${RTL:-../../project_rv.srcs/sources_1/new}
SRCS=$(ls "$RTL"/*.v | grep -v -e '/top_soc\.v$' -e '/rom\.v$' -e '/ram\.v$')
iverilog -g2012 -s tb_coremark -s prof -o out/sim_prof tb_coremark.v prof.v $SRCS

ARGS=""; MODE=""
if [ "${NOMUL:-0}" = 1 ]; then
  R=($(riscv64-unknown-elf-nm -n out/coremark.elf | grep -A1 ' __mulsi3$' | awk '{print $1}'))
  ARGS="+mul_lo=${R[0]} +mul_hi=${R[1]}"; MODE=nomul
fi
vvp -n out/sim_prof +hex=out/coremark.hex $ARGS > out/prof.log
python3 prof_report.py out/prof.txt out/coremark.elf "$ITER" $MODE
