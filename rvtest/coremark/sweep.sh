#!/usr/bin/env bash
# Compiler option sweep, one iteration each. Restores the -O2 build at the end.
cd "$(dirname "$0")"
for o in "-O1" "-Os" "-O3" "-O3 -funroll-loops" "-O2 -fno-inline" "-O2"; do
  OPT="$o" ./run_coremark.sh 1 > out/sweep.log 2>&1
  printf "%-22s %s %s\n" "[$o]" "$(grep '^TIMED' out/sweep.log | cut -d'|' -f1)" "$(grep 'crcstate' out/sweep.log)"
done
