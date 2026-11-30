module control_unit (
    input clk,
    input rst,
    input en,
    input [3:0] opcode,
    input carry_flag,
    input zero_flag,

    output reg pc_incr,
    output reg pc_jump,
    output reg ir_load,
    output reg addr_sel,
    output reg mem_we,
    output reg a_load,
    output reg [1:0] a_src,
    output reg b_load,
    output reg alu_sub,
    output reg flags_load,
    output reg out_load,
    output reg halt
);

    //param signals;
    localparam NOP = 4'b0000;
    localparam LDA = 4'b0001;
    localparam LDI = 4'b0010;
    //localparam XXX = 4'b0011;
    localparam ADD = 4'b0100;
    localparam SUB = 4'b0101;
    //localparam XXX = 4'b0110;
    //localparam XXX = 4'b0111;
    localparam STA = 4'b1000;
    //localparam XXX = 4'b1001;
    localparam JMP = 4'b1010;
    localparam JC = 4'b1011;
    localparam JZ = 4'b1100;
    //localparam XXX = 4'b1101;
    localparam OUT = 4'b1110;
    localparam HLT = 4'b1111;

    reg step_done;
    //step counter for each opcode instruction
    reg [1:0] step_counter;
    always @(posedge clk) begin
        if (rst) begin
            step_counter <= 2'b0;
        end else if (en) begin
            if (step_done) begin
                step_counter <= 0;
            end else if (!halt) begin
                step_counter <= step_counter + 1;
            end
        end
    end

    //decoding
    always @(*) begin
        pc_incr = 0;
        pc_jump = 0;
        ir_load = 0;
        addr_sel = 0;
        mem_we = 0;
        a_load = 0;
        a_src = 0;
        b_load = 0;
        alu_sub = 0;
        flags_load = 0;
        out_load = 0;
        step_done = 0;
        halt = 0;

        if (en) begin
            if (step_counter == 2'h0) begin
                ir_load = 1;
                pc_incr = 1;
            end
            
            else begin
                case (opcode)
                    NOP: begin
                        step_done = 1;
                    end
                    LDA: begin
                        addr_sel = 1;
                        a_load = 1;
                        a_src = 2'b00;
                        step_done = 1;
                    end
                    LDI: begin
                        a_src = 2'b10;
                        a_load = 1;
                        step_done = 1;
                    end
                    ADD: begin
                        if (step_counter == 2'b01) begin
                            addr_sel = 1;
                            b_load = 1;
                        end else begin
                            a_src = 2'b01;
                            a_load = 1;
                            flags_load = 1;
                            step_done = 1;
                        end
                    end
                    SUB: begin
                        if (step_counter == 2'b01) begin
                            addr_sel = 1;
                            b_load = 1;
                        end else begin
                            alu_sub = 1;
                            a_src = 2'b01;
                            a_load = 1;
                            flags_load = 1;
                            step_done = 1;
                        end
                    end
                    STA: begin
                        mem_we = 1;
                        addr_sel = 1;
                        step_done = 1;
                    end
                    JMP: begin
                        pc_jump = 1;
                        addr_sel = 0;
                        step_done = 1;
                    end
                    JC: begin
                        pc_jump = carry_flag;
                        addr_sel = 0;
                        step_done = 1;
                    end
                    JZ: begin
                        pc_jump = zero_flag;
                        addr_sel = 0;
                        step_done = 1;
                    end
                    OUT: begin
                        out_load = 1;
                        step_done = 1;
                    end
                    HLT: begin
                        halt = 1;
                    end
                    default: begin
                        step_done = 1;
                    end
                endcase
            end
        end
    end
endmodule