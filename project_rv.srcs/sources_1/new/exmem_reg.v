`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/10 15:07:36
// Design Name: 
// Module Name: exmem_reg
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


module exmem_reg(
    input clk,
    input rst,
        
    input [31:0] ex_alu_result,
    input ex_write_en,
    input [4:0] ex_waddr,

    input ex_mem_to_reg,
    input ex_mem_write_en,
    input [2:0] ex_funct3,
    input [31:0] ex_sdata,
    
    output reg  [31:0] mem_alu_result,
    output reg  mem_write_en,
    output reg [4:0] mem_waddr,
    output reg mem_mem_to_reg,
    output reg mem_mem_write_en,
    output reg [2:0] mem_funct3,
    output reg [31:0] mem_sdata
    );
    always@(posedge clk) begin
    if(~rst)begin
    {mem_alu_result,mem_write_en,mem_waddr, 
    mem_mem_to_reg, mem_funct3,mem_mem_write_en,mem_sdata} <= 0;
    end
    else begin
    {mem_alu_result,mem_write_en,mem_waddr, 
    mem_mem_to_reg, mem_funct3,mem_mem_write_en,mem_sdata} <= {ex_alu_result,ex_write_en,ex_waddr, 
        ex_mem_to_reg, ex_funct3,ex_mem_write_en,ex_sdata};
    end
    end
endmodule
