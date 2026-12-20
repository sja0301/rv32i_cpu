# RV32I Five-Stage Pipelined CPU

A five-stage (IF / ID / EX / MEM / WB) pipelined RISC-V CPU implementing the RV32I base
integer instruction set in Verilog. The project includes a Vivado project and a
simulation-based verification and benchmarking flow built on official riscv-tests and CoreMark.

## Repository layout

```
project_rv.xpr                  Vivado project file
project_rv.srcs/
  sources_1/new/                CPU RTL
    top_soc.v                   SoC top: CPU + instruction ROM + data RAM
    top_cpu.v                   CPU top: pipeline wiring
    pc.v, id.v, ex.v, mem.v     pipeline stages (id.v also forwards EX/MEM results)
    ifid_reg.v, idex_reg.v,
    exmem_reg.v, memwb_reg.v    pipeline registers
    hazard_unit.v               load-use stall and branch/jump flush control
    regfile.v, rom.v, ram.v     register file and memories
    ins.txt                     default program image loaded by rom.v
  sim_1/new/tb_top_soc.v        Vivado behavioural testbench
  constrs_1/new/cpu_timing.xdc  clock constraint (7.2 ns)
reports/                        post-implementation timing and utilization reports
rvtest/
  run_all.sh                    runs the riscv-tests rv32ui suite on top_soc
  tb_rv.v, link.ld, my_env/     testbench, linker script and test environment for riscv-tests
  bin2hex.py                    binary -> $readmemh hex converter
  coremark/
    run_coremark.sh             builds and runs CoreMark on the CPU
    port/                       CoreMark port (bare-metal, MMIO output, cycle counter)
    tb_coremark.v               CoreMark testbench (top_cpu + unified 256 KB memory)
    run_prof.sh, prof.v,
    prof_report.py              passive profiler and microarchitecture what-if models
    sweep.sh                    compiler option sweep
```

## Implementation results

Target: Xilinx Zynq-7020 (`xc7z020clg400-1`), Vivado 2017.4. Clock constraint 7.2 ns (≈ 139 MHz).

| Metric | Value |
|---|---|
| WNS / WHS | +0.125 ns / +0.146 ns (timing met) |
| LUTs | 1636 (3.08 %) |
| Registers | 879 (0.83 %) |


## Verification and benchmarking

### Requirements

- RISC-V GCC: `riscv64-unknown-elf-gcc`
- Icarus Verilog (`iverilog`, `vvp`)
- Python 3
- Linux

To run riscv-tests and CoreMark, clone their repositories first:

```bash
git clone --depth 1 https://github.com/riscv-software-src/riscv-tests.git ~/riscv-tests
git clone --depth 1 https://github.com/eembc/coremark.git ~/coremark
```

### riscv-tests

```bash
cd rvtest
./run_all.sh
```

Expected: `passed: 40   failed: 0`

### CoreMark

```bash
cd rvtest/coremark
./run_coremark.sh 1
```


### Reference result (ITERATIONS=1, -O2, GCC 13.2)

```
TIMED  cycles=1080504 instret=757493 CPI=1.4264
CoreMark/MHz = 0.925
```

## Opening in Vivado

Open `project_rv.xpr` in Vivado.
