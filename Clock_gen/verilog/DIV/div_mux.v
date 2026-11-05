module div_mux(clk_osc, clk_div2, clk_div4, clk_div8, clk_div16, clk_div, div_sel);
    input  clk_osc;
    input  clk_div2;
    input  clk_div4;
    input  clk_div8;
    input  clk_div16;
    input [2:0] div_sel;
    output clk_div;

    reg mux_sig [3:0];

    CKMUX2D2 CKMUX2D2_inst0(
        .I0(clk_osc),
        .I1(clk_div2), 
        .S(div_sel[0]), 
        .Z(mux_sig[0])
    );

    CKMUX2D2 CKMUX2D2_inst1(
        .I0(clk_div4),
        .I1(clk_div8), 
        .S(div_sel[0]), 
        .Z(mux_sig[1])
    );

    CKMUX2D2 CKMUX2D2_inst2(
        .I0(mux_sig[0]),
        .I1(mux_sig[1]), 
        .S(div_sel[1]), 
        .Z(mux_sig[2])
    );

    CKMUX2D2 CKMUX2D2_inst3(
        .I0(mux_sig[2]),
        .I1(clk_div16), 
        .S(div_sel[2]), 
        .Z(mux_sig[3])
    );

    CKBD4 CKBD4_inst0(.I(mux_sig[3]),.Z(clk_div));

endmodule



