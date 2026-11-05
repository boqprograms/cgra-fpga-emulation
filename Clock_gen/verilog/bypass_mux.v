module bypass_mux(clk_div, clk_i, bypass_i, rstn_i, clk_o,slow_clk_o);
    input  clk_div;
    input  clk_i;
    input  bypass_i;
    input  rstn_i;
    output clk_o;
    output reg slow_clk_o;
    wire clk_bypass;
    reg [9:0] cnt;

    CKMUX2D2 CKMUX2D2_inst0(
        .I0(clk_div),
        .I1(clk_i), 
        .S(bypass_i), 
        .Z(clk_bypass)
    );
    
    CKBD4 CKBD4_inst0(.I(clk_bypass),.Z(clk_o));

    always @(posedge clk_bypass or negedge rstn_i) begin
    if (!rstn_i) begin
        cnt         <= 10'd0;
        slow_clk_o  <= 1'b0;
    end else if (cnt == 10'd511) begin
        cnt         <= 10'd0;
        slow_clk_o <= ~slow_clk_o;
    end else begin
        cnt <= cnt + 10'd1;
    end
end

endmodule



