set ila_ip [get_ips -quiet ila_config]
if {[llength $ila_ip] != 1} {
    error "Create the Native ILA IP named ila_config before running this script."
}
if {[get_property CONFIG.C_NUM_OF_PROBES $ila_ip] != 8} {
    error "ila_config must have 8 probes."
}
set widths {1 2 1 1 1 96 96 96}
for {set i 0} {$i < 8} {incr i} {
    if {[get_property CONFIG.C_PROBE${i}_WIDTH $ila_ip] != [lindex $widths $i]} {
        error "Wrong width for ILA probe $i; expected [lindex $widths $i]."
    }
}
set design_sources [get_filesets sources_1]
set defines [get_property verilog_define $design_sources]
if {[lsearch -exact $defines FPGA_CONFIG_ILA] < 0} {
    lappend defines FPGA_CONFIG_ILA
}
set_property verilog_define $defines $design_sources
generate_target all $ila_ip
puts "Configuration ILA enabled. Rebuild synthesis, implementation, and bitstream."


