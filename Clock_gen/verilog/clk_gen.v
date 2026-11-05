module clk_gen(
    input  rstn_i,
    input  bypass_i,
    input  clk_i,
    output clk_o,
    output slow_clk_o, 
    input [1:0] osc_sel_i,
    input [2:0] div_sel_i
    );

    wire clk_div;
    wire clk_osc;
    wire clk_osc_buff;

    CKBD4 CKBD4_inst0(
        .I(clk_osc),
        .Z(clk_osc_buff)
    );

    rosc rosc_inst0(
    .rstn_i(rstn_i),
    .clk_osc(clk_osc),
    .osc_sel_i(osc_sel_i)
    );  

    freq_div freq_div_inst0(
    .rstn_i(rstn_i),
    .clk_osc(clk_osc_buff),
    .clk_div(clk_div),
    .div_sel_i(div_sel_i)
    );  

    bypass_mux bypass_mux_inst0(
    .clk_div(clk_div), 
    .clk_i(clk_i), 
    .bypass_i(bypass_i), 
    .rstn_i(rstn_i),
    .clk_o(clk_o),
    .slow_clk_o(slow_clk_o)
    );

endmodule



