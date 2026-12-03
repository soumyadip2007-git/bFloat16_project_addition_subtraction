# bfloat16 Floating-Point Adder and Subtractor on FPGA

A 16-bit bfloat16 floating-point addition and subtraction unit implemented in Verilog HDL, simulated using Icarus Verilog and GTKWave, and analyzed using Xilinx Vivado for FPGA implementation.

---

## 📌 1. Project Overview

This project implements a **bfloat16 floating-point adder and subtractor** using modular RTL design.

The design is divided into multiple stages to perform exponent alignment, significand arithmetic, result adjustment, and rounding. The project also includes input storage, button debouncing, and seven-segment display control for the intended Basys 3 FPGA implementation.

### Key Features

- 16-bit bfloat16 addition and subtraction
- Modular Verilog RTL architecture
- Exponent alignment and significand arithmetic
- Guard, Round, and Sticky (GRS) bit processing
- Round-to-nearest-even logic
- Result normalization and exponent adjustment
- Special-case detection and handling
- Simulation using Icarus Verilog
- Waveform debugging using GTKWave
- Synthesis, timing analysis, and power estimation using Vivado
- Basys 3 FPGA hardware interface

---

## 📁 2. Repository Structure

```text
.
├── README.md
├── RTL/
│   ├── top_module.v
│   ├── aligner.v
│   ├── operator.v
│   ├── adjuster.v
│   ├── rounder.v
│   ├── clk_divider.v
│   ├── debouncer.v
│   ├── mode_button.v
│   ├── seven_segment_advanced.v
│   ├── counter.v
│   └── storing.v
├── Testbench/
└── constraints_file/
```

**Directory descriptions:**

| Directory/File | Description |
|---|---|
| `RTL/` | Verilog modules implementing the datapath and board interface |
| `Testbench/` | Simulation testbenches and verification files |
| `constraints_file/` | XDC pin constraints for the FPGA |
| `README.md` | Project documentation |

---

## 🔢 3. bfloat16 Number Format

The bfloat16 format uses 16 bits divided into three fields.

| Field | Bit Positions | Width |
|---|---|---|
| Sign | `[15]` | 1 bit |
| Exponent | `[14:7]` | 8 bits |
| Fraction | `[6:0]` | 7 bits |

For normal finite numbers, the represented value is:

\[
(-1)^S \times 2^{E-127} \times
\left(1+\frac{F}{128}\right)
\]

Where:

- `S` = Sign bit
- `E` = Stored exponent
- `F` = Fraction field
- `127` = Exponent bias

The relatively small fraction field makes exponent alignment and rounding important for obtaining accurate arithmetic results.

---

## ⚙️ 4. RTL Architecture

The design follows a modular datapath architecture.

### 4.1 Aligner

The aligner prepares the operands for arithmetic.

- Compares the exponents of the two operands.
- Identifies the larger and smaller exponents.
- Aligns the smaller significand using a right shift.
- Processes sign information and special-case flags.
- Passes aligned operands to the next stage.

### 4.2 Operator

The operator performs the core significand arithmetic.

- Performs addition or subtraction.
- Accounts for operand signs.
- Generates the intermediate arithmetic result.

### 4.3 Adjuster

The adjuster processes the intermediate result.

- Performs normalization-related adjustments.
- Updates the exponent and significand as required.
- Prepares the result for rounding.

### 4.4 Rounder

The rounder processes the final precision adjustments.

- Uses Guard, Round, and Sticky (GRS) bits.
- Implements the configured rounding rule.
- Handles rounding carry and exponent adjustment where required.
- Generates the final bfloat16 result.

### 4.5 Top-Level Integration

The top-level module connects the datapath stages and supporting modules.

It also integrates input storage, button debouncing, display-mode selection, clock division, counting, and seven-segment display control.

---

## 🛠️ 5. Tools and Technologies

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL hardware design |
| Icarus Verilog | RTL compilation and simulation |
| GTKWave | Waveform visualization and debugging |
| Xilinx Vivado | Synthesis, implementation, timing analysis, and power estimation |
| Digilent Basys 3 | Target FPGA development board |

---

## 🧪 6. Simulation and Verification

The RTL can be simulated independently of the physical FPGA using Icarus Verilog. GTKWave is used to inspect the waveforms and verify intermediate datapath signals.

### Simulation Workflow

1. Compile the RTL source files and testbench.
2. Run the simulation executable.
3. Generate a VCD waveform file.
4. Open the waveform in GTKWave.
5. Inspect input operands, operation selection, intermediate signals, and final results.
6. Compare the outputs against independently calculated expected bfloat16 values.

### Example Commands

Replace the placeholders with the actual filenames in the repository.

```bash
iverilog -g2012 -o sim.out <RTL_files> <testbench_file>
vvp sim.out
gtkwave <waveform_file.vcd>
```

### Recommended Test Cases

- Addition of positive finite operands
- Operands with different exponents
- Addition of operands with opposite signs
- Subtraction involving positive and negative operands
- Cancellation and zero results
- Results requiring normalization
- Cases where GRS bits change the rounded result
- Rounding ties and rounding-induced carry
- Large exponent differences
- Special values supported by the implementation

---

## 🔌 7. Basys 3 FPGA Implementation

The intended hardware platform is the Digilent Basys 3 board, which uses a Xilinx Artix-7 FPGA.

The XDC constraints file maps the top-level ports to physical FPGA pins.

### Intended Board Interface

| Interface | Function |
|---|---|
| Clock | Drives synchronous logic |
| Reset | Resets the design |
| Switches | Provide input bits or control selections |
| Push buttons | Control operand storage, operation selection, or display mode |
| LEDs | Display selected output or status information |
| Seven-segment display | Displays hexadecimal values or selected bfloat16 information |

The exact switch and button mapping is determined by the RTL and XDC constraints.

### Vivado Implementation Workflow

1. Create a Vivado project targeting the Basys 3 board.
2. Add the Verilog files from `RTL/`.
3. Set the correct top-level module.
4. Add the XDC file from `constraints_file/`.
5. Run synthesis and inspect resource utilization.
6. Run implementation and review timing reports.
7. Review the power report.
8. Generate the bitstream.
9. Program the FPGA and verify the hardware behavior.

---

## 📊 8. Vivado Power Analysis

The following power values were reported by Vivado.

### 8.1 Overall Power Consumption

| Metric | Value | Percentage |
|---|---:|---:|
| Total On-Chip Power | 0.119 W | 100% |
| Static Power | 0.072 W | 60% |
| Dynamic Power | 0.048 W | 40% |

### 8.2 Dynamic Power Breakdown

| Component | Power | Percentage |
|---|---:|---:|
| Clock | 0.003 W | 5% |
| Signals | 0.003 W | 5% |
| Logic | 0.003 W | 5% |
| I/O | 0.039 W | 83% |

### Power Analysis Observations

- The reported total on-chip power is **0.119 W**.
- Static power accounts for approximately **60%** of the reported total.
- Dynamic power accounts for approximately **40%** of the reported total.
- I/O is the largest component of the reported dynamic power breakdown.
- The power report provides an initial estimate for evaluating the design's power characteristics.

The high I/O share may be associated with switching activity at the board interfaces, but the exact cause requires further investigation of the power report and its switching-activity assumptions.

**Note:** The reported values are rounded. Static and dynamic power sum to 0.120 W, while the reported total is 0.119 W. These values should be treated as Vivado estimates, not direct measurements of power drawn by the physical FPGA board.

---

## ⏱️ 9. Vivado Timing Analysis

The following timing metrics were reported by Vivado.

| Timing Metric | Value | Interpretation |
|---|---:|---|
| WNS | +0.686 ns | Positive worst setup slack |
| TNS | 0.000 ns | No accumulated negative setup slack reported |
| WHS | +0.122 ns | Positive worst hold slack |
| THS | 0.000 ns | No accumulated negative hold slack reported |
| WPWS | +4.500 ns | Positive worst pulse-width slack |
| TPWS | 0.000 ns | No accumulated negative pulse-width slack reported |

### Timing Analysis Observations

- **WNS = +0.686 ns:** The worst reported setup check has positive slack.
- **TNS = 0.000 ns:** No accumulated negative setup slack was reported.
- **WHS = +0.122 ns:** The worst reported hold check has positive slack.
- **THS = 0.000 ns:** No accumulated negative hold slack was reported.
- **WPWS = +4.500 ns:** The worst reported pulse-width check has positive slack.
- **TPWS = 0.000 ns:** No accumulated negative pulse-width slack was reported.

These results indicate positive slack for the reported worst setup, hold, and pulse-width checks.

However, timing results must be interpreted alongside the complete Vivado timing report. All relevant paths must be constrained for these results to establish timing closure. In particular, the derived clock used by the counter should be checked to ensure that it is properly handled by timing analysis.

---

## 🚀 10. Future Improvements

- Expand automated verification using an independent bfloat16 reference model.
- Verify rounding behavior across tie cases and boundary conditions.
- Improve verification of special cases.
- Analyze the trade-off between timing, resource utilization, and power.
- Investigate unnecessary I/O switching activity.
- Review clocking and timing constraints for complete path coverage.
- Document physical FPGA testing and measured results, if performed.

---

## 📝 11. Conclusion

This project explores the RTL implementation of bfloat16 floating-point addition and subtraction using a modular Verilog architecture.

It combines floating-point datapath design, GRS-based rounding, simulation-based debugging, and FPGA implementation analysis.

The reported Vivado results show positive worst-case setup, hold, and pulse-width slack, with an estimated total on-chip power of **0.119 W**.

These results provide an initial baseline for further optimization and verification of the design.

---

**Technologies:** Verilog HDL · Icarus Verilog · GTKWave · Xilinx Vivado · Basys 3 FPGA