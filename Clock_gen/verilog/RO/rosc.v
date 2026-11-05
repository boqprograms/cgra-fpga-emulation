module rosc(
    input  rstn_i,
    output clk_osc,
    input [1:0] osc_sel_i
);  

    wire clk_inv;

    CKND2D4 CKND2D4_inst(
        .A1(rstn_i),
        .A2(clk_osc),
        .ZN(clk_inv)
    ); 

    delay_mux delay_mux_inst(
      .clk_inv(clk_inv),  
      .clk_osc(clk_osc),
      .osc_sel(osc_sel_i)   
    );

endmodule



