# UART
UART transmitter/receiver designed in Verilog, verified via real hardware loopback with an automated scoreboard, framing-error detection, and a 2-flop synchronizer for clock-domain safety. 8/8 test bytes passing, including edge cases (0x00, 0xFF) and randomized data.
