# ZCU104 pins: course tutorial J55 mapping; is_scan_pin on J87 pin 1.
set_property PACKAGE_PIN AH18 [get_ports clk_in1_p]
set_property PACKAGE_PIN AH17 [get_ports clk_in1_n]
set_property IOSTANDARD DIFF_SSTL12 [get_ports {clk_in1_p clk_in1_n}]
set_property PACKAGE_PIN G8 [get_ports scan_load_chain]
set_property PACKAGE_PIN H8 [get_ports scan_load_chip]
set_property PACKAGE_PIN G7 [get_ports scan_phi]
set_property PACKAGE_PIN H7 [get_ports scan_phi_bar]
set_property PACKAGE_PIN G6 [get_ports scan_data_in]
set_property PACKAGE_PIN H6 [get_ports scan_data_out]
set_property PACKAGE_PIN J6 [get_ports rst_n]
set_property PACKAGE_PIN J7 [get_ports scan_id]
set_property PACKAGE_PIN J9 [get_ports is_scan_pin]
set_property IOSTANDARD LVCMOS33 [get_ports {scan_* rst_n is_scan_pin}]
set_property PULLDOWN TRUE [get_ports {scan_load_chain scan_load_chip scan_phi scan_phi_bar scan_data_in rst_n scan_id is_scan_pin}]

# Course scan protocol: nonoverlapping phases, static data, synchronized access.
create_clock -name scan_phi -period 1000.000 [get_ports scan_phi]
create_clock -name scan_phi_bar -period 1000.000 [get_ports scan_phi_bar]
create_clock -name scan_load_chip -period 1000.000 [get_ports scan_load_chip]
set_property CLOCK_BUFFER_TYPE NONE [get_ports {scan_phi scan_phi_bar scan_load_chip}]
set_clock_groups -asynchronous \
    -group [get_clocks -include_generated_clocks clk_in1_p] \
    -group [get_clocks scan_phi] \
    -group [get_clocks scan_phi_bar] \
    -group [get_clocks scan_load_chip]
set_false_path -from [get_ports {scan_data_in scan_load_chain scan_id rst_n is_scan_pin}]
set_false_path -to [get_ports scan_data_out]

