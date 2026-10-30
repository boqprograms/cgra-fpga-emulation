`timescale 1ns/1ps
module tb_fp16;
    logic clk = 0;
    always #5 clk = ~clk;
    logic [15:0] a = 0, b = 0, c = 0;
    logic [7:0] operation = 0;
    wire [15:0] add_result, mult_result, fma_result;
    wire add_valid, mult_valid, fma_valid;

    // FPGA arithmetic units.
    fp16_addsub u_addsub (
        .aclk(clk),
        .s_axis_a_tvalid(1'b1), .s_axis_a_tdata(a),
        .s_axis_b_tvalid(1'b1), .s_axis_b_tdata(b),
        .s_axis_operation_tvalid(1'b1),
        .s_axis_operation_tdata(operation),
        .m_axis_result_tvalid(add_valid),
        .m_axis_result_tdata(add_result)
    );
    fp16_mult u_mult (
        .aclk(clk),
        .s_axis_a_tvalid(1'b1), .s_axis_a_tdata(a),
        .s_axis_b_tvalid(1'b1), .s_axis_b_tdata(b),
        .m_axis_result_tvalid(mult_valid),
        .m_axis_result_tdata(mult_result)
    );
    fp16_fma u_fma (
        .aclk(clk),
        .s_axis_a_tvalid(1'b1), .s_axis_a_tdata(a),
        .s_axis_b_tvalid(1'b1), .s_axis_b_tdata(b),
        .s_axis_c_tvalid(1'b1), .s_axis_c_tdata(c),
        .m_axis_result_tvalid(fma_valid),
        .m_axis_result_tdata(fma_result)
    );

    task automatic check_case(
        input logic [15:0] av, bv, cv,
        input logic subtract,
        input logic [15:0] expected_add, expected_mult, expected_fma
    );
        @(negedge clk);
        a = av; b = bv; c = cv;
        operation = {7'b0, subtract};
        // Check before the next clock edge: these IPs must have zero latency.
        #2;
        if ({add_valid, mult_valid, fma_valid} !== 3'b111)
            $fatal(1, "Result valid missing; check IP latency and flow control");
        if (add_result !== expected_add)
            $fatal(1, "Add/sub: got %h expected %h", add_result, expected_add);
        if (mult_result !== expected_mult)
            $fatal(1, "Multiply: got %h expected %h", mult_result, expected_mult);
        if (fma_result !== expected_fma)
            $fatal(1, "FMA: got %h expected %h", fma_result, expected_fma);
    endtask

    initial begin
        // Exact FP16 values, covering both signs and operation selection.
        // a=1.5, b=2, c=0.5: add=3.5, multiply=3, FMA=3.5.
        check_case(16'h3e00, 16'h4000, 16'h3800, 0,
                   16'h4300, 16'h4200, 16'h4300);
        check_case(16'h3e00, 16'h4000, 16'h3800, 1,
                   16'hb800, 16'h4200, 16'h4300);
        // a=-2, b=0.5, c=1: add=-1.5, multiply=-1, FMA=0.
        check_case(16'hc000, 16'h3800, 16'h3c00, 0,
                   16'hbe00, 16'hbc00, 16'h0000);
        check_case(16'hc000, 16'h3800, 16'h3c00, 1,
                   16'hc100, 16'hbc00, 16'h0000);
        $display("PASS: FP16 add, subtract, multiply, FMA, and zero latency");
        $finish;
    end
    initial begin
        #1000;
        $fatal(1, "Timeout");
    end
endmodule

