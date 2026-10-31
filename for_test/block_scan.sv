module block_scan (
    input wire clk,
    input wire rst_n,
    output reg static_wen,
    output reg static_ren,
    output reg [19:0] static_addr,
    output reg [31:0] static_wdata,
    input wire [31:0] static_rdata,
    input wire static_ready,
    input wire scan_phi,
    input wire scan_phi_bar,
    input wire scan_data_in,
    output wire scan_data_out,
    input wire scan_load_chip,
    input wire scan_load_chain
);
    // At 100 MHz, allow >=100 ns for each pin level, setup, and phase gap.
    // Hold data/load_chain around phi; wait after load_chip before toggling scan_id.
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [4:0] scan_meta;
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *) reg [4:0] scan_sync;
    reg phi_prev, phi_bar_prev, load_chip_prev;
    reg [86:0] scan_master, scan_slave;
    wire [86:0] scan_load = {static_ready, static_rdata, static_wdata,
                             static_addr, static_ren, static_wen};
    wire phi_rise = scan_sync[4] & ~phi_prev;
    wire phi_bar_rise = scan_sync[3] & ~phi_bar_prev;
    wire load_chip_rise = scan_sync[1] & ~load_chip_prev;

    // Only the first synchronizer stage sees the asynchronous scan pins.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_meta <= 0;
            scan_sync <= 0;
        end else begin
            scan_meta <= {scan_phi, scan_phi_bar, scan_data_in,
                          scan_load_chip, scan_load_chain};
            scan_sync <= scan_meta;
        end
    end

    // Preserve the two-phase scan sequence using core-clock enables.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            phi_prev <= 0;
            phi_bar_prev <= 0;
            load_chip_prev <= 0;
            scan_master <= 0;
            scan_slave <= 0;
            static_wen <= 0;
            static_ren <= 0;
            static_addr <= 0;
            static_wdata <= 0;
        end else begin
            phi_prev <= scan_sync[4];
            phi_bar_prev <= scan_sync[3];
            load_chip_prev <= scan_sync[1];
            if (phi_rise)
                scan_master <= scan_sync[0] ? scan_load :
                               {scan_sync[2], scan_slave[86:1]};
            if (phi_bar_rise)
                scan_slave <= scan_master;
            if (load_chip_rise) begin
                static_wen <= scan_slave[0];
                static_ren <= scan_slave[1];
                static_addr <= scan_slave[21:2];
                static_wdata <= scan_slave[53:22];
            end
        end
    end

    assign scan_data_out = scan_slave[0];
endmodule
