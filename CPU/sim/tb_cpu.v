`timescale 1ns/1ps
module tb_cpu;
    // ---- inputs to the CPU (testbench drives these) ----
    reg clk, rst;
    reg pc_incr, pc_jump, ir_load, addr_sel, mem_we;
    reg a_load, b_load, alu_sub, flags_load, out_load;
    reg [1:0] a_src;

    // ---- outputs from the CPU (testbench watches these) ----
    wire [7:0] out_value, a_out;
    wire [3:0] opcode;
    wire carry_flag, zero_flag;

    // ---- the CPU ----
    cpu dut (
        .clk(clk), .rst(rst),
        .pc_incr(pc_incr), .pc_jump(pc_jump), .ir_load(ir_load),
        .addr_sel(addr_sel), .mem_we(mem_we),
        .a_load(a_load), .a_src(a_src), .b_load(b_load),
        .alu_sub(alu_sub), .flags_load(flags_load), .out_load(out_load),
        .out_value(out_value), .a_out(a_out), .opcode(opcode),
        .carry_flag(carry_flag), .zero_flag(zero_flag)
    );

    // ---- clock ----
    initial clk = 0;
    always #5 clk = ~clk;

    // ---- helper: turn every control signal off ----
    task clear;
        begin
            pc_incr = 0; pc_jump = 0; ir_load = 0; addr_sel = 0; mem_we = 0;
            a_load = 0; a_src = 2'b00; b_load = 0; alu_sub = 0;
            flags_load = 0; out_load = 0;
        end
    endtask

    // ---- helper: wait one clock edge, then print state ----
    task tick;
        begin
            @(posedge clk); #1;
            $display("t=%0t  opcode=%h  A=%h  OUT=%h  C=%b Z=%b",
                     $time, opcode, a_out, out_value, carry_flag, zero_flag);
            clear;
        end
    endtask

    initial begin
        $dumpfile("cpu.vcd");
        $dumpvars(0, tb_cpu);

        clear;
        rst = 1; tick;
        tick;
        rst = 0;
        tick;
        ir_load = 1; pc_incr = 1;
        tick;
        addr_sel = 1; a_load = 1;
        tick;
        ir_load = 1; pc_incr = 1;
        tick;
        b_load = 1; addr_sel = 1;
        tick;
        ir_load = 1; pc_incr = 1;
        a_load = 1; a_src = 2'b01;
        flags_load = 1;
        tick;
        // ===== OUT =====
        out_load = 1;
        tick;
        $display("Final OUT = %h (expected 0a)", out_value);
        $finish;
    end
endmodule