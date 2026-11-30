`timescale 1ns/1ps
module tb_cpu_with_control_unit;
    // ---- inputs to the CPU (testbench drives these) ----
    reg clk;
    reg rst;

    // ---- outputs from the CPU (testbench watches these) ----
    wire [7:0] a_out;
    wire [7:0] out_value;
    wire [3:0] opcode;
    wire carry_flag;
    wire zero_flag;

    // ---- the CPU ----
    cpu dut (
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .a_out(a_out),
        .out_value(out_value),
        .opcode(opcode),
        .carry_flag(carry_flag),
        .zero_flag(zero_flag)
    );

    // ---- helper: wait one clock edge, then print state ----
    task tick;
        begin
            @(posedge clk); #1;
            $display("t=%0t  opcode=%h  A=%h  OUT=%h  C=%b Z=%b",
                     $time, opcode, a_out, out_value, carry_flag, zero_flag);
        end
    endtask

    // ---- clock ----
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        $dumpfile("cpu.vcd");
        $dumpvars(0, tb_cpu_with_control_unit);
        

        rst = 1; tick; tick;
        rst = 0;
        repeat (2500) tick;
        
        $display("Final OUT = %h (expected 0a)", out_value);
        $finish;
    end
endmodule