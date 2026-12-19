# UART on FPGA · Verilog loopback

[![Loopback](https://github.com/Hari-Priyan08/UART-Communication-Protocol/actions/workflows/loopback.yml/badge.svg)](https://github.com/Hari-Priyan08/UART-Communication-Protocol/actions/workflows/loopback.yml)

**Arty S7-50 project** &nbsp; / &nbsp; Vivado 2018.2 &nbsp; / &nbsp; 8 data bits · no parity · 1 stop bit

What happens between a parallel write and a received byte? This design serializes the input, feeds the TX signal straight back into the receiver and raises `rdy` when the byte is available.

[Run the byte sweep](#verify-all-256-bytes) · [Inspect the RTL](rtl/) · [Original testbench](sim/uart_top_tb.v)

![Vivado simulation waveform showing UART loopback](waveform.png.png)

## Follow one byte

```mermaid
flowchart LR
    W["Write 0x56"] --> T["TX state machine"]
    T -->|"Serial TX"| R["RX sampler"]
    R --> D["Read 0x56"]
    B["Baud generator"] -->|"1×"| T
    B -->|"16×"| R
```

For `0x56`, the data bits leave the transmitter in the order **0 1 1 0 1 0 1 0**. The start bit pulls the line low. The stop bit returns it high.

| Source | What to trace in a waveform |
|---|---|
| [uart_top.v](rtl/uart_top.v) | Internal `tx` wire connects transmitter and receiver. |
| [baudrate_gen.v](rtl/baudrate_gen.v) | Separate clock enables share one system clock. |
| [transmitter_tx.v](rtl/transmitter_tx.v) | Pulse `wr_en` for one cycle while idle. Watch `busy` and `bitpos`. |
| [receiver_rx.v](rtl/receiver_rx.v) | The receiver samples each bit at count 7 and accepts a high stop bit. Pulse `rdy_clr` after reading. |

## Verify all 256 bytes

With Icarus Verilog installed, run from the repository root.

```sh
iverilog -g2012 -s loopback_sweep -o uart_sim rtl/*.v sim/loopback_sweep.sv
vvp uart_sim
```

[The self-checking test](sim/loopback_sweep.sv) compares every byte from `00` to `FF`, checks the handshake and fails on timeout. [The first CI run](https://github.com/Hari-Priyan08/UART-Communication-Protocol/actions/runs/50470996807) completed with `PASS: 256 bytes, busy and ready handshakes`.

In Vivado, add the four Verilog files as design sources. Set `uart_top` as design top and `loopback_sweep` as simulation top. Run all. For the original two-byte trace, select `uart_top_tb` instead and look for `40` and `56`.

## Timing and hardware scope

The committed parameters are **160 / 10**. They produce a TX enable every 16 clocks and an RX enable every clock. The testbench clock period is 10 ns. These are accelerated simulation settings.

For a board build, set the actual input frequency and baud parameters. Check the integer divider error for both enables. The included top has no external RX or TX port. A physical serial demo needs an I/O wrapper, input synchronization and board-specific constraints. Internal loopback alone cannot test clock mismatch between independent endpoints.

<details><summary>Vivado RTL schematic</summary>

![Elaborated RTL](schematic.png.png)

</details>
