module cpu (
    input clk,
    input rst,

    input pc_incr,
    input pc_jump,
    input ir_load,
    input addr_sel,

    input mem_we,
    input a_load,
    input [1:0] a_src,

    input b_load,
    input alu_sub
    input flags_load,
    input out_load,

    output [7:0] out_value,
    output [3:0] opcode,
    output carry_flag,
    output zero_flag
)
    wire [3:0] pc_out;
    wire [3:0] operand;

    wire [3:0] mem_addr;
    wire [7:0] mem_data;

    wire [7:0] a_out;
    wire [7:0] a_in;
    wire [7:0] b_out;
    wire [7:0] b_in;

    wire [7:0] alu_result;
    wire alu_carry;
    wire alu_zero;

    program_counter pc(.clk(clk), .rst(rst), .jump(pc_jump), .incr(pc_incr), .jump_addr(operand), .pc_out(pc_out));
    instruction_register ir(.clk(clk), .rst(rst), .load(ir_load), .data_in(mem_data), .opcode(opcode), .operand(operand));
    memory mem(.clk(clk), .we(mem_we), .addr(mem_addr), .data_in(a_out), .data_out(mem_data));
    alu alu(.a(a_out), .b(b_out), .sub(alu_sub), .result(alu_result), .carry(alu_carry), .zero(alu_zero));

    register a(.clk(clk), .rst(rst), .load(a_load), .data_in(a_in), .data_out(a_out));
    register b(.clk(clk), .rst(rst), .load(b_load), .data_in(b_in), .data_out(b_out));
    register out(.clk(clk), .rst(rst), .load(out_load), .data_in(a_out), .data_out(out_value));

    assign mem_addr = addr_sel ? pc_out : operand;

    always @(*) begin
        case (a_src)
            2'b00: a_in <= mem_data;
            2'b01: a_in <= alu_result;
            2'b11: a_in <= {4'b0000, operand};
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            carry_flag <= 0;
            zero_flag <= 0;
        end else if (flags_load) begin
            alu_zero <= zero_flag;
            alu_carry <= carry_flag;
        end
    end

endmodule