module for_test( 
    // input signals
    input logic rst_n,
    input logic clk_i,
    input logic is_scan_pin,

    // To the pads
    input scan_id,
    input scan_phi,
    input scan_phi_bar,
    input scan_data_in,
    output reg scan_data_out,
    input scan_load_chip,
    input scan_load_chain
`ifdef FPGA_CONFIG_ILA
    ,output wire debug_is_scan
    ,output wire debug_clear
    ,output wire [95:0] debug_config
    ,output wire [95:0] debug_chain_out
    ,output wire [95:0] debug_status
`endif

);
    // block_scan
    reg static_wen;
    reg static_ren;
    reg [19:0]  static_addr;
    reg [32-1:0]  static_wdata;
    reg [31:0]  static_rdata;
    reg static_ready;

    reg  static_wen_A;
    reg  static_ren_A;
    reg  [19:0] static_addr_A;
    reg  [31:0] static_wdata_A;
    reg  [31:0] static_rdata_A;
    reg  static_ready_A;
    reg  scan_id_A;

    block_scan block_scan_inst (
        // Inputs & outputs to the group mux
        .static_wen(static_wen),
        .static_ren(static_ren),
        .static_addr(static_addr),
        .static_wdata(static_wdata),
        .static_rdata(static_rdata),
        .static_ready(static_ready),

        // To the pads
        .scan_phi(scan_phi),
        .scan_phi_bar(scan_phi_bar),
        .scan_data_in(scan_data_in),
        .scan_data_out(scan_data_out),
        .scan_load_chip(scan_load_chip),
        .scan_load_chain(scan_load_chain)
    );

    // FPGA emulation includes group A only.
    wire select_A = (static_addr[19:18] == 2'b00);
    assign static_wen_A = select_A & static_wen;
    assign static_ren_A = select_A & static_ren;
    assign static_addr_A = select_A ? static_addr : 20'b0;
    assign static_wdata_A = select_A ? static_wdata : 32'b0;
    assign static_rdata = select_A ? static_rdata_A : 32'b0;
    assign static_ready = select_A ? static_ready_A : 1'b0;
    assign scan_id_A = scan_id;

    // group A
    cgra cgra(
        // clock Inputs
        .rst_n(rst_n),
        .clk(clk_i),

        //group mux inputs
        .static_wen_group_mux(static_wen_A),
        .static_ren_group_mux(static_ren_A),
        .static_addr_group_mux(static_addr_A[13:0]),
        .static_wdata_group_mux(static_wdata_A),
        .scan_id_group_mux(scan_id_A),

        //io inputs
        .is_scan_pin(is_scan_pin),

        // Outputs
        .static_rdata_group_mux(static_rdata_A),
        .static_ready_group_mux(static_ready_A)
`ifdef FPGA_CONFIG_ILA
        ,.debug_is_scan(debug_is_scan)
        ,.debug_clear(debug_clear)
        ,.debug_config(debug_config)
        ,.debug_chain_out(debug_chain_out)
        ,.debug_status(debug_status)
`endif
    );

endmodule 



