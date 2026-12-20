// Minimal riscv-tests environment for a bare RV32I core (no CSR / ecall / trap).
// Pass: writes 1 to 0x1ffc.  Fail: writes (TESTNUM<<1)|1 to 0x1ffc.
#ifndef _ENV_MINI_H
#define _ENV_MINI_H

#define RVTEST_RV32U
#define RVTEST_RV64U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN  .section .text.init; .globl _start; _start:
#define RVTEST_CODE_END

#define RVTEST_PASS                       \
    li TESTNUM, 1;                        \
    li t0, 0x1ffc;                        \
    sw TESTNUM, 0(t0);                    \
1:  j 1b;

#define RVTEST_FAIL                       \
    sll TESTNUM, TESTNUM, 1;              \
    or  TESTNUM, TESTNUM, 1;              \
    li t0, 0x1ffc;                        \
    sw TESTNUM, 0(t0);                    \
1:  j 1b;

#define RVTEST_DATA_BEGIN .data; .align 4;
#define RVTEST_DATA_END

#endif
