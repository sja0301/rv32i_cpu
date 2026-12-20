`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/09 11:59:51
// Design Name: 
// Module Name: ex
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


module ex(
    input rst,
    
    input [7:0] id_aluop,
    input [2:0] id_alusel,
    input [31:0] operand1,
    input [31:0] operand2,
    input [4:0] id_waddr,
    input id_write_en,
    input id_mem_to_reg,
    input id_mem_write_en,
    input id_jump,
    input [2:0] id_funct3,
    input [31:0] id_imm,
    input [31:0] id_sdata,
    
    input [31:0] id_pc_addr,
    
    output reg [31:0] ex_alu_result,
    output reg [4:0] ex_waddr,
    output reg ex_write_en,
    output reg ex_mem_write_en,
    output reg ex_jump,
    output reg ex_mem_to_reg,
    output reg [2:0] ex_funct3,
    output reg [31:0]ex_sdata,
    output reg branch,
    
    output [31:0] jump_addr,
    output [31:0] branch_addr
    );
    reg [31:0] ans;
    wire signed [31:0] signed_operand1;
    wire signed [31:0] signed_operand2;
    assign signed_operand1 = $signed(operand1);
    assign signed_operand2 = $signed(operand2);
    
    assign jump_addr = ans & 32'hffff_fffe;
    assign branch_addr = id_pc_addr + id_imm;
    
    reg branch_en;
    
    always@(*)begin
    
    ans       = 32'b0;
    branch_en = 1'b0;

    
    case(id_aluop)
    
    8'h1: ans = operand1 + operand2;
    8'h2: ans = operand1 - operand2;
    8'h3: ans = operand1 & operand2;
    8'h4: ans = operand1 | operand2;
    8'h5: ans = operand1 ^ operand2;
    8'h11: ans = operand1 << operand2[4:0];
    8'h12: ans = operand1 >> operand2[4:0];
    8'h13: ans = signed_operand1 >>> operand2[4:0];
    8'h21: ans = (signed_operand1 < signed_operand2) ? 32'b1 : 32'b0;
    8'h22: ans = (operand1 < operand2) ? 32'b1 : 32'b0;
    
    8'h20: begin                                               // Branch Check
    case(id_funct3)
    3'b000: branch_en = (operand1 == operand2);                // BEQ
    3'b001: branch_en = (operand1 != operand2);                // BNE
    3'b100: branch_en = (signed_operand1 < signed_operand2);   // BLT
    3'b101: branch_en = (signed_operand1 >= signed_operand2);  // BGE
    3'b110: branch_en = (operand1 < operand2);                 // BLTU
    3'b111: branch_en = (operand1 >= operand2);                // BGEU
    default: branch_en = 1'b0;
    endcase
    end
                    
    default: begin
    ans = 32'b0;
    branch_en = 1'b0;
    end
    
    endcase
    end
    
    always@(*)begin
    
        if (~rst) begin
        
    ex_alu_result = 32'b0;
    ex_waddr      = 5'b0;
    ex_write_en   = 1'b0;
    ex_mem_write_en = 1'b0;
    ex_mem_to_reg = 1'b0;
    ex_funct3     = 3'b0;
    branch        = 1'b0;
    ex_sdata         = 32'b0;
    ex_jump = 1'b0;
    end else begin

    
    ex_waddr = id_waddr;
    ex_write_en = id_write_en;
    ex_mem_to_reg = id_mem_to_reg;
    ex_mem_write_en = id_mem_write_en;
    ex_funct3 = id_funct3;
    ex_jump = id_jump;
    ex_sdata = id_sdata;
    branch = branch_en;
    end

    if (id_alusel == 3'h4) begin
    ex_alu_result = id_imm;
    end else begin
    ex_alu_result = ans;
    end
    
    
    end
    

    
    
endmodule
