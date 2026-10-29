module fpga_top (
    input  wire clk_in1_p,
    input  wire clk_in1_n,
    input  wire reset,
    input  wire is_scan_pin,
    input  wire scan_id,
    input  wire scan_phi,
    input  wire scan_phi_bar,
    input  wire scan_data_in,
    output wire scan_data_out,
    input  wire scan_load_chip,
    input  wire scan_load_chain
);
    wire clk_200;
    wire locked;
    wire reset_request = reset | ~locked;
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync;
    wire rst_n = reset_sync[1];

    // FPGA clock generation.
    clk_wiz_fpga u_clock (
        .clk_out1(clk_200),
        .reset(reset),
        .locked(locked),
        .clk_in1_p(clk_in1_p),
        .clk_in1_n(clk_in1_n)
    );

    // Hold reset until the clock is stable, then release synchronously.
    always @(posedge clk_200 or posedge reset_request) begin
        if (reset_request)
            reset_sync <= 2'b00;
        else
            reset_sync <= {reset_sync[0], 1'b1};
    end

    for_test u_design (
        .rst_n(rst_n),
        .clk_i(clk_200),
        .is_scan_pin(is_scan_pin),
        .scan_id(scan_id),
        .scan_phi(scan_phi),
        .scan_phi_bar(scan_phi_bar),
        .scan_data_in(scan_data_in),
        .scan_data_out(scan_data_out),
        .scan_load_chip(scan_load_chip),
        .scan_load_chain(scan_load_chain)
    );
endmodule
