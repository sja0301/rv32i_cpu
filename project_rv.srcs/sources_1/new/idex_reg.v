`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/09 11:21:29
// Design Name: 
// Module Name: idex_reg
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


module idex_reg(
    input clk,
    input rst,
    
    input [7:0] id_aluop,
    input [2:0] id_alusel,
    input [31:0] regnum_out1,
    input [31:0] regnum_out2,
    input [31:0] id_imm,
    input [4:0] id_waddr,
    input id_write_en,
    input [31:0] id_sdata,
    input      [31:0] id_pc_addr,
    
    input flush_id_ex,
    
    output reg [7:0] ex_aluop,
    output reg [2:0] ex_alusel,
    output reg [31:0] operand1,
    output reg [31:0] operand2,
    output reg [4:0] ex_id_waddr,
    output reg ex_write_en,
    output reg [31:0] ex_imm,
    output reg [31:0] ex_sdata,
    output reg [31:0] ex_pc_addr,
    
    input id_is_load,
    input id_jump,
    input id_mem_to_reg,
    input id_mem_write_en,
    input [2:0] id_funct3,
    
    output reg ex_is_load,
    output reg ex_jump,
    output reg ex_mem_to_reg,
    output reg ex_mem_write_en,
    output reg [2:0] ex_funct3
    );
    always@(posedge clk)begin
    if(~rst || flush_id_ex)begin
    {ex_aluop,ex_alusel,operand1,
    operand2,ex_id_waddr,ex_write_en,ex_is_load,
    ex_mem_to_reg,ex_mem_write_en,ex_funct3,ex_imm,ex_jump,ex_sdata,ex_pc_addr}<=0;
    end
    
    
    else begin
    {ex_aluop,ex_alusel,operand1,
    operand2,ex_id_waddr,ex_write_en,ex_is_load,
    ex_mem_to_reg,ex_mem_write_en,ex_funct3, ex_imm,ex_jump,ex_sdata,ex_pc_addr}<=
    {id_aluop,id_alusel,regnum_out1,
     regnum_out2,id_waddr,id_write_en,id_is_load,
     id_mem_to_reg,id_mem_write_en,id_funct3,id_imm,id_jump,id_sdata,id_pc_addr};
    end
    end
endmodule
