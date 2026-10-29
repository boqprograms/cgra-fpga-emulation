# Full FPGA scan simulation

`tb_fpga_scan.sv` instantiates the actual `fpga_top`, including Clocking
Wizard and its reset logic. It drives only the board clock and external
scan/configuration pins. There are no forced internal values or input files.
The original `for_test/tb_for_test.sv` is unchanged.

The case configures all sixteen PEs for FP16 addition and the controller
for elementwise operation. It loads one 4x4 block at SRAM addresses
340--343 (the last block, so normal controller termination follows it).
A contains 1.0, B contains 2.0, and C is initialized to -1.0. Expected C
is sixteen copies of 3.0, represented as four 64-bit words
`4200420042004200`. These values are exactly representable in FP16.

The test checks serial-frame control readback, read acknowledgements,
configuration-register readback, input memory readback, controller done
through its status register, and all four output words. A mismatch or
50 ms simulation timeout is fatal. It prints PASS only after all checks.
This is a small end-to-end case, not exhaustive arithmetic or scan testing.

## Run in the existing Vivado project

After pulling the repository update, close any active simulation. In the
Vivado Tcl Console run:

```tcl
source N:/cgra-fpga-emulation/fpga/tests/setup_scan_test.tcl
launch_simulation -mode behavioral
```

Once the simulator opens, add the testbench signals to the waveform if
needed, then run:

```tcl
add_wave /tb_fpga_scan/phase
add_wave /tb_fpga_scan/rst_n
add_wave /tb_fpga_scan/scan_phi
add_wave /tb_fpga_scan/scan_phi_bar
add_wave /tb_fpga_scan/scan_data_in
add_wave /tb_fpga_scan/scan_data_out
add_wave /tb_fpga_scan/scan_load_chip
add_wave /tb_fpga_scan/scan_load_chain
add_wave /tb_fpga_scan/scan_id
add_wave /tb_fpga_scan/is_scan_pin
add_wave /tb_fpga_scan/result_word
add_wave /tb_fpga_scan/checked_words
run all
```

Phase 1 = reset/start clear, 2 = configuration load, 3 = memory load and
readback, 4 = compute and status polling, 5 = result checking, 6 = pass.
Serial scan has a 1 us period and dominates runtime: simulate milliseconds,
not just the default initial 1000 ns. No physical board is needed.

Keep the four generated IPs in the project with simulation products:
`clk_wiz_fpga` (300 MHz input, 100 MHz output), `fp16_addsub`, `fp16_mult`,
`fp16_fma` (FP16, latency zero, NonBlocking). The design sources and global
`sys_defs.svh` must already be registered. Setting this simulation top
does not change synthesis top `fpga_top`.

Expected final line:

```
PASS: full FPGA scan configuration, memory load, FP16 addition, completion, and result readback (4 words)
```

For the submission, capture scan loading/capture waveforms and the final
output words with the PASS message. If the test stops, capture the first
fatal message and phase. Do not bypass a failing check.

## Validation status

The new test and complete RTL hierarchy passed a SystemVerilog syntax and
elaboration check using port-only declarations for the generated AMD IPs.
Actual AMD IP behavior and this full simulation have not been run on the
Mac; the lab Vivado run is still required. Earlier isolated memory and
arithmetic tests do not replace this run.
