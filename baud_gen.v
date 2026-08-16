module baud_gen #(
    parameter CLK_FREQ  = 1000,
    parameter BAUD_RATE = 100
)(
    input  wire clk,
    input  wire rst,
    output reg  tick
);

    localparam integer COUNT_MAX = CLK_FREQ / BAUD_RATE;
    reg [31:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
            tick    <= 0;
        end else if (counter == COUNT_MAX - 1) begin
            counter <= 0;
            tick    <= 1;
        end else begin
            counter <= counter + 1;
            tick    <= 0;
        end
    end

endmodule

