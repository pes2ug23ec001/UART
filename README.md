# UART
How it works

UART sends data one bit at a time with no shared clock — both sides agree on timing (baud rate) in advance. Each byte is framed as: START (0) → 8 data bits (LSB first) → STOP (1). The receiver detects the falling edge of the start bit, then builds its own internal timing from that moment to sample each subsequent bit in the middle of its period.

Verification approach:
Real hardware loopback — TX's actual output drives RX's actual input; nothing is faked in the testbench
Automated scoreboard — every received byte is checked against an expected-value array, with pass/fail tracked automatically
Edge cases covered — 0x00, 0xFF, and 6 randomized bytes sent back to back, respecting the busy signal between sends
Framing-error detection — the receiver flags a bad stop bit instead of silently accepting a misaligned frame
2-flop synchronizer — guards against metastability on the incoming rx line, standard practice for signals crossing into an unrelated timing domain
