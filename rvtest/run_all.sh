#!/usr/bin/env bash
# Usage: ./run_all.sh            run every rv32ui test
#        ./run_all.sh add lw     run only the named tests
#        VCD=1 ./run_all.sh lw   also dump out/wave.vcd
set -u
cd "$(dirname "$0")"

RTL=${RTL:-../project_rv.srcs/sources_1/new}
TESTS_DIR=${TESTS_DIR:-$HOME/riscv-tests}
P=riscv64-unknown-elf-
CFLAGS="-march=rv32i -mabi=ilp32 -static -mcmodel=medany -nostdlib -nostartfiles \
        -Wl,--no-relax -I my_env -I $TESTS_DIR/isa/macros/scalar -T link.ld"

ALL="add addi and andi auipc beq bge bgeu blt bltu bne jal jalr \
     lb lbu lh lhu lui lw or ori sb sh sll slli slt slti sltiu sltu \
     sra srai srl srli sub sw xor xori simple ld_st st_ld"

mkdir -p out
# bash globs skip dotfiles, so the macOS "._*.v" files are not picked up
iverilog -g2012 -s tb_rv -o out/sim tb_rv.v "$RTL"/*.v || { echo "iverilog compile failed"; exit 1; }

if [ $# -gt 0 ]; then TESTS="$*"; else TESTS=$ALL; fi
VCDARG=""; [ "${VCD:-0}" = 1 ] && VCDARG="+vcd"

npass=0; nfail=0
for t in $TESTS; do
  src=$TESTS_DIR/isa/rv32ui/$t.S
  if [ ! -f "$src" ]; then printf "%-8s SKIP (no source)\n" "$t"; continue; fi

  if ! ${P}gcc $CFLAGS "$src" -o out/$t.elf 2> out/$t.build.log; then
    printf "%-8s BUILD-ERROR (see out/%s.build.log)\n" "$t" "$t"; nfail=$((nfail+1)); continue
  fi
  ${P}objcopy -O binary -j .text out/$t.elf out/$t.text.bin
  ${P}objcopy -O binary -j .data out/$t.elf out/$t.data.bin
  ${P}objdump -d out/$t.elf > out/$t.dump
  python3 bin2hex.py out/$t.text.bin out/$t.rom.hex
  python3 bin2hex.py out/$t.data.bin out/$t.ram.hex

  RAMARG=""; [ -s out/$t.ram.hex ] && RAMARG="+ram=out/$t.ram.hex"
  log=$(vvp -n out/sim +rom=out/$t.rom.hex $RAMARG $VCDARG)
  res=$(echo "$log" | grep -E '^(PASS|FAIL|TIMEOUT)|missing \+rom')
  perf=$(echo "$log" | grep '^PERF' | sed 's/^PERF  //')
  printf "%-8s %-20s %s\n" "$t" "$res" "$perf"
  case "$res" in PASS*) npass=$((npass+1));; *) nfail=$((nfail+1));; esac
done

echo "----------------------------------------"
echo "passed: $npass   failed: $nfail"
