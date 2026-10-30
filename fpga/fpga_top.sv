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

    // FPGA clock generation.
    clk_wiz_fpga u_clock (
        .clk_out1(clk_core),
        .reset(reset),
        .locked(locked),
        .clk_in1_p(clk_in1_p),
        .clk_in1_n(clk_in1_n)
    );

    // Hold reset until the clock is stable, then release synchronously.
    always @(posedge clk_core or posedge reset_request) begin
        if (reset_request)
            reset_sync <= 2'b00;
        else
            reset_sync <= {reset_sync[0], 1'b1};
    end

    // Synchronize the external configuration pulse.
    (* ASYNC_REG = "TRUE" *) reg [1:0] config_sync;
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
    );
endmodule

