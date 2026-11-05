module group_scan_mem_reg_if(
    // Input signals
    input clk,
    input rst_n,
   
    // Inputs & outputs to the group_mux
    input static_wen_group_mux,
    input static_ren_group_mux,
    input [13:0] static_addr_group_mux,
    input [31:0] static_wdata_group_mux,
    output reg [31:0] static_rdata_group_mux,
    output reg  static_ready_group_mux,
    input scan_id_group_mux,

    // To SRAM
    output reg sramA_ren,
    output reg sramA_wen,
    output reg sramB_ren,
    output reg sramB_wen,
    output reg sramC_ren,
    output reg sramC_wen,
    output reg [63:0] sram_wdata,
    output reg [63:0] sram_wmask,
    output reg [8:0] sram_addr,
    input [63:0] sram_rdata,
    input sram_ready,
    
    output reg reg_wen,
    output reg reg_ren,
    output reg [2:0] reg_addr,
    output reg [31:0] reg_wdata,
    input reg_ready,
    input [31:0] reg_rdata
);

    // mem_reg_mux
    reg   scan_wen;
    reg   scan_ren;
    reg [13:0]  scan_addr;
    reg [31:0]  scan_wdata;
    reg [31:0]  scan_rdata;
    reg         scan_ready;

    // syn and pulse generator
    reg id_valid;

    // instiate rwctr 
    rwctr rwctr_inst(
        .clk(clk),                   // Connect clock
        .rst_n(rst_n),               // Connect reset
        .id_valid(id_valid),       // Connect scan_id from top level
        .static_wen(static_wen_group_mux), // Connect static_wen from top level
        .static_ren(static_ren_group_mux), // Connect static_ren from top level
        .static_addr(static_addr_group_mux[13:0]), // Connect static_addr from top level
        .static_wdata(static_wdata_group_mux), // Connect static_wdata from top levelS
        .static_ready(static_ready_group_mux), // Connect static_ready to top level
        .static_rdata(static_rdata_group_mux), // Connect static_rdata to top level
        .scan_wen(scan_wen),     // Connect scan_wen to top level
        .scan_ren(scan_ren),     // Connect scan_ren to top level
        .scan_addr(scan_addr),   // Connect scan_addr to top level
        .scan_wdata(scan_wdata), // Connect scan_wdata to top level
        .scan_rdata(scan_rdata), // Connect static_rdata to top level
        .scan_ready(scan_ready)  // Connect static_ready to top level
    );

   // instiate mem_reg_mux
   mem_reg_mux mem_reg_mux_inst (
        .scan_ren(scan_ren),    // Connect scan_ren from top level
        .scan_wen(scan_wen),    // Connect scan_wen from top level
        .scan_addr(scan_addr),  // Connect scan_addr from top level
        .scan_wdata(scan_wdata),// Connect scan_wdata from top level
        .scan_rdata(scan_rdata),// Connect scan_rdata to top level
        .scan_ready(scan_ready),// Connect scan_ready to top level
        .sramA_ren(sramA_ren),    // Connect sram_ren to top level
        .sramA_wen(sramA_wen),    // Connect sram_wen to top level
        .sramB_ren(sramB_ren),    // Connect sram_wen to top level
        .sramB_wen(sramB_wen),    // Connect sram_wen to top level
        .sramC_ren(sramC_ren),    // Connect sram_wen to top level
        .sramC_wen(sramC_wen),    // Connect sram_wen to top level
        .sram_wdata(sram_wdata),// Connect sram_wdata to top level
        .sram_wmask(sram_wmask),
        .sram_addr(sram_addr),
        .sram_rdata(sram_rdata),
        .sram_ready(sram_ready),
        .reg_wen(reg_wen),      // Connect reg_wen to top level
        .reg_ren(reg_ren),      // Connect reg_ren to top level
        .reg_addr(reg_addr),
        .reg_wdata(reg_wdata),    // Connect cr_wdata to top level
        .reg_ready(reg_ready),
        .reg_rdata(reg_rdata)    // Connect cr_rdata from top level
    );

    syn_pulse_gen syn_pulse_gen_inst(
        .clk(clk),                   // Connect clock
        .rst_n(rst_n),               // Connect reset
        .scan_id(scan_id_group_mux),  // Connect scan_id from top level
        .id_valid(id_valid)          // Connect id_valid from top level
    );

endmodule 




