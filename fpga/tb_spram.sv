`timescale 1ns/1ps
module tb_spram;
    logic clk = 0;
    always #5 clk = ~clk;
    logic rst_n = 1, wen = 0, ren = 0;
    logic [8:0] addr = 0;
    logic [63:0] wdata = 0, wmask = 0;
    wire [63:0] rdata;
    wire ready;
    spram dut (.*);

    task automatic write_word(input logic [8:0] a,
                              input logic [63:0] d, m);
        @(negedge clk); #1;
        addr = a; wdata = d; wmask = m; wen = 1; ren = 0;
        @(posedge clk); #1;
        wen = 0;
    endtask

    task automatic read_check(input logic [8:0] a,
                              input logic [63:0] expected);
        @(negedge clk); #1;
        addr = a; ren = 1; wen = 0;
        @(posedge clk); #1;
        if (rdata !== expected) $fatal(1, "Read mismatch at %0d", a);
        @(negedge clk); #1;
        if (ready !== 0) $fatal(1, "Ready asserted early");
        ren = 0;
        @(negedge clk); #1;
        if (ready !== 1) $fatal(1, "Missing delayed ready");
        @(negedge clk); #1;
        if (ready !== 0) $fatal(1, "Ready did not clear");
        if (rdata !== expected) $fatal(1, "Idle output did not hold");
    endtask

    initial begin
        #1; rst_n = 0;
        #1;
        if (ready !== 0) $fatal(1, "Reset did not clear ready");
        #1; rst_n = 1;
        write_word(0, 64'h1122334455667788, '1);
        write_word(343, 64'hfedcba9876543210, '1);
        write_word(0, 64'haabbccdd00000000, 64'hffffffff00000000);
        write_word(0, 64'h00000000deadbeef, 64'h00000000ffffffff);
        read_check(0, 64'haabbccdddeadbeef);
        write_word(0, '0, '0);
        read_check(0, 64'haabbccdddeadbeef);
        write_word(0, '0, 64'h1);
        read_check(0, 64'haabbccdddeadbeee);
        read_check(343, 64'hfedcba9876543210);
        // Reset acknowledges no read, but does not erase BRAM contents.
        rst_n = 0; #1;
        if (ready !== 0) $fatal(1, "Reset did not clear ready");
        rst_n = 1;
        read_check(0, 64'haabbccdddeadbeee);
        $display("PASS: BRAM wrapper masked writes, reads, ready, and retention");
        $finish;
    end
    initial begin
        #10000;
        $fatal(1, "Timeout");
    end
endmodule
