# bfloat16 Floating-Point Adder and Subtractor on FPGA

A 16-bit bfloat16 floating-point addition and subtraction unit
implemented in Verilog HDL. The project explores a modular
floating-point datapath, including exponent alignment, significand
arithmetic, result adjustment, and rounding.

The RTL has been simulated using **Icarus Verilog** and inspected with
**GTKWave**. **Xilinx Vivado** is used for synthesis, implementation,
timing analysis, and power estimation, with the **Digilent Basys 3
FPGA** as the target hardware platform.

## Project Overview

Floating-point arithmetic requires more than a simple integer adder.
Operands may have different exponents, their significands must be
aligned, their signs affect the arithmetic operation, and the result may
require normalization and rounding.

This project implements bfloat16 addition and subtraction using separate
Verilog modules. A top-level module integrates the datapath with input
storage, button debouncing, display-mode control, LEDs, and a
seven-segment display.

## Features

-   16-bit bfloat16 addition and subtraction.
-   Modular RTL architecture written in Verilog HDL.
-   Exponent comparison and significand alignment.
-   Sign-aware significand addition and subtraction.
-   Result adjustment and normalization-related processing.
-   Guard, Round, and Sticky (GRS) bit handling.
-   Round-to-nearest-even logic in the rounding stage.
-   Special-case detection and handling implemented in the RTL.
-   Icarus Verilog simulation and GTKWave waveform inspection.
-   Vivado synthesis, implementation, timing analysis, and power
    estimation.
-   Intended deployment on the Digilent Basys 3 FPGA board.
-   LED and seven-segment display output interface.

> The exact set of supported special cases and the completeness of IEEE
> 754 behavior should be confirmed against the RTL and verification
> tests. This project should not be considered fully IEEE 754 compliant
> without comprehensive verification.

## bfloat16 Format

The bfloat16 format contains 16 bits:

  Field       Bit positions           Width
  ----------- --------------- -------------
  Sign        `[15]`                  1 bit
  Exponent    `[14:7]`               8 bits
  Fraction    `[6:0]`                7 bits
  **Total**   **`[15:0]`**      **16 bits**

For a normal finite value, the represented number is

\[ (-1)\^S `\times 2`{=tex}\^{E-127}
`\times `{=tex}`\left`{=tex}(1+`\frac{F}{128}`{=tex}`\right`{=tex}) \]

where:

-   \(S\) is the sign bit.
-   \(E\) is the stored exponent.
-   \(F\) is the fraction field.
-   \(127\) is the exponent bias.

The short fraction field makes correct alignment and rounding important
to the final result.

## RTL Architecture

The design is divided into modules so that each stage of the datapath
can be examined and tested independently.

### Aligner

-   Compares the operand exponents.
-   Identifies the larger and smaller exponents.
-   Aligns the smaller significand using a right shift.
-   Passes sign, exponent, significand, and special-case information to
    later stages.

### Operator

-   Performs significand addition or subtraction.
-   Accounts for the effective sign of the second operand when
    subtraction is selected.
-   Produces the intermediate arithmetic result.

### Adjuster

-   Processes the intermediate arithmetic result.
-   Performs normalization-related adjustments.
-   Updates the exponent and significand as required by the result.

### Rounder

-   Processes Guard, Round, and Sticky (GRS) information.
-   Applies the implemented rounding rule.
-   Handles rounding carry and the corresponding exponent adjustment
    where required.
-   Produces the final bfloat16 result.

### Top-Level and Board Interface

The top-level module connects the arithmetic stages and integrates
supporting modules for input storage, button debouncing, display-mode
selection, clock division, counting, and seven-segment output.

## Repository Structure

The repository currently uses the following top-level structure:

``` text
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
│   └── <testbench source files>
└── constraints_file/
    └── <Basys 3 XDC constraints file>
```

The module filenames shown under `RTL/` reflect the design files
discussed for this project. Replace the placeholders under `Testbench/`
and `constraints_file/` with the exact filenames present in those
folders if you want the README to document every file.

## Tools and Technologies

  -----------------------------------------------------------------------
  Tool                                Purpose
  ----------------------------------- -----------------------------------
  Verilog HDL                         RTL design

  Icarus Verilog                      RTL compilation and simulation

  GTKWave                             Waveform inspection and debugging

  Xilinx Vivado                       Synthesis, implementation, timing
                                      analysis, and power estimation

  Digilent Basys 3                    Target FPGA development board
  -----------------------------------------------------------------------

## Simulation and Verification

Icarus Verilog can be used to simulate the RTL without programming the
FPGA. GTKWave can then be used to inspect input operands, operation
selection, intermediate datapath signals, and final results.

Example workflow:

1.  Compile the RTL files and the testbench.
2.  Run the generated simulation executable.
3.  Generate a VCD waveform from the testbench.
4.  Open the waveform in GTKWave.
5.  Compare the output with independently calculated expected bfloat16
    results.

Example commands (replace the placeholders with the actual file paths):

``` bash
iverilog -g2012 -o sim.out <RTL_files> <testbench_file>
vvp sim.out
gtkwave <waveform_file.vcd>
```

### Recommended test cases

-   Addition of positive finite operands.
-   Operands with different exponents.
-   Addition of operands with opposite signs.
-   Subtraction involving positive and negative operands.
-   Cancellation and zero results.
-   Results requiring normalization.
-   Cases where GRS bits change the rounded result.
-   Rounding ties and rounding-induced carry.
-   Large exponent differences.
-   Special values supported by the implementation.

Simulation should check both final results and relevant intermediate
signals. Passing selected test cases does not, by itself, prove complete
numerical correctness.

## Basys 3 FPGA Implementation

The target hardware platform is the Digilent Basys 3 board, which uses a
Xilinx Artix-7 FPGA. The XDC constraints file maps top-level ports to
physical FPGA pins.

The intended board interface includes:

  -----------------------------------------------------------------------
  Interface                           Intended purpose
  ----------------------------------- -----------------------------------
  Clock                               Drives synchronous logic

  Reset                               Resets the design

  Switches                            Provide operand bits or control
                                      selections, as defined by the RTL

  Push buttons                        Control operand storage, arithmetic
                                      operation, or display mode

  LEDs                                Display selected result or status
                                      bits

  Seven-segment display               Display hexadecimal values or
                                      selected bfloat16 information
  -----------------------------------------------------------------------

The exact pin and control mapping is determined by `top_module.v` and
the XDC constraints file.

### Vivado workflow

1.  Create a Vivado project targeting the Basys 3 board.
2.  Add the Verilog source files from `RTL/`.
3.  Set the correct top-level module.
4.  Add the XDC file from `constraints_file/`.
5.  Run synthesis and review resource utilization.
6.  Run implementation and inspect timing reports.
7.  Review the power report.
8.  Generate the bitstream.
9.  Program the FPGA and verify the hardware behavior.

Before programming the board, verify pin assignments, I/O standards,
clock constraints, and whether all relevant timing paths are
constrained.

## Vivado Power Results

The reported Vivado total on-chip power is **0.119 W**.

### Power summary

  Metric                  Reported value   Reported share
  --------------------- ---------------- ----------------
  Total on-chip power            0.119 W             100%
  Static power                   0.072 W              60%
  Dynamic power                  0.048 W              40%

### Dynamic power breakdown

  Component     Reported power   Reported share
  ----------- ---------------- ----------------
  Clock                0.003 W               5%
  Signals              0.003 W               5%
  Logic                0.003 W               5%
  I/O                  0.039 W              83%

The reported dynamic power breakdown is dominated by I/O power. This may
be related to switching activity at the board interfaces, but the
breakdown alone does not establish the exact cause. The switching
activity assumptions and power-analysis settings should be checked when
interpreting the estimate.

> **Rounding note:** The reported values are rounded. Static power
> (0.072 W) plus dynamic power (0.048 W) equals 0.120 W, which differs
> from the reported total (0.119 W) by 0.001 W. This can occur due to
> rounding in the displayed report.

These values are **Vivado estimates**, not direct measurements of power
drawn by a physical Basys 3 board.

## Vivado Timing Results

The reported timing metrics are:

  Metric     Reported slack Interpretation
  -------- ---------------- ----------------------------------------------------
  WNS             +0.686 ns Positive worst setup slack
  TNS              0.000 ns No accumulated negative setup slack reported
  WHS             +0.122 ns Positive worst hold slack
  THS              0.000 ns No accumulated negative hold slack reported
  WPWS            +4.500 ns Positive worst pulse-width slack
  TPWS             0.000 ns No accumulated negative pulse-width slack reported

The positive WNS, WHS, and WPWS values indicate positive slack for the
corresponding worst reported checks. The zero TNS, THS, and TPWS values
indicate no accumulated negative slack for those reported checks.

These values should be interpreted alongside the full Vivado timing
report. In particular, confirm that all relevant paths are constrained.
If a derived clock is used by a counter, check whether it is recognized
and constrained as a generated clock, or consider using the primary
clock with a clock-enable pulse instead.

## Future Improvements

-   Expand automated tests using an independent bfloat16 reference
    model.
-   Verify rounding behavior across tie cases and boundary conditions.
-   Expand verification of special cases.
-   Compare timing and resource use for alternative datapath
    architectures.
-   Investigate reducing unnecessary I/O switching activity.
-   Review clocking and timing constraints for complete path coverage.
-   Document physical FPGA test results separately from simulation and
    Vivado estimates.

## Conclusion

This project explores a modular Verilog implementation of bfloat16
floating-point addition and subtraction. It combines datapath design,
GRS-based rounding, simulation-based debugging, and FPGA implementation
analysis.

The reported Vivado results show positive worst-case setup, hold, and
pulse-width slack, with an estimated total on-chip power of 0.119 W.
These results provide an initial implementation baseline; final
conclusions about hardware operation and power should be supported by
complete timing-constraint checks and, where available, physical-board
verification.
