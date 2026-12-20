`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/19 16:19:39
// Design Name: 
// Module Name: top_soc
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


module top_soc(
    input clk,
    input rst,


    output [31:0] debug_pc,
    output [31:0] debug_instruction,
    output [31:0] debug_ram_addr
    );
    
    wire [31:0] ins_addr;
    wire [31:0] ins;
    wire        rom_en;
    
    
    wire [31:0] ram_addr;
    wire [31:0] ram_wdata;
    wire [3:0]  ram_write_en;
    wire [31:0] ram_rdata;
    
        top_cpu cpu0(
        .clk          (clk),
        .rst          (rst),

        .ins          (ins),
        .ins_addr     (ins_addr),
        .rom_en       (rom_en),

        .ram_rdata    (ram_rdata),
        .ram_addr     (ram_addr),
        .ram_wdata    (ram_wdata),
        .ram_write_en (ram_write_en)
    );
    
        rom instruction_rom0(
        .rom_en   (rom_en),
        .word_addr (ins_addr[11:2]),
        .ins      (ins)
    );
    
        ram data_ram0(
        .clk       (clk),
        .word_addr  (ram_addr[11:2]),
        .ram_wdata (ram_wdata),
        .en        (ram_write_en),
        .ram_rdata (ram_rdata)
    );


    (* keep = "true" *) wire [31:0] keep_pc = ins_addr;
    (* keep = "true" *) wire [31:0] keep_ins = ins;
    (* keep = "true" *) wire [31:0] keep_ram_addr = ram_addr;

    assign debug_pc = keep_pc;
    assign debug_instruction = keep_ins;
    assign debug_ram_addr = keep_ram_addr;

endmodule
