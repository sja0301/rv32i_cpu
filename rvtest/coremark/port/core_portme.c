#include "coremark.h"

/* MMIO registers implemented by tb_coremark.v */
#define SIM_PUTC  (*(volatile ee_u32 *)0x10000000)  /* write: print a character      */
#define SIM_MARK  (*(volatile ee_u32 *)0x10000004)  /* write 1/2: timed region start/stop */
#define SIM_CYCLE (*(volatile ee_u32 *)0x1000000C)  /* read: cycle counter            */

#if VALIDATION_RUN
volatile ee_s32 seed1_volatile = 0x3415;
volatile ee_s32 seed2_volatile = 0x3415;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PERFORMANCE_RUN
volatile ee_s32 seed1_volatile = 0x0;
volatile ee_s32 seed2_volatile = 0x0;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PROFILE_RUN
volatile ee_s32 seed1_volatile = 0x8;
volatile ee_s32 seed2_volatile = 0x8;
volatile ee_s32 seed3_volatile = 0x8;
#endif
volatile ee_s32 seed4_volatile = ITERATIONS;
volatile ee_s32 seed5_volatile = 0;

/* Ticks are core clock cycles. The nominal clock only affects the
   "seconds" CoreMark prints; CoreMark/MHz is computed from cycles. */
#define EE_TICKS_PER_SEC 100000000u

static CORE_TICKS start_time_val, stop_time_val;

void start_time(void)
{
    SIM_MARK = 1;
    start_time_val = SIM_CYCLE;
}

void stop_time(void)
{
    stop_time_val = SIM_CYCLE;
    SIM_MARK = 2;
}

CORE_TICKS get_time(void)
{
    return stop_time_val - start_time_val;
}

secs_ret time_in_secs(CORE_TICKS ticks)
{
    return ticks / EE_TICKS_PER_SEC;
}

ee_u32 default_num_contexts = 1;

void portable_init(core_portable *p, int *argc, char *argv[])
{
    (void)argc;
    (void)argv;
    p->portable_id = 1;
}

void portable_fini(core_portable *p)
{
    p->portable_id = 0;
}

void uart_putc(char c)
{
    SIM_PUTC = (ee_u32)(ee_u8)c;
}
