module memory (
    input clk,
    input we,
    input [3:0] addr, 
    input [7:0] data_in,
    output [7:0] data_out
);

    reg [7:0] mem [0:15];
    initial begin
        $readmemh("../src/programs/jump_program.hex", mem);
    end

    always @(posedge clk) begin
        if (we) begin
            mem[addr] <= data_in;
        end
    end

    assign data_out = mem[addr];
endmodule