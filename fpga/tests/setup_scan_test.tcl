set test_dir [file dirname [file normalize [info script]]]
set test_file [file join $test_dir tb_fpga_scan.sv]
if {[llength [get_files -quiet $test_file]] == 0} {
    add_files -fileset sim_1 -norecurse $test_file
}
set_property top tb_fpga_scan [get_filesets sim_1]
puts "Simulation top is tb_fpga_scan. Run Behavioral Simulation, then Run All."
