module top (
    input clk,
    input rst_btn,
    output [5:0] led_out
);

    wire rst = ~rst_btn;
    // ---- slow enable: one pulse every 0.5 s (27 MHz / 13,500,000) ----
    localparam MAX_COUNT = 24'd13_499_999;

    reg [23:0] counter;
    wire en;

    always @(posedge clk) begin
        if (rst || counter == MAX_COUNT)
            counter <= 24'd0;
        else
            counter <= counter + 1;
    end
    assign en = (counter == MAX_COUNT);

    cpu cpu (.clk(clk), .rst(rst1), .en(en), .led_out(led_out));
endmodule