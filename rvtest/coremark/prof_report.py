#!/usr/bin/env python3
# Usage: prof_report.py out/prof.txt out/coremark.elf <iterations> [nomul]
# Function profile, branch statistics and first-order cycle models for microarchitecture changes.
# "nomul" expects a profile taken with +mul_lo/+mul_hi and models a 1-cycle hardware multiplier.
import subprocess, sys, bisect

prof, elf, iters = sys.argv[1], sys.argv[2], int(sys.argv[3])
nomul = len(sys.argv) > 4 and sys.argv[4] == 'nomul'
S, P = {}, {}
for line in open(prof):
    f = line.split()
    if f[0] == 'S':
        S[f[1]] = int(f[2])
    else:
        P[int(f[1], 16)] = tuple(map(int, f[2:5]))

syms = []
for line in subprocess.check_output(['riscv64-unknown-elf-nm', '-n', elf], text=True).splitlines():
    f = line.split()
    if len(f) == 3 and f[1] in 'tT':
        syms.append((int(f[0], 16), f[2]))
addrs = [a for a, _ in syms]
def sym(pc):
    return syms[bisect.bisect_right(addrs, pc) - 1][1]

fn = {}
for pc, (r, e, t) in P.items():
    d = fn.setdefault(sym(pc), [0, 0, 0])
    d[0] += r; d[1] += e; d[2] += t

N, C, L = S['instret'], S['cycles'], S['loaduse']
print(f"cycles={C} instret={N} CPI={C/N:.4f} CoreMark/MHz={iters*1e6/C:.3f}\n")

print("Instruction mix:")
for k in ('n_alu', 'n_load', 'n_store', 'n_branch', 'n_jal', 'n_jalr'):
    print(f"  {k[2:]:7s} {S[k]:9d}  {S[k]*100/N:5.1f}%")

print("\nTop functions (retired instructions):")
for name, (r, e, t) in sorted(fn.items(), key=lambda x: -x[1][0])[:12]:
    print(f"  {name:28s} {r:9d} {r*100/N:5.1f}%   branches {e:8d} taken {t:8d}")

# A branch whose target is below its own PC is backward.
back = set()
for line in open(elf.replace('.elf', '.dump')):
    f = line.split()
    if len(f) >= 4 and f[0].endswith(':') and f[2][0] == 'b' and ',' in f[3]:
        try:
            pc = int(f[0][:-1], 16); tgt = int(f[3].split(',')[-1], 16)
        except ValueError:
            continue
        if tgt < pc:
            back.add(pc)

be = bt = fe = ft = 0
for pc, (r, e, t) in P.items():
    if nomul and sym(pc) == '__mulsi3':
        continue
    if pc in back:
        be += e; bt += t
    else:
        fe += e; ft += t
B, T = be + fe, bt + ft
J, Jr, R = S['n_jal'], S['n_jalr'], S['n_ret']
n = N

if nomul:
    r = fn['__mulsi3'][0]
    calls = P[addrs[[s for _, s in syms].index('__mulsi3')]][0]
    print(f"\n__mulsi3: {r} instr, {calls} calls, {r/calls:.1f} instr/call")
    n = N - r - calls            # body gone, auipc gone, call jalr becomes the MUL
    Jr -= 2 * calls              # the call and its return
    R -= calls
    S['jdep_ex'] -= calls        # each call's jalr depends on its auipc, which goes away too

print(f"\nBranches{' (without __mulsi3)' if nomul else ''}: executed={B} taken={T} ({T*100/B:.1f}%)")
print(f"  backward {be:8d} taken {bt*100/max(be,1):5.1f}%")
print(f"  forward  {fe:8d} taken {ft*100/max(fe,1):5.1f}%")
print(f"  accuracy: not-taken {100-T*100/B:.1f}%  BTFN {(bt+fe-ft)*100/B:.1f}%  "
      f"bimodal64 {100-S['mis64']*100/B:.1f}%  bimodal256 {100-S['mis256']*100/B:.1f}%  "
      f"bimodal1k {100-S['mis1k']*100/B:.1f}%  gshare1k {100-S['misg']*100/B:.1f}%")
print(f"  operand from instr in EX: {S['dep_ex']} ({S['dep_ex']*100/B:.1f}%), from load in MEM: {S['dep_memld']}")
print(f"  jalr: {Jr} (returns {R}), rs1 from EX {S['jdep_ex']}, from load in MEM {S['jdep_memld']}")

def row(name, cyc):
    print(f"  {name:56s} CPI {cyc/n:.3f}  CM/MHz {iters*1e6/cyc:.3f}  (x{C/cyc:.2f})")

print(f"\nFirst-order models{' with 1-cycle hardware MUL' if nomul else ''} (cycle counts only, no Fmax effect):")
base = n + L + 2 * (T + J + Jr)
row("current branch handling", base)
row("A. JAL redirect in ID", base - J)
c_id = n + L + T + J + Jr
row("B. branch+jump resolved in ID, no extra stalls", c_id)
row("C. B + stalls for operands from EX / load in MEM",
    c_id + S['dep_ex'] + 2 * S['dep_memld'] + S['jdep_ex'] + 2 * S['jdep_memld'])
row("D. BTFN + JAL redirect in ID, resolve in EX",
    n + L + bt + (be - bt) * 2 + ft * 2 + J + 2 * Jr)
for tag, m in (("64", 'mis64'), ("256", 'mis256')):
    row(f"E. bimodal{tag} + ideal BTB, JALR 2 cycles", n + L + 2 * S[m] + 2 * Jr)
row("F. bimodal256 + ideal BTB + ideal RAS", n + L + 2 * S['mis256'] + 2 * (Jr - R))
row("G. perfect control flow (load-use only)", n + L)
