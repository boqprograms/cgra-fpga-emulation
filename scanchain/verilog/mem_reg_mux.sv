// Mem and reg mux
// This module selects the interface between the SRAM and the control registers.
// If the MSB of scan_addr is 0, the SRAM is selected; if it is 1, the registers are selected.

module mem_reg_mux (
    // to scan_syn_ctr
    input  scan_ren,
    input  scan_wen,
    input  [13:0] scan_addr,
    input  [31:0] scan_wdata,
    output reg [31:0] scan_rdata,  
    output reg scan_ready,

    // to sram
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
    


    //to/from registers
    output reg reg_wen,
    output reg reg_ren,
    output reg [2:0] reg_addr,
    output reg [31:0] reg_wdata,
    input reg_ready,
    input [31:0] reg_rdata
);

    always @* begin
        scan_ready <= reg_ready | sram_ready;
        scan_rdata <= reg_ready ? reg_rdata : (sram_ready ? 
                                                                (scan_addr[1] ? 32'h0 : 
                                                                scan_addr[0] ? sram_rdata[63:32] : sram_rdata[31:0]) : 32'h0);
    end

    //write enable and read enable settings
    always @* begin


        reg_wen     =  scan_addr[13] ? scan_wen : 0;
        reg_ren     =  scan_addr[13] ? scan_ren : 0;

        sramA_wen   = (scan_addr[13:11] == 3'b000) ? scan_wen : 0;
        sramA_ren   = (scan_addr[13:11] == 3'b000) ? scan_ren : 0;

        sramB_wen   = (scan_addr[13:11] == 3'b001) ? scan_wen : 0;
        sramB_ren   = (scan_addr[13:11] == 3'b001) ? scan_ren : 0;

        sramC_wen   = (scan_addr[13:11] == 3'b010) ? scan_wen : 0;
        sramC_ren   = (scan_addr[13:11] == 3'b010) ? scan_ren : 0;
    end

    always @* begin
        reg_wdata    =  scan_addr[13]  ? scan_wdata[31:0] : 0;
        reg_addr     =  scan_addr[13]  ? scan_addr[12:10] : 0;
        sram_wdata   = !scan_addr[13]  ? (scan_addr[1] ? {64'b0} : (scan_addr[0] ? {scan_wdata, 32'b0} : {32'b0, scan_wdata})) : 0;
        sram_addr    = !scan_addr[13]  ? scan_addr[10:2]   : 0;
        sram_wmask   = ((!scan_addr[13]) & scan_wen)  ? (scan_addr[1] ? {64'b0} : (scan_addr[0] ? {32'hFFFFFFFF, 32'b0} : {32'b0, 32'hFFFFFFFF})) : 64'hFFFFFFFFFFFFFFFF;
    end

endmodule



