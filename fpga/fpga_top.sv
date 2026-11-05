module fpga_top (
    input  wire clk_in1_p,
    input  wire clk_in1_n,
    input  wire rst_n,
    input  wire is_scan_pin,
    input  wire scan_id,
    input  wire scan_phi,
    input  wire scan_phi_bar,
    input  wire scan_data_in,
    output wire scan_data_out,
    input  wire scan_load_chip,
    input  wire scan_load_chain
);
    wire clk_core;
    wire locked;
    wire reset = ~rst_n;
    wire reset_request = reset | ~locked;
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync;
    wire core_rst_n = reset_sync[1];
    (* ASYNC_REG = "TRUE" *) reg [1:0] config_sync;

`ifdef FPGA_CONFIG_ILA
    wire debug_is_scan, debug_clear;
    wire [95:0] debug_config, debug_chain_out, debug_status;

    // Configuration debug capture.
    ila_config u_ila_config (
        .clk(clk_core),
        .probe0(is_scan_pin),
        .probe1(config_sync),
        .probe2(debug_is_scan),
        .probe3(core_rst_n),
        .probe4(debug_clear),
        .probe5(debug_config),
        .probe6(debug_chain_out),
        .probe7(debug_status)
    );
`endif

    // FPGA clock generation.
    clk_wiz_fpga u_clock (
        .clk_out1(clk_core),
        .reset(reset),
        .locked(locked),
        .clk_in1_p(clk_in1_p),
        .clk_in1_n(clk_in1_n)
    );

    // Reset synchronization.
    always @(posedge clk_core or posedge reset_request) begin
        if (reset_request)
            reset_sync <= 2'b00;
        else
            reset_sync <= {reset_sync[0], 1'b1};
    end

    // Configuration synchronization.
    always @(posedge clk_core or negedge core_rst_n) begin
        if (!core_rst_n)
            config_sync <= 2'b00;
        else
            config_sync <= {config_sync[0], is_scan_pin};
    end

    for_test u_design (
        .rst_n(core_rst_n),
        .clk_i(clk_core),
        .is_scan_pin(config_sync[1]),
        .scan_id(scan_id),
        .scan_phi(scan_phi),
        .scan_phi_bar(scan_phi_bar),
        .scan_data_in(scan_data_in),
        .scan_data_out(scan_data_out),
        .scan_load_chip(scan_load_chip),
        .scan_load_chain(scan_load_chain)
`ifdef FPGA_CONFIG_ILA
        ,.debug_is_scan(debug_is_scan)
        ,.debug_clear(debug_clear)
        ,.debug_config(debug_config)
        ,.debug_chain_out(debug_chain_out)
        ,.debug_status(debug_status)
`endif
    );
endmodule



