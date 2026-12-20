`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/18 18:15:46
// Design Name: 
// Module Name: ram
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


module ram(
    input clk,
    input [9:0] word_addr,
    input [31:0] ram_wdata,
    input [3:0] en,
    
    output [31:0] ram_rdata

    );
    reg [31:0] ram_array [0:1023];
    
    
    always@(posedge clk) begin
            if (en[0]) ram_array[word_addr][7:0]   <= ram_wdata[7:0];
            if (en[1]) ram_array[word_addr][15:8]  <= ram_wdata[15:8];
            if (en[2]) ram_array[word_addr][23:16] <= ram_wdata[23:16];
            if (en[3]) ram_array[word_addr][31:24] <= ram_wdata[31:24];

    end
    
    assign ram_rdata = ram_array[word_addr];
    
endmodule
