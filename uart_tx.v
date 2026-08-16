module uart_tx (
    input  wire clk,
    input  wire rst,
    input  wire tick,        // from your baud_gen module
    input  wire [7:0] data,  // byte to send
    input  wire send,        // pulse high to start sending
    output reg  tx,          // the actual serial line
    output reg  busy         // high while transmitting
);

    localparam IDLE  = 0, START = 1, DATA = 2, STOP = 3;
    reg [1:0] state;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx    <= 1;      // idle line is HIGH
            busy  <= 0;
        end else begin
            case (state)

                IDLE: begin
                    tx <= 1;
                    if (send) begin
                        data_reg  <= data;
                        state     <= START;
                        busy      <= 1;
                    end
                end

                START: begin
                    if (tick) begin
                        tx        <= 0;       // start bit
                        bit_index <= 0;
                        state     <= DATA;
                    end
                end

                DATA: begin
                    if (tick) begin
                        tx <= data_reg[bit_index];  // send current bit
                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                    end
                end

                STOP: begin
                    if (tick) begin
                        tx    <= 1;   // stop bit
                        state <= IDLE;
                        busy  <= 0;
                    end
                end

            endcase
        end
    end

endmodule
