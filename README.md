# FPGA Logic Analyzer

A logic analyzer written in SystemVerilog for the DE10-Lite FPGA board (Intel MAX 10). It waits for a rising edge on an input signal, records 4096 samples, then sends them to a computer over UART so they can be plotted as a waveform.

**Status:** in progress, verified in simulation with Icarus Verilog. Hardware testing on the DE10-Lite is planned.

## How it works

```
signal -> trigger -> capture controller -> memory -> readout -> UART -> computer
```

| Module | What it does |
|---|---|
| `rate_div.sv` | Parameterized clock divider. Sets the sample rate, and doubles as the UART bit timer |
| `trigger.sv` | Detects a rising edge (0 to 1) on the input |
| `capture_ram.sv` | 4096 x 8-bit memory that stores the samples |
| `capture_ctrl.sv` | State machine (IDLE, ARMED, CAPTURING, DONE) that controls when samples are saved |
| `uart_tx.sv` | Sends one byte as a start bit, 8 data bits (LSB first) and a stop bit at 115200 baud |
| `read.sv` | State machine that steps through all 4096 samples and sends each one through the UART |

## Progress

- [x] Sample-rate divider
- [x] Rising-edge trigger
- [x] 4096-sample memory
- [x] Capture controller
- [x] UART transmitter
- [x] Readout state machine
- [ ] Top-level module and full-system test
- [ ] Python script to receive and plot captures
- [ ] Run on the DE10-Lite

## Verification

Each module has its own testbench in `testbenches/`. The UART and readout testbenches are self-checking: they act as the receiver, sample each bit in its middle, rebuild the bytes and compare them with what was sent. The readout test sends all 4096 samples with 0 errors.

The controller testbench caught a bug where the sample at the trigger moment was dropped, because writing only started after the state changed. The fix was to also write on the trigger itself.

![UART transmitter waveform](screenshots/uart_tx_waveform.png)

## Running the tests

Requires [Icarus Verilog](https://steveicarus.github.io/iverilog/). From the project folder:

```bash
iverilog -g2012 -o sim design/uart_tx.sv design/rate_div.sv testbenches/tb_uart_tx.sv && vvp sim
```

Swap in the files for the module you want to test. Waveforms are saved to `wave.vcd` and can be opened with GTKWave.

## Folders

- `design/`: the hardware modules
- `testbenches/`: one testbench per module
- `screenshots/`: test output and waveforms