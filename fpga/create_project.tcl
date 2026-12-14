# Recreates a source-only project; regenerate IP products in Vivado 2026.1.
# This helper was prepared from the saved project's source list; not rerun in Vivado.
set root [file dirname [file dirname [file normalize [info script]]]]
create_project cgra_fpga [file join $root fpga vivado_build] -part xczu7ev-ffvc1156-2-e -force
set design_files {
    for_test/block_scan.sv
    sys_defs.svh
    cgra/verilog/cgra.sv
    controller/verilog/controller.sv
    fpga/rtl/cs_reg.sv
    controller/verilog/elem_fsm.sv
    for_test/for_test.sv
    scanchain/verilog/group_scan_mem_reg_if.sv
    scanchain/verilog/mem_reg_mux.sv
    controller/verilog/mmul_fsm.sv
    pe/verilog/pe.sv
    pe_array/verilog/pe_array.sv
    scanchain/verilog/rwctr.sv
    controller/verilog/seq_fsm.sv
    spram/verilog/spram.sv
    scanchain/verilog/syn_pulse_gen.sv
    timer/verilog/timer.sv
    fpga/fpga_top.sv
    for_test/group_mux.sv
}
foreach rel $design_files { add_files -norecurse [file join $root $rel] }
set_property include_dirs [list $root] [get_filesets sources_1]
set_property verilog_define {FPGA_CONFIG_ILA} [get_filesets sources_1]
set_property file_type {Verilog Header} [get_files *sys_defs.svh]
set_property is_global_include false [get_files *sys_defs.svh]
add_files -fileset constrs_1 -norecurse [file join $root fpga fpga_top.xdc]
foreach ip [glob [file join $root fpga ip * *.xci]] { read_ip $ip }
set tests [glob [file join $root fpga tests *.sv]]
lappend tests [file join $root fpga tb_fp16.sv] [file join $root fpga tb_spram.sv]
add_files -fileset sim_1 -norecurse $tests
set_property include_dirs [list $root [file join $root fpga tests]] [get_filesets sim_1]
set_property top fpga_top [get_filesets sources_1]
set_property top tb_fpga_python_mmul [get_filesets sim_1]
generate_target all [get_ips]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
