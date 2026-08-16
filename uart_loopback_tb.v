module uart_loopback_tb;
    reg clk = 0;
    reg rst = 1;
    reg send = 0;
    reg [7:0] tx_data = 0;

    wire tick;
    wire tx_line;
    wire tx_busy;
    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_err;

    integer i;
    reg [7:0] sb_mem [0:31];
    integer sb_wr_ptr = 0;
    integer sb_rd_ptr = 0;
    integer pass_count = 0;
    integer fail_count = 0;

    baud_gen #(.CLK_FREQ(1000), .BAUD_RATE(100)) baud_inst (
        .clk(clk), .rst(rst), .tick(tick)
    );

    uart_tx tx_inst (
        .clk(clk), .rst(rst), .tick(tick),
        .data(tx_data), .send(send),
        .tx(tx_line), .busy(tx_busy)
    );

    uart_rx #(.CLK_FREQ(1000), .BAUD_RATE(100)) rx_inst (
        .clk(clk), .rst(rst),
        .rx(tx_line),
        .data_out(rx_data),
        .data_valid(rx_valid),
        .framing_error(framing_err)
    );

    always #5 clk = ~clk;

    always @(posedge rx_valid) begin
        if (sb_rd_ptr < sb_wr_ptr) begin
            if (rx_data === sb_mem[sb_rd_ptr]) begin
                pass_count = pass_count + 1;
                $display("Time %0t: RECEIVED: %h | EXPECTED: %h | PASS | framing_error=%b", $time, rx_data, sb_mem[sb_rd_ptr], framing_err);
            end else begin
                fail_count = fail_count + 1;
                $display("Time %0t: RECEIVED: %h | EXPECTED: %h | *** FAIL *** | framing_error=%b", $time, rx_data, sb_mem[sb_rd_ptr], framing_err);
            end
            sb_rd_ptr = sb_rd_ptr + 1;
        end
    end

    task send_byte(input [7:0] byte_val);
        begin
            @(posedge clk);
            while (tx_busy) @(posedge clk);
            tx_data = byte_val;
            send = 1;
            @(posedge clk);
            send = 0;
            sb_mem[sb_wr_ptr] = byte_val;
            sb_wr_ptr = sb_wr_ptr + 1;
        end
    endtask

    initial begin
        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, uart_loopback_tb);

        #10 rst = 0;
        #10;

        send_byte(8'h00);
        send_byte(8'hFF);

        for (i = 0; i < 6; i = i + 1) begin
            send_byte($random);
        end

        #2000;

        $display("---- Scoreboard Summary ----");
        $display("  PASS: %0d", pass_count);
        $display("  FAIL: %0d", fail_count);

        $finish;
    end

endmodule
