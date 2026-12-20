`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/07 14:20:46
// Design Name: 
// Module Name: id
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


module id(
    input rst,
    
    input [31:0] id_ins,
    input [31:0] id_ins_addr,
    
    
    output reg rs1_en,
    output reg rs2_en,
    output reg [4:0] rs1_addr,
    output reg [4:0] rs2_addr,
    
    input [31:0] rs1,
    input [31:0] rs2,
    
    output reg [7:0] id_aluop,
    output reg [2:0] id_alusel,
    
    output reg [31:0] regnum_out1,
    output reg [31:0] regnum_out2,
    output reg [31:0] id_imm,
    output reg [31:0] id_sdata,
    
    output reg [4:0] id_waddr,
    output reg id_write_en,
    
    input [4:0] ex_waddr,
    input [31:0] ex_alu_result,
    input ex_wen,
    
    input [4:0] mem_waddr,
    input [31:0] mem_wdata,
    input mem_wen,
    
    output reg id_is_load,
    output reg id_mem_to_reg,
    output reg id_mem_write_en,
    output reg jump,
    output reg [2:0] id_funct3
    );
    
    reg [31:0] imm;
    
    wire [6:0] opcode = id_ins[6:0];
    wire [2:0] funct3 = id_ins[14:12];
    wire [6:0] funct7 = id_ins[31:25];
    
    wire [31:0] rs1_val = (ex_wen && (ex_waddr == rs1_addr) 
          && (rs1_addr != 0)) ? ex_alu_result :
         (mem_wen && (mem_waddr == rs1_addr) && 
         (rs1_addr != 0)) ? mem_wdata : rs1;
         
    wire [31:0] rs2_val = (ex_wen && (ex_waddr == rs2_addr) 
               && (rs2_addr != 0)) ? ex_alu_result :
              (mem_wen && (mem_waddr == rs2_addr) && 
              (rs2_addr != 0)) ? mem_wdata : rs2;
              

    
    always@(*)begin
    if(~rst)begin
    id_aluop = 0;
    id_alusel = 0;
    rs1_addr = 0;
    rs2_addr = 0;
    id_waddr = 0;
    id_write_en = 0;
    id_funct3 = 0;
    rs1_en =0;
    rs2_en =0;
    imm = 0;
    id_imm = 0;
    id_sdata = 0;
    regnum_out1 = 0;
    regnum_out2 = 0;
    id_is_load = 0;
    id_mem_to_reg = 0;
    id_mem_write_en = 0;
    jump = 0;
    
    end
    
    else begin
    id_aluop = 0;
    id_alusel = 0;
    rs1_addr = id_ins[19:15];
    rs2_addr = id_ins[24:20];
    id_waddr = id_ins[11:7];
    id_write_en = 0;
    id_funct3 = funct3;
    rs1_en = 0;
    rs2_en = 0;
    imm = 0;
    id_imm = 0;
    id_sdata = 0;
    regnum_out1 = 0;
    regnum_out2 = 0;
    id_is_load = 0;
    id_mem_to_reg = 0;
    id_mem_write_en = 0;
    jump = 0;

    
    case (opcode)
    
        7'b0110011: begin // R-type
        rs1_en = 1'b1; 
        rs2_en = 1'b1;
        id_write_en = 1'b1;
        regnum_out1 = rs1_val;
        regnum_out2 = rs2_val;
        
        case (funct3) 
        
        3'b000: begin  //ADD & SUB
        id_alusel = 3'h1; //ARITHMETIC
        id_aluop  = (funct7[5] == 1'b1) ? 8'h02 : 8'h01; //SUB : ADD
        end
        
        3'b001: begin //SLL
        id_alusel = 3'h2; //SHIFT
        id_aluop = 8'h11;
        end
        3'b010: begin //SLT
        id_alusel = 3'h3; //COMPARISON
        id_aluop = 8'h21;
        end
        3'b011: begin //SLTU
        id_alusel = 3'h3;
        id_aluop = 8'h22;
        end
        3'b100: begin //XOR
        id_alusel = 3'h1;
        id_aluop = 8'h05;
        end
        3'b101: begin
        id_alusel = 3'h2;
        id_aluop = (funct7[5] == 1'b1) ? 8'h13 : 8'h12; // SRA : SRL
        end
        
        3'b110: begin //OR
        id_alusel = 3'h1;
        id_aluop = 8'h04;
        end
        
        3'b111: begin //AND
        id_alusel = 3'h1;
        id_aluop = 8'h03;
        end
        
        endcase
        end
        
        7'b0010011: begin // I-type 
        
        rs1_en = 1'b1;
        rs2_en = 1'b0;
        id_write_en = 1'b1; 
        
        imm = {{20{id_ins[31]}}, id_ins[31:20]};
        regnum_out1 = rs1_val;
        regnum_out2 = imm;
        
        case(funct3)
        
        3'b000: begin //ADDi
        id_alusel = 3'd1;
        id_aluop = 8'h01;
        end
        
        3'b001: begin //SLLi
        id_alusel = 3'h2; //SHIFT
        id_aluop = 8'h11;
        end
        
        3'b010: begin //SLTi
        id_alusel = 3'h3; //COMPARISON
        id_aluop = 8'h21;
        end
        
        3'b011: begin //SLTiU
        id_alusel = 3'h3;
        id_aluop = 8'h22;
        end
        
        3'b100: begin //XORi
        id_alusel = 3'h1;
        id_aluop = 8'h05;
        end
        
        3'b101: begin
        id_alusel = 3'd2;
        id_aluop  = (id_ins[30] == 1'b1) ? 8'h13 : 8'h12; // SRAI : SRLI
        end
        
        3'b110: begin //ORi
        id_alusel = 3'h1;
        id_aluop = 8'h04;
        end
        
        3'b111: begin //ANDi
        id_alusel = 3'h1;
        id_aluop = 8'h03;
        end
        

        
    endcase
    end
    
        //U-Type
        7'b0110111: begin // LUI
        
            rs1_en = 0;
            rs2_en = 0;
            id_write_en = 1;
            
            imm = {id_ins[31:12], 12'b0};
            regnum_out1 = imm;
            regnum_out2 = 0;
            id_alusel = 3'h1;
            id_aluop = 8'h01;
        end
        
        7'b0010111: begin // AUIPC
        rs1_en = 0;
        rs2_en = 0;
        id_write_en = 1;
        
        imm = {id_ins[31:12], 12'b0};
        
        regnum_out1 = imm;
        regnum_out2 = id_ins_addr;
        
        id_alusel = 3'h1;
        id_aluop = 8'h01;
        end
        
        7'b0000011: begin  //Load
        rs1_en = 1;
        rs2_en = 0;
        id_write_en = 1;
        id_is_load = 1;
        id_mem_to_reg = 1;
        
        imm = {{20{id_ins[31]}}, id_ins[31:20]};
        regnum_out1 = rs1_val;  //Base Address
        regnum_out2 = imm;  //Offset
        
        id_alusel = 3'h1;
        id_aluop = 8'h01;
        
        end
        
        7'b1100011: begin   //B-Type
        
        rs1_en = 1;
        rs2_en = 1;
        id_write_en = 0;
        id_is_load = 0;
        id_mem_to_reg = 0;
        
        imm = {{20{id_ins[31]}}, id_ins[7], id_ins[30:25], id_ins[11:8], 1'b0};
        
        regnum_out1 = rs1_val;
        regnum_out2 = rs2_val;
        id_imm = imm;
        
        id_aluop = 8'h20;
        id_alusel = 3'h0;
        end
        
        7'b0100011: begin  //S-Type
        rs1_en = 1'b1;
        rs2_en = 1'b1;
        id_write_en = 0;
        id_is_load = 0;
        id_mem_to_reg = 0;
        id_mem_write_en = 1'b1;
        
        imm = {{20{id_ins[31]}}, id_ins[31:25], id_ins[11:7]};
        
        regnum_out1 = rs1_val;
        regnum_out2 = imm;
        
        id_sdata = rs2_val;
        
        id_aluop = 8'h01;
        id_alusel = 3'h1;
        
        end
        
        //J-Type
        
        7'b1101111: begin  //JAL Jump And Link
        
        rs1_en = 0;
        rs2_en = 0;
        id_write_en = 1;
        id_is_load = 0;
        id_mem_to_reg = 0;
        id_mem_write_en = 0;
        jump = 1;
        
        imm = {{12{id_ins[31]}}, id_ins[19:12], 
        id_ins[20], id_ins[30:21], 1'b0};
        
        regnum_out1 = id_ins_addr;
        regnum_out2 = imm;
        
        id_imm = id_ins_addr + 32'h4;
        id_aluop = 8'h01;
        id_alusel = 3'h4;                        //Write Address Back
        
        end
        
        7'b1100111: begin                // I-Type JALR Jump and Link (Register based)
        rs1_en = 1'b1;
        rs2_en = 0;
        id_write_en = 1;
        
        jump = 1;
        
        imm = {{20{id_ins[31]}}, id_ins[31:20]};
        
        regnum_out1 = rs1_val;
        regnum_out2 = imm;
        
        id_imm = id_ins_addr + 32'h4;
        
        id_aluop = 8'h01;
        id_alusel = 3'h4;
        end
        
        7'b1110011: begin    //ECALL/EBREAK
        
        end
    
        7'b0001111: begin    //FENCE
        
        end
    default: begin
    end
    
    
    
    
    endcase
    
    end
    end
endmodule
