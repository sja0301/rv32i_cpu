`timescale 1ns/1ps
// CoreMark testbench: top_cpu + one unified 256KB behavioral memory (no RTL changes).
// MMIO: 0x10000000 W putc | 0x10000004 W mark (1=start, 2=stop) | 0x10000008 W exit | 0x1000000C R cycle
// Plusargs: +hex=<file> [+maxcycles=N]
module tb_coremark;
  localparam AW = 16;                    // 2^16 words = 256KB
  reg clk = 0, rst = 0;
  always #5 clk = ~clk;

  wire [31:0] ins_addr, ram_addr, ram_wdata;
  wire [3:0]  ram_write_en;
  wire        rom_en;
  reg  [31:0] mem [0:(1<<AW)-1];

  wire        is_mmio  = (ram_addr[31:28] == 4'h1);
  wire [31:0] ins      = rom_en ? mem[ins_addr[AW+1:2]] : 32'h0;

  integer cycles = 0;
  wire [31:0] ram_rdata = (ram_addr == 32'h1000000C) ? cycles :
                          is_mmio ? 32'h0 : mem[ram_addr[AW+1:2]];

  top_cpu cpu(.clk(clk), .rst(rst), .ins(ins), .ins_addr(ins_addr), .rom_en(rom_en),
              .ram_rdata(ram_rdata), .ram_addr(ram_addr), .ram_wdata(ram_wdata),
              .ram_write_en(ram_write_en));

  // ---- performance counters, same method as tb_rv.v ----
  integer retired = 0, n_loaduse = 0, n_branch = 0, n_jump = 0;
  integer t_cyc0, t_ret0, t_lu0, t_br0, t_j0;     // snapshot at timed-region start
  integer t_cyc,  t_ret,  t_lu,  t_br,  t_j;      // deltas over the timed region
  wire id_bubble = (cpu.id_ins_addr == 32'h0) && (cpu.id_ins == 32'h00000013);

  always @(posedge clk) if (rst) begin
    cycles <= cycles + 1;
    if (!cpu.flush_idex && !id_bubble) retired <= retired + 1;
    if (cpu.ex_branch) n_branch <= n_branch + 1;
    if (cpu.ex_jump)   n_jump   <= n_jump + 1;
    if (cpu.stall_pc && !cpu.ex_branch && !cpu.ex_jump) n_loaduse <= n_loaduse + 1;
  end

  task print_region(input [8*16-1:0] name, input integer c, input integer r,
                    input integer lu, input integer br, input integer j);
    $display("%0s cycles=%0d instret=%0d CPI=%0.4f | loaduse=%0d (%0.2f%%) br_taken=%0d jump=%0d (flush cycles %0.2f%%)",
             name, c, r, c * 1.0 / r, lu, lu * 100.0 / c, br, j, (br + j) * 200.0 / c);
  endtask

  // ---- memory writes and MMIO ----
  integer i;
  always @(posedge clk) if (rst && ram_write_en != 0) begin
    if (!is_mmio) begin
      if (ram_write_en[0]) mem[ram_addr[AW+1:2]][7:0]   <= ram_wdata[7:0];
      if (ram_write_en[1]) mem[ram_addr[AW+1:2]][15:8]  <= ram_wdata[15:8];
      if (ram_write_en[2]) mem[ram_addr[AW+1:2]][23:16] <= ram_wdata[23:16];
      if (ram_write_en[3]) mem[ram_addr[AW+1:2]][31:24] <= ram_wdata[31:24];
    end else if (ram_addr == 32'h10000000) begin
      $write("%c", ram_wdata[7:0]);
    end else if (ram_addr == 32'h10000004) begin
      if (ram_wdata == 1) begin
        t_cyc0 = cycles; t_ret0 = retired; t_lu0 = n_loaduse; t_br0 = n_branch; t_j0 = n_jump;
      end else if (ram_wdata == 2) begin
        t_cyc = cycles - t_cyc0; t_ret = retired - t_ret0; t_lu = n_loaduse - t_lu0;
        t_br = n_branch - t_br0; t_j = n_jump - t_j0;
      end
    end else if (ram_addr == 32'h10000008) begin
      $display("\n==== simulation finished, main() returned %0d ====", ram_wdata);
      print_region("TIMED ", t_cyc, t_ret, t_lu, t_br, t_j);
      print_region("WHOLE ", cycles, retired, n_loaduse, n_branch, n_jump);
      $finish;
    end
  end

  integer maxcycles = 200000000;
  reg [1023:0] hexf;
  initial begin
    for (i = 0; i < (1<<AW); i = i + 1) mem[i] = 32'h0;
    if (!$value$plusargs("hex=%s", hexf)) begin $display("ERROR: missing +hex=<file>"); $finish; end
    $readmemh(hexf, mem);
    if ($value$plusargs("maxcycles=%d", maxcycles)) ;
    repeat (5) @(posedge clk);
    @(negedge clk);
    rst = 1;
  end

  always @(posedge clk) if (cycles > maxcycles) begin
    $display("\nTIMEOUT at pc=%h after %0d cycles", ins_addr, cycles);
    $finish;
  end
endmodule
