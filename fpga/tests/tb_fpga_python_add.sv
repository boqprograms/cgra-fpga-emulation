`timescale 1ns/1ps
`include "sys_defs.svh"

module tb_fpga_python_add;
    logic clk_in1_p = 0;
    wire clk_in1_n = ~clk_in1_p;
    always #1.666667 clk_in1_p = ~clk_in1_p;

    logic rst_n = 0, is_scan_pin = 0, scan_id = 0;
    logic scan_phi = 0, scan_phi_bar = 0, scan_data_in = 0;
    logic scan_load_chip = 0, scan_load_chain = 0;
    wire scan_data_out;
    fpga_top dut (.*);

    localparam integer STEP = 250;
    localparam integer BASE = 0;
    localparam logic [63:0] SENTINEL = 64'hbad0bad0bad0bad0;
    logic [63:0] a_words [0:3];
    logic [63:0] b_words [0:3];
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

    // Serial scan transport, LSB first with nonoverlapping phases.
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
        // Configuration is sampled only on the generated core clock.
        @(negedge dut.clk_core); is_scan_pin = 1;
        repeat (3) @(negedge dut.clk_core);
        is_scan_pin = 0;
        repeat (3) @(negedge dut.clk_core);
    endtask

    initial begin
        if (`N != 4 || `SIZE != 16 || $bits(DATA_CHAIN_PACKET) != 96)
            $fatal(1, "Python workload expects a 4x4 FP16 array and 96-bit packets");

        // Exact FP16 words from the supplied cgra_basic_test.py matrices.
        a_words[0] = 64'h440048004a004c00;
        a_words[1] = 64'h4200470049804b80;
        a_words[2] = 64'h4000460049004b00;
        a_words[3] = 64'h3c00450048804a80;
        b_words[0] = 64'h34003a0056405a40;
        b_words[1] = 64'hbc00c000c200c400;
        b_words[2] = 64'h5100524053805460;
        b_words[3] = 64'h380049004d004f80;
        expected_words[0] = 64'h4aa04b6057305ac0;
        expected_words[1] = 64'h4800480048004800;
        expected_words[2] = 64'h51a05300543054e0;
        expected_words[3] = 64'h3e004a004dc05040;

        phase = 1;
        #100; rst_n = 1;
        wait (dut.core_rst_n === 1'b1);
        repeat (10) @(negedge dut.clk_core);

        // Reset/default-register checks from the Python test.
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

        // A uses reversed columns; B uses reversed rows, as in the script.
        phase = 3;
        for (int index = 0; index < 4; index++) begin
            write64(0, BASE + index, a_words[index]);
            write64(1, BASE + index, b_words[index]);
            write64(2, BASE + index, SENTINEL);
            $display("LOAD A[%0d]=%h B[%0d]=%h", index, a_words[index], index, b_words[index]);
        end

        phase = 4;
        config_packet = '0;
        config_packet.CONTROLLER_PACKET.input_packet_type = `controller_packet_type;
        config_packet.CONTROLLER_PACKET.func_type = `ELEMENT_FUNC;
        config_packet.CONTROLLER_PACKET.state = `ELEM_START_STATE;
        config_packet.CONTROLLER_PACKET.read_address = BASE;
        config_packet.CONTROLLER_PACKET.write_address = BASE;
        controller_config = config_packet;
        load_packet(config_packet);

        config_packet = '0;
        config_packet.PE_PACKET.overwritten_packet_type = `controller_packet_type;
        config_packet.PE_PACKET.op = ADD;
        config_packet.PE_PACKET.a_dir = NORTH;
        config_packet.PE_PACKET.b_dir = NORTH;
        config_packet.PE_PACKET.use_original_values = 1;
        config_packet.PE_PACKET.use_immediate = 0;
        config_packet.PE_PACKET.immediate = 16'h4900; // FP16 10.0, unused by ADD here.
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
        $display("Starting supplied Python workload: 4x4 FP16 elementwise A+B");
        write32(20'h02c00, 1);
        completed = 0;
        // Like the Python test, allow a run interval before polling done.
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
            read64(2, BASE + index, result_word);
            expected_word = expected_words[index];
            if (result_word !== expected_word)
                $fatal(1, "C[%0d], matrix row %0d: got %h expected %h", index, 3-index, result_word, expected_word);
            checked_words++;
            $display("C[%0d], matrix row %0d = %h PASS", index, 3-index, result_word);
        end
        phase = 8;
        $display("PASS: supplied Python matrix-add workload through FPGA scan (4 words, 16 distinct positions)");
        #100; rst_n = 0;
        $finish;
    end

    initial begin
        #50000000;
        $fatal(1, "Test timeout in phase %0d", phase);
    end
endmodule

