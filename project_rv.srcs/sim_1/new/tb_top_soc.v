`timescale 1ns / 1ps

module tb_top_soc;

    reg clk = 0;
    reg rst = 0;

    always #5 clk = ~clk;

    top_soc dut (
        .clk (clk),
        .rst (rst)
    );

    reg [31:0] regs [0:31];
    integer i;
    integer errors = 0;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 0;
    end

    always @(posedge clk) begin
        if (rst && dut.cpu0.wb_write_en && dut.cpu0.wb_waddr != 0)
            regs[dut.cpu0.wb_waddr] <= dut.cpu0.wb_wdata;
    end

    task check(input [4:0] r, input [31:0] expected);
        begin
            if (regs[r] !== expected) begin
                $display("[FAIL] x%0d = %h, expected %h", r, regs[r], expected);
                errors = errors + 1;
            end
            else
                $display("[PASS] x%0d = %h", r, regs[r]);
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        #1 rst = 1;

        repeat (100) @(posedge clk);
        #1;

        check(1,  32'd5);    // addi x1, x0, 5
        check(2,  32'd7);    // addi x2, x0, 7
        check(3,  32'd12);   // add  x3, x1, x2
        check(4,  32'd12);   // lw   x4, 0(x0)
        check(5,  32'd13);   // addi x5, x4, 1  (load-use)
        check(6,  32'd0);    // skipped by BEQ
        check(7,  32'd1);    // instruction at JALR target
        check(8,  32'h30);   // JALR target address
        check(9,  32'h28);   // JALR link (PC+4)
        check(10, 32'd0);    // skipped by JALR

        if (dut.data_ram0.ram_array[0] !== 32'd12) begin
            $display("[FAIL] RAM[0] = %h, expected 0000000c", dut.data_ram0.ram_array[0]);
            errors = errors + 1;
        end
        else
            $display("[PASS] RAM[0] = %h", dut.data_ram0.ram_array[0]);

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d error(s)", errors);

        $finish;
    end

endmodule
