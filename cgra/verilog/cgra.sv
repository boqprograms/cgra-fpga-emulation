`include "sys_defs.svh"

module cgra(
    // clock Inputs
    input logic rst_n,
    input logic clk,
    // input logic bypass,
    // input logic clk_i,
    // input logic [1:0] osc_sel_i,
    // input logic [2:0] div_sel_i,

    //group mux inputs
    input static_wen_group_mux,
    input static_ren_group_mux,
    input [13:0] static_addr_group_mux,
    input [31:0] static_wdata_group_mux,
    input scan_id_group_mux,

    //io inputs
    input logic is_scan_pin,

    // Outputs
    //output logic slow_clk_o, 
    output reg [31:0] static_rdata_group_mux,
    output reg  static_ready_group_mux
`ifdef FPGA_CONFIG_ILA
    ,output wire debug_is_scan
    ,output wire debug_clear
    ,output wire [95:0] debug_config
    ,output wire [95:0] debug_chain_out
    ,output wire [95:0] debug_status
`endif
);

    // logic clk;
    logic start;

    //this isnt going to work super well tho...
    //scan chain reg is ours, but the group mux and block scan is shared
    //so unless we know who the other group is, if we intergrate only up to the group mux our intercae makes no sense
    //better to integrate sram + control/stauts registrs + pe_array and make the testbench act as the scan chain for now
    //also I have no clue if clock is shared or not, and where EXACTLY the clock inputs are FF coming from
    //at this point imma just wait for zhengya OH



    reg is_scan_pin_last;
    wire is_scan;

    always @(posedge clk) begin
        is_scan_pin_last <= is_scan_pin;
    end
    assign is_scan = (~is_scan_pin_last) & is_scan_pin;

    // signals for SRAM connection
    wire sramA_read;
    wire sramA_write;
    wire sramB_read;
    wire sramB_write;
    wire sramC_read;
    wire sramC_write;

    wire [8:0]  sramA_addr;
    wire [(`N*`SIZE)-1:0] sramA_wdata;
    wire [(`N*`SIZE)-1:0] sramA_rdata;
    wire scan_chain_sramA_read_req;

    wire [8:0]  sramB_addr;
    wire [(`N*`SIZE)-1:0] sramB_wdata;
    wire [(`N*`SIZE)-1:0] sramB_rdata;
    wire scan_chain_sramB_read_req;

    wire [8:0]  sramC_addr;
    wire [(`N*`SIZE)-1:0] sramC_wdata;
    wire [(`N*`SIZE)-1:0] sramC_rdata;
    wire scan_chain_sramC_write_req;
    wire [`N*`SIZE-1:0] PE_sramC_wdata;

    wire [(`N*`SIZE)-1:0] sram_wmask;

    // Sram ready bits
    logic sramA_ready, sramB_ready, sramC_ready;



    spram sramA ( //start bit sets SRAM to scan or PE mode? //otherwise just or the input?
        .clk(clk),
        .rst_n(rst_n),
        .wen(sramA_write),
        .ren(sramA_read),
        .addr(sramA_addr),
        .wdata(sramA_wdata),
        .wmask(sram_wmask),
        .rdata(sramA_rdata),
        .ready(sramA_ready)
    );
    spram sramB (
        .clk(clk),
        .rst_n(rst_n),
        .wen(sramB_write),
        .ren(sramB_read),
        .addr(sramB_addr),
        .wdata(sramB_wdata),
        .wmask(sram_wmask),
        .rdata(sramB_rdata),
        .ready(sramB_ready)
    );
    spram sramC (
        .clk(clk),
        .rst_n(rst_n),
        .wen(sramC_write),
        .ren(sramC_read),
        .addr(sramC_addr),
        .wdata(sramC_wdata),
        .wmask(sram_wmask),
        .rdata(sramC_rdata),
        .ready(sramC_ready)
    );



    wire reg_wen;
    wire reg_ren;
    wire reg_ready;
    wire [2:0] reg_addr;
    wire [31:0] reg_wdata;
    wire [31:0] reg_rdata;


    wire [8:0] temp_addr;

    wire [(`N*`SIZE)-1:0] scan_sram_wdata;

    assign sramA_wdata = scan_sram_wdata;
    assign sramB_wdata = scan_sram_wdata;
    assign sramC_wdata = PE_sramC_wdata |  scan_sram_wdata;

    group_scan_mem_reg_if group_scan_mem_reg_if(
        // Input signals
        .clk(clk),
        .rst_n(rst_n),

        // Inputs from group mux
        .static_wen_group_mux(static_wen_group_mux),
        .static_ren_group_mux(static_ren_group_mux),
        .static_addr_group_mux(static_addr_group_mux),
        .static_wdata_group_mux(static_wdata_group_mux),
        .scan_id_group_mux(scan_id_group_mux),
                                                                            
        //internal inputs
        .sram_rdata(sramA_ready? sramA_rdata : sramB_ready? sramB_rdata : sramC_rdata),
        .sram_ready(sramA_ready | sramB_ready | sramC_ready),

        .reg_ready(reg_ready),
        .reg_rdata(reg_rdata),

        //outputs to group mux
        .static_rdata_group_mux(static_rdata_group_mux),
        .static_ready_group_mux(static_ready_group_mux),

        // Output to SRAM
        .sramA_ren(scan_chain_sramA_read_req),
        .sramA_wen(sramA_write),
        .sramB_ren(scan_chain_sramB_read_req),
        .sramB_wen(sramB_write),
        .sramC_ren(sramC_read),
        .sramC_wen(scan_chain_sramC_write_req),
        .sram_wdata(scan_sram_wdata),
        .sram_wmask(sram_wmask),
        .sram_addr(temp_addr),

        //output to reg
        .reg_wen(reg_wen),
        .reg_ren(reg_ren),
        .reg_addr(reg_addr),
        .reg_wdata(reg_wdata)
    );

    DATA_CHAIN_PACKET PE_status_core;
    wire [95:0] PE_config;
    
    cs_reg cs_reg(
        //input
        .clk(clk),
        .rst_n(rst_n),
        .reg_wen(reg_wen),
        .reg_ren(reg_ren),
        .addr(reg_addr),
        .reg_wdata(reg_wdata),
        .PE_status_core(PE_status_core),
        //output
        .start(start),
        .PE_config(PE_config),
        .reg_ready(reg_ready),
        .reg_rdata(reg_rdata)
    );



    DATA_CHAIN_PACKET packet_internal;
    wire clear_internal;

`ifdef FPGA_CONFIG_ILA
    assign debug_is_scan = is_scan;
    assign debug_clear = clear_internal;
    assign debug_config = PE_config;
    assign debug_chain_out = packet_internal;
    assign debug_status = PE_status_core;
`endif

    wire writeback_internal;


    wire controller_memory_read_req;
    wire [8:0] PE_read_addr;
    wire controller_memory_write_req;
    wire [8:0] PE_write_addr;
    wire controller_pe_read_req;

    assign sramA_read   =   controller_memory_read_req  |   scan_chain_sramA_read_req;
    assign sramB_read   =   controller_memory_read_req  |   scan_chain_sramB_read_req;
    assign sramC_write  =   controller_memory_write_req |   scan_chain_sramC_write_req;




    assign sramA_addr   =   temp_addr   |   (controller_memory_read_req     ?   PE_read_addr    :   '0);
    assign sramB_addr   =   temp_addr   |   (controller_memory_read_req     ?   PE_read_addr    :   '0);
    assign sramC_addr   =   temp_addr   |   (controller_memory_write_req    ?   PE_write_addr   :   '0);



    pe_array pe_array (
            // Inputs 
            .clk(clk),
            .clear(clear_internal),    
            .start(start),
            .writeback(writeback_internal),
            .is_scan(is_scan),                       // Shared by all PEs
            .packet_in(PE_config),            // Assume snaking from side to side
            .A_packed(controller_pe_read_req ? sramA_rdata : '0),   // Left inputs
            .B_packed(controller_pe_read_req ? sramB_rdata : '0),   // Top inputs
            // Outputs
            .packet_out(packet_internal),          // for N = odd this will be on the bottom right
            .result_packed(PE_sramC_wdata)  // Assume bottom row gets result put into one packet word for memory
        );


    assign PE_read_addr     =   PE_status_core.CONTROLLER_PACKET.read_address;
    assign PE_write_addr    =   PE_status_core.CONTROLLER_PACKET.write_address;

    controller controller(
        // Inputs
        .clk(clk), 
        .resetn(rst_n), 
        .is_scan(is_scan),
        .start(start),
        .packet_in(packet_internal),
        // Outputs
        .clear(clear_internal),
        .writeback(writeback_internal), 
        .packet_out(PE_status_core),
        .memory_read_request(controller_memory_read_req),
        .memory_write_request(controller_memory_write_req),
        .pe_read_request(controller_pe_read_req)
    );

endmodule



