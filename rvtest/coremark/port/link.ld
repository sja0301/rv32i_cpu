OUTPUT_ARCH(riscv)
ENTRY(_start)

/* One unified 256KB memory in tb_coremark.v serves both instruction fetch and data. */
MEMORY {
  MEM (rwx) : ORIGIN = 0x00000000, LENGTH = 256K
}

SECTIONS {
  .text   : { *(.text.init) *(.text*) } > MEM
  .rodata : { *(.rodata*) *(.srodata*) } > MEM
  .data   : { *(.data*) *(.sdata*) } > MEM
  .bss    : {
    . = ALIGN(4);
    _bss_start = .;
    *(.bss*) *(.sbss*) *(COMMON)
    . = ALIGN(4);
    _bss_end = .;
  } > MEM
  _stack_top = ORIGIN(MEM) + LENGTH(MEM);
}
