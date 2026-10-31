`timescale 1ns/1ps
module tb_scan_core;
    reg clk = 0;
    always #5 clk = ~clk;
    reg rst_n = 0;
    reg scan_phi = 0, scan_phi_bar = 0, scan_data_in = 0;
    reg scan_load_chip = 0, scan_load_chain = 0;
    wire scan_data_out, static_wen, static_ren;
    wire [19:0] static_addr;
    wire [31:0] static_wdata;
    reg [31:0] static_rdata = 0;
    reg static_ready = 0;
    reg [86:0] tx, rx, expected;
    integer checked_frames = 0;
    integer trial;
    block_scan dut (.*);

    // Vary pin phase and spacing independently of the 10 ns core period.
    task automatic settle;
        integer delay_ns;
        begin
            delay_ns = $urandom_range(100, 249);
            #(delay_ns);
        end
    endtask

    task automatic shift_frame(input [86:0] frame, output reg [86:0] received);
        integer i;
        begin
            received = 0;
            for (i = 0; i < 87; i = i + 1) begin
                scan_data_in = frame[i]; settle;
                received[i] = scan_data_out;
                scan_phi = 1; settle;
                scan_phi = 0; settle;
                scan_phi_bar = 1; settle;
                scan_phi_bar = 0; settle;
            end
        end
    endtask

    initial begin
        #21;
        rst_n = 1;
        settle;
        if ({static_wdata, static_addr, static_ren, static_wen} !== 54'b0 ||
            scan_data_out !== 0) $fatal(1, "Reset did not clear scan state");
        for (trial = 0; trial < 12; trial = trial + 1) begin
            tx = {$urandom, $urandom, $urandom};
            shift_frame(tx, rx);
            scan_load_chip = 1; settle;
            scan_load_chip = 0; settle;
            if ({static_wdata, static_addr, static_ren, static_wen} !== tx[53:0])
                $fatal(1, "Request load mismatch in trial %0d", trial);
            static_rdata = $urandom;
            static_ready = trial[0];
            expected = {static_ready, static_rdata, tx[53:0]};
            settle;
            scan_load_chain = 1; settle;
            scan_phi = 1; settle;
            scan_phi = 0; settle;
            // Exercise both capture sequences used by the full-system tests.
            if (trial[0]) begin scan_load_chain = 0; settle; end
            scan_phi_bar = 1; settle;
            scan_phi_bar = 0; settle;
            scan_load_chain = 0; settle;
            shift_frame(87'b0, rx);
            if (rx !== expected) $fatal(1, "Response capture mismatch in trial %0d", trial);
            if ({static_wdata, static_addr, static_ren, static_wen} !== tx[53:0])
                $fatal(1, "Shifting changed the loaded request");
            checked_frames = checked_frames + 1;
        end
        #3; rst_n = 0; #1;
        if ({static_wdata, static_addr, static_ren, static_wen} !== 54'b0 ||
            scan_data_out !== 0) $fatal(1, "Reset did not clear loaded state");
        $display("PASS: core-clock scan, 12 request/response frames with varied timing and both capture sequences");
        $finish;
    end
    initial begin
        #5000000;
        $fatal(1, "Scan test timeout");
    end
endmodule
