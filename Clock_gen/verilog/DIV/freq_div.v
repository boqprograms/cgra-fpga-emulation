module freq_div(
    input  rstn_i,
    input  clk_osc,
    output clk_div,
    input [2:0] div_sel_i
);  

    reg clk_div2;
    reg clk_div4;
    reg clk_div8;
    reg clk_div16;

    always @(posedge clk_osc or negedge rstn_i) begin
        if (!rstn_i)
            clk_div2 <= 1'b0;
        else
            clk_div2 <= ~clk_div2;
    end

    always @(posedge clk_div2 or negedge rstn_i) begin
        if (!rstn_i)
            clk_div4 <= 1'b0;
        else
            clk_div4 <= ~clk_div4;
    end

    always @(posedge clk_div4 or negedge rstn_i) begin
        if (!rstn_i)
            clk_div8 <= 1'b0;
        else
            clk_div8 <= ~clk_div8;
    end

    always @(posedge clk_div8 or negedge rstn_i) begin
        if (!rstn_i)
            clk_div16 <= 1'b0;
        else
            clk_div16 <= ~clk_div16;
    end

    div_mux div_mux_inst0(
        .clk_osc(clk_osc), 
        .clk_div2(clk_div2), 
        .clk_div4(clk_div4), 
        .clk_div8(clk_div8), 
        .clk_div16(clk_div16), 
        .clk_div(clk_div), 
        .div_sel(div_sel_i)
        );
  
endmodule



