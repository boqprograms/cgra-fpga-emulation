# FPGA adaptation of the original scan testbench

`for_test/tb_for_test_fpga.sv` is derived directly from
`for_test/tb_for_test.sv`. The original is unchanged. The new file retains
its `rotate_chain`, `load_chip`, `load_chain`, `write_stuff`, and
`read_stuff` procedures, along with its frame layout, configuration-write
order, upper-half-first memory loading, and SRAM C output order.

Changes are limited to adapting this flow for the FPGA and validating its
completion/results:

- Instantiate fpga_top and drive its differential board clock instead of
  using test_clk_gen and the for_test DUT directly.
- Wait for internal clock/reset readiness; use local 250 ns scan delays.
- Remove FSDB and ASIC SDF calls; Vivado handles waveforms.
- Obtain the input directory from DATA_DIR rather than a hardcoded AFS path.
- Validate file opening, malformed/unknown data, complete packets, and bounds.
- Clear the actual start register with known zero before configuration.
- Allow the new is_scan_pin synchronizer to settle.
- Poll the controller done bit via scan instead of waiting only 15 cycles.
- Check read acknowledgements and scan control/address readback.
- Optionally compare scan results with an independent expected file.
- Stop on timeout or mismatches, and close all files.

## Required input files

Place the existing workload files in `for_test/` (or set scan_data_dir):

- `datapath_goldenbrick.in`: binary 32-bit values; three per 96-bit packet,
  highest word first. A 4x4 array requires one controller plus sixteen PE
  packets, in the original testbench's loading order.
- `sram_a.hex`, `sram_b.hex`, `sram_c.hex`: hexadecimal 32-bit values; two
  per 64-bit word, upper half first. At most 344 words per memory. These
  are inputs, including C's initial contents, not expected computation results.

Whitespace and trailing blank lines are allowed. No new workload or golden
values are substituted for the supplied files. The files were not present
in origin/main when this adapter was authored, so actual workload identity,
coverage and expected outputs remain to be checked once supplied.

## Run

Close the current simulation and run in Vivado:

```tcl
source N:/cgra-fpga-emulation/fpga/tests/setup_file_test.tcl
launch_simulation -mode behavioral
run all
```

The setup prints missing inputs before launch. To choose another location,
set this before sourcing it:

```tcl
set scan_data_dir N:/cgra-fpga-emulation/for_test/goldenbrick
```

For numerical verification, also set:

```tcl
set scan_expected_file N:/cgra-fpga-emulation/for_test/expected_c.hex
```

The independent expected file uses **one 64-bit hex word per entry**, starting
at C address zero. It can cover a prefix of the output memory, up to all
344 words; PASS applies only to those expected words. Do not use an arbitrary
C initialization file as golden output. If the operation's valid output
region is elsewhere, prepare a full expected prefix including the known
preceding addresses, or adapt the comparison range explicitly.

The test writes 344 64-bit words to `scan_read_out.txt` in the XSim working
directory. Without an expected file, it reports CAPTURE COMPLETE, explicitly
stating that numerical correctness was not checked. With expected results,
it prints PASS only if the compared outputs match and completion/read checks
succeed. No hardware sources are changed by selecting this simulation.

Loading full memories through serial scan takes much longer than the small
addition smoke test. Use Run All, not just the initial 1000 ns. The 1-second
simulation timeout is a guard, not a normal required runtime.

## Validation

The adapter and complete RTL hierarchy passed syntax/elaboration checking
with port-only declarations for generated AMD IP. Actual AMD simulation and
file-driven numerical checks remain pending the workload and golden files.
