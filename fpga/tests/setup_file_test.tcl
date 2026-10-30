set test_dir [file dirname [file normalize [info script]]]
set repo_root [file dirname [file dirname $test_dir]]
set header_files [get_files -quiet *sys_defs.svh]
set_property FILE_TYPE {Verilog Header} $header_files
set_property IS_GLOBAL_INCLUDE false $header_files
set include_dirs [get_property INCLUDE_DIRS [get_filesets sim_1]]
lappend include_dirs $repo_root
set_property INCLUDE_DIRS [lsort -unique $include_dirs] [get_filesets sim_1]
set test_file [file join $repo_root for_test tb_for_test_fpga.sv]
if {[llength [get_files -quiet $test_file]] == 0} {
    add_files -fileset sim_1 -norecurse $test_file
}
set_property FILE_TYPE SystemVerilog [get_files *.sv]
set_property top tb_for_test_fpga [get_filesets sim_1]
if {![info exists scan_data_dir]} {
    set scan_data_dir [file join $repo_root for_test]
}
set scan_options [list -testplusarg "DATA_DIR=$scan_data_dir"]
if {[info exists scan_expected_file]} {
    lappend scan_options -testplusarg "EXPECTED=$scan_expected_file"
}
set_property xsim.simulate.xsim.more_options $scan_options [get_filesets sim_1]
foreach basename {datapath_goldenbrick.in sram_a.hex sram_b.hex sram_c.hex} {
    set candidate [file join $scan_data_dir $basename]
    if {![file exists $candidate]} {
        puts "MISSING INPUT: $candidate"
    }
}
puts "Simulation top: tb_for_test_fpga; data directory: $scan_data_dir"
puts "Without scan_expected_file, this captures results but does not claim numerical PASS."
