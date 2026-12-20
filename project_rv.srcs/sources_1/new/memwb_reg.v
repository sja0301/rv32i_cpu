`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/10 15:40:58
// Design Name: 
// Module Name: memwb_reg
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


module memwb_reg(
    input clk,
    input rst,
    
    input [31:0] mem_wdata,
    input mem_write_en,
    input [4:0] mem_waddr,
    
    
    output reg [31:0] wb_wdata,
    output reg wb_write_en,
    output reg [4:0] wb_waddr

    );
    
    always@(posedge clk)begin
    if(~rst)begin
    {wb_wdata,wb_write_en,wb_waddr} <= 0;
    end else begin
    {wb_wdata,wb_write_en,wb_waddr} <= {mem_wdata,
    mem_write_en,mem_waddr};
    end
    
    end
endmodule
