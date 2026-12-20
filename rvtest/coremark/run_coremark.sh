#!/usr/bin/env bash
# Usage: ./run_coremark.sh [iterations]      (default 2)
#        OPT="-O3 -funroll-loops" ./run_coremark.sh 3
set -eu
cd "$(dirname "$0")"

ITER=${1:-2}
OPT=${OPT:-"-O2"}
RTL=${RTL:-../../project_rv.srcs/sources_1/new}
CM=${CM:-$HOME/coremark}
P=riscv64-unknown-elf-
ARCH="-march=rv32i -mabi=ilp32"

mkdir -p out
${P}gcc $ARCH $OPT -static -mcmodel=medany -nostdlib -nostartfiles -ffreestanding \
    -Wl,--no-relax -T port/link.ld -I port -I "$CM" \
    -DITERATIONS=$ITER -DPERFORMANCE_RUN=1 -DCOMPILER_FLAGS="\"$OPT $ARCH\"" \
    port/crt0.S port/core_portme.c port/sim_lib.c \
    "$CM"/core_list_join.c "$CM"/core_main.c "$CM"/core_matrix.c "$CM"/core_state.c "$CM"/core_util.c \
    -lgcc -o out/coremark.elf

${P}size out/coremark.elf
${P}objdump -d out/coremark.elf > out/coremark.dump
${P}objcopy -O binary out/coremark.elf out/coremark.bin
python3 ../bin2hex.py out/coremark.bin out/coremark.hex

# Only top_cpu and its submodules: the testbench provides the memories
SRCS=$(ls "$RTL"/*.v | grep -v -e '/top_soc\.v$' -e '/rom\.v$' -e '/ram\.v$')
iverilog -g2012 -s tb_coremark -o out/sim tb_coremark.v $SRCS

echo "Running CoreMark with ITERATIONS=$ITER (this can take a few minutes)..."
time vvp -n out/sim +hex=out/coremark.hex | tee out/coremark.log
