module delay_mux(clk_inv, osc_sel, clk_osc);
    input clk_inv;
    input [1:0] osc_sel;
    output  clk_osc;

    wire [3:0] clk_sig;
    wire [1:0] mux_sig;

    delay_cell0 delay_cell0_inst0(.din(clk_inv),.dout(clk_sig[0]));
    delay_cell1 delay_cell1_inst0(.din(clk_sig[0]),.dout(clk_sig[1]));
    delay_cell1 delay_cell1_inst1(.din(clk_sig[1]),.dout(clk_sig[2]));
    delay_cell1 delay_cell1_inst2(.din(clk_sig[2]),.dout(clk_sig[3]));


    CKMUX2D2 CKMUX2D2_inst0(
        .I0(clk_sig[0]),
        .I1(clk_sig[1]), 
        .S(osc_sel[0]), 
        .Z(mux_sig[0])
    );

    CKMUX2D2 CKMUX2D2_inst1(
        .I0(clk_sig[2]),
        .I1(clk_sig[3]), 
        .S(osc_sel[0]), 
        .Z(mux_sig[1])
    );

    CKMUX2D2 CKMUX2D2_inst2(
        .I0(mux_sig[0]),
        .I1(mux_sig[1]), 
        .S(osc_sel[1]), 
        .Z(clk_osc)
    );

endmodule



