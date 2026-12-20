`timescale 1ns / 1ps

module mem(
    input rst,
    
    input [31:0] alu_result,
    input [31:0] rs2_data,
    input ex_write_en,
    input [4:0] ex_waddr,
    
    input [31:0] ram_rdata,

    input ex_mem_to_reg,
    input ex_is_store,
    input [2:0] ex_funct3,
    
    output [31:0] ram_addr,
    output reg [31:0] ram_wdata,
    output reg [3:0] ram_write_en,

    
    output reg [31:0] mem_wdata,
    output mem_write_en,
    output [4:0] mem_waddr
    
    );
    
    reg [31:0] formatted_rdata;
    
    assign ram_addr = alu_result;
    assign mem_write_en = ex_write_en;
    assign mem_waddr = ex_waddr;
    
    wire [1:0] align = alu_result[1:0];
    
   
    always@(*)begin
    
    if(~rst) begin
    
    ram_write_en = 0;
    ram_wdata = 0;
    
    end else if (ex_is_store) begin
    
    case(ex_funct3)
    
    3'b000: begin                         //SB Store Byte
    ram_wdata = {4{rs2_data[7:0]}};
    
    case(align)
    
    2'b00: ram_write_en = 4'b0001;
    2'b01: ram_write_en = 4'b0010;
    2'b10: ram_write_en = 4'b0100;
    2'b11: ram_write_en = 4'b1000;
    
    endcase
    end
    
    3'b001: begin                         //SH Store Half Word
    ram_wdata = {2{rs2_data[15:0]}};
    
    if(align[1]==0) begin
    ram_write_en = 4'b0011;
    end else begin
    ram_write_en = 4'b1100;
    end

    end
    
    3'b010: begin                         //SW Store Word
    
    ram_wdata = rs2_data;
    ram_write_en = 4'b1111;
    
    end
    
    default: begin
    ram_wdata = 0;
    ram_write_en = 0;
    end
    
    endcase
    end
    
    else begin
    ram_write_en = 0;
    ram_wdata = 0;
    end
    end
    
    always@(*) begin
    
    
    if (~rst) begin
        formatted_rdata = 0;
    end else begin
    
        case(ex_funct3)
        
        3'b000: begin         //LB Load Byte
        
        case(align)
        2'b00: formatted_rdata = {{24{ram_rdata[7]}}, ram_rdata[7:0]};
        2'b01: formatted_rdata = {{24{ram_rdata[15]}}, ram_rdata[15:8]};
        2'b10: formatted_rdata = {{24{ram_rdata[23]}}, ram_rdata[23:16]};
        2'b11: formatted_rdata = {{24{ram_rdata[31]}}, ram_rdata[31:24]};
        endcase
        end
        
        3'b001: begin         //LH Load Half Word
        
        if(align[1]==0) begin
        formatted_rdata = {{16{ram_rdata[15]}}, ram_rdata[15:0]};
        end else begin
        formatted_rdata = {{16{ram_rdata[31]}}, ram_rdata[31:16]};
        end
        end
        
    3'b010: formatted_rdata = ram_rdata;  //LW Load Word
        
    3'b100: begin                         //LBU Load Byte Unsigned
    
    case(align)
    
    2'b00: formatted_rdata = {24'b0, ram_rdata[7:0]};
    2'b01: formatted_rdata = {24'b0, ram_rdata[15:8]};
    2'b10: formatted_rdata = {24'b0, ram_rdata[23:16]};
    2'b11: formatted_rdata = {24'b0, ram_rdata[31:24]};
    
    endcase
    end
    
    3'b101: begin                         //LHU Load Halfword Unsigned
    if (align[1] == 1'b0) begin
    formatted_rdata = {16'b0, ram_rdata[15:0]};
    end else begin
    formatted_rdata = {16'b0, ram_rdata[31:16]};
    end
    end
    
    default: formatted_rdata = 32'b0;
                    
        endcase
        end
    end
    
    always@(*) begin
    if (ex_mem_to_reg) begin
    mem_wdata = formatted_rdata;
    end else begin
    mem_wdata = alu_result;
    end
    end
    
    endmodule
    

    
    
    
    
    
    
