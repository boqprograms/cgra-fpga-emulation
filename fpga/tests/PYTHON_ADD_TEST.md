# FPGA version of cgra_basic_test.py

`tb_fpga_python_add.sv` ports the supplied Python chip test's workload and
checks into Vivado simulation. The original passing `tb_fpga_scan.sv` is
unchanged. No hardware RTL or constraints are modified.

## Matrices (logical row order)

```
A =  1   2   3   4       B =  0.5  10   20   30
     5   6   7   8            40   50   60   70
     9  10  11  12            -1   -2   -3   -4
    13  14  15  16             0.25 0.75 100  200

C = A + B (elementwise, not matrix multiplication)
     1.5   12     23    34
    45     56     67    78
     8      8      8     8
    13.25  14.75 115   216
```

The exact FP16 memory words are embedded, so no Python installation,
FT232H connection, or input files are required on the lab computer.
A is stored as reversed columns; B and C as reversed rows, with the first
lane in bits 63:48. This explicitly follows the supplied Python script,
including its correction of A's elementwise packing for asymmetric data.

| SRAM address | A | B | Expected C |
|---|---|---|---|
| 0 | 440048004a004c00 | 34003a0056405a40 | 4aa04b6057305ac0 |
| 1 | 4200470049804b80 | bc00c000c200c400 | 4800480048004800 |
| 2 | 4000460049004b00 | 5100524053805460 | 51a05300543054e0 |
| 3 | 3c00450048804a80 | 380049004d004f80 | 3e004a004dc05040 |

## Preserved flow

1. Apply/reset the FPGA top level and wait for its core clock/reset readiness.
2. Write start/config defaults and verify them through scan.
3. Load A and B words 0-3, upper half first; initialize C with
   `bad0bad0bad0bad0`, as in the Python script.
4. Shift in the controller packet, then sixteen identical ADD PE packets.
   The unused immediate is FP16 10.0, matching the Python packet.
5. Read all three status words and compare with the controller packet.
6. Start the full controller sweep, poll done via scan, and stop via scan.
7. Read C words 0-3, upper half first, and compare all 16 positions.
8. Report PASS only if all checks succeed; assert reset before finishing.

As in the supplied script, only the first four A/B words are initialized;
the controller traverses the remaining memory too, but only the first
matrix's C words are checked. Later blocks may contain unknown data in
simulation. This does not claim verification of their numeric results.

The ASIC clock-config transaction at group 3, ring oscillator, bypass pin,
and slow_clk_o check are omitted: the FPGA uses the actual Clocking Wizard
model (300 MHz input, 100 MHz core). Group-A no-op parking is unnecessary
with the FPGA's group-A-only wrapper. Scan periods and waiting intervals
are shortened from Python wall-clock sleeps while preserving nonoverlap,
settling time, synchronization, and completion checks.

## Run in Vivado

Pull the update and close any current simulation. In the Tcl Console:

```tcl
source N:/cgra-fpga-emulation/fpga/tests/setup_python_add_test.tcl
launch_simulation -mode behavioral
run all
```

No synthesis or implementation rerun is needed for these testbench-only
files. To return to the original 1+2 test, source setup_scan_test.tcl.

The simulation top is `tb_fpga_python_add`. Useful waveform signals include
phase, scan_phi, scan_phi_bar, scan_data_in, scan_data_out, scan_load_chip,
scan_load_chain, scan_id, is_scan_pin, result_word, expected_word, and
checked_words. Phases 1-8 follow the numbered flow above. The timeout is
50 ms of simulated time. The serial scan traffic takes milliseconds, so
use Run All instead of stopping at the default initial 1000 ns.

## Validation status

The FP16 words were calculated from the supplied script's matrices using
Python's binary16 conversion. The testbench and complete RTL hierarchy
passed SystemVerilog syntax/elaboration checks using port-only declarations
for generated AMD IP. This is not an actual AMD-IP simulation: Vivado must
run this new workload before a PASS can be claimed. Keep the first mismatch
if it fails; do not weaken the expected values or disable the checks.
