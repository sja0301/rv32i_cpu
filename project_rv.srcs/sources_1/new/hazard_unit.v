`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/22 17:50:01
// Design Name: 
// Module Name: hazard_unit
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


module hazard_unit(
    input [4:0] id_readaddr1,
    input [4:0] id_readaddr2,
    input regread1_en,
    input regread2_en,
    input [4:0] ex_writeaddr,
    
    input ex_is_load,

    
    input branch,
    input jump,
    
    output reg stall_pc,
    output reg stall_if_id,
    output reg flush_if_id,
    output reg flush_id_ex
    
    );
    
    wire load_use_hazard;
    
    assign load_use_hazard = ex_is_load && (ex_writeaddr != 5'b0) && 
                                 ((regread1_en && (id_readaddr1 == ex_writeaddr)) || 
                                  (regread2_en && (id_readaddr2 == ex_writeaddr)));
    
    always@(*) begin
    
    stall_pc = 1'b0;
    stall_if_id = 1'b0;
    flush_if_id = 1'b0;
    flush_id_ex = 1'b0;
    
    if(load_use_hazard) begin
    stall_pc = 1'b1;
    stall_if_id = 1'b1;
    flush_id_ex = 1'b1;
    end
    
    if(branch||jump) begin
    flush_if_id = 1'b1;
    flush_id_ex = 1'b1;
    end
    
    end
    
endmodule
