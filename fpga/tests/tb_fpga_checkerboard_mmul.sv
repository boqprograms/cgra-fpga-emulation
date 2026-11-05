`timescale 1ns/1ps
`include "sys_defs.svh"

module tb_fpga_checkerboard_mmul;
    logic clk_in1_p = 0;
    wire clk_in1_n = ~clk_in1_p;
    always #1.666667 clk_in1_p = ~clk_in1_p;

    logic rst_n = 0, is_scan_pin = 0, scan_id = 0;
    logic scan_phi = 0, scan_phi_bar = 0, scan_data_in = 0;
    logic scan_load_chip = 0, scan_load_chain = 0;
    wire scan_data_out;
    fpga_top dut (.*);

    localparam integer STEP = 250;
    localparam integer INPUT_WORDS = 2 * `N - 1;
    localparam integer INPUT_BASE = `MEMORY_SIZE - INPUT_WORDS;
    localparam integer OUTPUT_BASE = `MEMORY_SIZE - `N;
    localparam logic [63:0] SENTINEL = 64'hbad0bad0bad0bad0;
    logic [63:0] a_words [0:INPUT_WORDS-1];
    logic [63:0] b_words [0:INPUT_WORDS-1];
    logic [63:0] expected_words [0:3];
    logic [63:0] expected_word;
    logic [95:0] controller_config;
    logic [31:0] expected_status;
    logic [3:0] phase = 0;
    integer checked_words = 0;
    DATA_CHAIN_PACKET config_packet, status_packet;
    logic [31:0] value, hi;
    logic [63:0] result_word;
    logic completed;

    // Scan transport.
    task automatic shift_frame(input logic [86:0] tx,
                               output logic [86:0] rx);
        rx = '0;
        for (int bit_index = 0; bit_index < 87; bit_index++) begin
            scan_data_in = tx[bit_index];
            #STEP;
            rx[bit_index] = scan_data_out;
            scan_phi = 1; #STEP;
            scan_phi = 0; #STEP;
            scan_phi_bar = 1; #STEP;
            scan_phi_bar = 0;
        end
    endtask

    task automatic capture_frame(output logic [86:0] rx);
        scan_load_chain = 1; #STEP;
        scan_phi = 1; #STEP;
        scan_phi = 0; #STEP;
        scan_load_chain = 0; #STEP;
        scan_phi_bar = 1; #STEP;
        scan_phi_bar = 0; #STEP;
        shift_frame('0, rx);
    endtask

    task automatic transaction(input logic write_access,
                               input logic [19:0] address,
                               input logic [31:0] data,
                               output logic [31:0] response);
        logic [86:0] tx, rx, unused_rx;
        tx = '0;
        tx[0] = write_access;
        tx[1] = !write_access;
        tx[21:2] = address;
        tx[53:22] = data;
        shift_frame(tx, unused_rx);
        #STEP; scan_load_chip = 1;
        #STEP; scan_load_chip = 0;
        #STEP;
        scan_id = ~scan_id;
        #1000;
        response = '0;
        if (!write_access) begin
            capture_frame(rx);
            if (rx[53:0] !== tx[53:0])
                $fatal(1, "Scan frame mismatch at address %h", address);
            if (rx[86] !== 1'b1)
                $fatal(1, "Read acknowledgement missing at address %h", address);
            response = rx[85:54];
        end
    endtask

    task automatic write32(input logic [19:0] address,
                           input logic [31:0] data);
        logic [31:0] unused_response;
        transaction(1, address, data, unused_response);
    endtask

    task automatic read32(input logic [19:0] address,
                          output logic [31:0] data);
        transaction(0, address, '0, data);
    endtask

    function automatic logic [19:0] mem_address(input integer bank,
                                                input integer word_index,
                                                input integer upper_half);
        return (bank << 11) | (word_index << 2) | upper_half;
    endfunction

    task automatic write64(input integer bank, word_index,
                           input logic [63:0] data);
        write32(mem_address(bank, word_index, 1), data[63:32]);
        write32(mem_address(bank, word_index, 0), data[31:0]);
    endtask

    task automatic read64(input integer bank, word_index,
                          output logic [63:0] data);
        logic [31:0] low_half, high_half;
        read32(mem_address(bank, word_index, 1), high_half);
        read32(mem_address(bank, word_index, 0), low_half);
        data = {high_half, low_half};
    endtask

    task automatic load_packet(input DATA_CHAIN_PACKET packet);
        write32(20'h02800, packet[95:64]);
        write32(20'h02400, packet[63:32]);
        write32(20'h02000, packet[31:0]);
        @(negedge dut.clk_core); is_scan_pin = 1;
        repeat (3) @(negedge dut.clk_core);
        is_scan_pin = 0;
        repeat (3) @(negedge dut.clk_core);
    endtask

    initial begin
        if (`N != 4 || `SIZE != 16 || $bits(DATA_CHAIN_PACKET) != 96)
            $fatal(1, "Matrix multiply expects a 4x4 FP16 array and 96-bit packets");

        // Matrix inputs and expected results.
        a_words[0] = 64'h3c00000000000000;
        a_words[1] = 64'h4000400000000000;
        a_words[2] = 64'h3c003c003c000000;
        a_words[3] = 64'h4000400040004000;
        a_words[4] = 64'h00003c003c003c00;
        a_words[5] = 64'h0000000040004000;
        a_words[6] = 64'h0000000000003c00;
        b_words[0] = 64'h4200000000000000;
        b_words[1] = 64'h4400440000000000;
        b_words[2] = 64'h4200420042000000;
        b_words[3] = 64'h4400440044004400;
        b_words[4] = 64'h0000420042004200;
        b_words[5] = 64'h0000000044004400;
        b_words[6] = 64'h0000000000004200;
        expected_words[0] = 64'h4d004d804d004d80;
        expected_words[1] = 64'h4d804d004d804d00;
        expected_words[2] = 64'h4d004d804d004d80;
        expected_words[3] = 64'h4d804d004d804d00;

        phase = 1;
        #100; rst_n = 1;
        wait (dut.core_rst_n === 1'b1);
        repeat (10) @(negedge dut.clk_core);

        // Register checks.
        phase = 2;
        write32(20'h02c00, 0);
        write32(20'h02800, 0);
        write32(20'h02400, 0);
        write32(20'h02000, 0);
        read32(20'h02c00, value);
        if (value !== 0) $fatal(1, "Default start-register readback failed");
        for (int index = 0; index < 3; index++) begin
            read32(20'h02000 | (index << 10), value);
            if (value !== 0) $fatal(1, "Default config%0d readback failed", index);
        end

        // Memory loading.
        phase = 3;
        for (int index = 0; index < INPUT_WORDS; index++) begin
            write64(0, INPUT_BASE + index, a_words[index]);
            write64(1, INPUT_BASE + index, b_words[index]);
            $display("LOAD A[%0d]=%h B[%0d]=%h", INPUT_BASE+index, a_words[index], INPUT_BASE+index, b_words[index]);
        end
        for (int index = 0; index < `N; index++)
            write64(2, OUTPUT_BASE + index, SENTINEL);
        for (int index = 0; index < INPUT_WORDS; index++) begin
            read64(0, INPUT_BASE + index, result_word);
            if (result_word !== a_words[index])
                $fatal(1, "A[%0d] scan readback mismatch", INPUT_BASE+index);
            read64(1, INPUT_BASE + index, result_word);
            if (result_word !== b_words[index])
                $fatal(1, "B[%0d] scan readback mismatch", INPUT_BASE+index);
        end

        phase = 4;
        config_packet = '0;
        config_packet.CONTROLLER_PACKET.input_packet_type = `controller_packet_type;
        config_packet.CONTROLLER_PACKET.func_type = `MMUL_FUNC;
        config_packet.CONTROLLER_PACKET.state = `MMUL_START_STATE;
        config_packet.CONTROLLER_PACKET.read_address = INPUT_BASE;
        config_packet.CONTROLLER_PACKET.write_address = OUTPUT_BASE;
        controller_config = config_packet;
        load_packet(config_packet);

        config_packet = '0;
        config_packet.PE_PACKET.overwritten_packet_type = `controller_packet_type;
        config_packet.PE_PACKET.op = MAC;
        config_packet.PE_PACKET.a_dir = NORTH;
        config_packet.PE_PACKET.b_dir = NORTH;
        config_packet.PE_PACKET.use_original_values = 1;
        config_packet.PE_PACKET.use_immediate = 0;
        config_packet.PE_PACKET.immediate = 16'h4900;
        for (int pe_index = 0; pe_index < `N * `N; pe_index++)
            load_packet(config_packet);

        phase = 5;
        for (int index = 0; index < 3; index++) begin
            read32(20'h03000 | (index << 10), value);
            expected_status = controller_config[index*32 +: 32];
            if (value !== expected_status)
                $fatal(1, "Status%0d before start: got %h expected %h", index, value, expected_status);
        end

        phase = 6;
        $display("Starting checkerboard matrices: 4x4 FP16 matrix multiplication A*B");
        write32(20'h02c00, 1);
        completed = 0;
        repeat (2000) @(negedge dut.clk_core);
        for (int poll = 0; poll < 5; poll++) begin
            read32(20'h03800, hi);
            status_packet = '0;
            status_packet[95:64] = hi;
            $display("POLL %0d: status2=%h done=%b", poll+1, hi, status_packet.CONTROLLER_PACKET.done);
            if (status_packet.CONTROLLER_PACKET.done === 1'b1) begin
                completed = 1;
                break;
            end
        end
        if (!completed) $fatal(1, "Controller did not report completion through scan");
        write32(20'h02c00, 0);

        phase = 7;
        for (int index = 0; index < 4; index++) begin
            read64(2, OUTPUT_BASE + index, result_word);
            expected_word = expected_words[index];
            if (result_word !== expected_word)
                $fatal(1, "C[%0d], matrix row %0d: got %h expected %h", OUTPUT_BASE+index, 3-index, result_word, expected_word);
            checked_words++;
            $display("C[%0d], matrix row %0d = %h PASS", OUTPUT_BASE+index, 3-index, result_word);
        end
        phase = 8;
        $display("PASS: checkerboard matrices multiplied through FPGA scan (4 words, 16 FP16 dot products)");
        #100; rst_n = 0;
        $finish;
    end

    initial begin
        #50000000;
        $fatal(1, "Test timeout in phase %0d", phase);
    end
endmodule


