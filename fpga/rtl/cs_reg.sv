`include "sys_defs.svh"

// control and status registers
module cs_reg (
    input             clk,
    input             rst_n,
    input             reg_wen,
    input             reg_ren,
    input      [2:0]  addr,
    input      [31:0] reg_wdata,

    // control registers (read only for core)
    output     reg start,
    output     reg [95:0] PE_config,

    // status register (read only for scan chain)
    input      DATA_CHAIN_PACKET PE_status_core,

    // Handshake bit for read 
    output     reg        reg_ready,
    output     reg [31:0] reg_rdata
);
    DATA_CHAIN_PACKET PE_status;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start       <= 0;
            PE_config   <= 96'h0;
            reg_ready   <= 0;
            reg_rdata   <= 32'h0;
            end 
        else begin
            if (reg_wen) begin
                reg_ready   <= 0;
                if (addr[2:0] == 3'b000)begin
                    PE_config[31:0] <= reg_wdata;
                end
                else if (addr[2:0] == 3'b001)begin
                    PE_config[63:32] <= reg_wdata;
                end
                else if (addr[2:0] == 3'b010)begin
                    PE_config[95:64] <= reg_wdata;
                end
                else if (addr[2:0] == 3'b011)begin
                    start <= reg_wdata[0];
                end
            end
            else if(reg_ren) begin
                if (addr[2:0] == 3'b000)begin
                    reg_rdata <= PE_config[31:0];
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b001)begin
                    reg_rdata <= PE_config[63:32];
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b010)begin
                    reg_rdata <= PE_config[95:64];
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b011)begin
                    reg_rdata <= {31'b0, start};
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b100)begin
                    reg_rdata <= PE_status[31:0];
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b101)begin
                    reg_rdata <= PE_status[63:32];
                    reg_ready <= 1;
                end
                else if (addr[2:0] == 3'b110)begin
                    reg_rdata <= PE_status[95:64];
                    reg_ready <= 1;
                end
                else begin
                    reg_ready <= 0;
                end
            end
            else begin
                reg_ready   <= 0;
            end
        end
    end

    // Status capture has no asynchronous reset.
    always @(posedge clk) begin
        if (rst_n) PE_status <= PE_status_core;
    end

endmodule



/* ==================================scratchpad verison
// control and status registers
module cs_reg (
    input             clk,
    input             rst_n,
    input             reg_wen,
    input             reg_ren,
    input      [2:0]  addr,

    // control registers
    input      [31:0] cr_wdata,
    output     reg start,
    output     reg [63:0] write_buffers,

    // status register (read only for scan chain)
    input      [95:0] sr_wdata_core,

    // Handshake bit for read 
    output     reg        reg_ready,
    output     reg [31:0] cr_sr_rdata
);

    reg [95:0] sr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start         <= 0;
            write_buffers  <= 64'h0;
            sr         <= 96'h0;
            cr_sr_rdata   <= 32'h0;
            reg_ready   <= 0;
            end 
        else begin
                if (reg_wen) 
                    begin
                    if (addr[2:1] == 2'b10)
                        begin
                        write_buffers[63:32] <= cr_wdata;
                        reg_ready <= 0;
                        end
                    else if (addr[2:1] == 2'b11)
                        begin
                        write_buffers[31:0] <= cr_wdata;
                        reg_ready <= 0;
                        end
                    else if (addr[2:0] == 3'b000)
                        begin
                        start <= cr_wdata[0];
                        reg_ready <= 0;
                        end
                    end 
                else begin 
                     if (reg_ren) 
                        begin
                        if (addr[2:1] == 2'b10) //4 leading 1s: read bufA or bufB
                            begin
                            cr_sr_rdata <= write_buffers[63:32];
                            reg_ready  <= 1;
                            end
                        else if (addr[2:1] == 2'b11)
                            begin
                            cr_sr_rdata <= write_buffers[31:0];
                            reg_ready  <= 1;
                            end
                        else if (addr[2:0] == 3'b000)//3 leading 1 and a 0: 00 read control reg
                            begin
                            cr_sr_rdata <= {31'b0, start};
                            reg_ready  <= 1;
                            end
                        else if (addr[2:0] == 3'b001) //3 leading 1 and a 0: 01 read satus reg 1
                            begin
                            cr_sr_rdata <= sr[31:0];
                            reg_ready  <= 1;
                            end
                        else if (addr[2:0] == 3'b010)  //3 leading 1 and a 0: 01 read satus reg 2
                            begin
                            cr_sr_rdata <= sr[63:32];
                            reg_ready  <= 1;
                            end
                        else if (addr[2:0] == 3'b011)  //3 leading 1 and a 0: 01 read satus reg 3
                            begin
                            cr_sr_rdata <= sr[95:64];
                            reg_ready  <= 1;
                            end
                        end 
                     else begin
                          cr_sr_rdata <= 0;
                          reg_ready  <= 0;
                     end
                end
                sr <= sr_wdata_core;
            end
    end

endmodule
*/