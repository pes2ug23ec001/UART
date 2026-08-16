module uart_tx_tb;
    reg clk = 0;
    reg rst = 1;
    reg send = 0;
    reg [7:0] data = 8'b10110101;  // the byte we'll try to send
    wire tick;
    wire tx;
    wire busy;
    reg [7:0] received_byte;
    integer j;

    // instantiate the baud generator
    baud_gen #(.CLK_FREQ(1000), .BAUD_RATE(100)) baud_inst (
        .clk(clk), .rst(rst), .tick(tick)
    );

    // instantiate the transmitter
    uart_tx tx_inst (
        .clk(clk), .rst(rst), .tick(tick),
        .data(data), .send(send),
        .tx(tx), .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        #10 rst = 0;

        fork
            begin
                #20 send = 1;
                #10 send = 0;
            end
            check_transmission(data);
        join

        #200 $finish;
    end

    // print tx line every time it changes, so we can read the frame in the console
    always @(tx) begin
        $display("Time %0t: tx = %b", $time, tx);
    end

    // self-checking receiver logic - samples tx and compares against expected byte
    task check_transmission(input [7:0] expected_data);
        begin
            // wait for the start bit (tx goes low from idle high)
            @(negedge tx);
            $display("Start bit detected at time %0t", $time);

            // land in the middle of the start bit, then step one full bit period at a time
            #(100/2);

            for (j = 0; j < 8; j = j + 1) begin
                #100;
                received_byte[j] = tx;   // sample mid-bit, LSB first (matches TX order)
            end

            if (received_byte === expected_data) begin
                $display("RECEIVED: %h | EXPECTED: %h | PASS", received_byte, expected_data);
            end else begin
                $display("RECEIVED: %h | EXPECTED: %h | *** FAIL ***", received_byte, expected_data);
            end
        end
    endtask

endmodule
