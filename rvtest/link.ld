OUTPUT_ARCH(riscv)
ENTRY(_start)

/* ROM: instruction memory at 0x0000.  RAM: data at 0x1000, which maps to
   ram_array[0] because the RAM only decodes addr[11:2]. 0x1ffc is reserved
   for the pass/fail result word. */
MEMORY {
  ROM (rx) : ORIGIN = 0x0000, LENGTH = 4K
  RAM (rw) : ORIGIN = 0x1000, LENGTH = 4088
}

SECTIONS {
  .text : { *(.text.init) *(.text*) } > ROM
  .data : { *(.data*) *(.sdata*) *(.rodata*) *(.srodata*) *(.bss*) *(.sbss*) } > RAM
}
