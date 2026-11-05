# CGRA FPGA emulation — ZCU104

Workspace for porting an existing EECS 598 CGRA ASIC design to the Xilinx ZCU104 using Vivado.

## Status

Initial source import only. **This is not yet an FPGA-synthesizable or hardware-validated port.** No Vivado synthesis, implementation, timing analysis, or board tests have been run. Existing design files and tests were copied without RTL changes. Their presence does not establish passing verification.

The original design predates this emulation project; this repository does not claim authorship of the original CGRA.

## Source baseline

Imported from local ECE598to commit `c86209c`. Original files remain in their existing directory structure. OS metadata, a compiled executable, and a stray control-character filename were excluded. The original checkout was not modified.

Current `sys_defs.svh` selects a 4×4 array with 16-bit data. Older documentation describes a 6×6 configuration; confirm the tapeout configuration before using this as the silicon reference.

## Existing sources

- `pe/`, `pe_array/`: processing elements and array interconnect, including DesignWare floating-point dependencies.
- `controller/`, `reg/`, `scanchain/`, `cgra/`: control, configuration, memory interface, and core integration.
- `spram/`: ASIC SRAM wrapper requiring an FPGA replacement.
- `for_test/`: existing external test/scan interface sources; integration still needs review.
- `Clock_gen/`: ASIC clock sources retained for reference, not selected for an FPGA build.
- `*/goldenbrick/`, `tb_*.sv`: existing reference code, vectors, and simulation testbenches.
- `fpga/`: reserved for FPGA-specific implementations, board constraints, and build scripts.

The inherited Makefile is for existing reference utilities, not a Vivado build entry point. Some inherited paths/dependencies require review.

## Porting checklist

1. Obtain the course ZCU104 starter project, required Vivado version, board constraints, and FT232H wiring.
2. Confirm the tapeout RTL revision and run known reference simulations.
3. Implement an FPGA memory replacement for `TS1N65LPLL344X64M4`, verifying masks, latency, ready signaling, and clock edges.
4. Resolve `DW_fp_addsub`, `DW_fp_mult`, and `DW_fp_mac` with supported implementations. Verify rounding, special values, and cycle timing.
5. Integrate board clock/reset and the intended external test interface.
6. Select an explicit synthesis source list; exclude testbenches, duplicate legacy modules, and ASIC netlists.
7. Simulate the adapted design against reference outputs.
8. Run Vivado synthesis and implementation; check resource use and timing before generating a bitstream.
9. Validate configuration readback, memory transfers, arithmetic, and matrix workloads on the board.

Do not substitute integer operators for FP16 arithmetic. Multicycle arithmetic replacements require corresponding control/dataflow changes.



