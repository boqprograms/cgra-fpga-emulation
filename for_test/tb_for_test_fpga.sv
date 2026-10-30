`timescale 1ns/1ps
`include "sys_defs.svh"

// Adapted from for_test/tb_for_test.sv; retains its scan tasks and file format.
module tb_for_test_fpga;
    localparam integer SCAN_CHAIN_LENGTH = 87;
    localparam integer SCAN_STEP = 250;
    logic clk_in1_p = 0;
    wire clk_in1_n = ~clk_in1_p;
    always #1.666667 clk_in1_p = ~clk_in1_p;
    logic rst_n = 0, is_scan_pin = 0, scan_id = 0;
    logic scan_phi = 0, scan_phi_bar = 0, scan_data_in = 0;
    logic scan_load_chip = 0, scan_load_chain = 0;
    wire scan_data_out;
    fpga_top dut (.*);
    wire clk_i = dut.clk_core;

    string data_dir, expected_path, output_path, filename;
    integer input_fd, output_fd, expected_fd;
    integer config_words, packets, words_a, words_b, words_c;
    integer expected_count, mismatches = 0;
    logic [31:0] word_value, upper_half;
    logic [63:0] observed, expected_words [0:`MEMORY_SIZE-1];
    logic got_word, done_seen;
    DATA_CHAIN_PACKET status_packet;
    integer phase = 0;

   reg [1-1:0] static_wen;
   reg [1-1:0] static_wen_read;
   initial static_wen      = 1'd0;
   initial static_wen_read = 1'd0;
   reg [1-1:0] static_ren;
   reg [1-1:0] static_ren_read;
   initial static_ren      = 1'd0;
   initial static_ren_read = 1'd0;
   reg [20-1:0] static_addr;
   reg [20-1:0] static_addr_read;
   initial static_addr      = 20'd0;
   initial static_addr_read = 20'd0;
   reg [32-1:0] static_wdata;
   reg [32-1:0] static_wdata_read;
   initial static_wdata      = 32'd0;
   initial static_wdata_read = 32'd0;
   reg [32-1:0] static_rdata;
   reg [32-1:0] static_rdata_read;
   initial static_rdata      = 32'd0;
   initial static_rdata_read = 32'd0;
   reg [1-1:0] static_ready;
   reg [1-1:0] static_ready_read;
   initial static_ready      = 1'd0;
   initial static_ready_read = 1'd0;
   // Scan chain tasks
   
   task load_chip;
      begin
         #SCAN_STEP scan_load_chip = 1;
         #SCAN_STEP scan_load_chip = 0;
         #SCAN_STEP;
         #SCAN_STEP;
         #SCAN_STEP;
      end
   endtask

   task load_chain;
      begin
         #SCAN_STEP scan_load_chain = 1;
         #SCAN_STEP scan_phi = 1;
         #SCAN_STEP scan_phi = 0;
         #SCAN_STEP scan_phi_bar = 1;
         #SCAN_STEP scan_phi_bar = 0;
         #SCAN_STEP scan_load_chain = 0;
         #SCAN_STEP;
         #SCAN_STEP;
         #SCAN_STEP;
         #SCAN_STEP;
      end
   endtask

   task rotate_chain;
      
      integer i;
      
      reg [SCAN_CHAIN_LENGTH-1:0] data_in;
      reg [SCAN_CHAIN_LENGTH-1:0] data_out;
      
      begin
         data_in[0:0] = static_wen;
         data_in[1:1] = static_ren;
         data_in[21:2] = static_addr;
         data_in[53:22] = static_wdata;
         data_in[85:54] = static_rdata;
         data_in[86:86] = static_ready;

         for (i = 0; i < SCAN_CHAIN_LENGTH; i=i+1) begin
            scan_data_in = data_in[0];
            data_out     = {scan_data_out, data_out[SCAN_CHAIN_LENGTH-1:1]};
            #SCAN_STEP scan_phi = 1;
            #SCAN_STEP scan_phi = 0;
            #SCAN_STEP scan_phi_bar = 1;
            #SCAN_STEP scan_phi_bar = 0;
            #SCAN_STEP data_in = data_in >> 1;
         end

         static_wen_read = data_out[0:0];
         static_ren_read = data_out[1:1];
         static_addr_read = data_out[21:2];
         static_wdata_read = data_out[53:22];
         static_rdata_read = data_out[85:54];
         static_ready_read = data_out[86:86];
      end
      
   endtask

   task write_stuff;
      input [19:0]   addr_in;
      input [31:0]  wdata_in;
      begin
         static_wen = 1;
         static_ren = 0;
         static_addr = addr_in;
         static_wdata = wdata_in;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         @(negedge clk_i)
         scan_id = ~scan_id;
      end 
   endtask
   
   logic dummy;

   task read_stuff;
      input [19:0]  addr_in; // modify
      begin
         static_wen = 0;
         static_ren = 1;
         static_addr = addr_in;
         static_wdata = 0;
         static_rdata = 0;
         static_ready = 0;
         rotate_chain();
         load_chip();
         repeat(4) begin
         @(negedge clk_i)
         dummy = 1;
         end
         scan_id = ~scan_id;
         repeat(20) begin
         @(negedge clk_i)
         dummy = 1;
         end
         load_chain();
         rotate_chain();
      end 
   endtask

 

    task automatic next_word(input integer fd, input bit binary_format,
                             output logic [31:0] data, output bit available);
        integer result;
        if (binary_format) result = $fscanf(fd, "%b", data);
        else result = $fscanf(fd, "%h", data);
        available = (result == 1);
        if (!available && !$feof(fd))
            $fatal(1, "Malformed input token in %s", filename);
        if (available && $isunknown(data))
            $fatal(1, "Unknown bits in input file %s", filename);
    endtask

    task automatic read_checked(input logic [19:0] address);
        read_stuff(address);
        if (static_ready_read !== 1'b1)
            $fatal(1, "Read acknowledgement missing at %h", address);
        if (static_addr_read !== address || static_ren_read !== 1'b1 || static_wen_read !== 1'b0)
            $fatal(1, "Scan control readback mismatch at %h", address);
    endtask

    task automatic load_memory(input string basename, input integer bank,
                               output integer word_count);
        logic [31:0] hi_word, low_word;
        bit available;
        filename = {data_dir, "/", basename};
        input_fd = $fopen(filename, "r");
        if (!input_fd) $fatal(1, "Cannot open %s", filename);
        word_count = 0;
        next_word(input_fd, 0, hi_word, available);
        while (available) begin
            if (word_count >= `MEMORY_SIZE)
                $fatal(1, "Too many memory words in %s", filename);
            next_word(input_fd, 0, low_word, available);
            if (!available) $fatal(1, "Missing lower half of memory word in %s", filename);
            write_stuff((bank << 11) | (word_count << 2) | 1, hi_word);
            write_stuff((bank << 11) | (word_count << 2), low_word);
            word_count++;
            next_word(input_fd, 0, hi_word, available);
        end
        $fclose(input_fd);
        if (!word_count) $fatal(1, "Empty input file %s", filename);
        $display("Loaded %0d memory words from %s", word_count, filename);
    endtask

    initial begin
        if (`N != 4 || `SIZE != 16 || $bits(DATA_CHAIN_PACKET) != 96)
            $fatal(1, "File format expects a 4x4 FP16 array and 96-bit packets");
        if (!$value$plusargs("DATA_DIR=%s", data_dir)) data_dir = "for_test";
        if (!$value$plusargs("OUTPUT=%s", output_path)) output_path = "scan_read_out.txt";
        expected_path = "";
        if ($value$plusargs("EXPECTED=%s", expected_path)) begin
            filename = expected_path;
            expected_fd = $fopen(expected_path, "r");
            if (!expected_fd) $fatal(1, "Cannot open expected results %s", expected_path);
            expected_count = 0;
            begin
                integer result;
                logic [63:0] expected_word;
                result = $fscanf(expected_fd, "%h", expected_word);
                while (result == 1) begin
                    if (expected_count >= `MEMORY_SIZE || $isunknown(expected_word))
                        $fatal(1, "Invalid expected result file");
                    expected_words[expected_count] = expected_word;
                    expected_count++;
                    result = $fscanf(expected_fd, "%h", expected_word);
                end
                if (!$feof(expected_fd) || expected_count == 0)
                    $fatal(1, "Malformed or empty expected result file");
            end
            $fclose(expected_fd);
        end else expected_count = 0;

        phase = 1;
        #100; rst_n = 1;
        wait (dut.core_rst_n === 1'b1);
        repeat (10) @(negedge clk_i);
        write_stuff(20'h02c00, 0);

        phase = 2;
        filename = {data_dir, "/datapath_goldenbrick.in"};
        input_fd = $fopen(filename, "r");
        if (!input_fd) $fatal(1, "Cannot open %s", filename);
        config_words = 0;
        packets = 0;
        next_word(input_fd, 1, word_value, got_word);
        while (got_word) begin
            case (config_words % 3)
                0: write_stuff(20'h02800, word_value);
                1: write_stuff(20'h02400, word_value);
                2: begin
                    write_stuff(20'h02000, word_value);
                    @(negedge clk_i); is_scan_pin = 1;
                    repeat (3) @(negedge clk_i);
                    is_scan_pin = 0;
                    repeat (3) @(negedge clk_i);
                    packets++;
                end
            endcase
            config_words++;
            next_word(input_fd, 1, word_value, got_word);
        end
        $fclose(input_fd);
        if (config_words % 3 != 0 || packets != `N*`N+1)
            $fatal(1, "Expected 17 complete configuration packets, got %0d words / %0d packets", config_words, packets);
        $display("Loaded %0d configuration packets through the original scan tasks", packets);

        phase = 3;
        load_memory("sram_a.hex", 0, words_a);
        load_memory("sram_b.hex", 1, words_b);
        load_memory("sram_c.hex", 2, words_c);

        phase = 4;
        write_stuff(20'h02c00, 1);
        done_seen = 0;
        for (int attempt = 0; attempt < 16; attempt++) begin
            read_checked(20'h03800);
            status_packet = '0;
            status_packet[95:64] = static_rdata_read;
            if (status_packet.CONTROLLER_PACKET.done === 1'b1) begin
                done_seen = 1;
                break;
            end
        end
        if (!done_seen) $fatal(1, "Controller completion was not observed");
        write_stuff(20'h02c00, 0);

        phase = 5;
        output_fd = $fopen(output_path, "w");
        if (!output_fd) $fatal(1, "Cannot write %s", output_path);
        for (int index = 0; index < `MEMORY_SIZE; index++) begin
            read_checked(20'h01000 | (index << 2) | 1);
            upper_half = static_rdata_read;
            read_checked(20'h01000 | (index << 2));
            observed = {upper_half, static_rdata_read};
            $fdisplay(output_fd, "%016h", observed);
            if (index < expected_count && observed !== expected_words[index]) begin
                mismatches++;
                $display("MISMATCH C[%0d]: got %h expected %h", index, observed, expected_words[index]);
            end
        end
        $fclose(output_fd);
        if (mismatches) $fatal(1, "%0d output mismatches", mismatches);
        phase = 6;
        if (expected_count)
            $display("PASS: original file-driven scan flow; %0d output words matched expected results", expected_count);
        else
            $display("CAPTURE COMPLETE: controller finished; output saved to %s. Numerical correctness NOT checked: supply +EXPECTED=<file>.", output_path);
        $finish;
    end

    initial begin
        #1000000000;
        $fatal(1, "Timeout in phase %0d", phase);
    end

endmodule
