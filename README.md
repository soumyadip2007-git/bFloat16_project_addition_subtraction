# bFloat16_project_addition_subtraction
It is project that will add or subtract 2 Floating Point Numbers using BFloat16 format

# bfloat16 Floating-Point Adder and Subtractor on FPGA

A 16-bit bfloat16 floating-point addition and subtraction unit designed in Verilog HDL, verified through simulation using Icarus Verilog and GTKWave, and intended for implementation on the Xilinx Basys 3 FPGA board.

## Overview

This project implements arithmetic operations on two 16-bit bfloat16 operands. It explores the hardware design of floating-point arithmetic, including exponent alignment, significand arithmetic, normalization, and rounding.

The design is developed using modular RTL and tested with simulation test cases before FPGA deployment.

## Features

- 16-bit bfloat16 addition and subtraction.
- Sign, exponent, and fraction field processing.
- Effective sign handling for subtraction.
- Exponent comparison and significand alignment.
- Significand addition and subtraction.
- Result normalization and exponent adjustment.
- Guard, Round, and Sticky (GRS) bit handling for rounding.
- Round-to-nearest-even support in the rounding logic.
- Special-case handling through dedicated control logic.
- Simulation using Icarus Verilog and waveform inspection using GTKWave.
- Intended hardware implementation on the Basys 3 FPGA board.
- Seven-segment display and LED-based result visualization.

> **Note:** Support for individual IEEE 754 special cases and rounding behavior should be confirmed against the implemented RTL and verification tests before claiming complete standards compliance.

## bfloat16 Format

The bfloat16 format uses 16 bits:

| Field | Bits | Width |
|---|---|---:|
| Sign | [15] | 1 bit |
| Exponent | [14:7] | 8 bits |
| Fraction | [6:0] | 7 bits |
| **Total** | **[15:0]** | **16 bits** |

For normal finite values, the represented number is

\[
(-1)^S \times 2^{E-127} \times
\left(1+\frac{F}{2^7}\right)
\]

where \(S\) is the sign bit, \(E\) is the stored exponent, and \(F\) is the fraction field.

The exponent bias is 127. Normalization, rounding, and special-case handling are important for obtaining correct arithmetic results.

## Architecture

The design is divided into functional RTL modules to make the datapath easier to understand, test, and maintain.

### 1. Aligner

- Compares the exponents of the two operands.
- Identifies the larger and smaller exponents.
- Aligns the smaller significand using a right shift.
- Generates alignment information required by subsequent stages.
- Handles sign and special-case control information.

### 2. Operator

- Performs significand addition or subtraction.
- Uses the effective sign of the second operand when subtraction is selected.
- Produces the intermediate arithmetic result for further processing.

### 3. Adjuster

- Processes the intermediate result.
- Handles normalization-related adjustments.
- Updates the exponent and significand as required by the arithmetic result.

### 4. Rounder

- Uses Guard, Round, and Sticky (GRS) information.
- Applies the implemented rounding rule.
- Handles rounding carry and the resulting exponent adjustment where required.

The exact interfaces and pipeline boundaries are defined by the RTL source files.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL hardware description |
| Icarus Verilog | Compilation and simulation |
| GTKWave | Waveform analysis and debugging |
| Xilinx Vivado | Synthesis, implementation, timing analysis, and bitstream generation |
| Basys 3 FPGA | Target hardware platform |

## Simulation and Verification

The design is simulated independently of the physical FPGA using Icarus Verilog. GTKWave is used to inspect internal signals and verify intermediate calculations.

### Example simulation workflow

1. Compile the RTL modules and testbench.
2. Run the generated simulation executable.
3. Generate a VCD waveform file from the testbench.
4. Open the VCD file in GTKWave.
5. Inspect operands, operation selection, intermediate signals, and final results.
6. Compare the simulated outputs against expected bfloat16 results.

Example commands:

```bash
iverilog -g2012 -o sim.out <rtl_files> <testbench_file>
vvp sim.out
gtkwave <waveform_file.vcd>
```

Replace the placeholders with the actual filenames in the project.

### Recommended test cases

- Addition of positive finite values.
- Addition involving operands with different exponents.
- Addition of operands with opposite signs.
- Subtraction of positive and negative operands.
- Cancellation resulting in zero.
- Results requiring significand normalization.
- Cases where GRS bits affect the rounded result.
- Rounding ties and rounding-induced carry.
- Very small operands and large exponent differences.
- Special values, if supported by the RTL.

Simulation results should be checked against independently calculated expected results. Passing selected test cases does not by itself establish complete numerical correctness.

## Basys 3 FPGA Implementation

The target platform is the Digilent Basys 3 board, which uses a Xilinx Artix-7 FPGA.

The intended hardware interface uses physical switches, push buttons, LEDs, and the onboard seven-segment display.

The project’s XDC constraints should map the top-level RTL ports to the appropriate Basys 3 pins.

### Intended interface

| Board interface | Intended function |
|---|---|
| Clock | Drives synchronous logic |
| Reset button | Resets the design |
| Switches | Enter operand bits or select display information, according to the top-level RTL |
| Push buttons | Select operands, arithmetic operation, or display mode |
| LEDs | Display selected result or status bits |
| Seven-segment display | Display hexadecimal values or selected bfloat16 fields |

The exact switch and button mapping depends on the implemented top module.

### Vivado implementation workflow

1. Create a Vivado project targeting the Basys 3 FPGA.
2. Add the synthesizable Verilog source files.
3. Set the correct top-level module.
4. Add the Basys 3 XDC constraints file.
5. Run synthesis and review the utilization report.
6. Run implementation and inspect timing results.
7. Review the power report if required.
8. Generate the bitstream.
9. Program the Basys 3 board and verify the hardware behavior.

Before programming the board, verify that all used ports have correct pin assignments and I/O standards, and that the design meets its timing requirements.

## Timing and Resource Analysis

Vivado can be used to evaluate the implemented design using:

- **WNS:** Worst setup slack.
- **TNS:** Total negative setup slack.
- **WHS:** Worst hold slack.
- **THS:** Total negative hold slack.
- **WPWS / TPWS:** Worst and total pulse-width slack metrics reported by Vivado.
- **Resource utilization:** LUTs, flip-flops, and other FPGA resources.
- **Power estimation:** Estimated dynamic and static power consumption.

These metrics should be recorded from the actual Vivado reports rather than assumed in advance.

## Project Structure

A suggested repository structure is:

```text
bfloat16-fpga/
├── README.md
├── rtl/
│   ├── aligner.v
│   ├── operator.v
│   ├── adjuster.v
│   ├── rounder.v
│   └── top_module.v
├── sim/
│   └── testbench.v
├── constraints/
│   └── basys3.xdc
└── waveforms/
    └── simulation.vcd
```

Adapt the filenames and directory structure to match the actual repository. Generated simulation files and Vivado build outputs may be excluded from version control when appropriate.

## Future Improvements

- Expand automated test coverage using an independent bfloat16 reference model.
- Verify rounding behavior across boundary and tie cases.
- Test all supported special cases and document unsupported cases.
- Improve the datapath architecture and evaluate timing/resource trade-offs.
- Investigate pipelining or clock-enable-based control if required.
- Measure and compare synthesis utilization, timing, and power estimates.
- Complete on-board verification of addition and subtraction.

## Conclusion

This project explores the implementation of a bfloat16 floating-point arithmetic unit using modular Verilog RTL. It combines arithmetic datapath design, simulation-based debugging, rounding logic, and an FPGA implementation workflow.

The project provides practical experience with digital hardware design and the transition from RTL simulation to FPGA synthesis, implementation, and hardware verification.

