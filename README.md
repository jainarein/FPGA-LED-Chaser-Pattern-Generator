# FPGA-Based LED Chaser and Pattern Generator

A VHDL-based 8-bit LED pattern generator built around a counter-based clock divider, a four-state finite state machine (FSM), and an 8-bit pattern register. The design is simulated using **Xilinx Vivado XSim**.

## Project Overview

The two-bit switch input (`sw(1:0)`) selects one of four LED patterns. A clock-enable tick controls the rate at which the pattern changes, while the FSM selects the appropriate update operation.

### Features

- Left-to-right LED chaser
- Right-to-left LED chaser
- Alternate LED blinking
- All LEDs blinking together
- Configurable clock and pattern-step frequencies using VHDL generics
- Active-high synchronous reset
- Testbench covering all four pattern selections

## Pattern Selection

| `sw(1:0)` | Selected pattern | LED sequence |
|---|---|---|
| `00` | Left-to-right chaser | `10000000` → `01000000` → ... → `00000001` → repeat |
| `01` | Right-to-left chaser | `00000001` → `00000010` → ... → `10000000` → repeat |
| `10` | Alternate blinking | `10101010` ↔ `01010101` |
| `11` | All LEDs ON/OFF | `11111111` ↔ `00000000` |

## Design Architecture

### 1. Clock Divider

The clock divider uses a counter to generate a one-clock-cycle enable pulse (`tick`). It does not create a separate slow clock; the sequential logic continues to use the input clock.

The divider terminal count is:

\[
DIV\_MAX = \frac{CLK\_FREQ}{STEP\_FREQ} - 1
\]

With the default generic values:

- `CLK_FREQ = 100_000_000` Hz
- `STEP_FREQ = 4` steps per second
- `DIV_MAX = 24,999,999`

Set `CLK_FREQ` to match the clock frequency of the FPGA board being used.

### 2. Finite State Machine

The design has four states:

- `S_LEFT_RIGHT`
- `S_RIGHT_LEFT`
- `S_ALTERNATE`
- `S_ALL_BLINK`

The switch input is decoded into the next state. When the selected pattern changes, the pattern register is loaded with that pattern's initial value.

### 3. LED Pattern Register

An 8-bit register (`shreg`) stores the current LED pattern.

- Chaser patterns use rotation so the active LED wraps around.
- Blinking patterns use bitwise inversion.

### 4. Reset

The active-high synchronous reset clears the divider and initializes the state and LED pattern to the left-to-right chaser starting value (`10000000`).

## Repository Structure

```text
FPGA-LED-Chaser-Pattern-Generator/
├── README.md
├── src/
│   └── led_chaser.vhd
├── simulation/
│   └── tb_led_chaser.vhd
└── images/
    └── simulation_waveform.png
```

## Simulation

The testbench instantiates `led_chaser` with smaller generic values to make the pattern changes visible in a short simulation:

- `CLK_FREQ = 8`
- `STEP_FREQ = 1`
- Clock period = 10 ns
- Divider tick interval = 8 clock cycles (80 ns)

The testbench releases reset and then selects each of the four patterns in sequence. The provided waveform screenshot shows the clock, reset, switch selection, and LED output during the simulation.

### Run in Xilinx Vivado

1. Create or open a Vivado RTL project.
2. Add `src/led_chaser.vhd` as a design source.
3. Add `simulation/tb_led_chaser.vhd` as a simulation source.
4. Set `tb_led_chaser` as the simulation top.
5. Run **Run Simulation → Run Behavioral Simulation**.
6. Inspect `sw` and `led` in the waveform window. Set `led` to hexadecimal or binary radix as preferred.

## Target and Verification Status

The accompanying course project report identifies the intended target architecture as **Xilinx Zynq-7000 (`xc7z020`)**. The RTL uses configurable clock-frequency generics, so the divider can be adjusted for a board's clock.

**Verification performed:** behavioural simulation in Vivado XSim using the supplied testbench.

**Hardware status:** the supplied project materials document simulation verification. They do not establish that the design was programmed onto or tested on a physical FPGA board. A board-specific constraints file (XDC) and pin assignments would be needed for a physical board implementation.

## Tools and Languages

- VHDL
- Xilinx Vivado
- Vivado XSim

## Possible Extensions

- Add more LED patterns, such as a bouncing or Knight-Rider sequence.
- Add run-time speed selection.
- Add pause/resume control with button debouncing.
- Add a processor-controlled pattern interface on a Zynq platform.

## Contributors

This was developed as a group semester project for the **Introduction to FPGA Design** course at Jaypee Institute of Information Technology (JIIT), Noida.

## License

No license has been specified. If you want others to reuse, modify, or distribute this project, choose and add an appropriate open-source license.
