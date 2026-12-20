`timescale 1ns/1ps
// Passive profiler for tb_coremark (second top module). Covers the timed region only
// and writes out/prof.txt when CoreMark stops its timer. No effect on the CPU.
module prof;
  localparam N = 16384;                     // words of code tracked (64KB)
  integer ret [0:N-1];                      // retired count per PC
  integer bex [0:N-1];                      // branch executed per PC
  integer btk [0:N-1];                      // branch taken per PC

  reg [1:0] bht64 [0:63], bht256 [0:255], bht1k [0:1023], gsh [0:1023];
  reg [9:0] ghr = 0;
  integer mis64 = 0, mis256 = 0, mis1k = 0, misg = 0;

  integer n_load = 0, n_store = 0, n_branch = 0, n_jal = 0, n_jalr = 0, n_ret = 0, n_alu = 0;
  integer dep_ex = 0, dep_memld = 0, jdep_ex = 0, jdep_memld = 0;
  integer i, fd;
  reg active = 0;

  wire        clk    = tb_coremark.clk;
  wire [31:0] ins    = tb_coremark.cpu.id_ins;
  wire [31:0] pc     = tb_coremark.cpu.id_ins_addr;
  wire        retire = tb_coremark.rst && !tb_coremark.cpu.flush_idex && !tb_coremark.id_bubble;
  wire [6:0]  opc    = ins[6:0];
  wire [4:0]  rs1    = ins[19:15];
  wire [4:0]  rs2    = ins[24:20];

  wire        ex_w   = tb_coremark.cpu.ex_write_en && tb_coremark.cpu.ex_waddr != 0;
  wire [4:0]  ex_a   = tb_coremark.cpu.ex_waddr;
  wire        ml_w   = tb_coremark.cpu.exmem_mem_to_reg && tb_coremark.cpu.exmem_write_en
                       && tb_coremark.cpu.exmem_waddr != 0;
  wire [4:0]  ml_a   = tb_coremark.cpu.exmem_waddr;

  wire        ex_isbr = tb_coremark.cpu.idex_aluop == 8'h20;
  wire [31:0] ex_pc   = tb_coremark.cpu.idex_pc_addr;
  wire        ex_tk   = tb_coremark.cpu.ex_branch;
  wire [9:0]  gidx    = ex_pc[11:2] ^ ghr;

  // +mul_lo/+mul_hi: leave __mulsi3 out of predictor and dependency statistics,
  // which approximates the same program on a core with a hardware multiplier.
  reg [31:0] mul_lo = 0, mul_hi = 0;
  wire ex_skip = ex_pc >= mul_lo && ex_pc < mul_hi;
  wire id_skip = pc >= mul_lo && pc < mul_hi;

  initial begin
    if ($value$plusargs("mul_lo=%h", mul_lo)) ;
    if ($value$plusargs("mul_hi=%h", mul_hi)) ;
    for (i = 0; i < N; i = i + 1) begin ret[i] = 0; bex[i] = 0; btk[i] = 0; end
    for (i = 0; i < 64; i = i + 1) bht64[i] = 2'b01;
    for (i = 0; i < 256; i = i + 1) bht256[i] = 2'b01;
    for (i = 0; i < 1024; i = i + 1) begin bht1k[i] = 2'b01; gsh[i] = 2'b01; end
  end

  function [1:0] upd(input [1:0] c, input t);
    upd = t ? (c == 2'b11 ? c : c + 2'b01) : (c == 2'b00 ? c : c - 2'b01);
  endfunction

  reg dump = 0;

  always @(posedge clk) begin
    if (tb_coremark.ram_write_en != 0 && tb_coremark.ram_addr == 32'h10000004) begin
      if (tb_coremark.ram_wdata == 1) active = 1;
      else if (tb_coremark.ram_wdata == 2) begin
        active = 0;
        dump = 1;   // written one cycle later, after tb_coremark has latched its deltas
      end
    end else if (dump) begin
        dump = 0;
        fd = $fopen("out/prof.txt", "w");
        $fdisplay(fd, "S cycles %0d", tb_coremark.t_cyc);
        $fdisplay(fd, "S instret %0d", tb_coremark.t_ret);
        $fdisplay(fd, "S loaduse %0d", tb_coremark.t_lu);
        $fdisplay(fd, "S n_load %0d", n_load);
        $fdisplay(fd, "S n_store %0d", n_store);
        $fdisplay(fd, "S n_branch %0d", n_branch);
        $fdisplay(fd, "S n_jal %0d", n_jal);
        $fdisplay(fd, "S n_jalr %0d", n_jalr);
        $fdisplay(fd, "S n_ret %0d", n_ret);
        $fdisplay(fd, "S n_alu %0d", n_alu);
        $fdisplay(fd, "S dep_ex %0d", dep_ex);
        $fdisplay(fd, "S dep_memld %0d", dep_memld);
        $fdisplay(fd, "S jdep_ex %0d", jdep_ex);
        $fdisplay(fd, "S jdep_memld %0d", jdep_memld);
        $fdisplay(fd, "S mis64 %0d", mis64);
        $fdisplay(fd, "S mis256 %0d", mis256);
        $fdisplay(fd, "S mis1k %0d", mis1k);
        $fdisplay(fd, "S misg %0d", misg);
        for (i = 0; i < N; i = i + 1)
          if (ret[i] != 0 || bex[i] != 0)
            $fdisplay(fd, "P %h %0d %0d %0d", i * 4, ret[i], bex[i], btk[i]);
        $fclose(fd);
    end

    if (active && retire) begin
      ret[pc[15:2]] = ret[pc[15:2]] + 1;
      case (opc)
        7'b0000011: n_load  = n_load + 1;
        7'b0100011: n_store = n_store + 1;
        7'b1101111: n_jal   = n_jal + 1;
        7'b1100011: begin
          n_branch = n_branch + 1;
          if (id_skip) ;
          else if (ex_w && (ex_a == rs1 || ex_a == rs2)) dep_ex = dep_ex + 1;
          else if (ml_w && (ml_a == rs1 || ml_a == rs2)) dep_memld = dep_memld + 1;
        end
        7'b1100111: begin
          n_jalr = n_jalr + 1;
          if (rs1 == 5'd1 && ins[11:7] == 5'd0) n_ret = n_ret + 1;
          if (id_skip) ;
          else if (ex_w && ex_a == rs1) jdep_ex = jdep_ex + 1;
          else if (ml_w && ml_a == rs1) jdep_memld = jdep_memld + 1;
        end
        default: n_alu = n_alu + 1;
      endcase
    end

    if (active && ex_isbr) begin
      bex[ex_pc[15:2]] = bex[ex_pc[15:2]] + 1;
      if (ex_tk) btk[ex_pc[15:2]] = btk[ex_pc[15:2]] + 1;
    end

    if (active && ex_isbr && !ex_skip) begin
      if (bht64[ex_pc[7:2]][1]   != ex_tk) mis64  = mis64 + 1;
      if (bht256[ex_pc[9:2]][1]  != ex_tk) mis256 = mis256 + 1;
      if (bht1k[ex_pc[11:2]][1]  != ex_tk) mis1k  = mis1k + 1;
      if (gsh[gidx][1]           != ex_tk) misg   = misg + 1;
      bht64[ex_pc[7:2]]  = upd(bht64[ex_pc[7:2]], ex_tk);
      bht256[ex_pc[9:2]] = upd(bht256[ex_pc[9:2]], ex_tk);
      bht1k[ex_pc[11:2]] = upd(bht1k[ex_pc[11:2]], ex_tk);
      gsh[gidx]          = upd(gsh[gidx], ex_tk);
      ghr = {ghr[8:0], ex_tk};
    end
  end
endmodule
