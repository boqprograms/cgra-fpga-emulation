# Implementation only: latch and synchronizer pins exist after synthesis.
set mux_gates [get_pins -hierarchical -filter {NAME =~ u_design/group_mux_inst/*_reg*/G}]
if {[llength $mux_gates] == 0} {
    error "No group mux latch gates found; check synthesized hierarchy"
}
create_clock -name group_mux_en -period 1000.000 $mux_gates
set_clock_groups -asynchronous \
    -group [get_clocks group_mux_en] \
    -group [get_clocks -include_generated_clocks clk_in1_p] \
    -group [get_clocks scan_phi] \
    -group [get_clocks scan_phi_bar] \
    -group [get_clocks scan_load_chip]
set sync_cells [get_cells -hierarchical -filter {NAME =~ *syn_pulse_gen_inst/scan_id_d_reg || NAME =~ *syn_pulse_gen_inst/scan_id_2d_reg}]
if {[llength $sync_cells] != 0} {
    set_property ASYNC_REG TRUE $sync_cells
}
