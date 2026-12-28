# FPGA Logic Analyzer

I built a logic analyzer in SystemVerilog for the DE10-Lite FPGA board. It watches 8 digital signals, waits for one of them to go from 0 to 1, records 4096 samples, and then sends them to my laptop over UART. A Python script then plots them so you can see what each signal did.

Right now it works in simulation (Icarus Verilog). Next I'm running it on the actual board.

![Captured waveform](screenshots/capture_plot.png)

This is a capture from my full-system test. Each row is one input and the red line is where the trigger happened.

## What it's for

Digital signals change way too fast to see with a multimeter. A logic analyzer records a bunch of signals at once and lets you look at them afterwards, which is how you debug things like a sensor or a UART link that isn't working. The trigger makes sure the memory gets used on the moment you actually care about.

## How it works

The signals go through these parts in order: trigger, capture controller, memory, readout, UART, and then the Python script on the PC.

| File | What it does |
|---|---|
| `rate_div.sv` | Clock divider. Sets how often a sample is taken (1 MHz from the 50 MHz clock). I also reuse it as the UART bit timer |
| `trigger.sv` | Fires when input 0 goes from 0 to 1 |
| `capture_ctrl.sv` | State machine that decides when to save samples (IDLE, ARMED, CAPTURING, DONE) |
| `capture_ram.sv` | Memory for 4096 samples, 8 bits each |
| `read.sv` | State machine that goes through all 4096 samples and sends each one to the UART |
| `uart_tx.sv` | Sends one byte at 115200 baud (start bit, 8 data bits, stop bit) |
| `logic_analyzer.sv` | Top level that connects everything |
| `python/plot_capture.py` | Splits each byte into 8 signals and plots them |

One capture is about 4 ms long and takes about 0.36 s to send.

## Testing

Every module has its own testbench in `testbenches/`, and there's a test for the whole system.

- The UART, readout and full-system tests check themselves. They act like the receiver, rebuild each byte and compare it to what it should be.
- The full-system test feeds a counting pattern into the 8 inputs, reads all 4096 bytes off the UART line and checks that each one is exactly 1 more than the last. It passes with 0 errors.
- My controller testbench caught a bug where the sample right at the trigger was getting dropped, because saving only started after the state changed. I fixed it by also saving on the trigger itself.

![UART waveform](screenshots/uart_tx_waveform.png)

## A few design decisions

- I kept each part in its own module with its own test so I could find bugs before connecting everything.
- The UART uses the same divider as the sampler. It's held in reset while idle so every bit lasts exactly the right amount of time.
- The readout waits one clock cycle after picking a memory address because the memory gives back the data on the next clock edge.

## Running it

You need Icarus Verilog and Python 3 with matplotlib. From the project folder:

```bash
iverilog -g2012 -o sim design/*.sv testbenches/tb_logic_analyzer.sv && vvp sim
python3 python/plot_capture.py
```

The first line runs the full-system test and saves the capture to `capture.txt`. The second line plots it.

## What's next

- Run it on the DE10-Lite with a USB-to-UART adapter
- Have the Python script read straight from the board instead of a file
- Let you pick which input triggers it, and trigger on falling edges too