`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/05 16:31:50
// Design Name: 
// Module Name: pc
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


module pc(
    input clk,
    input rst,
    
    input stall_pc,
    input branch,
    input [31:0] branch_addr,
    
    input ex_jump,
    input [31:0] jump_addr,
    
    output rom_en,
    output reg [31:0] addr
    );
    
    
    assign rom_en = rst;
    
    always@(posedge clk) begin
    
    if(~rst)
    begin
    addr <= 32'h0;
    end
    else if(branch) begin
    addr <= branch_addr;
    end else if(ex_jump) begin
    addr <= jump_addr;
    end
    else if(stall_pc) begin
    addr <= addr;
    end
    else begin
    addr <= addr + 32'h4;
    end
    end
endmodule
