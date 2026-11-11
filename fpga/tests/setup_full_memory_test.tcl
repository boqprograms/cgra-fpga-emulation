if {![info exists full_memory_case] || $full_memory_case ni {elem mmul seq}} {
    error "Set full_memory_case to elem, mmul, or seq before sourcing this script."
}
set test_dir [file dirname [file normalize [info script]]]
set repo_root [file dirname [file dirname $test_dir]]
set simset [get_filesets sim_1]
set header_files [get_files -quiet *sys_defs.svh]
set_property FILE_TYPE {Verilog Header} $header_files
set_property IS_GLOBAL_INCLUDE false $header_files
set include_dirs [get_property INCLUDE_DIRS $simset]
lappend include_dirs $repo_root $test_dir
set_property INCLUDE_DIRS [lsort -unique $include_dirs] $simset
set_property FILE_TYPE SystemVerilog [get_files *.sv]
set test_file [file join $test_dir tb_fpga_full_memory.sv]
if {[llength [get_files -quiet $test_file]] == 0} {
    add_files -fileset sim_1 -norecurse $test_file
}
set_property top tb_fpga_${full_memory_case}_full_memory $simset
