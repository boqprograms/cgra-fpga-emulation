`timescale 1ns/1ps
`include "sys_defs.svh"

module tb_fpga_scan;
    logic clk_in1_p = 0;
    wire clk_in1_n = ~clk_in1_p;
    always #1.666667 clk_in1_p = ~clk_in1_p;

    logic rst_n = 0, is_scan_pin = 0, scan_id = 0;
    logic scan_phi = 0, scan_phi_bar = 0, scan_data_in = 0;
    logic scan_load_chip = 0, scan_load_chain = 0;
    wire scan_data_out;
    fpga_top dut (.*);

    localparam integer STEP = 250;
    localparam integer BASE = `MEMORY_SIZE - `N;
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
        scan_phi_bar = 1; #STEP;
        scan_phi_bar = 0;
        scan_load_chain = 0; #STEP;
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
        write32(mem_address(bank, word_index, 0), data[31:0]);
        write32(mem_address(bank, word_index, 1), data[63:32]);
    endtask

    task automatic read64(input integer bank, word_index,
                          output logic [63:0] data);
        logic [31:0] low_half, high_half;
        read32(mem_address(bank, word_index, 0), low_half);
        read32(mem_address(bank, word_index, 1), high_half);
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
            $fatal(1, "This test expects a 4x4 FP16 array and 96-bit packets");
        phase = 1;
        #100; rst_n = 1;
        wait (dut.core_rst_n === 1'b1);
        repeat (10) @(negedge dut.clk_core);
        write32(20'h02c00, 0);

        phase = 2;
        // Controller enters first, followed by the sixteen PE packets.
        config_packet = '0;
        config_packet.CONTROLLER_PACKET.input_packet_type = `controller_packet_type;
        config_packet.CONTROLLER_PACKET.func_type = `ELEMENT_FUNC;
        config_packet.CONTROLLER_PACKET.state = `ELEM_START_STATE;
        config_packet.CONTROLLER_PACKET.read_address = BASE;
        config_packet.CONTROLLER_PACKET.write_address = BASE;
        load_packet(config_packet);

        config_packet = '0;
        config_packet.PE_PACKET.overwritten_packet_type = `controller_packet_type;
        config_packet.PE_PACKET.op = ADD;
        config_packet.PE_PACKET.use_original_values = 1;
        for (int pe_index = 0; pe_index < `N * `N; pe_index++)
            load_packet(config_packet);
        read32(20'h02800, value);
        if (value !== config_packet[95:64])
            $fatal(1, "Configuration register readback mismatch");

        phase = 3;
        // One final matrix block: A=1, B=2, expected elementwise sum=3.
        for (int row = 0; row < `N; row++) begin
            write64(0, BASE + row, 64'h3c003c003c003c00);
            write64(1, BASE + row, 64'h4000400040004000);
            write64(2, BASE + row, 64'hbc00bc00bc00bc00);
        end
        read64(0, BASE, result_word);
        if (result_word !== 64'h3c003c003c003c00)
            $fatal(1, "SRAM A scan readback mismatch");
        read64(1, BASE, result_word);
        if (result_word !== 64'h4000400040004000)
            $fatal(1, "SRAM B scan readback mismatch");
        read64(2, BASE, result_word);
        if (result_word !== 64'hbc00bc00bc00bc00)
            $fatal(1, "SRAM C initialization mismatch");

        phase = 4;
        $display("Starting 4x4 FP16 elementwise addition through scan");
        write32(20'h02c00, 1);
        completed = 0;
        for (int poll = 0; poll < 8; poll++) begin
            read32(20'h03800, hi);
            status_packet = '0;
            status_packet[95:64] = hi;
            if (status_packet.CONTROLLER_PACKET.done === 1'b1) begin
                completed = 1;
                break;
            end
        end
        if (!completed) $fatal(1, "Controller did not report completion through scan");
        write32(20'h02c00, 0);

        phase = 5;
        for (int row = 0; row < `N; row++) begin
            read64(2, BASE + row, result_word);
            if (result_word !== 64'h4200420042004200)
                $fatal(1, "C[%0d]: got %h expected 4200420042004200", BASE + row, result_word);
            checked_words++;
            $display("C[%0d] = %h PASS", BASE + row, result_word);
        end
        phase = 6;
        $display("PASS: full FPGA scan configuration, memory load, FP16 addition, completion, and result readback (%0d words)", checked_words);
        $finish;
    end

    initial begin
        #50000000;
        $fatal(1, "Test timeout in phase %0d", phase);
    end
endmodule

