`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/05 16:47:32
// Design Name: 
// Module Name: ifid_reg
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


module ifid_reg(
    input clk,
    input rst,
    
    input flush_if_id,
    input stall_if_id,
    
    input [31:0] if_ins_addr,
    input [31:0] if_ins,
    output reg [31:0]id_ins_addr,
    output reg [31:0]id_ins
    );
    always@(posedge clk)
    begin
    if(~rst || flush_if_id) begin
    {id_ins_addr,id_ins} <= {32'b0,32'b0010011};
    end
    else if (stall_if_id) begin
    {id_ins_addr,id_ins} <= {id_ins_addr,id_ins};
    end
    else begin
    {id_ins_addr,id_ins} <= {if_ins_addr,if_ins};
    end
    end
endmodule
