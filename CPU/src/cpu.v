module cpu (
    input clk,
    input rst,
    input en,

    output [7:0] a_out,
    output [7:0] out_value,
    output [3:0] opcode,
    output reg carry_flag,
    output reg zero_flag,
    output [5:0] led_out
);
    wire [3:0] pc_out;
    wire [3:0] operand;

    wire [3:0] mem_addr;
    wire [7:0] mem_data;

    reg [7:0] a_in;
    wire [7:0] b_out;

    wire [7:0] alu_result;
    wire alu_carry;
    wire alu_zero;

    //control signals
    wire pc_incr;
    wire pc_jump;
    wire ir_load;
    wire addr_sel;

    wire mem_we;
    wire a_load;
    wire [1:0] a_src;

    wire b_load;
    wire alu_sub;
    wire flags_load;
    wire out_load;

    wire halt;

    control_unit control_unit(.clk(clk), .rst(rst), .en(en), .opcode(opcode), . carry_flag(carry_flag), .zero_flag(zero_flag), .pc_incr(pc_incr), .pc_jump(pc_jump), .ir_load(ir_load), .addr_sel(addr_sel), .mem_we(mem_we), .a_load(a_load), .a_src(a_src), .b_load(b_load), .alu_sub(alu_sub), .flags_load(flags_load), .out_load(out_load), .halt(halt));
    program_counter pc(.clk(clk), .rst(rst), .jump(pc_jump), .incr(pc_incr), .jump_addr(operand), .pc_out(pc_out));
    instruction_register ir(.clk(clk), .rst(rst), .load(ir_load), .data_in(mem_data), .opcode(opcode), .operand(operand));
    memory mem(.clk(clk), .we(mem_we), .addr(mem_addr), .data_in(a_out), .data_out(mem_data));
    alu alu(.a(a_out), .b(b_out), .sub(alu_sub), .result(alu_result), .carry(alu_carry), .zero(alu_zero));

    register a(.clk(clk), .rst(rst), .load(a_load), .data_in(a_in), .data_out(a_out));
    register b(.clk(clk), .rst(rst), .load(b_load), .data_in(mem_data), .data_out(b_out));
    register out(.clk(clk), .rst(rst), .load(out_load), .data_in(a_out), .data_out(out_value));

    assign mem_addr = addr_sel ? operand : pc_out;

    always @(*) begin
        case (a_src)
            2'b00: a_in <= mem_data;
            2'b01: a_in <= alu_result;
            2'b10: a_in <= {4'b0000, operand};
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            carry_flag <= 0;
            zero_flag <= 0;
        end else if (flags_load) begin
            zero_flag <= alu_zero;
            carry_flag <= alu_carry;
        end
    end

    assign led_out = ~out_value[5:0];
endmodule