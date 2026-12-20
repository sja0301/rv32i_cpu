`timescale 1ns/1ps
// riscv-tests testbench for top_soc.
// Plusargs: +rom=<file> +ram=<file> [+vcd]
module tb_rv;
  reg clk = 0, rst = 0;
  wire [31:0] pc, inst, ra;

  top_soc dut(.clk(clk), .rst(rst), .debug_pc(pc),
              .debug_instruction(inst), .debug_ram_addr(ra));

  always #5 clk = ~clk;

  reg [1023:0] romf, ramf;
  integer i, cycles = 0;

  initial begin
    if ($test$plusargs("vcd")) begin
      $dumpfile("out/wave.vcd");
      $dumpvars(0, tb_rv);
    end
    #1;  // let rom.v's own $readmemh("ins.txt") run first, then overwrite it
    for (i = 0; i < 1024; i = i + 1) begin
      dut.instruction_rom0.ins_mem[i] = 32'h00000013;  // nop
      dut.data_ram0.ram_array[i]      = 32'h0;
    end
    if ($value$plusargs("rom=%s", romf)) $readmemh(romf, dut.instruction_rom0.ins_mem);
    else begin $display("ERROR: missing +rom=<file>"); $finish; end
    if ($value$plusargs("ram=%s", ramf)) $readmemh(ramf, dut.data_ram0.ram_array);
    repeat (5) @(posedge clk);
    @(negedge clk);
    rst = 1;  // release active-low reset away from the clock edge to avoid a race
  end

  // ---- performance counters (only after reset release) ----
  // An instruction that leaves ID without flush_id_ex always completes, so it is
  // counted as retired there. IF/ID flush bubbles are {addr=0, ins=addi x0,x0,0}.
  integer run_cycles = 0, retired = 0, n_loaduse = 0, n_branch = 0, n_jump = 0;
  wire id_bubble = (dut.cpu0.id_ins_addr == 32'h0) && (dut.cpu0.id_ins == 32'h00000013);

  always @(posedge clk) if (rst) begin
    run_cycles <= run_cycles + 1;
    if (!dut.cpu0.flush_idex && !id_bubble) retired <= retired + 1;
    if (dut.cpu0.ex_branch) n_branch <= n_branch + 1;
    if (dut.cpu0.ex_jump)   n_jump   <= n_jump + 1;
    if (dut.cpu0.stall_pc && !dut.cpu0.ex_branch && !dut.cpu0.ex_jump)
      n_loaduse <= n_loaduse + 1;
  end

  task print_perf;
    $display("PERF  cycles=%0d  instret=%0d  CPI=%0.3f  loaduse=%0d  br_taken=%0d  jump=%0d",
             run_cycles, retired, run_cycles * 1.0 / retired, n_loaduse, n_branch, n_jump);
  endtask

  always @(posedge clk) begin
    cycles <= cycles + 1;
    if (rst && dut.ram_write_en != 0 && dut.ram_addr == 32'h1ffc) begin
      if (dut.ram_wdata == 1)
        $display("PASS  (%0d cycles)", cycles);
      else
        $display("FAIL  case=%0d  code=%h  (%0d cycles)", dut.ram_wdata >> 1, dut.ram_wdata, cycles);
      print_perf;
      $finish;
    end
    if (cycles > 200000) begin
      $display("TIMEOUT  pc=%h", pc);
      $finish;
    end
  end
endmodule
