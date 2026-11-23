`timescale 1ns/1ps

module tb_register_with_split;

    // Inputs
    reg clk;
    reg rst;
    reg load;
    reg [7:0] data_in;

    // Outputs
    wire [3:0] operand;
    wire [3:0] opcode;

    register_with_split dut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .data_in(data_in),
        .opcode(opcode),
        .operand(operand)
    );

    initial clk = 0;
    initial rst = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("register_with_split.vcd");
        $dumpvars(0, tb_register_with_split);

        // Test 1: Checking rst
        load = 1; data_in = 8'b11110101;
        #10
        $display("Should be 1111 opcode: %b", opcode);
        $display("Should be 0101 operand: %b", operand);
        $display("");
        load = 0; rst = 1;
        #10
        $display("Should be 0: %d, %d", opcode, operand);

        // Test 2: rst priority
        load = 1; data_in = 8'd1; rst = 1;
        #10
        $display("Should be 0 opcode: %d", opcode);
        $display("Should be 0 operand: %b", operand);
        $display("");

        $finish;
    end
endmodule