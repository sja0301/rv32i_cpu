`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/15 12:14:47
// Design Name: 
// Module Name: top_cpu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


(* keep_hierarchy = "yes" *)
module top_cpu(
    input clk,
    input rst,
    
    input [31:0] ins,
    
    output [31:0] ins_addr,
    output rom_en,

    input  [31:0] ram_rdata,
    output [31:0] ram_addr,
    output [31:0] ram_wdata,
    output [3:0]  ram_write_en
    );
    
    wire [31:0] pc_ins_addr;
    wire pc_ram_en;
    
    
    wire [31:0] reg_rs1;
    wire [31:0] reg_rs2;
    wire [31:0] reg_ins;
    
    
    wire [31:0] id_ins;
    wire [31:0] id_ins_addr;
    wire id_rs1_en;
    wire id_rs2_en;
    wire [4:0] id_rs1_addr;
    wire [4:0] id_rs2_addr;
    wire [7:0] id_aluop;
    wire [2:0] id_alusel;
    wire [31:0] id_regnum_out1;
    wire [31:0] id_regnum_out2;
    wire [31:0] id_imm;
    wire [4:0] id_waddr;
    wire id_write_en;
    
    wire id_is_load;
    wire id_mem_to_reg;
    wire id_mem_write_en;
    wire id_jump;
    wire [2:0] id_funct3;
    wire [31:0] id_sdata;
    
    
    wire [7:0]  idex_aluop;
    wire [2:0]  idex_alusel;
    wire [31:0] idex_operand1;
    wire [31:0] idex_operand2;
    wire [31:0] idex_imm;
    wire [4:0]  idex_waddr;
    wire        idex_write_en;
    
    wire        idex_is_load;
    wire        idex_jump;
    wire        idex_mem_to_reg;
    wire        idex_mem_write_en;
    wire [2:0]  idex_funct3;
    wire [31:0] idex_sdata;
    wire [31:0] idex_pc_addr;
    
    
    wire [31:0] ex_alu_result;
    wire [4:0] ex_waddr;
    wire ex_write_en;
    wire [31:0] ex_sdata;
    wire ex_is_load;
    wire ex_jump;
    wire ex_mem_to_reg;
    wire ex_mem_write_en;
    wire [2:0] ex_funct3;
    wire ex_branch;
    wire [31:0] branch_addr;
    wire [31:0] ex_jump_addr;
    
    
    wire [31:0] exmem_alu_result;
    wire [31:0] exmem_sdata;
    wire        exmem_write_en;
    wire [4:0]  exmem_waddr;
    wire        exmem_mem_to_reg;
    wire        exmem_is_store;
    wire [2:0]  exmem_funct3;
    
    
    wire [4:0] mem_waddr;
    wire [31:0] mem_wdata;
    wire mem_write_en;
    
    wire mem_mem_to_reg;

    
    wire [31:0] wb_wdata;
    wire wb_write_en;
    wire [4:0] wb_waddr;
    
    wire stall_pc;
    wire stall_ifid;
    wire flush_ifid;
    wire flush_idex;
    

    
    wire [31:0] mem_alu_result;
    wire [2:0]  mem_funct3;
    
    
    pc pc0(
        .clk(clk),
        .rst(rst),
        .stall_pc(stall_pc),
        .branch(ex_branch),
        .branch_addr(branch_addr),
        .ex_jump(ex_jump),
        .jump_addr(ex_jump_addr),
        .rom_en(rom_en),
        .addr(ins_addr)
        );
        
        
    regfile regfile0(
        .clk(clk),
        .rst(rst),
        .write_en(wb_write_en),
        .waddr(wb_waddr),
        .wdata(wb_wdata),
        .ren1(id_rs1_en),
        .ren2(id_rs2_en),
        .raddr1(id_rs1_addr),
        .raddr2(id_rs2_addr),
        .rdata1(reg_rs1),
        .rdata2(reg_rs2)
        );
    
    

    ifid_reg ifid_reg0(
        .clk(clk),
        .rst(rst),
        .flush_if_id(flush_ifid),
        .stall_if_id(stall_ifid),
        .if_ins_addr(ins_addr),
        .if_ins(ins),
        .id_ins(id_ins),
        .id_ins_addr(id_ins_addr)
    );
    
    
    id id0(
        .rst                (rst),
        .id_ins             (id_ins),
        .id_ins_addr        (id_ins_addr),
        .rs1_en             (id_rs1_en),
        .rs2_en             (id_rs2_en),
        .rs1_addr           (id_rs1_addr),
        .rs2_addr           (id_rs2_addr),
        .rs1                (reg_rs1),
        .rs2                (reg_rs2),
        .id_aluop           (id_aluop),
        .id_alusel          (id_alusel),
        .regnum_out1        (id_regnum_out1),
        .regnum_out2        (id_regnum_out2),
        .id_imm             (id_imm),
        .id_waddr           (id_waddr),
        .id_write_en        (id_write_en),
        .id_sdata           (id_sdata),
    
        .ex_waddr           (ex_waddr),
        .ex_alu_result      (ex_alu_result),
        .ex_wen             (ex_write_en),
    
        .mem_waddr          (mem_waddr),
        .mem_wdata          (mem_wdata),
        .mem_wen            (mem_write_en),
    
        .id_is_load         (id_is_load),
        .id_mem_to_reg      (id_mem_to_reg),
        .id_mem_write_en    (id_mem_write_en),
        .jump               (id_jump),
        .id_funct3          (id_funct3)
    );
    
    idex_reg idex_reg0(
        .clk              (clk),
        .rst              (rst),
    
        .id_aluop         (id_aluop),
        .id_alusel        (id_alusel),
        .regnum_out1      (id_regnum_out1),
        .regnum_out2      (id_regnum_out2),
        .id_imm           (id_imm),
        .id_waddr         (id_waddr),
        .id_write_en      (id_write_en),
    
        .flush_id_ex      (flush_idex),
    
        .ex_aluop         (idex_aluop),
        .ex_alusel        (idex_alusel),
        .operand1         (idex_operand1),
        .operand2         (idex_operand2),
        .ex_id_waddr      (idex_waddr),
        .ex_write_en      (idex_write_en),
        .ex_imm           (idex_imm),
        .ex_sdata   (idex_sdata),
        .ex_pc_addr (idex_pc_addr),
    
        .id_is_load       (id_is_load),
        .id_jump          (id_jump),
        .id_mem_to_reg    (id_mem_to_reg),
        .id_mem_write_en  (id_mem_write_en),
        .id_funct3        (id_funct3),
        
        .id_sdata         (id_sdata),
        .id_pc_addr       (id_ins_addr),
    
        .ex_is_load       (idex_is_load),
        .ex_jump          (idex_jump),
        .ex_mem_to_reg    (idex_mem_to_reg),
        .ex_mem_write_en  (idex_mem_write_en),
        .ex_funct3        (idex_funct3)
    );
    
    
ex ex0(
        .rst                (rst),
    
        .id_aluop           (idex_aluop),
        .id_alusel          (idex_alusel),
        .operand1           (idex_operand1),
        .operand2           (idex_operand2),
        .id_waddr           (idex_waddr),
        .id_write_en        (idex_write_en),
    
        .id_mem_to_reg      (idex_mem_to_reg),
        .id_mem_write_en    (idex_mem_write_en),
        .id_jump            (idex_jump),
        .id_funct3          (idex_funct3),
    
        .id_imm             (idex_imm),
        .id_sdata           (idex_sdata),
        .id_pc_addr         (idex_pc_addr),
    
        .ex_alu_result      (ex_alu_result),
        .ex_waddr           (ex_waddr),
        .ex_write_en        (ex_write_en),
        .ex_mem_write_en    (ex_mem_write_en),
        .ex_jump            (ex_jump),
        .ex_mem_to_reg      (ex_mem_to_reg),
        .ex_funct3          (ex_funct3),
        .ex_sdata           (ex_sdata),
    
        .branch             (ex_branch),
        .jump_addr          (ex_jump_addr),
        .branch_addr        (branch_addr)
    );
    
exmem_reg exmem_reg0(
        .clk                (clk),
        .rst                (rst),
    
        .ex_alu_result      (ex_alu_result),
        .ex_write_en        (ex_write_en),
        .ex_waddr           (ex_waddr),
    
        .ex_mem_to_reg      (ex_mem_to_reg),
        .ex_mem_write_en    (ex_mem_write_en),
        .ex_funct3          (ex_funct3),
        .ex_sdata           (ex_sdata),
    
        .mem_alu_result     (exmem_alu_result),
        .mem_write_en       (exmem_write_en),
        .mem_waddr          (exmem_waddr),
        .mem_mem_to_reg     (exmem_mem_to_reg),
        .mem_mem_write_en       (exmem_is_store),
        .mem_funct3         (exmem_funct3),
        .mem_sdata          (exmem_sdata)
    );
    
    mem mem0(
        .rst                (rst),
    
        .alu_result         (exmem_alu_result),
        .rs2_data           (exmem_sdata),
        .ex_write_en        (exmem_write_en),
        .ex_waddr           (exmem_waddr),
    
        .ram_rdata          (ram_rdata),
        .ex_is_store        (exmem_is_store),
        .ex_funct3          (exmem_funct3),
        .ex_mem_to_reg      (exmem_mem_to_reg),
    
        .ram_addr           (ram_addr),
        .ram_wdata          (ram_wdata),
        .ram_write_en       (ram_write_en),
    
        .mem_wdata          (mem_wdata),
        .mem_write_en       (mem_write_en),
        .mem_waddr          (mem_waddr)
    );
        
    memwb_reg memwb_reg0(
        .clk          (clk),
        .rst          (rst),
    
        .mem_wdata    (mem_wdata),
        .mem_write_en (mem_write_en),
        .mem_waddr    (mem_waddr),
    
    
        .wb_wdata     (wb_wdata),
        .wb_write_en  (wb_write_en),
        .wb_waddr     (wb_waddr)
    );
    
    
    hazard_unit hazard_unit0(
        .id_readaddr1 (id_rs1_addr),
        .id_readaddr2 (id_rs2_addr),
        .regread1_en  (id_rs1_en),
        .regread2_en  (id_rs2_en),
    
        .ex_writeaddr (idex_waddr),
        .ex_is_load   (idex_is_load),
    
        .branch       (ex_branch),
        .jump         (ex_jump),
        .stall_pc     (stall_pc),
        .stall_if_id  (stall_ifid),
        .flush_if_id  (flush_ifid),
        .flush_id_ex  (flush_idex)
    );

    
    
endmodule
