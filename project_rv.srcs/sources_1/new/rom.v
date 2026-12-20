`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/18 15:25:12
// Design Name: 
// Module Name: rom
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


module rom(
    input rom_en,
    input [9:0] word_addr,
    output reg [31:0] ins
    );
    
    reg [31:0] ins_mem [0:1023];
    
    initial begin
            $readmemh("ins.txt", ins_mem);
    end
        
    always@(*) begin
    if(rom_en) begin
    ins <= ins_mem[word_addr];
    end
    else begin
    ins <= 0;
    end
    end
endmodule
