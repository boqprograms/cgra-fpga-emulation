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
