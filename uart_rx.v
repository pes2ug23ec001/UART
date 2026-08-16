module uart_rx #(
    parameter CLK_FREQ  = 1000,
    parameter BAUD_RATE = 100
)(
    input  wire clk,
    input  wire rst,
    input  wire rx,               // the incoming serial line
    output reg  [7:0] data_out,   // the reconstructed byte
    output reg  data_valid,       // pulses high for one cycle when a byte is ready
    output reg  framing_error     // high for one cycle if the stop bit was wrong
);

    localparam integer COUNT_MAX = CLK_FREQ / BAUD_RATE;
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [1:0] state;
    reg [15:0] counter;
    reg [2:0] bit_index;

    reg rx_sync1, rx_sync2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_sync1 <= 1;
            rx_sync2 <= 1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state         <= IDLE;
            data_valid    <= 0;
            framing_error <= 0;
            counter       <= 0;
            bit_index     <= 0;
        end else begin
            data_valid    <= 0;
            framing_error <= 0;

            case (state)

                IDLE: begin
                    if (rx_sync2 == 0) begin
                        state   <= START;
                        counter <= 0;
                    end
                end

                START: begin
                    if (counter == (COUNT_MAX/2)) begin
                        counter   <= 0;
                        bit_index <= 0;
                        state     <= DATA;
                    end else begin
                        counter <= counter + 1;
                    end
                end

                DATA: begin
                    if (counter == COUNT_MAX - 1) begin
                        counter              <= 0;
                        data_out[bit_index]  <= rx_sync2;
                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                    end else begin
                        counter <= counter + 1;
                    end
                end

                STOP: begin
                    if (counter == COUNT_MAX - 1) begin
                        data_valid    <= 1;
                        framing_error <= (rx_sync2 != 1);
                        state         <= IDLE;
                    end else begin
                        counter <= counter + 1;
                    end
                end

            endcase
        end
    end

endmodule
