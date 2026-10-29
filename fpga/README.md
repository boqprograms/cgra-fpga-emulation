# FPGA-specific implementation

Add memory/arithmetic adapters, board wrapper, constraints, and Vivado scripts here after confirming the course setup. No guessed pin assignments or placeholder arithmetic implementations are supplied.

Keep the original ASIC sources available for comparison. Select either the ASIC or FPGA implementation of each replacement module in the build, never both.

## FPGA memory

`spram/verilog/spram.sv` replaces the ASIC macro with synchronous,
BRAM-directed RTL. The interface and existing falling-edge ready pipeline
are retained. Writes take priority; a mask bit of 1 enables that bit.
Read data holds during writes and idle cycles. Reset clears the ready
pipeline only; memory contents and read data are not reset.

To preserve arbitrary per-bit masking, each bit uses a separate memory
plane. This consumes more BRAM than a byte-enable or word-enable design.
Confirm actual BRAM usage and inference in Vivado synthesis reports.
Read-during-write output behavior and special cases must be checked in
the integrated test; the original ASIC macro model is not supplied here.

For a focused memory check, add `fpga/tb_spram.sv` to Simulation Sources
along with the memory design source and select `tb_spram` as simulation
top. Run until the PASS message. This checks masked writes (including
single bits), first/last addresses, read data hold, delayed ready, and
memory retention across reset. Restore the system testbench as simulation
top afterward. This test has not been run on the development Mac because
no HDL simulator is installed; run it in Vivado before integration.

## Board and scan constraints

The pin mapping and protocol-based scan exceptions in `fpga_top.xdc` follow the course tutorial Module 5/6 XDCs. J55 uses the
course's eight-signal mapping. The additional `is_scan_pin` uses J87 pin 1
(FPGA J9, LVCMOS33). The top-level reset is now active-low `rst_n` on J55
pin 6; the wrapper converts it for the Clocking Wizard. Internal reset
release remains synchronized. Clocking Wizard is configured in Vivado
for 300 MHz differential input and 100 MHz output.

Add both XDCs to constrs_1, set USED_IN_SYNTHESIS false on fpga_impl.xdc,
and set its PROCESSING_ORDER to LATE. These constraints require the same
protocol assumptions as the course: nonoverlapping scan phases, stable
transaction data, and scan-to-core settling time. `is_scan_pin` is an additional configuration pulse synchronized by two
registers in the FPGA wrapper. Hold it high and low for at least three
core cycles, and keep the configuration data stable through synchronization
and edge detection.
The tutorial's hardware kit does not automatically drive this extra pin.
Run integrated scan simulation before considering protocol verification
complete. Do not use J87 pin 1 for the separate clock-forwarding tutorial
while it is assigned to is_scan_pin.

## Group-A scan implementation

The FPGA `for_test` wrapper now decodes group-A accesses directly and returns
zero/not-ready for other group addresses. It retains the 87-bit block_scan,
CGRA scan interface, and group-A address format. It intentionally omits the
other groups and ASIC clock configuration register; those are outside this
emulation's scope. The original group_mux module remains available as source
but is not instantiated by fpga_top. A scan_id toggle on a non-A address is
synchronized but cannot issue a memory/register request because its enables
are gated off. External software must settle address/data before toggling it.

This removes 33 group-mux latches and the artificial group_mux_en clock.
fpga_impl.xdc is now an empty implementation hook. Both scan_id synchronizer
registers have ASYNC_REG in RTL, as does the wrapper's new is_scan_pin chain.
Bundled scan address/data paths still rely on the course protocol (data held
stable before the access toggle and through capture). CDC structural warnings
for those latch buses require that protocol justification; they do not imply
that a conventional per-bit synchronizer should be inserted on the data bus.
Rebuild synthesis/implementation and run the full scan test after this change.
