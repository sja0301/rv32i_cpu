`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/07 14:31:15
// Design Name: 
// Module Name: regfile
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


module regfile(
    input clk,
    input rst,
    
    input write_en,
    input [4:0] waddr,
    input [31:0] wdata,
    
    input ren1,
    input ren2,
    input [4:0] raddr1,
    input [4:0] raddr2,
    output reg [31:0] rdata1,
    output reg [31:0] rdata2
    );
    reg [31:0] regfile [0:31];
    integer i;
    
    always@(posedge clk or negedge rst)
    begin
    if(~rst)begin
    
    for (i=0;i<32;i=i+1)
    begin
    regfile[i] <= 0;
    end
    
    end
    else if(waddr != 0 && write_en)begin
    regfile[waddr] <= wdata;
    end
    end

    
    always@(*)
    begin
    if(~rst)begin
    rdata1 = 0;
    end
    else if(raddr1 == 0)begin
    rdata1 = 0;
    end
    else if (ren1 && write_en && (raddr1 == waddr))begin
    rdata1 = wdata;
    end
    else if(ren1) begin
    rdata1 = regfile[raddr1];
    end
    else begin
    rdata1= 0;
    end
    end
    
    always@(*)
    begin
    if (~rst) begin
        rdata2 = 0;
        end
    else if (raddr2 == 0) begin
            rdata2 = 0;
            end
    else if (ren2 && write_en && (raddr2 == waddr)) begin
            rdata2 = wdata;
            end
    else if (ren2) begin
            rdata2 = regfile[raddr2];
            end
    else begin
            rdata2 = 0;
            end
            end
endmodule
