module instruction_register (
    input clk,
    input rst,
    input load,
    input [7:0] data_in,
    output reg [3:0] opcode,
    output reg [3:0] operand
);

    initial begin
        opcode <= 4'b0000;
        operand <= 4'b0000;
    end
    
    always @(posedge clk) begin
        if (rst) begin
            opcode <= 0;
            operand <= 0;
        end else if (load) begin
            opcode <= data_in[7:4];
            operand <= data_in[3:0];
        end
    end
endmodule